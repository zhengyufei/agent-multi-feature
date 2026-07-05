# Master Baseline 问题观察报告

生成时间：2026-07-05

用途：提交给旧系统维护团队判断 `master` 基线在部委 `/api/ministry/receive` 入口上的行为是否符合旧系统预期。

## 结论摘要

本次只观察 `master` 派生出的安全对比分支，不直接在 `master` 上测试。

- baseline 分支：`codex/verify-master-baseline`
- baseline 来源：`master`
- baseline worktree：`D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul-master-baseline`
- 测试入口：`POST /api/ministry/receive`
- 测试数据来源：`D:\work\multi-feature_cheng\ministry-mock-suite`
- 测试 harness：`D:\work\multi-feature_cheng\cheng-acceptance-tests`

观察到的核心现象：5 个 receive 路由样例在 `master` 基线中全部返回 HTTP 200，但业务外层均为 `statusCode=7 / 参数解码错误`，未进入预期的具体路由语义。

这更像是一个共性入口/解码层问题，而不是 5 个互相独立的业务 handler 问题。

## 测试范围

本次测试覆盖以下 5 个明文 mock envelope 样例：

| case | orderID 路由 | 语义 |
| --- | --- | --- |
| `policy_302` | `2-302-*` | 策略协商 |
| `test_data_307_tst_type_1` | `2-307-*` | 测试数据同步，`tstType=1` |
| `device_cmd_309` | `2-309-*` | 设备命令/数据传输 |
| `platform_event_303` | `2-303-*` | 平台事件 |
| `unknown_subtype_399` | `2-399-*` | 未注册 subtype 负例 |

测试请求使用外层 JSON envelope，`reqMsgCnt` 为明文 JSON 字符串。后端以 `DEBUG=true`、本地 PostgreSQL、Redis 进程环境启动。

## Master Baseline 实际结果

证据文件：

- `D:\work\multi-feature_cheng\_hub\plans\gate-ministry-entry-contract\verify\semantic-compare\baseline.json`
- `D:\work\multi-feature_cheng\_hub\plans\gate-ministry-entry-contract\verify\semantic-compare\baseline.md`

结果表：

| case | HTTP | statusCode | statusText | rspMsgCnt | 响应加密头 |
| --- | ---: | ---: | --- | --- | --- |
| `policy_302` | 200 | 7 | 参数解码错误 | yes | no |
| `test_data_307_tst_type_1` | 200 | 7 | 参数解码错误 | yes | no |
| `device_cmd_309` | 200 | 7 | 参数解码错误 | yes | no |
| `platform_event_303` | 200 | 7 | 参数解码错误 | yes | no |
| `unknown_subtype_399` | 200 | 7 | 参数解码错误 | yes | no |

## 我认为需要旧系统团队判断的问题点

### 1. `master` 是否应该支持 DEBUG/本地测试模式下的明文 `reqMsgCnt`

本次 5 个样例均没有进入具体业务路由，而是在入口解码阶段统一返回 `参数解码错误`。

如果旧系统设计上要求本地 DEBUG 模式支持明文 mock envelope，那么这是 `master` 的入口解码兼容问题。

如果旧系统设计上只接受带完整 SM2/SM4 加密头的请求，那么这个现象不一定是生产 bug，但需要明确写入旧系统约束：`master` 不支持明文 mock receive envelope，验收必须使用真实加密请求。

### 2. `master` 对所有业务路由样例都停在解码层，无法验证 302/307/309/303 的 handler 语义

`policy_302`、`test_data_307_tst_type_1`、`device_cmd_309`、`platform_event_303` 理论上应至少进入路由分发或 handler 处理，再返回成功或业务错误。

实际全部为 `statusCode=7`，说明旧 master 对这些本地验收样例的可测性为 0；无法通过当前 mock/harness 判断旧 master 中这些 handler 是否正确。

### 3. 未知 subtype `399` 没有到达“未注册 subtype”语义

