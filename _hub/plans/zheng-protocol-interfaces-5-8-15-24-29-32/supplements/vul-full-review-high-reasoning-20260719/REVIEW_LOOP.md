# VUL High Reasoning Review Loop

## Round 42 完整裁决 - 2026-07-20

### Reviewer Findings

- Reviewer A：无问题。
- Reviewer B：1 个 P2。
- Reviewer C：2 个 P2。
- 去重后：3 个 P2。

### Main-Agent Adjudication

| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| 序列同步使用早期 `last_value`，在线写入期间可能把序列调低 | B | P2 | ACCEPT_CURRENT_FEATURE | 改为逐表取得与 DML 冲突的锁后重新读取最新 `MAX` 和序列状态，仅在下一序列值不够时向前推进 |
| 序列和表对象名直接插入特权 SQL，可被特殊对象名改变 SQL 结构 | C | P2 | ACCEPT_CURRENT_FEATURE | 只读取 PostgreSQL 目录中有字段归属关系的序列，schema/table/column/sequence 全部通过方言标识符引用，`setval` 对象和值使用绑定参数 |
| 连接失效任务本身失败时可能覆盖原始或随后到达的取消 | C | P2 | ACCEPT_CURRENT_FEATURE | 失效助手分别返回新增取消与失效异常；原始取消或清理期间新增取消优先传播，失效异常保留为异常链 |

### Code Changes

- `utils/sync_sequence.py`：按 `pg_depend`/`pg_attribute` 解析真实序列归属；安全引用标识符；逐表写锁后读取最新状态；使用 `setval(..., false)` 设置准确的下一个值，禁止回退。
- `app/tasks/scheduler.py`：连接失效失败与取消分别保留，取消语义优先且连接清理仍等待确定终态。
- `tests/test_sync_sequence_security.py`：真实 PostgreSQL 覆盖特殊引号/分号对象名、空表首值、非空表下一值和并发未提交写入。
- `tests/test_scheduler_scan_contract.py`：覆盖取消后连接失效也失败的异常优先级。

### Verification

- RED：调度失效异常、目录安全引用、并发写入三项 `3 failed`。
- GREEN：三项边界 `3 passed`；调度/持久化/生命周期/序列聚合 `184 passed`。
- 真实 PostgreSQL：同步等待未提交写入，提交后读取最新最大 ID，下一默认 ID 为 `51`；特殊对象名只修改目录关联序列；空表首值为 `1`，最大 ID `8` 后下一值为 `9`。
- 完整后端：`1935 passed, 14 skipped`。
- 生产后端凭据 URL 扫描、改动 Python Ruff `E9/F/I`、`git diff --check`：PASS。
- 本轮未改前端；Round 40 同工作树应用侧 `402 passed`、前端生产构建 PASS。

### Deferred / Rejected / Escalated

- Deferred：无。
- Rejected：无。
- Escalated：Git 历史中已暴露的测试库管理员密码仍需项目组轮换。

### Next Step

- 按用户要求暂停，不启动 Round 43。恢复时由固定 A/B/C reviewer 对 Round 42 修复后的完整 diff 复审；因此 review loop 当前尚未满足“同一轮无新增或未解决 P0/P1/P2”的正式 stop condition。

## Round 41 完整裁决 - 2026-07-20

### Reviewer Findings

- Reviewer A：1 个 P3。
- Reviewer B：1 个 P3，与 A 重复。
- Reviewer C：1 个 P1。
- 去重后：1 个 P1、1 个 P3。

### Main-Agent Adjudication

| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| 两份序列同步脚本在当前受跟踪树中硬编码可直接使用的 PostgreSQL 管理员 DSN | C | P1 | ACCEPT_CURRENT_FEATURE | 本次范围为全量 VUL 审查；删除明文 DSN，脚本改为显式环境变量注入，兼容入口复用唯一实现；历史中已暴露的密码仍需项目组轮换 |
| advisory 获取先发生普通错误、连接失效期间再收到取消时会传播原错误而非取消 | A/B | P3 | ACCEPT_CURRENT_FEATURE | 连接仍会安全失效，但关闭语义和故障记录不准确；失效助手返回新增取消后，清理完成再传播 `CancelledError` |

### Code Changes

- `utils/sync_sequence.py`：唯一序列同步实现，要求显式 `SYNC_SEQUENCE_DATABASE_URL`，缺失时拒绝执行。
- `sync_sequence.py`：保留原入口但仅转发到唯一实现，不再复制代码或携带凭据。
- `app/tasks/scheduler.py`：连接失效期间到达的新取消在清理完成后恢复取消语义。
- `tests/test_sync_sequence_security.py`、`tests/test_scheduler_scan_contract.py`：新增凭据、配置注入、入口复用和取消语义合同。
- 调度测试中固定到 `2026-07-20 10:30` 的时间夹具在本轮运行期间过期，改为相对数据库时间，消除与业务无关的时间炸弹。

### Verification

- RED：凭据/入口合同 `4 failed`；取消语义合同在夹具修正后 `1 failed`。
- GREEN：新增合同 `5 passed`；真实 PostgreSQL 保护集 `135 passed`；调度、持久化、生命周期聚合 `181 passed`。
- 受跟踪生产后端文件扫描：不存在带密码的 PostgreSQL URL。
- 完整后端：`1932 passed, 14 skipped`；本轮未改前端，Round 40 前端生产构建和应用侧 `402 passed` 基线保持有效。
- 改动 Python Ruff `E9/F/I`、`git diff --check`：PASS。

### Deferred / Rejected / Escalated

- Deferred：无。
- Rejected：无。
- Escalated：已进入 Git 历史的测试库管理员密码必须由项目组轮换；代码仓无法撤销既有泄露。

### Next Step

- 继续 Round 42，由固定 A/B/C reviewer 复审更新后的完整 diff；代码侧无新增或未解决 P0/P1/P2 后，再单独确认外部凭据轮换处置。

## Round 40 完整裁决 - 2026-07-20

### Reviewer Findings

- Reviewer A：无问题。
- Reviewer B：1 个 P1。
- Reviewer C：无问题。
- 去重后：1 个 P1。

### Main-Agent Adjudication

| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| advisory lock 获取期间被取消时，服务端可能已持锁但客户端尚未得到结果，连接可能带锁返回池中 | B | P1 | ACCEPT_CURRENT_FEATURE | 获取和提交阶段的任意异常或取消均进入重复取消安全的连接失效流程；只有物理会话被隔离后才传播原异常，消除不确定获取窗口 |

