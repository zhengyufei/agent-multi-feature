# 设备管理本地接口验收报告

- **Feature**：`zheng-device-management`
- **验证日期**：`2026-07-11`
- **验证性质**：本包证明本地 mock、协议契约、真实本地 HTTP 服务和 PostgreSQL 验收结果；不等同于生产部委联调。
- **当前交付范围**：设备管理协议 `303-309`、`307` 的六类 `tstType`、设备管理 direct API 的调用方契约。
- **回归范围**：安全设备注册 `308`、安全设备指令 `309`、统一入口 ACK、文件入口与 307 文件关联。
- **包内资料**：[运维接口说明](OPS_INTERFACE_GUIDE.md)、[执行结果](run-results.md)、[本地 Python 环境](docs/local-python-env.md)、[前端调用方契约评审](docs/frontend-api-review.md)、[可运行 DDL](sql/device_management_handoff.sql)。

## 简说

| 接口 | case | 交付等级 | 预期 | 实测 | 证据 |
| --- | --- | --- | --- | --- | --- |
| 17 | `test_data_307_tst_type_1` | L3 文件交付关联 | `statusCode=0` | 通过 | [请求](requests/test_data_307_tst_type_1.json) / [响应](responses/test_data_307_tst_type_1.json) |
| 18 | `test_data_307_tst_type_2` | L3 文件交付关联 | `statusCode=0` | 通过 | [请求](requests/test_data_307_tst_type_2.json) / [响应](responses/test_data_307_tst_type_2.json) |
| 19 | `test_data_307_tst_type_3` | L3 明确不可用 | outer `0`，inner `-1` | 通过 | [请求](requests/test_data_307_tst_type_3.json) / [响应](responses/test_data_307_tst_type_3.json) |
| 20 | `test_data_307_tst_type_4` | L3 文件交付关联 | `statusCode=0` | 通过 | [请求](requests/test_data_307_tst_type_4.json) / [响应](responses/test_data_307_tst_type_4.json) |
| 21 | `test_data_307_tst_type_5` | L3 明确不可用 | outer `0`，inner `-1` | 通过 | [请求](requests/test_data_307_tst_type_5.json) / [响应](responses/test_data_307_tst_type_5.json) |
| 22 | `test_data_307_tst_type_6` | L3 明确不可用 | outer `0`，inner `-1` | 通过 | [请求](requests/test_data_307_tst_type_6.json) / [响应](responses/test_data_307_tst_type_6.json) |
| 23 | `device_register_308` | L2 回归 ACK | `statusCode=0` | 通过 | [请求](requests/device_register_308.json) / [响应](responses/device_register_308.json) |
| 24 | `device_cmd_309` | L3 业务证据 | `statusCode=0` | 通过 | [请求](requests/device_cmd_309.json) / [响应](responses/device_cmd_309.json) |
| 29 | `platform_event_303` | L3 业务证据 | `statusCode=0` | 通过 | [请求](requests/platform_event_303.json) / [响应](responses/platform_event_303.json) |
| 30 | `platform_status_304` | L3 业务证据 | `statusCode=0` | 通过 | [请求](requests/platform_status_304.json) / [响应](responses/platform_status_304.json) |
| 31 | `platform_log_305` | L3 业务证据 | `statusCode=0` | 通过 | [请求](requests/platform_log_305.json) / [响应](responses/platform_log_305.json) |
| 32 | `platform_file_306` | L3 业务证据 | `statusCode=0` | 通过 | [请求](requests/platform_file_306.json) / [响应](responses/platform_file_306.json) |

## 验收结论

- 307 的 `tstType=1/2/4`：先由真实 `/api/ministry/file` 接收完整、已落盘、解压成功的 RECEIVE 文件，再通过真实 HTTP 请求关联到 `TestDataInteraction`；不创建 PENDING 占位记录。
- 307 的 `tstType=3/5/6`：当前没有真实导出器，系统持久化明确失败结果并返回 `tstProcRslt=-1`，不伪造文件或成功结果。
- 最新本地服务证据：协议接收与 PostgreSQL 验收 `47 passed`、设备管理调用方契约 `5 passed`、真实加密 multipart `/file -> 307` 链路 `1 passed`。分别见 [接收验收](docs/acceptance-round17-receive/summary.md)、[调用方验收](docs/acceptance-round17-frontend/summary.md)、[Round 18 文件关联](docs/acceptance-round18-file-to-307/summary.md)。
- 当前 direct API 已满足本 feature 的前端调用方契约；本 feature 不修改前端代码，也不验收 UI 展示语义。
- 设备管理 direct API 保留主干的“本地持久化 + 按业务条件直报部侧”语义；本地状态、审计和文件记录不替代部侧上报成功，结果以实际接口响应为准。
- [包内 DDL](sql/device_management_handoff.sql) 已收敛为纯 feature 增量：扩容 `object_id`、增加单例 key 唯一约束；不再包含建表、历史字段、基线约束或兼容检测。

## 详细解释

### 接口 17：预警资产数据下发

