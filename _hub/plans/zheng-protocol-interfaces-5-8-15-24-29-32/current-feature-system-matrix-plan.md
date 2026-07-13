# Current Feature System Matrix Implementation Plan

> **For Codex:** REQUIRED SUB-SKILL: Use `superpowers:executing-plans` to implement this plan task-by-task.

**Goal:** 在不修改 `vul` 生产代码的前提下，扩展本地 HTTP + PostgreSQL 系统测试，使用当前协议模板和每轮唯一业务 ID 覆盖 feature 的接口 5、6、7、8、15、24、29、30、31、32。

**Architecture:** 保留历史 `order.txt` 原样重放线，新增“当前协议全接口系统矩阵”。矩阵按业务依赖顺序调用 `/api/ministry/receive`：5→6、7→8、15、设备前置→24、29→30→31→32；每一步归档请求、响应、审计和业务表结果。当前后端在 `DEBUG=true` 下接收明文 `reqMsgCnt`，因此可以安全生成新 ID，而不伪造历史加密报文。

**Tech Stack:** Python 3.11、pytest、现有 `HttpClient`、现有 `PsqlProbe`、FastAPI/Uvicorn、PostgreSQL。

## 范围判定

- 本轮不修改 `features/.../vul` 业务代码。
- 全部请求通过真实 HTTP 进入当前 feature 后端并连接本地 PostgreSQL。
- 接口 6 与接口 5 共用随机序列，并把 subtype 从 11 映射为 21。
- 接口 8 与接口 7 共用同一个 `2-101-*` orderID，验证回调更新已有任务。
- 接口 24 使用本地 DB 最小测试设备作为显式前置；接口 23 注册路径实测存在 `eng_type` 整数写入字符串列的问题，不拿非 feature 接口阻断接口 24。
- 接口 29–32 验证当前统一入口 handler 和本地落库，不等同于真实省到部外呼成功。
- 接口 32 本轮覆盖 306 文件元数据；真实 `/api/ministry/file` 分片通道继续由独立文件测试覆盖。
- 每轮同时更新外层 orderID 和具有唯一/关联语义的 eventID、logID、dataFileID、fileID、objectID、device hash。

## Task 1: 当前协议用例构造器

**Files:**
- Create: `cheng-acceptance-tests/tests/common/ministry/current_feature_system.py`
- Create: `cheng-acceptance-tests/tests/blackbox/ministry/test_current_feature_system_builder.py`

1. 先写失败测试，断言 10 个接口齐全、5/6 与 7/8 关联正确、所有 orderID 为三段式且每轮唯一。
2. 实现基于 `RECEIVE_CASES` 的深拷贝构造器。
3. 更新事件、日志、文件和设备业务 ID，避免只改外层 ID 导致唯一键冲突或关联证据失真。

## Task 2: 全接口 HTTP + DB 场景测试

**Files:**
- Create: `cheng-acceptance-tests/tests/scenario/ministry/test_current_feature_system_matrix.py`

1. 按依赖顺序逐接口 POST 当前协议报文。
2. 每一步断言 HTTP 200、外层 `statusCode=0`、orderID 一致和加密响应头完整。
3. 断言 `ministry_message_audit` 为 `responded`。
4. 断言接口 5/6 的 `work_order` 创建和回写、接口 7/8 的 `task` 创建和回写。
5. 断言接口 15、24、29、30、31、32 对应业务表状态。
6. 每个接口独立归档 request、response、audit 和 business evidence。

## Task 3: 正式执行入口

**Files:**
- Create: `cheng-acceptance-tests/tools/run_current_feature_system_matrix.py`
- Modify: `cheng-acceptance-tests/README.md`

1. 支持后端 URL、本地 env 文件和报告目录参数。
2. 显式开启 integration + PG，调用正式 pytest 场景，不增加旁路断言。
3. 复用本地 psql 和 `.env.dev.local` 发现逻辑。

## Task 4: 本地系统运行与 Review

1. 以 `ENV_FILE=.env.dev.local`、`SCHEDULER_ENABLED=false` 在独立端口启动当前后端。
2. 运行构造器测试、全接口系统矩阵和 acceptance 全量回归。
3. Review 关联 ID、数据库断言、方向性表述、失败证据、生产仓零改动。
4. 运行 Ruff 和 `git diff --check`，停止本次后端。

## Task 5: 独立交付包

**Files:**
- Create: `_hub/plans/.../verify/local-mock-interface-report/current-feature-system-matrix/README.md`
- Create: `_hub/plans/.../verify/local-mock-interface-report/current-feature-system-matrix/run-results.md`
- Copy: pytest summary、manifest、逐接口请求/响应/DB 证据和后端日志。
- Modify: `_hub/plans/.../manual-review-notes.md`

1. 汇总所有接口的 URL、运行结果、数据库断言和 evidence 链接。
2. 明确回答“是否只改 ID”：说明可改的 ID、必须联动的业务 ID、加密历史报文不可直接改 ID。
3. 记录生产代码状态和未覆盖边界。