### Code Changes

- `app/tasks/scheduler.py`：把 advisory-lock 获取/提交纳入不确定结果保护；抽取可靠连接失效助手，并与解锁失败路径共用。
- `tests/test_scheduler_scan_contract.py`：覆盖获取阶段取消及连续取消不得打断连接失效。
- `tests/test_round11_persistence_recovery.py`：使用真实 PostgreSQL 在服务端锁请求已执行后取消，验证独立连接能重新取得并释放同一锁键。

### Verification

- RED：获取阶段取消后未开始连接失效，新增单元测试 `1 failed`。
- GREEN：取消竞态单元测试 `1 passed`；真实 PostgreSQL 不确定获取恢复 `1 passed`。
- 调度、持久化、生命周期聚合：`176 passed`。
- 完整后端：`1927 passed, 14 skipped`；应用侧：`402 passed`；前端生产构建：PASS。
- 改动 Python Ruff `E9/F/I`、`git diff --check`：PASS。

### Deferred / Rejected

- Deferred：无。
- Rejected：无。
- Escalated：无。

### Next Step

- 继续 Round 41，由固定 A/B/C reviewer 复审更新后的完整 diff；本轮无新增或未解决 P0/P1/P2 才满足 stop condition。

## Round 39 完整裁决 - 2026-07-20

### Reviewer Findings

- Reviewer A：无问题。
- Reviewer B：无问题。
- Reviewer C：1 个 P1、1 个 P2。
- 去重后：1 个 P1、1 个 P2。

### Main-Agent Adjudication

| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| advisory unlock 的首次 shield 后直接等待仍可被后续取消打断 | C | P1 | ACCEPT_CURRENT_FEATURE | 解锁任务改用统一重复取消安全等待；解锁失败或返回 false 时 invalidate 连接，禁止带 session advisory lock 返回连接池 |
| 子任务完成与调用方取消同一事件循环轮次发生时可能吞掉取消 | C | P2 | ACCEPT_CURRENT_FEATURE | 等待助手通过当前等待者 `Task.cancelling()` 计数区分调用方新增取消与子任务自身取消，不再仅依赖子任务 `done()` |

### Code Changes

- `app/tasks/scheduler.py`：advisory unlock 复用重复取消安全等待，并在解锁结果不确定时使连接失效；清理等待按等待者取消计数保留同轮取消信号。
- `tests/test_scheduler_scan_contract.py`：覆盖三次连续取消期间 advisory unlock 不得提前结束，以及子任务完成/等待者取消同轮竞态。

### Verification

- RED：advisory unlock 三次取消 `1 failed`；同轮完成/取消 `1 failed`。
- GREEN：两项边界 `2 passed`；调度、持久化、生命周期聚合 `174 passed`。
- 完整后端 `1925 passed, 14 skipped`；应用侧 `402 passed`；前端生产构建：PASS。
- 改动 Python Ruff `E9/F/I`、`git diff --check`：PASS。

### Deferred / Rejected

- Deferred：无。
- Rejected：无。
- Escalated：无。

### Next Step

- 继续 Round 40，由固定 A/B/C reviewer 复审更新后的完整 diff；本轮无新增或未解决 P0/P1/P2 才满足 stop condition。

## Round 38 完整裁决 - 2026-07-20

### Reviewer Findings

- Reviewer A：1 个 P1。
- Reviewer B：2 个 P2。
- Reviewer C：1 个 P1。
- 去重后：2 个 P1、1 个 P2；连续取消由 B/C 重复报告，并按较高等级 P1 裁决。

### Main-Agent Adjudication

| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| 服务关闭只发出 APScheduler 取消，不等待两条扫描任务链完成收尾 | A | P1 | ACCEPT_CURRENT_FEATURE | 新增异步关闭，显式跟踪两条父任务链；停止新调度后等待活动任务、注册 worker、线程调用和租约清理，再清空状态并结束 lifespan |
| 重复取消可打断同步 SDK 线程等待并提前释放租约 | B/C | P1 | ACCEPT_CURRENT_FEATURE | 统一清理等待循环使用 `shield` 吸收任意次数取消，子任务达到确定终态后再传播取消；operation、heartbeat 与租约释放使用同一规则 |
| 到期轮次健康判断重新依赖应用节点时钟 | B | P2 | ACCEPT_CURRENT_FEATURE | 锁行会话内读取 PostgreSQL 北京时间并用于到期、租约和 wakeup 判断；真实 PostgreSQL 以相反节点时钟验证；旧主 job 还需处于 misfire 窗口内 |

### Code Changes

- `app/tasks/scheduler.py`：增加重复取消安全的任务等待、同步 SDK 线程等待、两条父 job 跟踪和 `stop_async()`；生产关闭入口等待异步收尾；持久对账读取数据库时钟并排除已超 misfire 的旧主 job。
- `tests/test_scheduler_scan_contract.py`：覆盖连续取消、异步关闭等待、DetectionTask/Ministry Task 两个真实入口跟踪。
- `tests/test_round11_persistence_recovery.py`：真实 PostgreSQL 验证应用节点时钟落后时仍按数据库时钟恢复已到期轮次。

### Verification

- RED：连续取消 `1 failed`；异步关闭 `1 failed`；数据库时钟真库 `1 failed`。
- GREEN：连续取消与异步关闭 `2 passed`；数据库时钟真库 `1 passed`；两条实际任务入口关闭 `2 passed`。
- 调度契约 `106 passed`；调度、持久化、生命周期聚合 `170 passed`。
- 完整后端 `1923 passed, 14 skipped`；应用侧 `402 passed`；前端生产构建：PASS。
- 改动 Python Ruff `E9/F/I`、`git diff --check`：PASS。
- 测试说明：首次异步关闭 RED 在能力缺失断言前创建了阻塞任务，夹具未进入回收导致 pytest 等待；补齐测试自身 `finally` 后重新确认产品断言失败，不计为生产问题。

### Deferred / Rejected

- Deferred：无。
- Rejected：无。
- Escalated：无。

### Next Step

- 继续 Round 39，由固定 A/B/C reviewer 复审更新后的完整 diff；本轮无新增或未解决 P0/P1/P2 才满足 stop condition。

## Round 37 完整裁决 - 2026-07-20

### Reviewer Findings

