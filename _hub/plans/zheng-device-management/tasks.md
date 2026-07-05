# 任务 - zheng-device-management

任务应该可以独立验证，并尽量接近一次 commit 的大小。

## 任务列表

- [x] T1（plan / 现状盘点）：形成设备管理与 307 baseline。
  - 文件：`_hub/plans/zheng-device-management/device-management-current-state.md`
  - 读取：`features/zheng-device-management/vul/backend/app/services/data_transfer_service.py`、`app/api/miit_report_device_management_api.py`、`app/models/platform_extra.py`、`app/models/detection_tool.py`、`app/tasks/scheduler.py`、`backend/tests/ministry_contract_templates.py`、`cheng-mock-suite/fixtures/receive/`
  - 验证命令：`rg -n "handle_test_data_interaction|tstType|dataSubType|engHash|devHash|FileTransferRecord|TestDataInteraction" features/zheng-device-management/vul/backend`
  - 完成标准：文档明确列出已稳定能力、仅 ACK 能力、缺测试能力、缺事实表能力、后续不纳入本 feature 的能力。

- [x] T2（plan / 术语映射）：形成设备管理字段映射表。
  - 文件：`_hub/plans/zheng-device-management/device-management-term-map.md`
  - 覆盖：平台标识、平台 hash、本级/下级平台、`devHash`、`engHash`、`device_hash`、设备类型、注册参数、能力参数、状态、事件、日志、文件证据。
  - 验证命令：`rg -n "devHash|engHash|device_hash|DeviceStatus|PlatformEvent|FileTransferRecord|DetectionTool" features/zheng-device-management/vul/backend/app`
  - 完成标准：每个字段都有本地来源、规范来源、当前消费者、缺口和测试建议。

- [x] T3（vul / backend contract）：扩展 307 contract template 到 `tstType=1..6`。
  - 文件：`features/zheng-device-management/vul/backend/tests/ministry_contract_templates.py`、`features/zheng-device-management/vul/backend/tests/test_ministry_contract_templates.py`
  - 测试：新增或调整 `test_ministry_contract_case_matrix_covers_t5_required_interfaces`，要求 receive contract cases 包含接口 17-22 的 307 六类样例。
  - 验证命令：`conda run --no-capture-output -n vul-backend-py311 python -m pytest tests/test_ministry_contract_templates.py -q`
  - 完成标准：测试先能暴露当前仅覆盖 `tstType=1` 的缺口，随后六类 contract 全通过。

- [x] T4（cheng-mock-suite / 307 fixtures）：扩展 mock fixture 和 manifest。
  - 文件：`features/zheng-device-management/cheng-mock-suite/fixtures/receive/test_data_307_tst_type_1.json` 到 `test_data_307_tst_type_6.json`、`fixtures/protocol_ministry_platform/manifest.json`、`tests/test_fixtures.py`、`tests/test_cases.py`、`tests/test_protocol_ministry_platform_manifest.py`
  - 测试：fixture 必须包含 `dataType=2`、`dataSubType=307`、`tstReqParams.tstType`，文件型场景包含可追踪 file metadata。
  - 验证命令：`conda run --no-capture-output -n vul-backend-py311 python -m pytest tests/test_fixtures.py tests/test_cases.py tests/test_protocol_ministry_platform_manifest.py -q`
  - 完成标准：mock suite 可以枚举和发送 307 六类样例，不破坏现有 `policy_302` 与 `file_103` 默认 contract suite。

