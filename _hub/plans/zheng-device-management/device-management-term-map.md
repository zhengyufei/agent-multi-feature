# 设备管理术语映射

生成时间：2026-07-05

## 映射原则

- `engHash` 表示工信部协议中的安全设备或检测工具唯一标识。
- `devHash` 表示平台或设备注册/状态类报文中的设备 hash。
- `device_hash` 是本地 `DetectionTool` 的字段，优先承接 `engHash`；当协议来源只有 `devHash` 时，必须在代码或 evidence 中写明转换语义。
- `orderID`/`order_id` 是统一入口、307、文件记录和审计之间的主关联键。

## 字段映射

| 规范/业务术语 | 协议字段 | 本地字段/模型 | 当前消费者 | 缺口与测试建议 |
|---|---|---|---|---|
| 平台标识 | `orgCode`, `ispCode`, `platformCode` | `outer.orgCode`, `settings.PLATFORM_CODE`, `platform_code` | `DataTransferService`, `PlatformEvent`, `DetectionTool` | 测试不同来源字段的优先级，避免空值写入 |
| 平台 hash | `devHash` 或按平台信息计算 | `compute_platform_dev_hash()`, `_compute_dev_hash()` | 日志上报、scheduler | 在 307 evidence 中只引用，不新增算法 |
| 本级平台 | `settings.PLATFORM_CODE` | 配置项与 direct API 默认值 | 设备信息、策略协商响应 | 保持配置读取兼容 |
| 下级平台 | `outer.orgCode`, `platformCode` | `PlatformRegistration.source/target`, `PlatformEvent.platform_code` | 303/304/305/306/308 handlers | 补来源为空时的错误路径 |
| 安全设备 | `engRegParams.engRegInfo[].engDev` | `DetectionTool` | 308 注册、scheduler 工具选择 | `engHash` 必须映射到 `DetectionTool.device_hash` |
| 检测工具 | `engHash`, `engType` | `DetectionTool.device_hash`, `device_type`, `tool_type` | scheduler、任务执行 | 测试 `engHash` 不匹配时 fallback 行为不被 307 误用 |
| 设备 hash | `devHash`, `engHash` | `DetectionTool.device_hash`, `DeviceStatus.dev_hash` | 303/304/308/309, direct API | 明确字段来源，避免 `devHash` 和 `engHash` 混写 |
| 设备类型 | `engType`, `devType`, `device_type` | `DetectionTool.device_type`, `DeviceStatus.dev_type` | 设备注册、状态上报 | 建议补枚举/字符串兼容测试 |
| 注册参数 | `engRegParams`, `registerReqParams` | `DetectionTool`, `PlatformRegistration` | 308/309 handlers | 本 feature 只稳定本地语义，不做真实设备联调 |
| 能力参数 | `cmd`, `capability`, 设备扩展字段 | `DetectionTool.*`, JSON 扩展 | 309、scheduler | 不新增能力协议，只记录可用字段 |
| 策略协商参数 | `policyReqParams`, `polyReqParams` | `PolicyNegotiation`, `PolicyNegotiationHistory`, `KeyValueStore` | 302/direct policy API | 保持现有 302 行为，307 只引用结果 |
| 状态消息 | `devInfoReqParams` | `DeviceStatus` | 304 handler | 测试缺少 `devHash` 和部分对象为空 |
| 事件 | `eventInfoReqParams` | `PlatformEvent` | 303 handler、direct API | 测试 `eventSource`/`devHash` fallback |
| 日志 | `logInfoReqParams`, `logInfoLst` | `TestDataInteraction`, `FileTransferRecord`, JSON | 305 handler、307 `tstType=3/6` | 没有事实表时必须输出降级说明 |
| 文件证据 | `data.fileInfoLst`, `/api/ministry/file` metadata | `FileTransferRecord`, `ReportFileRecord`, `ministry_message_audit` | 306、307 文件型场景 | 用 `order_id` 和 `file_id` 建立追踪测试 |
| 307 测试类型 | `tstReqParams.tstType` | `TestDataInteraction.tst_type` | `handle_test_data_interaction()` | 必须覆盖 1-6、缺参和非法值 |
| 307 处理结果 | `tstResParams.tstProcRslt` | `TestDataInteraction.tst_proc_rslt` | 307 响应、contract tests | 从顶层 `tstProcRslt` 收敛到嵌套响应 |
