# 新 PC 接手上下文 - gate-ministry-entry-contract

## 结论先行

当前 feature 的核心定位是：在修改真实后端前，先建立“工信部统一入口 + 文件入口 + 部侧 mock + contract 验证”的保护网。

当前已经完成的是 `cheng-mock-suite` 的协议级部侧监管平台 mock 和 mock-driven 验证能力。尚未完成真实 `vul` 后端联调，也未修改 `vul` 后端业务代码。

当前 PC Docker 版本太老，不建议继续在本机硬凑 PG/Redis/Docker 环境。推荐新 PC 负责真实后端启动、PG/Redis、mock 联调和 evidence 产出；当前 PC 已把 mock/test/code/doc 推到 feature branch，供新 PC 接手。

## 当前 feature

| 项 | 值 |
| --- | --- |
| Feature ID | `gate-ministry-entry-contract` |
| Feature branch | `zheng/20260702/feature/gate-ministry-entry-contract` |
| Base branch | `vul` 用 `master`；`cheng-acceptance-tests` 和 `cheng-mock-suite` 用 `main` |
| Plan 目录 | `G:\work\multi-feature_cheng\_hub\plans\gate-ministry-entry-contract` |
| 当前重点 | 后端协议入口重构前的 mock/test 保护网 |

Feature services:

```yaml
services:
  - vul
  - cheng-acceptance-tests
  - cheng-mock-suite
```

## 对话压缩上下文

这轮工作不是直接从代码实现开始的，而是先从产品设计、旧系统、当前后端、产品经理讲解和工作计划里反推系统边界。

已经形成的核心理解：

| 主题 | 当前结论 |
| --- | --- |
| 产品定位 | 这是一个“漏洞治理工作流平台”，重点不是自己发现漏洞，而是接收、汇总、流转、处置、考核漏洞相关数据 |
| 漏洞发现 | 主要由外部扫描器、安全设备、下级平台、测试数据/靶标等来源承担；当前系统更像治理和协议汇聚中心 |
| 工作流 | 围绕漏洞接入、任务/指令、整改、验证、上报、统计和考核形成闭环 |
| 优先级 | 产品经理讲解中强调先完成考核相关，再做运行相关 |
| 郑宇飞任务 | 工作计划里标了 `郑宇飞` 的功能都视为我们要做的 feature 候选，执行 feature 时先检查是否已有完整实现 |
| 当前 feature 选择 | `gate-ministry-entry-contract` 是第一优先，因为它决定后续所有外部系统和后端重构能否被稳定验收 |

关于 mock 的讨论结论：

| mock 类型 | 当前状态 | 说明 |
| --- | --- | --- |
| `部侧监管平台 mock` | 已纳入待开发 feature；本轮先做协议级基础版 | 用于模拟上级/部侧平台接收系统上报、注册、文件和指令相关交互 |
| `测试数据/靶标 mock` | 已纳入待开发 feature，但本轮未实现 | 郑宇飞任务中有一部分可归到这里，后续用于考核数据和靶标资产验证 |
| `扫描工具/检测引擎 mock` | 暂不做 | 因为当前扫描器 Python 代码已经有绿盟、安恒等设备对接意图/代码，应先确认已有正确性保障 |
| `安全设备/下级平台 mock` | 存疑，未实现 | 当前看到有对接代码或扫描器适配，但未确认是否有 mock 或可靠验收机制 |

当前 feature 的基本判断：

1. 它不是一次完整业务开发，而是一次“入口协议重构前的验收保护网”。
2. 当前后端已有一部分接收、上报、注册代码，但协议字段、文件入口、unknown subtype、加密回包等存在偏差风险。
3. 已有 URL、request、response 原则上不修改，优先改内部实现；mock/test 先锁住行为和协议边界。
4. `observe` 模式保护局部重构，`contract` 模式面向后续产品/协议验收。
5. 这套 mock 和 evidence 会让后续任务列表中的功能可以逐项验证，不再只靠人工读代码判断“好像完成了”。