- Reviewer A：1 个 P2。
- Reviewer B：1 个 P2。
- Reviewer C：1 个 P1。
- 去重后：1 个 P1、2 个 P2，无重复项。

### Main-Agent Adjudication

| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| claim retry misfire 后，参数匹配但下一唤醒已到下周期的主 job 会阻断旧轮次接管 | C | P1 | ACCEPT_CURRENT_FEATURE | 到期轮次只有存在有效租约、近期主唤醒或仍在 misfire 宽限内的确定性 retry job 才能视为健康，否则立即按数据库原轮次重注册 |
| job 匹配快速返回会回滚 `_recover_running_execution_id` 的重复记录清理 | A | P2 | ACCEPT_CURRENT_FEATURE | 注册恢复和周期对账在 DetectionTask 健康 job 快速返回前提交当前事务；两条真库路径均验证旧记录落为失败 |
| 父调度协程取消后未等待 operation/heartbeat 清理就释放租约 | B | P2 | ACCEPT_CURRENT_FEATURE | 先取消并等待业务 operation 完成，再取消并等待 heartbeat，最后释放租约；同步扫描器 SDK 调用通过统一线程包装等待底层调用结束后传播取消 |

### Code Changes

- `app/tasks/scheduler.py`：确定性 claim-retry job ID；到期轮次的租约和可执行唤醒检查；健康 job 快速返回提交；取消时子任务有序收尾；全部扫描器同步调用使用取消安全的线程包装。
- `tests/test_scheduler_scan_contract.py`：覆盖丢失 retry 后旧轮次恢复、有效 retry 保持、快速路径提交、租约释放顺序和同步线程取消等待。
- `tests/test_detection_task_rerun_pg.py`：真实 PostgreSQL 分别验证注册恢复和周期对账会提交重复运行记录清理。

### Verification

- RED：三项 reviewer 缺口 `4 failed`；同步线程取消边界 `1 failed`。
- GREEN：Round 37 聚焦 `5 passed`；调度契约 `104 passed`；真实 PostgreSQL 快速路径 `2 passed`。
- 调度、持久化、生命周期聚合：`167 passed`；完整后端：`1918 passed, 14 skipped`；应用侧：`402 passed`。
- 前端生产构建、改动 Python Ruff `E9/F/I` 和 `git diff --check`：PASS。

### Deferred / Rejected

- Deferred：无。
- Rejected：无。
- Escalated：无。

### Next Step

- 继续 Round 38，由固定 A/B/C reviewer 复审更新后的完整 diff；本轮无新增或未解决 P0/P1/P2 才满足 stop condition。

## Round 36 完整裁决 - 2026-07-20

### Reviewer Findings

- Reviewer A：1 个 P1、1 个 P2。
- Reviewer B：无问题。
- Reviewer C：2 个 P1。
- 去重后：2 个 P1、1 个 P2；A/C 重复报告了本地 job 仅按存在性判断的问题。

### Main-Agent Adjudication

| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| APScheduler job 存在但携带旧轮次或旧 execution_id 时被误判为已对账 | A/C | P1 | ACCEPT_CURRENT_FEATURE | 对账必须锁行重载当前状态，并严格比较 job 的任务 ID、轮次和执行记录；缺失轮次参数也不得视为匹配 |
| 注册恢复使用无锁 ORM 快照，可在等待期间覆盖较新的显式注册 | C | P1 | ACCEPT_CURRENT_FEATURE | 注册恢复改为 `SELECT FOR UPDATE + populate_existing`，锁后及执行记录恢复后再次核对代际 |
| 抢锁失败的 DateTrigger 重试没有统一 misfire 宽限 | A | P2 | ACCEPT_CURRENT_FEATURE | claim retry 与主任务、周期对账统一使用可配置的 300 秒 misfire 宽限 |

### Code Changes

- `app/tasks/scheduler.py`：增加本地 job 与数据库当前轮次的严格语义比较；对账不再因 job 仅仅存在就跳过；注册恢复锁行重载并重复核对代际；claim retry 补齐 misfire 宽限。
- `tests/test_scheduler_scan_contract.py`：覆盖旧轮次/旧 execution_id 替换、正确 job 保持、空轮次拒绝、显式注册竞态、现存 job 仍参与对账和 retry misfire 配置。

### Verification

- RED：首批 5 个缺口用例 `5 failed`；严格空轮次边界 `1 failed`。
- GREEN：调度契约 `99 passed`；真实 PostgreSQL 运行期对账预检 `1 passed`；调度、持久化和生命周期聚合 `159 passed`。
- 完整后端回归：`1911 passed, 14 skipped`；应用侧：`402 passed`；前端生产构建：PASS。
- 改动 Python Ruff `E9/F/I`、`git diff --check`：PASS。
- 环境说明：一次并行应用侧测试使用了尚未建立 schema 的新隔离库，fixture 阶段产生 5 个错误；按既有顺序复用后端全量创建的本地 `codex_vul_full_review` 后，单例和全量均通过，不属于生产或测试代码缺陷。

### Deferred / Rejected

- Deferred：无。
- Rejected：无。
- Escalated：无。

### Next Step

- 继续 Round 37，由固定 A/B/C reviewer 复审更新后的完整 diff；本轮无新增或未解决 P0/P1/P2 才满足 stop condition。

## Round 35 完整裁决 - 2026-07-20

### Reviewer Findings

- Reviewer A：1 个 P1、1 个 P2。
- Reviewer B：1 个 P1、1 个 P2。
- Reviewer C：2 个 P1、1 个 P2。
- 去重后：4 个 P1、1 个 P2；单条坏任务阻断整批由三位 reviewer 重复报告。

### Main-Agent Adjudication

| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| 对账旧快照可分配更高代际并覆盖较新的显式注册 | A | P1 | ACCEPT_CURRENT_FEATURE | 每候选先预留代际，再锁行重载；更晚显式注册推进代际后，旧对账不得持久轮次或替换 job |
| 行锁内 stale 分支仍把旧 execution_id 同步到新轮次 | C | P1 | ACCEPT_CURRENT_FEATURE | 所有跨轮次同步统一清空旧执行 ID，新轮次从数据库恢复当前记录 |
| map 中失效 job 被当成真实注册，DateTrigger misfire 后任务永久丢失 | C | P1 | ACCEPT_CURRENT_FEATURE | 对账通过 APScheduler `get_job` 核实并清理 stale map；持久任务配置 300 秒可调 misfire 宽限 |
| 单条候选异常跳过同批后续任务并阻断另一条链 | A/B/C | P1 | ACCEPT_CURRENT_FEATURE | 两条链分别查询，逐候选隔离异常；失败候选进入有界注册重试，后续候选继续处理 |
| 全部本地 job ID 展开为 SQL NOT IN，参数量无界 | B | P2 | ACCEPT_CURRENT_FEATURE | SQL 只使用游标和固定 LIMIT 扫描 ID，本地存活状态在 Python 中核实 |

