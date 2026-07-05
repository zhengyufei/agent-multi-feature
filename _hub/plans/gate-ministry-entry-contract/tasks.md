# 任务 - gate-ministry-entry-contract

任务应该可以独立验证，并尽量接近一次 commit 的大小。

## 任务列表

- [x] T1（`vul/backend` / routing）：统一入口按规范字段分发。
  - 文件：`app/integrations/ministry_conn/services/dispatcher.py`、`app/integrations/ministry_conn/handlers/registry.py`、`app/integrations/ministry_conn/handlers/register_handler.py`
  - 测试：新增或更新 unified entry routing contract tests。
  - 验证命令：见 `verify/t1-routing-evidence-summary.md` 和 `verify/REVIEW_LOOP.md` Round 1。
  - 完成标准：`orderType/orderSubType` 和 `dataType/dataSubType` 均能正确分发；未知 subtype 明确错误，不 fallback 误路由。

- [x] T2（`vul/backend` / response）：统一响应加密和 envelope。
  - 文件：`dispatcher.py`、`data_transfer_service.py`、`work_order_service.py`、`task_service.py`
  - 测试：响应可解密，`rspMsgCnt` 与 `X-Enc-*` 头字段匹配。
  - 验证命令：见 `verify/t2-response-evidence-summary.md`、`verify/t2-contract-after-fix.md` 和 `verify/REVIEW_LOOP.md` Round 2-3。
  - 完成标准：不再二次加密；caller public key、group public key、platform private key 语义正确。

- [x] T3（`vul/backend` / file）：修复 `/api/ministry/file`。
  - 文件：`app/integrations/ministry_conn/routers/inbound.py`、`app/integrations/ministry_conn/services/file_services.py`
  - 测试：multipart 文件入口最小成功路径、分片待完成路径、错误路径。
  - 验证命令：见 `verify/t3-file-evidence-summary.md` 和 `verify/REVIEW_LOOP.md` Round 4。
  - 完成标准：处理 `X-Enc-Key-G`，不再把 public key 当 private key，返回规范回执。

- [x] T4（`vul/backend` / audit）：原始报文、幂等、重放策略。
  - 文件：实现阶段按方案确定，可能涉及 models、services、sql。
  - 测试：重复 orderID 不重复写业务表；错误报文可定位。
  - 验证命令：见 `verify/t4-audit-evidence-summary.md` 和 `verify/REVIEW_LOOP.md` Round 5。
  - 完成标准：至少对 301-309 和 201-203 有可验证幂等策略。

- [x] T5（`vul/backend` / contract tests）：建立可复用合同测试模板。
  - 文件：`tests/` 或项目现有测试目录。
  - 测试：覆盖 15、17、24、29、33 的最小路径；为后续 5/6、7/8、17-22、29-32 扩展留模板。
  - 验证命令：
    - `conda run -n vul-backend-py311 python -m pytest tests\test_ministry_contract_templates.py tests\test_ministry_dispatcher_routing.py tests\test_ministry_file_endpoint.py tests\test_ministry_audit_replay.py tests\test_ministry_response_payloads.py -q`
    - `conda run -n vul-backend-py311 ruff check tests\test_ministry_contract_templates.py tests\ministry_contract_templates.py`
    - `conda run -n vul-backend-py311 python -m py_compile tests\test_ministry_contract_templates.py tests\ministry_contract_templates.py`
  - 完成标准：旧 `/ministry/receive` 路径不再作为验收依据，统一使用 `/api/ministry/receive`。
  - 当前补充：已新增 `tests/ministry_contract_templates.py` 和 `tests/test_ministry_contract_templates.py`，作为当前入口重构的合同验证模板；本任务不包含郑宇飞新接口 feature 开发。

- [x] T6（`cheng-acceptance-tests` / acceptance skeleton）：轻量化验收测试套。
  - 文件：`G:\work\multi-feature_cheng\cheng-acceptance-tests`
  - 测试：保留 pytest/report/suite 基础能力，移除旧 staking/web3/MySQL/Redis 强依赖，新增 `ministry` domain 骨架。
  - 验证命令：`python -m pytest --collect-only`、`python tools/run.py --suite smoke --env local -- --collect-only`
  - 完成标准：无 PG/Redis、无 web3 依赖时可以收集并运行纯协议骨架测试；真实落库用例只能以 `requires_pg` 或 `integration` 标记存在，默认不跑。

- [x] T7（`ministry-mock-suite` / local mock skeleton）：新建部侧 mock 套骨架。
  - 文件：`G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\cheng-mock-suite`
  - 测试：提供 fixture、发送工具、mock receiver、记录器、基础 pytest，用于本地无 PG/Redis 的协议 contract 验证。
  - 验证命令：`python -m pytest`、`python tools/send_case.py --case policy_302 --base-url http://127.0.0.1:8000`
  - 完成标准：可以生成 302、307、309、303、unknown subtype 等样例 envelope；mock receiver 能接收当前后端主动上报并记录 request/response。
  - 当前补充：已建立 `mock_ministry/mocks/protocol_ministry_platform/`，作为“协议级部侧监管平台 mock”路径；覆盖 `/ministry/receive`、`/ministry/file`、当前代码中的 `/api/v1/platformFileUpload`，并记录 envelope/subtype/header validation 元数据。
  - 下一步验证计划：见 `mock-driven-refactor-verification-plan.md`。该计划把 mock 分成 `observe` 和 `contract` 两种验证模式，用于局部重构保护和协议偏差识别。

## 依赖关系

- T1 是 T2/T4/T5 的前置。
- T2 和 T3 可并行。
- T4 可在 T1 路由方案确定后并行。
- T5 贯穿执行，先写最小样例，再随 T1/T2/T3 补齐。
- T6 和 T7 可与 T1-T5 并行推进，但不得修改后端业务实现。
- T6 只负责 `cheng-acceptance-tests`；T7 只负责 `ministry-mock-suite`，两者共享契约文档，不共享写入目录。

## Gate 清单

- [x] 每个任务都有文件、测试、验证命令和完成标准
- [x] Runtime/config/data 任务与 `ops.md` 一致
- [x] 跨 service 任务与 `contract.md` 一致
