# 部级文件上传跨进程锁后续方案

本文用于后续启动 new feature 时作为背景材料。当前 `gate-ministry-entry-contract` feature 已经为 `/api/ministry/file` 增加了单进程内分片锁，但多 worker、多实例部署下仍需要更强的跨进程锁策略。

## 背景

部级文件入口处理的是分片上传：

```text
接收 fileChunk
  -> 保存 {fileChunkID}.part
  -> 扫描已接收分片
  -> 收齐后合并
  -> 解密
  -> 解压
  -> 保存最终文件
  -> 清理临时目录
```

这类流程天然存在并发风险。如果同一个 `orderID + fileID` 的多个请求同时进入，可能同时写同一个目录、同时判断“分片已收齐”、同时合并、同时清理临时文件。

当前 feature 已经在 `file_services.py` 中新增了进程内锁：

```python
_FILE_LOCKS: dict[tuple[int, str, str], asyncio.Lock] = {}

def _file_lock(order_id: str, file_id: str | None = None) -> asyncio.Lock:
    ...
```

它按当前 event loop、`orderID`、`fileID` 生成 `asyncio.Lock`，可以保护单个 Python 进程内的并发。

## 当前现状

当前锁能覆盖：

```text
单 uvicorn worker
单 Python 进程
本地开发环境
单实例部署
```

例如同一个进程里同时收到两个相同 `orderID + fileID` 的分片请求时，一个请求会等待另一个请求完成，避免同时写 `.part` 或同时合并。

但它覆盖不了：

```text
uvicorn --workers 4
gunicorn 多 worker
Docker/K8s 多副本
多台后端机器
多个进程共享同一个 CHUNK_ROOT / FILE_STORAGE_ROOT
```

原因是 `_FILE_LOCKS` 是进程内内存字典。每个 worker 进程都有自己的 `_FILE_LOCKS`，进程 A 和进程 B 互相看不到对方的锁。

## 当前风险

如果生产存在多 worker 或多实例，并且这些实例共享文件目录，可能出现：

1. 两个进程同时写同一个 `{fileChunkID}.part`。
2. 一个进程正在合并，另一个进程又写入或替换分片。
3. 两个进程都判断分片已收齐，然后同时合并和解压。
4. 一个进程合并后清理临时目录，另一个进程还在读取分片。
5. 返回给部级的 `receivedChunks/unpackStatus` 与真实文件状态不一致。

当前代码已经使用临时文件和 `os.replace()` 降低单文件半写入风险，但这不能替代跨进程互斥。

## 预期目标

后续 feature 的目标不是重写文件上传业务，而是补齐文件分片处理的跨进程互斥能力。

期望效果：

1. 同一个 `orderID + fileID` 在任意 worker/实例中同一时间只有一个处理者进入关键区。
2. 不同 `orderID + fileID` 的文件可以并行处理。
3. 锁有 TTL，避免进程崩溃后永久死锁。
4. 释放锁时校验 owner token，避免误删其他进程后来获得的锁。
5. 本地单进程测试仍然简单，最好保留 in-process fallback。
6. 锁失败或超时应返回明确错误，不能继续无锁处理同一文件。

## 修改思路

### 方案 A：部署约束，文件入口单 worker

通过部署约束保证 `/api/ministry/file` 只由一个 worker/实例处理。

可选方式：

```text
文件入口独立服务，workers=1
网关将 /api/ministry/file 路由到单副本实例
生产不共享上传目录，每实例独立处理完整文件
```

优点：

- 代码改动最少。
- 风险低，适合短期上线或临时环境。

缺点：

- 依赖运维约束，容易被未来扩容打破。
- 吞吐能力有限。
- 无法从代码层面保证安全。

适用场景：

```text
短期本地/测试环境
明确生产部署就是单实例
文件上传量很小
```

### 方案 B：Redis 分布式锁

使用 Redis `SET key value NX PX ttl` 实现跨进程锁。

锁 key：

```text
ministry:file-lock:{orderID}:{fileID}
```

锁 value：

```text
uuid owner token
```

加锁：

```text
SET key owner_token NX PX ttl_ms
```

释放：

使用 Lua 脚本保证只删除自己的锁：

```lua
if redis.call("GET", KEYS[1]) == ARGV[1] then
  return redis.call("DEL", KEYS[1])
else
  return 0
end
```

优点：

- 项目已经需要 Redis，本地也计划使用真实 Redis。
- 多 worker、多实例都能共享锁。
- TTL 可以处理进程异常退出。
- 锁粒度可以做到 `orderID + fileID`，不会阻塞不同文件。

缺点：

- 需要确认生产 Redis 可用性。
- 需要处理获取锁超时、TTL 设置、释放失败等边界。
- 长时间合并/解压时可能需要合理 TTL，必要时做续租。

推荐程度：高。

### 方案 C：PostgreSQL advisory lock

