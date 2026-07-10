# 提案 - zheng-device-management

## 问题 / 动机

- 当前 `gate-ministry-entry-contract` 已把 `/api/ministry/receive`、`/api/ministry/file`、加密响应、审计幂等、mock suite 和 acceptance skeleton 收敛到可复用状态，本 feature 应以该分支为 base。
- Excel 中 `设备管理` 与 `测试数据交互` 相邻；原 handoff 建议拆开，但本次明确要求合并为一个 feature，因此需要用阶段边界控制范围。
- 现有代码已经有设备管理 direct API、`DetectionTool`、`DeviceStatus`、`PlatformEvent`、`FileTransferRecord`、`ReportFileRecord`、`TestDataInteraction`、`DataTransferService` 中 303-309 分支，但本地模型、规范术语、状态流转和测试证据还没有统一收敛。
- `dataSubType=307` 当前只有 `tstType=1` 的 contract/mock 样例，`handle_test_data_interaction()` 主要是保存记录后 ACK，尚未覆盖 `tstType=1..6` 的可验证业务语义。

## 目标

- 在 `vul` 中完成设备管理相关 API、model、service、scheduler、测试现状盘点，形成可追踪的本地能力边界。
- 将设备管理字段与规范术语收敛成映射：平台标识、平台 hash、`devHash`/`engHash`、设备类型、注册参数、能力参数、策略参数、状态、事件、日志、文件证据。
- 将 `dataSubType=307` 的测试数据交互扩展到 `tstType=1..6`，先补 contract/mock/测试，再实现最小业务分发与响应语义。
- 让 307 文件型场景与当前 `/api/ministry/file`、`FileTransferRecord`、审计记录形成可追踪关系。
- 将设备管理 direct API 明确收敛为本地事实操作；旧实现中隐式触发部委外联的行为不再保留，前端文案和契约同步标记为有意的兼容性变化。
- 在 `cheng-mock-suite` 和 `cheng-acceptance-tests` 中保留可复跑证据，最终通过 review loop 与 feature-verify。

## 非目标 / 边界

- 不一次性实现全部工信部接口号。
- 不做真实扫描器、外部安全设备 agent、生产设备或第三方平台的真实接入。
- 不承诺下级平台策略协商、事件、状态、日志、文件上传的全链路生产联调；本 feature 只确保本地语义和协议 contract 可验证。
- 不扩张到无关生产 DDL 或部署脚本；本 feature 必要增量已隔离在 `backend/sql/zheng_device_management_handoff.sql`，并同步 `ops.md`、manifest 和验证证据。
- 不把 `/api/ministry/receive` 前置 gate 的加密、审计、幂等基础逻辑重新设计一遍，只在其上扩展 307 和设备管理业务语义。

## 用户或运维影响

- 用户可见变更：设备管理 direct API 仍保留现有路由和本地数据能力，但不再隐式外联部委；307 协议请求不再只返回泛化 ACK，而是按 `tstType` 返回规范化处理结果。
- 内部 / 运维变更：无新增定时任务；需要由运维执行本 feature handoff SQL，补齐前置审计、文件追踪和 KVS 唯一约束。
- 兼容策略：统一入口继续接受 `orderType/orderSubType` 与 `dataType/dataSubType`；307 响应使用规范字段 `dataType=2`、`dataSubType=307`、`tstResParams.tstProcRslt`。

## 范围

| 项目 | 详情 |
|---|---|
| 类型 | B 跨服务：后端、mock suite、acceptance skeleton |
| 变更 services | `vul`, `cheng-mock-suite`, `cheng-acceptance-tests` |
| Data / API / runtime 资源 | `/api/ministry/receive#dataSubType=307`, `/api/ministry/file#307-file-linkage`, `/api/miit-report/device-management/*`, `TestDataInteraction`, `FileTransferRecord`, `DetectionTool`, `DeviceStatus`, `PlatformEvent`, `KeyValueStore` |
| 主要风险 | 307 语义不足、设备字段映射不一致、文件证据链断裂、数据库事实表不足、范围扩张 |

## 完成标准

- [x] `_hub/plans/zheng-device-management/device-management-current-state.md` 记录设备管理和 307 的现状、已完成能力、缺口和后续切分建议。
- [x] `_hub/plans/zheng-device-management/device-management-term-map.md` 记录本地字段与规范术语映射。
- [x] 后端 contract template 覆盖 307 的 `tstType=1..6`，并包含缺参、非法 `tstType`、文件 metadata 缺失等负例。
- [x] `cheng-mock-suite` 覆盖 307 六类 send cases，并声明可验证的预期内层业务结果。
- [x] `handle_test_data_interaction()` 按 `tstType` 分发并返回 `tstResParams.tstProcRslt`；事实表导出不足时返回明确业务失败并留存 evidence。
- [x] 设备管理 direct API 和 service 层最小行为测试稳定通过。
- [x] `vul/backend`、`cheng-mock-suite`、`cheng-acceptance-tests` 的计划验证命令通过或有非阻断 skip 说明。
- [ ] feature-review-loop 和 feature-verify 最终无 P0/P1/P2 阻断项。