### Code Changes

- `app/tasks/scheduler.py`：对账拆为固定批量 ID 查询、真实 job 核实、代际预留后锁行重载、逐候选隔离四步；统一 stale 执行 ID 语义。
- `app/config.py`、`.env.example`：增加可配置 misfire 宽限。
- `tests/test_scheduler_scan_contract.py`：覆盖坏候选隔离、双链独立、stale map、代际竞态、SQL 参数边界、行锁 stale 分支和 misfire 配置。
- Round 34 真实 PostgreSQL 运行期重跑发现用例继续通过。

### Verification

- RED：新增边界合同共 `8 failed`。
- GREEN：边界合同 `8 passed`；真实 PostgreSQL 运行期发现 `1 passed`。
- 调度、生命周期与真库聚焦回归：`182 passed`。
- 完整后端回归：`1905 passed, 14 skipped`。
- 应用侧基线：`402 passed`；前端生产构建：PASS。
- 改动文件 Ruff `E9/F/I`、`git diff --check`：PASS。

### Deferred / Rejected

- Deferred：无。
- Rejected：无。
- Escalated：无。

### Next Step

- 继续 Round 36，由固定 A/B/C reviewer 复审更新后的完整 diff；本轮无新增或未解决 P0/P1/P2 才满足 stop condition。

## Round 34 完整裁决 - 2026-07-20

### Reviewer Findings

- Reviewer A：1 个 P1。
- Reviewer B：无问题。
- Reviewer C：1 个 P1。
- 去重后：2 个 P1。

### Main-Agent Adjudication

| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| 运行期新建/重跑只注册当前实例，当前实例退出后其他存活实例无法发现 | A | P1 | ACCEPT_CURRENT_FEATURE | 每个实例增加有界、可配置的数据库调度对账，分批发现本实例缺失任务并复用持久租约防重 |
| 旧轮次同步到新轮次时携带旧 execution_id，可能悬挂人工重跑记录 | C | P1 | ACCEPT_CURRENT_FEATURE | 数据库轮次变化后同步 job 时清空旧执行 ID；新轮次启动时从数据库恢复当前运行记录 |

### Code Changes

- `app/tasks/scheduler.py`：增加每实例周期持久任务对账、分批游标和缺失任务注册；跨轮次同步不再继承旧执行 ID。
- `app/config.py`、`.env.example`：增加对账间隔和单批上限配置。
- `tests/test_scheduler_scan_contract.py`：覆盖对账 job 启动、双任务链缺失注册和跨轮次执行 ID 清理。
- `tests/test_round11_persistence_recovery.py`：真实 PostgreSQL 验证已在线实例可发现运行期人工重跑及其执行记录。

### Verification

- RED：跨轮次执行 ID、周期对账注册和对账方法 `3 failed`；真实 PostgreSQL 运行期发现 `1 failed`。
- GREEN：最小行为与真库集合 `4 passed`；期间 1 个单测仅缺少显式 `execution_id=None` 期望，补齐夹具后通过。
- 调度、生命周期与真实 PostgreSQL 聚焦回归：`177 passed`。
- 完整后端回归：`1900 passed, 14 skipped`。
- 应用侧基线：`402 passed`；前端生产构建：PASS。
- 改动文件 Ruff `E9/F/I`、`git diff --check`：PASS。

### Deferred / Rejected

- Deferred：无。
- Rejected：显式 `execution_id=None` 的单测期望差异属于测试断言签名，不是生产缺陷。
- Escalated：无。

### Next Step

- 继续 Round 35，由固定 A/B/C reviewer 复审更新后的完整 diff；本轮无新增或未解决 P0/P1/P2 才满足 stop condition。

## Round 33 完整裁决 - 2026-07-20

### Reviewer Findings

- Reviewer A：1 个 P1。
- Reviewer B：1 个 P1。
- Reviewer C：1 个 P2。
- 去重后：2 个 P1；Reviewer C 的删除后周期 job 空转与 Reviewer A 的落后实例旧轮次问题属于同一根因。

### Main-Agent Adjudication

| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| 落后实例拿不到旧轮次租约后不对齐数据库新轮次，无法接管且删除后永久空转 | A/C | P1 | ACCEPT_CURRENT_FEATURE | 领取失败后读取数据库 `next_run_at`；同轮次才重试，新轮次同步本地 job，空轮次移除本地 job；删除提交后立即移除当前实例 job |
| 创建执行记录提前提交释放父任务锁，停用/删除后旧执行可重新写运行中 | B | P1 | ACCEPT_CURRENT_FEATURE | `_create_execution_record` 只 flush；执行记录、父任务运行状态和开始日志由外层父行锁事务统一提交 |

### Code Changes

- `app/tasks/scheduler.py`：领取失败时读取并同步持久轮次；执行记录创建不再独立提交；提供提交后移除当前实例 Task job 的公开入口。
- `app/api/task.py`：Task 软删除事务提交后立即移除当前实例调度 job。
- `tests/test_scheduler_scan_contract.py`：补充新轮次同步和删除后 stale job 移除契约。
- `tests/test_detection_task_rerun_pg.py`：真实 PostgreSQL 验证执行记录创建期间父任务行锁仍由调用方持有。
- `app/tests/api/miit_report_device_management/test_report_file.py`：验证删除成功后立即移除当前实例 job。

### Verification

- RED：旧轮次同步/移除 `2 failed`；父行锁持有 `1 failed`；删除后本实例 job 移除 `1 failed`。
- GREEN：对应最小集合 `2 passed + 2 passed`。
- 调度、重跑、状态和真库聚焦回归：`172 passed`。
- 完整后端回归：`1897 passed, 14 skipped`。
- 应用侧测试：`402 passed`；前端生产构建：PASS。
- 改动文件 Ruff `E9/F/I`、`git diff --check`：PASS。

### Deferred / Rejected