当前 PC 的限制也影响了方案：

| 限制 | 处理方式 |
| --- | --- |
| 本地没有可用 PG/Redis/Docker 环境 | 先做“无 PG/Redis 可跑”的 mock + contract 骨架 |
| 后端真实成功路径依赖 DB/Redis | 暂时不跑真实落库型集成测试，交给新 PC |
| 后端代码目前可靠性不足 | mock 边界优先按原始产品/协议文档拆，不以当前代码作为唯一标准 |

因此，新 PC 接手后最重要的不是马上大改后端，而是先跑通：

```text
protocol mock -> vul 后端 -> evidence -> observe/contract 报告
```

等报告能稳定产出后，再按报告逐项改后端入口实现。

## 仓库和分支

### multi-feature 控制仓

```text
G:\work\multi-feature_cheng
origin: git@github.com:zhengyufei/agent-multi-feature.git
branch: main
```

控制仓里保存 feature plan、board、service registry 和这份上下文。

本次应提交的控制仓资料：

```text
_hub/config.json
_hub/board.md
_hub/plans/gate-ministry-entry-contract/**
```

### cheng-mock-suite

```text
G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\cheng-mock-suite
origin: git@github.com:zhengyufei/cheng-mock-suite.git
branch: zheng/20260702/feature/gate-ministry-entry-contract
base: main
```

这是当前已经重点开发的 mock 仓。

### cheng-acceptance-tests

```text
G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\cheng-acceptance-tests
origin: git@github.com:zhengyufei/cheng-acceptance-tests.git
branch: zheng/20260702/feature/gate-ministry-entry-contract
base: main
```

当前暂时不动。它只有前面建立的轻量化骨架，当前这一轮开发没有修改它。

### vul

```text
G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul
branch: zheng/20260702/feature/gate-ministry-entry-contract
base: master
```

当前这一轮没有修改后端代码，也没有启动真实后端 Python 服务。

## mock 现状

当前已完成的 mock 类型：

```text
协议级部侧监管平台 mock
```

实现路径：

```text
cheng-mock-suite/mock_ministry/mocks/protocol_ministry_platform/
```

核心文件：

| 文件 | 作用 |
| --- | --- |
| `contracts.py` | 定义当前 feature 关心的后端入口、部侧入口、subtype 覆盖范围 |
| `envelope.py` | 解析 outer envelope、`orderID`、`orderType/orderSubType`、`dataType/dataSubType`、`X-Enc-*` header |
| `responses.py` | 生成成功、拒绝、未知 subtype、非法 envelope 响应 |
| `server.py` | HTTP mock server |
| `evidence.py` | 读取和汇总 `requests.jsonl` |
| `assertions.py` | `observe` / `contract` 双模式断言 |
| `runner.py` | 启动 mock，调用已运行后端，生成结构化验证结果 |

支持的 mock 接收接口：

| 路径 | 说明 |
| --- | --- |
| `GET /health` | mock 健康检查 |
| `GET /contracts` | 输出当前 mock 覆盖的接口边界 |
| `POST /ministry/receive` | 后端主动推送到部侧平台的主要入口 |
| `POST /ministry/file` | 协议目标文件入口 |
| `POST /api/v1/platformFileUpload` | 当前后端文件上报代码里的现有路径，用来暴露和协议目标的偏差 |

支持的 fixture：

| case | 说明 |
| --- | --- |
| `policy_302` | 策略协商样例 |
| `test_data_307_tst_type_1` | 测试数据交互样例 |
| `device_cmd_309` | 安全设备指令样例 |
| `platform_event_303` | 下级平台事件样例 |
| `unknown_subtype_399` | 未知 subtype 样例 |

## observe / contract 模式

当前验证模型分两层：