使用 PostgreSQL advisory lock，例如：

```text
pg_advisory_lock(hash(orderID, fileID))
pg_advisory_unlock(hash(orderID, fileID))
```

或使用 transaction-level advisory lock：

```text
pg_advisory_xact_lock(...)
```

优点：

- 不额外依赖 Redis。
- DB 是现有强依赖，跨 worker/实例可见。

缺点：

- 文件处理流程不一定天然绑定一个长事务。
- 如果用 session-level lock，需要谨慎管理连接生命周期。
- 如果文件合并/解压耗时较长，占用 DB 连接不太理想。

适用场景：

```text
Redis 不可用
文件处理很短
团队更熟悉 Postgres 锁
```

推荐程度：中。

### 方案 D：文件锁

使用本机或共享文件系统上的 lock file。

优点：

- 不依赖 Redis/DB。
- 对单机多进程有效。

缺点：

- Windows/Linux 实现差异大。
- 网络共享文件系统上的锁语义不一定可靠。
- 多机器部署时风险高。

推荐程度：低。除非确认部署是单机多进程且文件系统锁语义可靠。

## 推荐方案

优先推荐方案 B：Redis 分布式锁。

原因：

1. 当前项目已经引入 Redis，本地环境也要求真实 Redis。
2. 文件上传锁的语义和 Redis 分布式锁匹配度高。
3. 对多 worker、多实例的保护比进程内锁完整。
4. 不需要为文件处理长时间占用数据库连接。

短期如果生产明确只有单 worker，可以先保留当前 in-process lock，并在 ops 文档中明确部署约束。但只要未来可能多 worker 或多副本，就应该做 Redis 锁 feature。

## 建议实现步骤

1. 新增文件锁抽象，例如：

```text
backend/app/integrations/ministry_conn/services/file_lock.py
```

定义统一接口：

```python
class FileTransferLock:
    async def acquire(self, order_id: str, file_id: str) -> bool: ...
    async def release(self) -> None: ...
```

2. 提供 Redis 实现：

```text
RedisFileTransferLock
```

职责：

- 生成 lock key。
- 生成 owner token。
- 使用 `SET NX PX` 加锁。
- 支持短时间等待/重试。
- 使用 Lua 脚本安全释放。

3. 保留进程内 fallback：

```text
InProcessFileTransferLock
```

用于：

- 本地无 Redis 的极简测试。
- 单元测试。
- DEBUG 环境明确允许 fallback。

生产不建议 silent fallback。Redis 不可用时应该返回错误或让服务启动失败，避免误以为有跨进程保护。

4. 在 `FileService.receive()` 中替换当前 `_file_lock()`：

```text
parse filename
  -> acquire distributed lock(orderID, fileID)
  -> 保存分片/扫描/合并/清理
  -> release lock
```

5. 增加配置项：

```text
MINISTRY_FILE_LOCK_BACKEND=redis|inprocess
MINISTRY_FILE_LOCK_TTL_SECONDS=300
MINISTRY_FILE_LOCK_WAIT_SECONDS=10
MINISTRY_FILE_LOCK_RETRY_INTERVAL_MS=100
```

6. 增加日志和错误响应：

如果获取锁超时：

```text
statusCode = report_other_error
unpackStatus = failed
unpackMessage = file transfer is busy, retry later
```

是否返回 busy 还是 pending，需要和维护人员确认。

## 建议测试用例

1. 同进程两个相同 `orderID + fileID` 请求串行执行。
2. Redis lock 获取失败时，不进入分片写入逻辑。
3. Redis lock 释放时 owner token 不匹配，不删除别人的锁。
4. Redis lock TTL 到期后，后续请求可以重新获取锁。
5. 不同 `fileID` 的请求可以并发。
6. 合并/解压异常时仍释放锁。
7. Redis 不可用且配置为 `redis` 时，返回明确错误或启动失败。
8. 配置为 `inprocess` 时，当前本地测试仍可运行。

## 需要确认的问题

1. 生产部署是否会使用多 worker、多副本或多台机器？
2. `/api/ministry/file` 的上传目录是否是共享目录？
3. 生产 Redis 是否可作为关键路径依赖？
4. 文件合并和解压最长可能耗时多久，用于确定 lock TTL。
5. 锁等待超时时应返回“稍后重试”、`pending`，还是 `failed`？
6. 部级是否会并发上传同一个 `orderID + fileID` 的不同分片，还是严格串行？

## 与当前 feature 的关系

当前 `gate-ministry-entry-contract` feature 先保留进程内锁是合理的：

- 它已经解决单进程并发写文件问题。
- 不引入新的 Redis 锁抽象，避免扩大当前协议入口重构范围。
- 跨进程锁需要结合部署方式和 Redis 可用性单独确认。

后续可单独启动 feature，例如：

```text
ministry-file-distributed-lock
```

该 feature 应基于当前 feature 分支继续开发。