- Deferred：无。
- Rejected：无。
- Escalated：无。

### Next Step

- 继续 Round 34，由固定 A/B/C reviewer 复审更新后的完整 diff；本轮无新增或未解决 P0/P1/P2 才满足 stop condition。

## Round 32 完整裁决 - 2026-07-20

### Reviewer Findings

- Reviewer A：3 个 P1。
- Reviewer B：2 个 P2。
- Reviewer C：1 个 P1、1 个 P2。
- 去重后：3 个 P1、1 个 P2；跨实例取消与停用重跑分别存在重复报告。
- 主审补充发现：Ministry Task 软删除没有同步撤销新增的持久调度租约，按 P1 一并处理。

### Main-Agent Adjudication

| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| 已耗尽次数的失败任务人工重跑会直接完成而不执行 | A | P1 | ACCEPT_CURRENT_FEATURE | 人工重跑替换已消耗的最后一次尝试；达到上限时先回退一次 executed_count，再创建新执行 |
| 停用任务仍可人工重跑并遗留运行记录 | A/C | P1 | ACCEPT_CURRENT_FEATURE | 停用任务统一返回 409，不能创建或注册执行 |
| 跨实例取消未撤销租约、锁序相反且周期任务丢失下一轮 | A/B/C | P1 | ACCEPT_CURRENT_FEATURE | 先锁父任务再锁执行记录，撤销三项租约，并根据持久任务配置计算下一轮后重新注册 |
| 启用与删除并发时可复活已删除任务 | B | P2 | ACCEPT_CURRENT_FEATURE | 启用入口在同一事务中锁父任务行并再次确认未删除，再清理租约和恢复调度 |
| Ministry Task 软删除保留 next_run_at 与调度租约 | 主审 | P1 | ACCEPT_CURRENT_FEATURE | 删除时同步停止任务并清空 next_run_at、token、until 与 occurrence |

### Code Changes

- `app/services/detection_task.py`：收紧启用、重跑和取消的父行锁、停用校验、次数语义、租约撤销及跨实例周期恢复。
- `app/tasks/scheduler.py`：执行开始前锁父任务，持久轮次判断排除停用/删除状态，并按任务配置计算下一轮。
- `app/services/task_crud.py`：Ministry Task 软删除同步撤销调度状态和租约。
- 调度契约、状态契约和真实 PostgreSQL 并发用例补齐上述行为。

### Verification

- Round 32 聚焦回归：`160 passed, 2 warnings`。
- 跨实例停用、取消及启用/删除竞态真实 PostgreSQL：`3 passed`。
- 首次完整回归：`1894 passed, 14 skipped, 1 failed`；唯一失败为 `test_detection_task_rerun_pg.py` 的调度器测试替身缺少 `_get_max_runs`，没有进入生产行为断言。
- 补齐测试替身最小契约后，单例真库回归：`1 passed`；完整后端回归：`1895 passed, 14 skipped`。
- 改动文件 Ruff `E9/F/I`、`git diff --check`：PASS。

### Deferred / Rejected

- Deferred：无新增 P0/P1/P2。
- Rejected：完整回归中的测试替身缺方法不属于生产缺陷，作为测试基础设施契约修正记录。
- Escalated：无。

### Next Step

- 继续 Round 33，由固定 A/B/C reviewer 复审更新后的完整 diff；只有本轮无新增或未解决 P0/P1/P2 才满足 stop condition。

## Round 31 完整裁决 - 2026-07-20

### Reviewer Findings

- Reviewer A：2 个 P1。
- Reviewer B：2 个 P1。
- Reviewer C：1 个 P1。
- 去重后：3 个 P1；同步完成竞态由 A/C 重复报告，停用/删除生命周期由 A/B 重复报告。

### Main-Agent Adjudication

| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| heartbeat 与业务协程同时完成时绕过恢复 | A/C | P1 | ACCEPT_CURRENT_FEATURE | 先处理 heartbeat 已完成事实；完整取回业务结果后登记一次恢复，再传播租约异常 |
| 人工重跑未撤销其他实例持有的旧租约 | B | P1 | ACCEPT_CURRENT_FEATURE | 在重跑行锁事务中取消旧执行记录，并清空三项租约后创建和注册新轮次 |
| 停用/删除未撤销租约、执行记录和跨实例终态 | A/B | P1 | ACCEPT_CURRENT_FEATURE | 控制入口锁父任务行、停用并清空轮次/租约、取消运行记录；提交后移除 job 并取消本实例协程；终态围栏要求任务仍启用且未删除 |

### Verification

- 同步完成竞态 RED `1 failed`，GREEN 与相关恢复路径 `4 passed`。
- 重跑/停用/删除 RED `3 failed`，GREEN `3 passed`。
- 跨实例真实 PostgreSQL 停用与租约/终态围栏：`1 passed`；首次失败为最小 schema 缺少响应装配关联表，修正测试夹具后通过。
- 调度、计划、持久恢复聚焦回归：`127 passed`。
- Round 31 前完整基线：`backend/tests 1885 passed, 14 skipped`，`app/tests 401 passed`。
- 改动文件 Ruff `E9/F/I`、`git diff --check`：PASS。

### Next Step

- 进入 Round 32，固定 A/B/C 对更新后的完整 diff 复审；无新增或未解决 P0/P1/P2 才满足 stop condition。

## Round 30 完整裁决 - 2026-07-20

### Reviewer Findings

- Reviewer A：2 个 P1。
- Reviewer B：2 个 P1、1 个 P3。
- Reviewer C：2 个 P2。
- 去重后：2 个 P1、2 个 P2、1 个 P3；轮次绑定和 heartbeat 恢复由 A/B 分别从不同故障路径报告。

### Main-Agent Adjudication

| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| 领取失败后旧轮次永久固定间隔重试 | A | P1 | ACCEPT_CURRENT_FEATURE | 领取失败后读取数据库当前轮次；已推进或已删除的旧轮次直接终止，只对仍有效且忙碌的同轮次重试 |
| heartbeat 失败取消单次任务但不恢复 | A/B | P1 | ACCEPT_CURRENT_FEATURE | 取消本地业务协程后，把任务送回统一有界注册恢复；租约释放或到期后可重新认领原轮次 |
| 租约 token 未绑定具体 occurrence | B | P1 | ACCEPT_CURRENT_FEATURE | 两张任务表增加 `scheduler_claim_occurrence_at`；领取、续租和终态写入同时验证 token、轮次和有效期；修改计划清除旧租约 |
| 租约使用应用节点时钟判断有效期 | C | P2 | ACCEPT_CURRENT_FEATURE | 领取、续租和终态围栏统一使用 PostgreSQL `clock_timestamp()` 转北京时间 naive 值 |
| 领取/核对租约的数据库异常丢失 DateTrigger | C | P2 | ACCEPT_CURRENT_FEATURE | 捕获并清理异常日志，进入统一注册恢复，不再让已消费轮次静默丢失 |
| 注册代际映射随历史任务数增长 | B | P3 | DEFER_OUT_OF_SCOPE | 当前映射承担防 ABA 代际围栏；清理需要新的持久/随机代际设计，未形成验收阻断且 P3 不驱动继续循环 |

### Code Changes

- `app/tasks/scheduler.py`：数据库时钟租约、轮次身份、旧轮次终止、领取/heartbeat 恢复和终态围栏。
- `app/models/detection_task.py`、`app/models/task.py`：增加持久租约轮次字段。
- `app/services/detection_task.py`：调度配置变化时废止旧租约。
- `sql/vul.sql`、`sql/ops/vul_full_review_upgrade.sql`：新装与幂等升级同步，升级时清理无法证明轮次身份的旧租约。
- 调度、计划、真实 PostgreSQL 和 SQL 安装测试覆盖上述行为。

### Verification

- RED：5 个单元场景、2 个 PostgreSQL 场景均按预期失败。
- GREEN：新增行为 `5 passed`，数据库时钟/轮次/升级 `2 passed`。
- 调度、计划、持久恢复和 SQL 安装聚焦回归：`136 passed`。
- 改动文件 Ruff `E9/F/I`、`git diff --check`：PASS。

### Next Step

- 进入 Round 31，固定 A/B/C 对更新后的完整 diff 复审；无新增或未解决 P0/P1/P2 才满足 stop condition。

## Round 29 完整裁决 - 2026-07-20

### Reviewer Findings

- Reviewer A：1 个 P1、2 个 P2。
- Reviewer B：2 个 P1、3 个 P2。
- Reviewer C：1 个 P1、2 个 P2。
- 去重后：3 个 P1、6 个 P2；旧注册重试覆盖新重跑、提交后 500 由多名 reviewer 重复报告。

### Main-Agent Adjudication

| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| advisory lock 连接中断会提前释放同轮次执行权 | A | P1 | ACCEPT_CURRENT_FEATURE | 两条任务链增加数据库 token/lease，heartbeat 续租，终态写入再次校验 token；advisory lock 降为快速互斥 |
| 旧注册重试可覆盖较新的人工重跑 | B/C | P1 | ACCEPT_CURRENT_FEATURE | 每次显式注册生成新代际；旧代际在持久化后、add_job 前再次围栏，重试重载当前执行记录 |
| 过期启用仍使用宿主机 datetime.now 判断 | B | P1 | ACCEPT_CURRENT_FEATURE | 修正误落补丁并强化 UTC 主机与北京时间得出相反结论的测试 |
| 启动 add_job 失败后重试立即随启动清理取消 | B | P2 | ACCEPT_CURRENT_FEATURE | 已持久化且成功进入恢复队列时注册返回 pending，不再中止启动 |
| 已提交创建/重跑因 add_job 失败返回歧义 500 | A/B | P2 | ACCEPT_CURRENT_FEATURE | API 继续返回已提交任务/执行 ID，后台按原轮次激活，避免客户端重复创建 |
| claim-retry 自身 add_job 失败会丢失接管机会 | B | P2 | ACCEPT_CURRENT_FEATURE | claim retry 激活失败也进入统一注册恢复队列 |
| 每任务一个无限重试协程会形成恢复风暴 | C | P2 | ACCEPT_CURRENT_FEATURE | 改为唯一 worker、每批 20、串行处理和最高 60 秒指数退避 |
| 调度恢复异常日志可能泄露数据库口令或 token | C | P2 | ACCEPT_CURRENT_FEATURE | 三条新日志统一使用 safe_error_context 与 errorID |
| 更新 task_type 后旧 job 继续运行并形成假成功 | A | P2 | ACCEPT_CURRENT_FEATURE | 任务类型创建后不可变；大小写归一后的同类型更新仍兼容 |

### Verification