- [x] T5（vul / 307 service）：实现 `handle_test_data_interaction()` 的最小分发。
  - 文件：`features/zheng-device-management/vul/backend/app/services/data_transfer_service.py`、必要时新增 focused helper under `features/zheng-device-management/vul/backend/app/services/`
  - 测试：`features/zheng-device-management/vul/backend/tests/test_ministry_response_payloads.py`、`tests/test_ministry_dispatcher_routing.py`、必要时新增 `tests/test_ministry_test_data_307_service.py`
  - 验证命令：`conda run --no-capture-output -n vul-backend-py311 python -m pytest tests/test_ministry_response_payloads.py tests/test_ministry_dispatcher_routing.py tests/test_ministry_test_data_307_service.py -q`
  - 完成标准：`tstType=1..6` 分发稳定；响应使用 `tstResParams.tstProcRslt`；缺少 `tstReqParams`、非法 `tstType`、文件 metadata 缺失不会返回伪成功。

- [x] T6（vul / 文件证据链）：关联 307 文件 metadata 与文件通道记录。
  - 文件：`features/zheng-device-management/vul/backend/app/services/data_transfer_service.py`、`features/zheng-device-management/vul/backend/app/models/platform_extra.py`、`features/zheng-device-management/vul/backend/tests/test_ministry_file_endpoint.py` 或新增 focused test
  - 测试：覆盖 `tstType=1/2/4` 接收或引用文件 metadata，`tstType=3/5/6` 生成响应文件说明或明确降级。
  - 验证命令：`conda run --no-capture-output -n vul-backend-py311 python -m pytest tests/test_ministry_file_endpoint.py tests/test_ministry_test_data_307_service.py -q`
  - 完成标准：orderID/fileID 可追踪到 `FileTransferRecord` 或 evidence 中的降级说明。

- [x] T7（vul / 设备管理本地稳定化）：补设备管理 direct API 和 service 最小行为测试。
  - 文件：`features/zheng-device-management/vul/backend/app/tests/api/miit_report_device_management/`、`features/zheng-device-management/vul/backend/app/api/miit_report_device_management_api.py`、`features/zheng-device-management/vul/backend/app/models/platform_extra.py`
  - 测试：覆盖设备信息、监控数据、策略、事件、文件记录、空 PostgreSQL/Redis、重复数据、缺字段错误路径。
  - 验证命令：`conda run --no-capture-output -n vul-backend-py311 python -m pytest app/tests/api/miit_report_device_management -q`
  - 完成标准：已有 direct API 行为向后兼容，错误路径稳定，字段映射与 `device-management-term-map.md` 一致。

- [x] T8（cheng-acceptance-tests / smoke）：增加 307 验收骨架。
  - 文件：`features/zheng-device-management/cheng-acceptance-tests/`
  - 测试：增加可 collect 的 307 smoke/contract case；无 live backend、PostgreSQL 或 Redis 时保持可跳过且说明原因。
  - 验证命令：`conda run --no-capture-output -n vul-backend-py311 python -m pytest --collect-only`
  - 完成标准：默认收集稳定；有 live 环境时可运行 307 smoke；无 live 环境时 skip 原因清晰。

- [x] T9（verify / 交付证据）：完成 review loop 和 feature-verify。
  - 文件：`_hub/plans/zheng-device-management/verify/EVIDENCE.md`、`_hub/plans/zheng-device-management/device-management-summary.md`、必要时 `drift-or-gap-report.md`
  - 验证命令：按 `ops.md` 跑三个 service 的测试与 ruff，再执行 `feature-review-loop` 和 `feature-verify`
  - 完成标准：最终 evidence 为 PASS，且无 P0/P1/P2 阻断项；未完成的生产联调或事实表缺口被写成非阻断 follow-up。

## 依赖关系

- 必须串行：T1 -> T2 -> T3/T4 -> T5 -> T6/T7 -> T8 -> T9。
- 可以并行：T3 后端 contract 与 T4 mock fixtures 可以并行；T6 文件证据链与 T7 direct API 稳定化可以在 T5 基础分发后并行。

## Gate 清单

- [x] 每个任务都有文件、测试、验证命令和完成标准
- [x] Runtime/config/data 任务与 `ops.md` 一致
- [x] 跨 service 任务与 `contract.md` 一致