| 模式 | 目的 | 结果解释 |
| --- | --- | --- |
| `observe` | 服务局部重构，记录当前项目真实行为 | 协议偏差作为 warning，适合重构前后对比 |
| `contract` | 以原始协议/产品要求作为标准答案 | 协议偏差作为 failure，适合验收前检查 |

这个设计来自当前讨论结论：第一版 mock 首先是为了保护局部重构；如果能同时按原始协议/产品要求做判断，那是最佳状态。

## 当前验证结果

在当前 PC 已验证：

```powershell
cd G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\cheng-mock-suite
python -m pytest
```

结果：

```text
26 passed
```

依赖扫描：

```powershell
rg -n "redis|psycopg|postgres|fastapi|uvicorn|web3|staking|eth-account" .
```

结果：无命中。`rg` exit code 为 `1` 属于预期，表示没有匹配。

`cheng-acceptance-tests` 状态：

```text
## zheng/20260702/feature/gate-ministry-entry-contract...origin/main
```

说明：当前这一轮没有改它。

## 已知未完成事项

没有完成真实后端联调：

```text
未启动 vul 后端 Python 服务
未启动 PG / Redis
未验证真实 /api/ministry/receive
未验证真实 /api/ministry/file
未验证真实后端 outbound 是否能打到 protocol mock
```

后端 `vul` 当前代码存在的重点疑点：

| 位置 | 疑点 |
| --- | --- |
| `backend/app/integrations/ministry_conn/routers/inbound.py` | `/api/ministry/receive` 是统一接收入口；`/api/ministry/file` 文件入口目前未完整传递/使用 `X-Enc-Key-G` |
| `backend/app/integrations/ministry_conn/routers/outbound.py` | 本系统主动上报/注册触发入口，真实 URL 前缀是 `/api/ministry`，注释中部分仍写 `/ministry` |
| `backend/app/integrations/ministry_conn/services/dispatcher.py` | 当前主要按 `orderType/orderSubType` 分发，`dataType/dataSubType` 支持不足；unknown subtype fallback 风险；响应加密字段可能不一致 |
| `backend/app/integrations/ministry_conn/handlers/register_handler.py` | 当前取 `orderSubType`，对 `dataSubType` 支持不足 |
| `backend/app/integrations/ministry_conn/services/data_transfer_service.py` | 可能存在二次加密、响应 inner 字段不规范、307 响应结构偏差 |
| `backend/app/integrations/ministry_conn/formatters/upload_formatters.py` | 文件上报当前使用 `/api/v1/platformFileUpload`，与协议目标 `/ministry/file` 存在偏差，需要联调时观察 |

## 新 PC 建议环境

建议新 PC 准备：

```text
Python 3.11
Git
Docker / Docker Compose 可用
PostgreSQL 14/15+
Redis 6/7+
能访问 GitHub 仓库
能访问 vul 内部仓库
可用端口：8000、18080
```

如果不使用 Docker，也可以本机直接安装 PostgreSQL 和 Redis。

## 新 PC 阅读资料顺序

建议新 PC 上的 Codex 先按这个顺序阅读：