`unknown_subtype_399` 是负例，期望语义不是成功，而是能解析 envelope 后识别为未注册 subtype，并返回类似 `ID不存在` 的业务拒绝。

实际仍是 `参数解码错误`。这说明 `master` 在路由识别之前已经失败，负例也无法验证到业务语义层。

### 4. 错误响应中存在 `rspMsgCnt`，但缺少响应加密头

baseline 响应体包含 `rspMsgCnt`，但响应头没有：

- `X-Enc-Key`
- `X-Enc-Key-G`
- `X-Enc-Nonce`
- `X-Enc-Auth-Tag`

需要旧系统团队判断：旧 master 的错误响应是否允许“有 `rspMsgCnt` 但没有配套加密头”。如果 `rspMsgCnt` 是密文，这种响应对调用方可能不可解；如果它只是兼容字段，也应明确说明。

## 和当前 feature 的对比结果

对比报告：

- `D:\work\multi-feature_cheng\_hub\plans\gate-ministry-entry-contract\verify\semantic-compare\compare.md`

| case | master baseline | 当前 feature |
| --- | --- | --- |
| `policy_302` | `statusCode=7` | `statusCode=0` |
| `test_data_307_tst_type_1` | `statusCode=7` | `statusCode=0` |
| `device_cmd_309` | `statusCode=7` | `statusCode=0` |
| `platform_event_303` | `statusCode=7` | `statusCode=0` |
| `unknown_subtype_399` | `statusCode=7` | `statusCode=1` |

对比分类全部为 `expected_fix`，没有发现 feature 相对 baseline 的语义回归。

## 复现方式

固定 mock/test repo commit：

- mock repo：`114c488 test: add semantic compare case manifest`
- test repo：`737accd test: add ministry semantic compare harness`

baseline 后端启动时使用本机环境覆盖：

```powershell
$env:APP_ENV = "dev"
$env:DEBUG = "true"
$env:HOST = "127.0.0.1"
$env:PORT = "8010"
$env:DB_HOST = "127.0.0.1"
$env:DB_PORT = "5432"
$env:DB_USER = "postgres"
$env:DB_PASSWORD = "postgres"
$env:DB_NAME = "vul"
$env:REDIS_HOST = "127.0.0.1"
$env:REDIS_PORT = "6379"
$env:REDIS_DB = "2"
$env:REDIS_URL = "redis://127.0.0.1:6379/2"
$env:UPSTREAM_BASE_URL = "http://127.0.0.1:18080"
$env:SCHEDULER_ENABLED = "false"
conda run --no-capture-output -n vul-backend-py311 python -m uvicorn app.main:app --host 127.0.0.1 --port 8010 --log-level warning
```

probe 命令：

```powershell
cd D:\work\multi-feature_cheng\cheng-acceptance-tests
conda run --no-capture-output -n vul-backend-py311 python tools\run_ministry_semantic_probe.py `
  --base-url http://127.0.0.1:8010 `
  --mock-root D:\work\multi-feature_cheng\ministry-mock-suite `
  --output-json D:\work\multi-feature_cheng\_hub\plans\gate-ministry-entry-contract\verify\semantic-compare\baseline.json `
  --output-md D:\work\multi-feature_cheng\_hub\plans\gate-ministry-entry-contract\verify\semantic-compare\baseline.md `
  --title "Baseline master semantic probe" `
  --branch codex/verify-master-baseline `
  --worktree D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul-master-baseline `
  --run-id baseline-20260705
```

## 判断边界

本报告不声称旧 master 的生产加密请求路径一定失败。本报告只证明：

1. 在本地 DEBUG/验收模式下，使用固定 mock suite 的明文 receive envelope 时，旧 master 对 5 个 receive 样例全部返回 `参数解码错误`。
2. 因为全部失败在解码层，本次无法用这套 mock/harness 验证旧 master 的 302/307/309/303/399 业务路由语义。
3. 是否需要支持该明文 mock 模式，以及错误响应缺少加密头是否符合旧系统合同，需要旧系统维护团队最终判断。
