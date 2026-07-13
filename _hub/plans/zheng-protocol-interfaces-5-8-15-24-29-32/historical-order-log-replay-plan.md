# Historical Order Log Replay Implementation Plan

> **For Codex:** REQUIRED SUB-SKILL: Use `superpowers:executing-plans` to implement this plan task-by-task.

**Goal:** 建立第三条独立测试线，从老系统 `order.txt` 提取真实部侧密文报文，启动当前 feature 后端并连接本地 PostgreSQL，经 HTTP 接口重放后同时验证响应契约和业务落库结果。

**Architecture:** 在 `cheng-acceptance-tests` 中增加流式日志解析、用例选择和系统重放能力，避免把 46 MB 原始日志复制进测试仓。测试以原始文件 SHA-256、源行号、原始请求、HTTP 响应和数据库断言形成可追溯证据；交付包在现有 `local-mock-interface-report` 下增加独立的 `historical-order-log-replay` 目录，与 Apifox、mock/acceptance 两条线互不混合。

**Tech Stack:** Python 3.11、pytest、标准库 JSON/HTTP、现有 `HttpClient`、现有 `PsqlProbe`、FastAPI/Uvicorn、PostgreSQL。

## 范围与判定

- 原始文件只读：`D:/work/multi-feature_cheng/_hub/docs/order.txt`，不得改写或纳入生产仓。
- 可原样重放：接口 5（`1-11/1-12`）、接口 7（`2-101` 请求）、接口 15（`2-302`）、接口 24（`2-309`）。
- 共享入口回归：`2-307`，验证本次入口重构未破坏既有测试数据路由。
- 历史证据但不可原样重放：接口 6、8、29、30、31、32；日志缺少完整入站请求体，仅记录覆盖事实与限制，不承诺系统重放通过。
- 系统通过标准：HTTP 200、外层 `statusCode=0`、响应 `orderID` 一致、加密响应头完整、`ministry_message_audit` 成功、对应业务表存在该 `orderID` 的记录。
- 不修改生产代码；若系统测试暴露生产缺陷，先记录失败证据并单独评审，不为让测试通过而改变被测行为。


## Task 1: 固化日志解析契约

**Files:**
- Create: `features/zheng-protocol-interfaces-5-8-15-24-29-32/cheng-acceptance-tests/framework/replay/__init__.py`
- Create: `features/zheng-protocol-interfaces-5-8-15-24-29-32/cheng-acceptance-tests/framework/replay/order_log.py`
- Test: `features/zheng-protocol-interfaces-5-8-15-24-29-32/cheng-acceptance-tests/tests/blackbox/ministry/test_historical_order_log_parser.py`

1. 先写失败测试：识别请求头、独立 JSON 外层报文、旧 `/deviceManagement` 包装报文、去重和协议路由。
2. 实现流式解析，禁止一次性读入 46 MB 文件。
3. 记录 `source_line`、`timestamp`、headers、outer body、route 和内容 SHA-256。
4. 运行解析器单测并确认通过。

## Task 2: 固化历史覆盖清单与用例选择

**Files:**
- Create: `features/zheng-protocol-interfaces-5-8-15-24-29-32/cheng-acceptance-tests/tests/common/ministry/historical_order_cases.py`
- Modify: `features/zheng-protocol-interfaces-5-8-15-24-29-32/cheng-acceptance-tests/tests/blackbox/ministry/test_historical_order_log_parser.py`

1. 定义 feature 路由与业务表断言的集中映射。
2. 写测试断言可重放接口与证据限定范围。
3. 从真实 `order.txt` 统计并验证 713 个唯一完整请求、各路由数量及原始文件 SHA-256。
4. 选择本地数据库中尚未出现的真实 `orderID`，避免幂等重放掩盖首次落库行为。

## Task 3: 增加真实 HTTP + PostgreSQL 系统测试

**Files:**
- Create: `features/zheng-protocol-interfaces-5-8-15-24-29-32/cheng-acceptance-tests/tests/scenario/ministry/test_historical_order_log_replay.py`
- Modify: `features/zheng-protocol-interfaces-5-8-15-24-29-32/cheng-acceptance-tests/framework/probes/postgres.py`
- Modify: `features/zheng-protocol-interfaces-5-8-15-24-29-32/cheng-acceptance-tests/tests/conftest.py`

1. 先写系统测试：按路由选择未落库历史请求并原样 POST `/api/ministry/receive`。
2. 断言 HTTP 与加密响应外层契约。
3. 断言审计表和接口业务表落库；SQL 参数必须安全转义或使用受限协议 ID 校验。
4. 每个用例归档请求、响应、数据库查询结果和源日志定位。
5. 用 marker 保证普通单测不依赖服务和数据库，只有显式开启 integration + PG 才执行系统重放。

## Task 4: 增加可维护的执行入口

**Files:**
- Create: `features/zheng-protocol-interfaces-5-8-15-24-29-32/cheng-acceptance-tests/tools/run_historical_order_log_replay.py`
- Modify: `features/zheng-protocol-interfaces-5-8-15-24-29-32/cheng-acceptance-tests/README.md`

1. 支持参数：日志路径、后端 URL、报告目录、仅解析、系统重放。
2. 默认读取 workspace `_hub/docs/order.txt`，允许环境变量覆盖。
3. 执行正式 pytest，不增加规避 pytest 的旁路脚本。
4. 失败时保留报告并返回非零退出码。

## Task 5: 启动本地系统并执行重放

**Files:**
- Runtime only: `features/zheng-protocol-interfaces-5-8-15-24-29-32/vul/backend/.env.dev.local`
- Evidence: `features/zheng-protocol-interfaces-5-8-15-24-29-32/cheng-acceptance-tests/reports/<run>/`

1. 确认本地 PostgreSQL `127.0.0.1:5432` 和 Redis `127.0.0.1:6379` 可用。
2. 以 `ENV_FILE=.env.dev.local`、`SCHEDULER_ENABLED=false` 在独立端口启动当前 feature 的 Uvicorn。
3. 先跑解析测试，再开启 `CHENG_ACCEPT_RUN_INTEGRATION=1` 和 `CHENG_ACCEPT_RUN_PG=1` 跑系统重放。
4. 核对后端日志、HTTP 证据和数据库证据一致。
5. 停止本次启动的后端进程，不影响原有服务。

## Task 6: Review 与交付包

**Files:**
- Create: `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/local-mock-interface-report/historical-order-log-replay/README.md`
- Create: `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/local-mock-interface-report/historical-order-log-replay/run-results.md`
- Create: `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/local-mock-interface-report/historical-order-log-replay/source-index.json`
- Copy: 选中用例的请求、响应、数据库结果和测试摘要。
- Modify: `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/local-mock-interface-report/REPORT.md`

1. 按 `cheng-interface-report` 格式生成第三条线的导航、环境、范围、逐用例证据和限制。
2. Review 解析正确性、敏感信息暴露范围、SQL 安全、断言有效性和不夸大结论。
3. 运行 Ruff、全量 pytest、第三条线解析测试和系统重放测试。
4. 对比生产仓状态，确认本轮没有修改生产代码。
5. 整理待提交文件和最终验证结果，等待项目负责人决定提交。