- 协议依据：`dataSubType=307`、`tstType=1`。
- 输入与输出：[请求](requests/test_data_307_tst_type_1.json)、[响应](responses/test_data_307_tst_type_1.json)。
- 本地处理：校验文件元数据与 `svcType`，关联完整 RECEIVE 文件记录后持久化 307 结果。
- 执行与结论：见 [运行结果](run-results.md#307-专项验证) 和 [接收验收](docs/acceptance-round17-receive/summary.md)，通过。

### 接口 18：VPT 系统漏洞定级数据下发

- 协议依据：`dataSubType=307`、`tstType=2`。
- 输入与输出：[请求](requests/test_data_307_tst_type_2.json)、[响应](responses/test_data_307_tst_type_2.json)。
- 本地处理：按文件标识或文件名关联已完成文件传输，保留规范化 metadata。
- 执行与结论：见 [运行结果](run-results.md#307-专项验证)，通过。

### 接口 19：漏洞管理台账日志查询

- 协议依据：`dataSubType=307`、`tstType=3`。
- 输入与输出：[请求](requests/test_data_307_tst_type_3.json)、[响应](responses/test_data_307_tst_type_3.json)。
- 本地处理：校验 `procTime`，持久化能力不可用结果。
- 预期与实测：outer ACK 成功，inner 返回 `tstProcRslt=-1`；不生成虚假导出文件，结论为通过当前边界验收。

### 接口 20：VPT 文件下发

- 协议依据：`dataSubType=307`、`tstType=4`。
- 输入与输出：[请求](requests/test_data_307_tst_type_4.json)、[响应](responses/test_data_307_tst_type_4.json)。
- 本地处理：与接口 17/18 相同，要求先有完整、已解压的 RECEIVE 文件证据。
- 执行与结论：见 [Round 18 文件关联](docs/acceptance-round18-file-to-307/summary.md)，通过。

### 接口 21：系统漏洞查询

- 协议依据：`dataSubType=307`、`tstType=5`。
- 输入与输出：[请求](requests/test_data_307_tst_type_5.json)、[响应](responses/test_data_307_tst_type_5.json)。
- 本地处理：校验 `procTime` 与 `vulInfoRange`，记录明确不可用结果。
- 预期与实测：inner 返回 `tstProcRslt=-1`，不生成导出文件，结论为通过当前边界验收。

### 接口 22：系统漏洞组合查询

- 协议依据：`dataSubType=307`、`tstType=6`。
- 输入与输出：[请求](requests/test_data_307_tst_type_6.json)、[响应](responses/test_data_307_tst_type_6.json)。
- 本地处理：校验组合查询条件，记录明确不可用结果。
- 预期与实测：inner 返回 `tstProcRslt=-1`，不伪造结果文件，结论为通过当前边界验收。

### 接口 23：平台安全设备注册回归

- 输入与输出：[请求](requests/device_register_308.json)、[响应](responses/device_register_308.json)。
- 本地影响：验证 307 改造没有破坏设备注册的统一入口路由和 ACK。
- 执行与结论：见 [运行结果](run-results.md#协议接收与回归验证)，通过。

### 接口 24：平台安全设备指令注册

- 输入与输出：[请求](requests/device_cmd_309.json)、[响应](responses/device_cmd_309.json)。
- 本地影响：验证设备指令注册可以完成对应业务处理。
- 执行与结论：见 [运行结果](run-results.md#协议接收与回归验证)，通过。

### 接口 29：平台事件上报

- 输入与输出：[请求](requests/platform_event_303.json)、[响应](responses/platform_event_303.json)。
- 本地影响：验证事件元数据可通过统一入口持久化。
- 执行与结论：见 [运行结果](run-results.md#协议接收与回归验证)，通过。

### 接口 30：平台状态上报

- 输入与输出：[请求](requests/platform_status_304.json)、[响应](responses/platform_status_304.json)。
- 本地影响：验证设备状态数据可通过统一入口持久化。
- 执行与结论：见 [运行结果](run-results.md#协议接收与回归验证)，通过。

### 接口 31：平台日志上报

- 输入与输出：[请求](requests/platform_log_305.json)、[响应](responses/platform_log_305.json)。
- 本地影响：验证日志枚举、时间与审计字段的协议校验。
- 执行与结论：见 [运行结果](run-results.md#协议接收与回归验证)，通过。

### 接口 32：平台文件 metadata 上报

- 输入与输出：[请求](requests/platform_file_306.json)、[响应](responses/platform_file_306.json)。
- 本地影响：验证文件元数据路径与 307 文件关联前置条件。
- 执行与结论：见 [运行结果](run-results.md#协议接收与回归验证)，通过。

## 限制说明

- 本报告不声明生产部委联调通过。
- 本报告不声明已实现真实漏洞导入、真实日志/漏洞查询导出或 UI 展示。
- 307 文件类验收证明的是文件接收、落盘、解压、元数据关联和审计链路，不证明业务文件内容已被导入对应业务表。
- 全量 ruff 的既有仓库问题不属于本 feature；本 feature 仅提供变更范围的 scoped ruff 结果。