- Round 29 注册/时区/类型/日志 RED-GREEN：\`9 passed\`。
- 调度与升级 SQL 合同：\`120 passed\`。
- 受保护真实 PostgreSQL 持久租约、轮次恢复：\`13 passed\`。
- 改动文件 Ruff \`E9/F/I\`、\`git diff --check\`：PASS。
- 前端生产构建：PASS，\`1918 modules transformed\`。

### Next Step

- 进入 Round 30，固定 A/B/C 对最新完整 diff 复审；无新增或未解决 P0/P1/P2 才满足 stop condition。

## Round 28 完整裁决 - 2026-07-20

### Reviewer Findings

- Reviewer A：2 个 P1、1 个 P2。
- Reviewer B：3 个 P2。
- Reviewer C：1 个 P1、2 个 P2。
- 去重后：3 个 P1、5 个 P2；“终态 loser job 未移除”由 B/C 重复报告。

### Main-Agent Adjudication

| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| 实际 DateTrigger 可与 UNLIMITED/CUSTOM 组合并在重启后再次执行 | A | P1 | ACCEPT_CURRENT_FEATURE | 所有非周期 trigger 最大次数固定为 1，不再依赖次数类型 |
| 重新启用已过期任务仍按旧时间注册并持续 misfire | A | P1 | ACCEPT_CURRENT_FEATURE | 启用时识别过期轮次，以当前时间唤醒但保留原轮次身份 |
| 轮次已提交但 add_job 失败，当前进程没有恢复路径 | A | P2 | ACCEPT_CURRENT_FEATURE | 每个任务维护唯一后台注册重试，重载数据库原轮次；成功、任务失效或停机后退出 |
| status=0/1 任务修改调度配置后未重新注册 | C | P1 | ACCEPT_CURRENT_FEATURE | 可恢复任务的调度字段变更统一清空旧轮次并替换 job |
| 终态 lock loser 的本地周期 job 未移除 | B/C | P2 | ACCEPT_CURRENT_FEATURE | 数据库下一轮为空时同步函数移除迟到副本 job |
| 取消周期执行后数据库下一轮与 job 参数不一致 | C | P2 | ACCEPT_CURRENT_FEATURE | 提交取消状态后同步 job args 和 next_run_time |
| HOURLY 未进入失败恢复与取消后周期恢复集合 | B | P2 | ACCEPT_CURRENT_FEATURE | HOURLY 与其他周期统一参与可恢复判定和取消后续轮 |
| CUSTOM/FIXED 缺少天数或次数时静默降级 | B | P2 | ACCEPT_CURRENT_FEATURE | 创建和更新均拒绝不完整或非正数配置，返回 422 |

### Code Changes

- \`app/tasks/scheduler.py\`：补齐单次次数、终态 job 清理、轮次同步、HOURLY 恢复、多实例注册失败进程内重试。
- \`app/services/detection_task.py\`：调度配置校验、状态 0/1 更新重注册、过期任务重新启用恢复。
- 调度合同和真实 PostgreSQL 恢复测试覆盖上述边界。

### Verification

- Round 28 RED-GREEN 新增行为：\`4 failed -> 4 passed\`。
- 调度专项：\`104 passed, 10 skipped\`；跳过项为未注入 PG 开关的同文件真库用例。
- 受保护真实 PostgreSQL 恢复集：\`12 passed\`。
- Round 27 后全量基线仍为后端 \`1863 passed, 14 skipped\`、\`app/tests 401 passed\`、前端构建 PASS；Round 28 最终全量将在下一轮收敛后重跑。

### Next Step

- 进入 Round 29，固定 A/B/C 对最新完整 diff 复审；无新增或未解决 P0/P1/P2 才满足 stop condition。

## Round 27 完整裁决 - 2026-07-20

### Reviewer Findings

- 初审去重后：2 个 P1、3 个 P2。
- 调度修复专项复核新增并去重：5 个 P1、1 个 P2；其中时区、轮次提交顺序和恢复轮次漂移存在重复报告。
- Reviewer C 初审无发现；专项复核确认迟到副本围栏方向正确，但补充了时区与崩溃前恢复缺口。

### Main-Agent Adjudication

| Finding | Severity | Decision | Reason |
| --- | --- | --- | --- |
| 多实例仅靠 advisory lock 会在释放后重复执行同一轮 | P1 | ACCEPT_CURRENT_FEATURE | 回调显式携带持久化 next_run_at 轮次，持锁后再次核对，迟到副本只同步下一轮 |
| 抢锁失败会消费 DateTrigger，holder 崩溃后无法接管 | P1 | ACCEPT_CURRENT_FEATURE | loser 使用同一轮次创建 APScheduler 重试，进程重启继续走数据库恢复 |
| recover_now 各实例生成不同当前时间并形成两个轮次 | P1 | ACCEPT_CURRENT_FEATURE | 原 next_run_at 保持轮次身份，当前时间只作为唤醒时间；NULL 首轮通过行锁串行预留 |
| job 可能先于 next_run_at 提交而永久丢失首轮 | P1 | ACCEPT_CURRENT_FEATURE | 注册函数先锁行并提交轮次，再添加可执行 job；真实 APScheduler/PG 用例验证 |
| holder 在首次状态提交前崩溃，过期待执行 Date 可能 misfire | P1 | ACCEPT_CURRENT_FEATURE | 启动时 status=0 且 next_run_at 过期也 recover_now，轮次身份保持不变 |
| 调度器和 trigger 依赖宿主机时区 | P1/P2 | ACCEPT_CURRENT_FEATURE | scheduler、Date/Interval/Cron 统一显式使用 Asia/Shanghai，边界传 aware 时间 |
| 缺失周期和次数类型时 DateTrigger 被视为无限 | P1 | ACCEPT_CURRENT_FEATURE | 默认 Date 组合最大执行次数固定为 1，完成后不可恢复 |
| sys_vul_type 创建时缺失/null/空值及更新空串可写入 | P2 | ACCEPT_CURRENT_FEATURE | 创建和更新统一拒绝空类型 |
| 历史已注销扫描器丢失 engType 并回退为 0 | P2 | ACCEPT_CURRENT_FEATURE | 页面合并当前与历史引擎快照，保留历史 engHash/engType，缺失映射阻断保存 |
| 接口 4 页面允许选择超过协议上限 99 台引擎 | P2 | ACCEPT_CURRENT_FEATURE | 协议常量统一为 99，选择器和校验共同约束 |

### Verification

- Round 27 修复聚合：`121 passed`。
- 调度完整契约：`89 passed`。
- 多实例轮次、抢锁、接管、注册顺序真实 PostgreSQL：`6 passed`。
- 前端生产构建：PASS，`1918 modules transformed`。
- 改动 Python Ruff `E9/F/I` 与 `git diff --check`：PASS。

### Next Step

- 进入 Round 28，固定 A/B/C 对最新完整 diff 复审；无新增或未解决 P0/P1/P2 才满足 stop condition。

## Round 26 完整裁决 - 2026-07-20

### Reviewer Findings

- Reviewer A：1 个 P1、3 个 P2。
- Reviewer B：1 个 P1、2 个 P2。
- Reviewer C：1 个 P1，与 Reviewer A 的 ZIP 问题重复。
- 去重后：2 个 P1、5 个 P2、0 个 P3。

### Main-Agent Adjudication

| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| 伪造 EOCD 条目数可绕过 ZipFile 分配前限制 | A/C | P1 | ACCEPT_CURRENT_FEATURE | 已改为有界扫描中央目录并核对真实条目、声明条目、目录偏移和目录字节上限 |
| 重启恢复任务可能因过期 next_run_at 被判定 misfire | B | P1 | ACCEPT_CURRENT_FEATURE | 执行中 DetectionTask/Task 启动恢复时强制使用当前时间，待调度任务仍保留原计划 |
| X-Ray 稳定名称未落入可反查字段 | A | P2 | ACCEPT_CURRENT_FEATURE | 创建计划写入 plan_name，并通过 filter_plan 精确反查计划和 xprocess |
| DAS 对账模块错误且 offset 分页重叠 | B | P2 | ACCEPT_CURRENT_FEATURE | 按扫描类型映射 DAS module，offset 使用 page*page_size，并提供专用名称反查合同 |
| sys_vul_type 显式 null 产生页面不可见记录 | A | P2 | ACCEPT_CURRENT_FEATURE | 显式 null 返回业务 400，省略字段仍保持原值 |
| 系统漏洞关联替换没有串行化 | B | P2 | ACCEPT_CURRENT_FEATURE | 更新入口先对父 sys_vulnerability 执行 SELECT FOR UPDATE，再删除重建关联 |
| 接口 4 页面只加载前 100 个注册设备 | A | P2 | ACCEPT_CURRENT_FEATURE | 按 total 分页加载全部注册设备并按 hash 去重 |

### Verification

- RED：伪造 EOCD、恢复时间和 DAS 合同按预期失败；首轮最多失败数到达后停止。
- Round 26 聚焦集合：`88 passed`。
- 调度与真实 PostgreSQL 扩展集合：`50 passed`。
- 扫描器专用反查集成契约：`1 passed`。
- 改动 Python Ruff `E9/F/I`：PASS。
- `git diff --check`：PASS。

### Next Step

- 继续 Round 27，固定 A/B/C reviewer 复审更新后的完整 diff；并行执行完整后端和前端回归。

## Round 25 完整裁决 - 2026-07-19

### Reviewer Findings

- Reviewer A：2 个 P1、3 个 P2、1 个 P3。
- Reviewer B：1 个 P1、2 个 P2。
- Reviewer C：1 个 P1、1 个 P3。
- 历史遗留：2 个 P3。

### Main-Agent Adjudication

| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| 接口 4/6 页面无法完整构造部侧响应 | A | P1 | ACCEPT_CURRENT_FEATURE | 阻断前端处置闭环，已补齐产品与系统工单响应字段、校验和协议数组构造 |
| 接口 4 冻结文件重试被无条件保存阻断 | A | P1 | ACCEPT_CURRENT_FEATURE | 已冻结工单应复用后端快照直接重试上报 |
| 结果字段缺少页面校验 | A | P2 | ACCEPT_CURRENT_FEATURE | 空结果可进入无效上报，已增加必填校验 |
| 数量 0 被显示为空缺 | A | P3 | ACCEPT_CURRENT_FEATURE | `0` 是有效协议数量，改用空值合并语义 |
| 系统漏洞列表筛选条件未生效 | A | P2 | ACCEPT_CURRENT_FEATURE | 已贯通漏洞 ID 与口令实例编码过滤参数 |
| 系统漏洞编辑无法清空字段和旧关联 | A | P2 | ACCEPT_CURRENT_FEATURE | 已区分字段未提供与显式 null/空数组，并清理被切换数据源隐藏的关联 |
| 远程扫描创建与本地检查点非原子 | B | P1 | ACCEPT_CURRENT_FEATURE | 已先持久化 creating 意图，再以确定名称创建并在恢复时精确对账，禁止不确定状态下重建 |
| 产品漏洞逐行导入发生数据库错误后事务失效 | B | P2 | ACCEPT_CURRENT_FEATURE | 每行改用嵌套事务保存点，单行失败不污染后续行 |
| 调度器部分启动失败时未清理已启动资源 | B | P2 | ACCEPT_CURRENT_FEATURE | 初始化函数承担启动失败补偿，关闭时保证后续组件继续回收 |
| ZIP 目录条目绕过条目上限 | C | P1 | ACCEPT_CURRENT_FEATURE | 打开 OpenPyXL 前从 EOCD 预检中央目录总条目，打开后再次防御性计数 |
| 加密或不支持压缩方式错误返回 500 | C | P3 | ACCEPT_CURRENT_FEATURE | 客户端文件格式错误统一映射为 HTTP 400 |
| 平台日志恢复/对账错误提示与状态刷新不完整 | 历史 | P3 | ACCEPT_CURRENT_FEATURE | 已兼容平铺与 detail 错误并在失败后刷新状态 |
| lifespan 部分启动或停止异常导致资源清理不完整 | 历史 | P3 | ACCEPT_CURRENT_FEATURE | 使用逆序清理栈并隔离单个 stop 失败 |

### Code Changes

- 产品漏洞导入：ZIP/XLSX 资源边界、取消安全、流式读取、行级保存点。
- 远程扫描调度：创建意图、确定名称、恢复对账、歧义阻断及数据库升级。
- 前端工单：接口 4/6 字段、计数、引擎、结果校验与冻结快照重试。
- 系统漏洞：筛选参数和显式清空/关联清理语义。
- 应用生命周期与平台日志页面：完整清理和失败状态刷新。

### Verification

- 调度契约：`58 passed`。
- 本轮修复聚合：`86 passed`。
- 部侧工单回归：`258 passed`。
- 产品漏洞真实 PostgreSQL 导入：`8 passed`。
- 持久化恢复真实 PostgreSQL：`8 passed`。
- SQL 升级可重入及 nullable 契约：`1 passed`。
- 改动 Python 文件 Ruff `E9/F/I`：PASS。
- `git diff --check`：PASS。
- 前端生产构建：PASS，`1918 modules transformed`。

### Next Step

- 继续 Round 26：固定 A/B/C reviewer 对更新后的完整 diff 重新审查；停止条件仍为无新增或未解决 P0/P1/P2。

## Round 25 - 2026-07-19

### Inputs

- Branch: `codex/20260719/vul-full-review-high-reasoning`
- VUL base: `13ec92e`
- Review scope: full VUL repository and shared-path interactions
- Reviewers: fixed A/B/C team retained from the previous 24 rounds

### Findings Received

- Historical P3-1: 平台日志恢复/对账错误未兼容平铺响应且失败后不刷新。
- Historical P3-2: lifespan 部分启动失败或单个 stop 失败时资源回收不完整。
- Reviewer C: P1，产品漏洞 XLSX 可通过压缩炸弹或超大稀疏工作表造成内存/CPU 耗尽。
- Reviewer A/B: reviewing.

### Changes In Progress

- 两个历史 P3 已按 RED-GREEN 修复。
- XLSX P1 已增加压缩结构、实际展开量、工作表维度、只读解析、取消竞争和 OSS 流式读取边界。

### Verification So Far

- Historical P3 focused: `3 passed`。
- Extended startup/frontend regression: `94 passed, 6 skipped`。
- XLSX attack contracts: `5 passed`。
- Existing product vulnerability validate/import: `25 passed`。
- Resource/config/security bundle: `118 passed`。
- Touched Ruff E9/F/I and `git diff --check`: PASS。

### Next Step

- 等待 Reviewer A/B 与 Reviewer C 修复复核，裁决后继续下一轮。