1. `G:\work\multi-feature_cheng\AGENTS.md`
2. `_hub/config.json`
3. `_hub/board.md`
4. `_hub/plans/gate-ministry-entry-contract/feature.yaml`
5. `_hub/plans/gate-ministry-entry-contract/proposal.md`
6. `_hub/plans/gate-ministry-entry-contract/design.md`
7. `_hub/plans/gate-ministry-entry-contract/contract.md`
8. `_hub/plans/gate-ministry-entry-contract/tasks.md`
9. `_hub/plans/gate-ministry-entry-contract/mock-driven-refactor-verification-plan.md`
10. 本文件：`NEW_PC_HANDOFF_CONTEXT.md`
11. `features/gate-ministry-entry-contract/cheng-mock-suite/README.md`
12. `features/gate-ministry-entry-contract/cheng-mock-suite/docs/protocol-ministry-platform-mock.md`
13. `features/gate-ministry-entry-contract/cheng-mock-suite/fixtures/protocol_ministry_platform/manifest.json`
14. `features/gate-ministry-entry-contract/cheng-mock-suite/tests/`
15. 后端代码：
    - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/routers/inbound.py`
    - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/routers/outbound.py`
    - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/services/dispatcher.py`
    - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/handlers/registry.py`
    - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/handlers/register_handler.py`
    - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/services/file_services.py`
    - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/services/data_transfer_service.py`
16. `_local/backend-conda-env.md`

## 新 PC 接手建议步骤

### 1. 拉取代码

拉取 multi-feature 控制仓：

```powershell
git clone git@github.com:zhengyufei/agent-multi-feature.git G:\work\multi-feature_cheng
cd G:\work\multi-feature_cheng
```

初始化或拉取 service worktree 时，以 `_hub/config.json` 为准。若不用 workspace 脚本，也可以直接单独 clone：

```powershell
git clone git@github.com:zhengyufei/cheng-mock-suite.git
cd cheng-mock-suite
git checkout zheng/20260702/feature/gate-ministry-entry-contract
```

同理拉取：

```text
git@github.com:zhengyufei/cheng-acceptance-tests.git
```

`vul` 后端仓使用内部远端和当前 feature branch：

```text
zheng/20260702/feature/gate-ministry-entry-contract
```

### 2. 先验证 mock 自身

```powershell
cd G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\cheng-mock-suite
python -m pytest
```

预期：

```text
26 passed
```

### 3. 启动 protocol mock

```powershell
python tools/run_mock_server.py --mock protocol-ministry-platform --host 127.0.0.1 --port 18080
```

检查 contracts：

```powershell
Invoke-RestMethod http://127.0.0.1:18080/contracts
```

### 4. 启动 vul 后端

后端应配置：

```text
UPSTREAM_BASE_URL=http://127.0.0.1:18080
```

然后启动后端，目标端口通常是：

```text
http://127.0.0.1:8000
```

具体启动命令需要新 PC 根据 `vul` 项目现状确认。

### 5. 运行自动联调入口

只验证 mock -> 后端：

```powershell
python tools/run_protocol_refactor_check.py --backend-base-url http://127.0.0.1:8000 --mode observe --send-case policy_302
```

触发后端 outbound 到 mock：

```powershell
python tools/run_protocol_refactor_check.py --backend-base-url http://127.0.0.1:8000 --mode observe --outbound-path /api/ministry/register/platform
```

离线检查 mock evidence：

```powershell
python tools/verify_protocol_ministry_platform.py --mode observe --format markdown
python tools/verify_protocol_ministry_platform.py --mode contract --format markdown
```

## 后端重构建议顺序

真实联调后，再开始后端局部重构。建议顺序：

1. `/api/ministry/receive` 路由字段识别：同时支持 `orderType/orderSubType` 和 `dataType/dataSubType`。
2. unknown subtype：明确失败，不允许 fallback 到错误 handler。
3. response envelope：统一加密职责，避免二次加密，字段名和 header 对齐。
4. `/api/ministry/file`：补 `X-Enc-Key-G`、文件认证标签、分片回执。
5. 原始报文记录、幂等和审计。

## 重要约束

- 不要为了让当前代码通过而修改 mock 标准。
- `observe` 模式可以记录当前行为和偏差。
- `contract` 模式应尽量以原始协议/产品要求为准。
- 旧 direct API 可以保留，但正式验收以 `/api/ministry/receive` 和 `/api/ministry/file` 为准。
- 真实后端联调 evidence 产出后，再决定后端代码修改范围。

## 本轮没有做的事

- 没有 commit/push `vul` 后端代码，因为没有后端代码改动。
- 没有修改 `cheng-acceptance-tests`。
- 没有启动真实后端。
- 没有使用 PG/Redis。
- 没有做真实 SM2/SM4 端到端联调。
