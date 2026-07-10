# 设计 - zheng-device-management

## 摘要

本 feature 采用“合并范围、分阶段收敛”的设计：在同一个隔离 feature 中同时承接设备管理任务和 `dataSubType=307` 测试数据交互，但实现顺序上先固化现状、术语和 contract，再补最小业务语义。这样满足当前合并要求，又避免把设备管理扩张成所有工信部接口的一次性交付。

## 方案取舍

| 方案 | 结果 | 取舍 |
|---|---|---|
| 拆成 `zheng-device-management` 与 `zheng-test-data-307` 两个 feature | 不采用 | 原 handoff 推荐，边界最干净，但与本次明确合并要求不一致 |
| 单 feature 内分两条泳道：设备管理治理 + 307 contract/语义 | 采用 | 能复用同一 base 和测试底座，同时用任务边界控制风险 |
| 一次性做完 303-309、307、文件上传、真实设备联调 | 不采用 | 范围过大，验收和回滚不可控 |

## 规则 / 流程

1. 现状先行：先产出 `device-management-current-state.md`，确认哪些能力已完成、哪些只是 ACK 或字段透传、哪些缺少事实表或测试。
2. 术语收敛：产出 `device-management-term-map.md`，明确 `devHash`、`engHash`、`device_hash`、平台编码、设备类型、状态、事件、日志、文件证据之间的映射。
3. Contract first：先扩展后端 contract templates 和 `cheng-mock-suite` fixtures，让 `tstType=1..6` 的期望行为可被测试表达。
4. 最小实现：`handle_test_data_interaction()` 从单一 ACK 改为按 `tstType` 分发，返回 `tstResParams.tstProcRslt`，并将请求、文件 metadata、降级原因写入 `TestDataInteraction`。
5. 文件关联：复用 `/api/ministry/file`、`FileTransferRecord`、`ministry_message_audit`。文件入口先完成真实 RECEIVE 记录，307 文件下发类再按业务 orderID 末尾 19 位序列与文件标识/名称关联并补充业务 metadata；关联缺失、未完成或不唯一时失败，绝不创建 PENDING 占位。查询类未生成真实文件时不创建发送记录。
6. 设备管理稳定化：只修设备管理 direct API 与 service 层暴露出的本地语义问题，不新增真实设备 agent 或生产联调逻辑。

## 数据和状态变化

- 数据模型：优先复用 `TestDataInteraction.file_data/data_content/status/tst_proc_rslt`、`FileTransferRecord`、`ReportFileRecord`、`DetectionTool`、`DeviceStatus`、`PlatformEvent`、`KeyValueStore`。不默认新增表。
- Cache / queue / external state：无新增 Redis key、MQ、外部平台状态。
- 状态流转：
  - 文件下发类参数合法且同序列文件通道已完成时写 `tst_proc_rslt=0,status=1`，响应 `tstResParams.tstProcRslt=0`。
  - 参数非法、缺少文件 metadata 或查询导出器不可用时写 `tst_proc_rslt=-1,status=2`，记录原因并返回明确业务失败。
  - 文件型场景使用 `FileTransferRecord.direction=RECEIVE`；业务单和文件单以 orderID 末尾 19 位序列关联，再由 `fileID`（若提供）与协议 `name` 锁定文件，原文件 orderID、完成状态、路径和分片信息保持不变。

## Service 变更

| Service | 变更 | 备注 |
|---|---|---|
| `vul` | 扩展 307 contract templates、service 分发、设备管理本地测试、文件关联测试 | 不重写统一入口 gate |
| `cheng-mock-suite` | 增加 307 `tstType=1..6` fixtures、manifest、runner 校验 | 默认 contract suite 可扩展但不强迫所有本地场景 live 运行 |
| `cheng-acceptance-tests` | 增加或调整 307 smoke/collect-only 骨架 | 默认仍可无后端/无 DB 收集或跳过 |

## 关注文件

- `features/zheng-device-management/vul/backend/app/services/data_transfer_service.py`
- `features/zheng-device-management/vul/backend/app/api/miit_report_device_management_api.py`
- `features/zheng-device-management/vul/backend/app/models/platform_extra.py`
- `features/zheng-device-management/vul/backend/app/models/detection_tool.py`
- `features/zheng-device-management/vul/backend/app/models/key_value_store.py`
- `features/zheng-device-management/vul/backend/app/tasks/scheduler.py`
- `features/zheng-device-management/vul/backend/tests/ministry_contract_templates.py`
- `features/zheng-device-management/vul/backend/tests/test_ministry_contract_templates.py`
- `features/zheng-device-management/vul/backend/app/tests/api/miit_report_device_management/`
- `features/zheng-device-management/cheng-mock-suite/fixtures/receive/`
- `features/zheng-device-management/cheng-mock-suite/fixtures/protocol_ministry_platform/manifest.json`
- `features/zheng-device-management/cheng-mock-suite/mock_ministry/mocks/protocol_ministry_platform/runner.py`
- `features/zheng-device-management/cheng-acceptance-tests/`

## 决策

- 本 feature 合并设备管理与 307，是按用户最新指令执行；计划中保留原 handoff 的拆分提醒，作为范围控制依据。
- 原 handoff 中 `app/services/scheduler_service.py` 路径不正确，实际调度文件为 `app/tasks/scheduler.py`。
- 原 handoff 中 `master-contract-drift-report.md` 不存在；需要规范背景时使用 `verify/semantic-compare/master-baseline-issues-for-legacy-team.md`、`verify/semantic-compare/compare.md` 和 `verify/EVIDENCE.md`。

## 风险和回滚

- 风险：307 查询语义依赖本地系统漏洞、台账日志等事实表和导出器。当前导出器不可用时返回可追踪业务失败；不得以 fixture metadata 冒充成功导出。
- 风险：设备管理字段 `engHash`、`devHash`、`device_hash` 混用。处理方式是先写映射表，再写测试。
- 风险：在同一 feature 中合并两个主题后范围变大。处理方式是禁止真实设备接入和生产联调，所有任务必须能独立验证。
- 回滚：代码层回滚本 feature 分支；数据库按 `ops.md` 评估约束依赖后处理，兼容字段默认保留，禁止直接执行全量 `vul.sql` 回滚。

## Gate 清单

- [x] 与 `proposal.md` 一致
- [x] 跨 service 契约已反映到 `contract.md`
- [x] Runtime/config/deployment 变更已反映到 `ops.md`
- [x] 任务已列入 `tasks.md`
