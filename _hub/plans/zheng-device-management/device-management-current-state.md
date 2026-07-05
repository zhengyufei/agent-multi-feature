# 设备管理与 307 现状盘点

生成时间：2026-07-05

## 结论

当前 base 已具备工信部统一入口、文件入口、加密响应和审计幂等底座；本 feature 需要补的是设备管理本地语义和 `dataSubType=307` 六类测试数据交互的业务闭环。设备管理已有 direct API 和多张本地模型，307 目前仍主要是“记录请求后 ACK”，还没有按 `tstType=1..6` 固化 contract、mock 和处理结果。

## 已存在且可复用的能力

| 能力 | 代码位置 | 当前状态 |
|---|---|---|
| 统一入口分发 | `vul/backend/tests/test_ministry_dispatcher_routing.py` | 已覆盖 201/202/203、301-309 的明确路由和 unknown subtype 负例 |
| 响应 envelope 与加密边界 | `vul/backend/app/services/data_transfer_service.py`、`tests/test_ministry_response_payloads.py` | `_build_response_payload()` 返回 plain inner，由 HTTP 边界统一加密 |
| 文件入口 | `/api/ministry/file` 相关测试 | 已支持 multipart 文件入口、分片、回执和审计 |
| 设备管理 direct API | `app/api/miit_report_device_management_api.py` | 覆盖设备 hash、设备信息、策略、监控、事件、文件记录 |
| 设备管理 direct API 测试 | `app/tests/api/miit_report_device_management/` | 已有 15 个 focused test 文件 |
| 检测工具模型 | `app/models/detection_tool.py` | 存储 `device_hash`、`device_type`、状态、注册状态和平台编码 |
| 设备/运行证据模型 | `app/models/platform_extra.py` | 含 `DeviceStatus`、`PlatformEvent`、`FileTransferRecord`、`ReportFileRecord`、`TestDataInteraction` |
| 调度与工具选择 | `app/tasks/scheduler.py` | 部委任务可从 `eng_lst.engDevs[].engHash` 匹配 `DetectionTool.device_hash` |

## 仅 ACK 或语义不足的能力

| 能力 | 当前行为 | 缺口 |
|---|---|---|
| 307 测试数据交互 | `handle_test_data_interaction()` 从 `tstReqParams` 读取少量字段，保存 `TestDataInteraction` 后返回 `{"tstProcRslt": 0}` | 未按 `tstType=1..6` 分发；响应未使用 `tstResParams.tstProcRslt` |
| 307 contract template | `tests/ministry_contract_templates.py` 只包含 `interface_17_test_data_307_tst_type_1` | 缺接口 18-22，即 `tstType=2..6` |
| mock suite 307 fixture | 只有 `fixtures/receive/test_data_307_tst_type_1.json` | 缺六类样例、文件 metadata 和 manifest 映射 |
| 文件型 307 场景 | base 已有 `/api/ministry/file` 和 `FileTransferRecord` | 307 payload 中的文件说明未和文件通道记录形成清晰关联 |
| 事实表输出 | `TestDataInteraction` 可存 JSON，但没有专门响应生成器 | `tstType=3/5/6` 如需台账日志、系统漏洞数据，当前要么依赖现有事实表，要么写明 fixture-backed 降级 |

## 缺测试或需要补齐的路径

- `tstReqParams` 缺失时不能默默当成 `tstType=1` 成功。
- 非法 `tstType` 不应返回伪成功。
- `tstType=1/2/4` 的文件 metadata 缺失或无法追踪时需要明确错误或降级说明。
- `tstType=3/5/6` 生成响应文件说明时，需要记录来源、orderID、fileID 和事实表不足的处理方式。
- 设备管理 direct API 需要继续保持空库、缺字段、重复数据、文件不存在等错误路径稳定。

## 不纳入本 feature 的能力

- 真实扫描器或外部安全设备 agent 接入。
- 生产环境下级平台全链路联调。
- 一次性实现全部工信部接口号。
- 重新设计统一入口、加密、审计和幂等底座。
- 默认生产 DDL；只有 TDD 证明现有 JSON 字段不足时才补 `ops.md` 和 manifest。
