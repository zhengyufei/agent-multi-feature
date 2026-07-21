# 三个高优先级 Tab 前后端接口差距

## 1. 使用范围与原则

本文只定义“漏洞上报管理”中三个最高优先级 Tab 的页面业务契约，不改变产品图和现有前端页面。产品字段、页面按钮和前端枚举均视为硬约束；后端应提供页面可直接消费的资源 API，前端不接触 `/api/ministry/receive`、`/api/ministry/file`、加密报文和阶段租约细节。

最终前端基线取本地 `master`（`D:\work\multi-feature_cheng\features\zheng-device-management\vul`，HEAD `68b615a`）。其三个页面目前都是静态 mock：日志页在 `SubPlatformLogReport.vue:281-446` 构造数据并模拟上报/下载，测试数据页在 `TestDataInteraction.vue:298-493` 构造数据并模拟全部动作，统计页在 `BusinessStatisticsReport.vue:185-298` 构造数据并模拟下载/上报。

联调顺序均为 P0，按“列表可见 → 详情/文件可用 → 上报状态可信”推进：

1. P0-1：下级平台日志上报。
2. P0-2：测试数据交互，必须覆盖接口 20。
3. P0-3：业务统计上报，必须覆盖接口 25。

## 2. 下级平台日志上报（P0-1）

### 2.1 产品与前端硬约束

- 查询条件：发生时间、平台 IP、上报编号、日志类型；展开后还有日志执行动作、日志等级、日志结果、上级事务编号、上报时间。证据：`frontend/src/views/vulnreport/components/DeviceManagement/SubPlatformLogReport.vue:8-109`。
- 列表字段：发生时间、日志编号、平台 Hash、平台 IP、上级事务编号、日志类型、日志等级、日志执行动作、日志结果、上报时间、上报编码。证据：同文件 `:129-157`。
- 页面动作：多选批量上报、查看日志内容、下载文件、分页。证据：同文件 `:116-183`。
- 前端现用枚举值是字符串，例如日志类型 `security/system/audit/operation`、动作 `block/alarm/record/pass`、等级 `emergency..debug`、结果 `success/fail/processing`。证据：同文件 `:194-225`。

### 2.2 当前已实现接口

| 方法与 URL | 当前能力 | 证据 |
|---|---|---|
| `GET /api/miit-report/device-management/platform-logs` | 仅支持 `log_id`、`order_id`、`log_type`、`page`、`page_size`，返回分页数据 | `backend/app/api/miit_report_device_management_api.py:753-769` |
| `POST /api/miit-report/device-management/platform-logs/report` | 按数据库主键批量上报，body 当前为 `log_ids`、`log_req_note` | `backend/app/api/miit_report_device_management_api.py:772-783`；`backend/app/schemas/device_management/platform_log.py:8-10` |

### 2.3 缺口

- 列表缺少页面要求的发生/上报时间范围、平台 IP、上报编号、动作、等级、结果筛选。
- 列表直接输出数据库模型，未定义前端所需 camelCase 字段、中文枚举名称及 `downloadable`。
- 没有独立详情与文件下载接口；当前“下载成功”只是前端提示。
- 前端字符串枚举与后端协议整数没有稳定映射，联调时不能让前端猜协议编码。
- 批量上报只返回一次成功/失败结果，缺少每行上报状态和失败原因；网络结果不确定时也需要可展示状态。

### 2.4 建议契约

扩展现有列表接口，保持 URL 不变：

```text
GET /api/miit-report/device-management/platform-logs
```

新增 query：`occurrence_start`、`occurrence_end`、`platform_ip`、`report_code`、`log_action`、`log_level`、`log_result`、`parent_tx_id`、`report_start`、`report_end`；保留现有 `log_id`、`log_type`、`page`、`page_size`。

每个列表项固定返回：

| 页面字段 | API 字段 | 说明 |
|---|---|---|
| 发生时间 | `occurrenceTime` | 北京时间字符串 |
| 日志编号 | `logId` | 页面业务编号 |
| 平台 Hash / IP | `platformHash` / `platformIp` | 不从日志内容临时解析 |
| 上级事务编号 | `parentTxId` | 对应协议关联 `orderID` |
| 类型/等级/动作/结果 | `logType`、`logLevel`、`logAction`、`logResult` | 返回前端字符串值，并同时返回对应 `*Name` 中文名 |
| 上报时间/编码 | `reportTime` / `reportCode` | 未上报时为 `null` |
| 页面状态 | `reportStatus`、`reportStatusName`、`lastError` | 支持未上报、上报中、成功、失败、结果不确定 |
| 文件能力 | `downloadable` | 明确按钮是否可用 |

新增：

- `GET /api/miit-report/device-management/platform-logs/{log_id}`：返回完整中文可展示详情。
- `GET /api/miit-report/device-management/platform-logs/{log_id}/download`：仅文件型日志返回文件流；无文件返回 404。

扩展批量上报 body 为 `logIds`、可选 `logReqNote`，同时兼容原 snake_case；响应返回 `items[{id,reportStatus,reportCode,reportTime,lastError}]`。HTTP 202 显示“结果待确认”，不得自动重复上报。

验收顺序：先完成组合筛选和字段映射，再联调详情/下载，最后联调批量上报及部分失败、202 不确定结果。

## 3. 测试数据交互（P0-2）

### 3.1 产品与前端硬约束

- 查询条件：测试类型、查询日志时指定类型、上级事务编号、接收时间、查询日志时指定执行动作。证据：`frontend/src/views/vulnreport/components/DeviceManagement/TestDataInteraction.vue:10-53`。
- 列表字段：测试类型、日志类型、执行动作、上级事务编号、接收时间。动作包括详情、下发文件、上报文件、请求、响应。证据：同文件 `:68-85`。
- 详情要求展示下发参数、资产/漏洞范围、系统漏洞列表，并支持更新系统漏洞、关联存量漏洞、删除关联和上报。证据：同文件 `:111-232`。
- 当前页面枚举是业务字符串，API 必须同时返回协议 `tstType/logType/opCode` 与中文名称，不能要求前端自行推断。当前静态值见同文件 `:262-304`。

### 3.2 当前已实现接口

| 方法与 URL | 当前能力 | 证据 |
|---|---|---|
| `GET /api/test-data-interactions` | 仅支持 `status`、`page`、`page_size` | `backend/app/api/test_data_interaction.py:14-43` |
| `GET /api/test-data-interactions/{interaction_id}` | 返回协议处理记录详情 | 同文件 `:46-54` |
| `POST /api/test-data-interactions/{interaction_id}/retry` | 失败记录加锁重试 | 同文件 `:57-77` |

当前详情字段主要是 `order_id`、`tst_type`、`log_type`、`op_code`、文件/请求/结果 JSON、状态和重试证据；证据：`backend/app/schemas/test_data_interaction.py:7-29`。

### 3.3 接口 20 不能遗漏

协议中的六类测试数据必须完整进入页面合同：

| 接口 | `tstType` | 页面中文名称 | 文件类型 |
|---:|---:|---|---:|
| 17 | 1 | 预警资产数据下发 | `svcType=9` |
| 18 | 2 | VPT 系统漏洞定级数据下发 | `svcType=10` |
| 19 | 3 | 漏管台账日志查询 | `svcType=11` |
| **20** | **4** | **VPT 文件下发** | **`svcType=5`** |
| 21 | 5 | 系统漏洞查询 | `svcType=10` |
| 22 | 6 | 系统漏洞组合查询 | `svcType=10+11` |

协议依据：`backend/docs/接口示例-字段注释.md:662-687`。本轮页面合同必须把接口 20 纳入，不能继续沿用旧版只列五种测试类型的范围。

### 3.4 缺口

- 列表没有页面所需的测试类型、日志类型、执行动作、事务编号、接收时间范围筛选。
- API 返回 snake_case 协议记录，未提供页面字段和中文枚举。
- “下发文件、上报文件、请求、响应”均无页面资源接口。
- 详情中的系统漏洞列表、刷新、关联、删除关联、上报没有与该 interaction 绑定的明确合同。
- 接口 20 已有协议接收合同与本地 PostgreSQL 路由测试，但页面业务 API、文件下载动作和前端接线仍未形成可联调链路。

### 3.5 建议契约

扩展列表 query：`tst_type`、`log_type`、`op_code`、`order_id_lst`、`received_start`、`received_end`、`status`、`page`、`page_size`。其中 `order_id_lst` 查询页面“上级事务编号”；若还需按当前交互报文编号查询，应另保留 `order_id`，两者不能混用。

列表和详情除保留原协议字段外，增加页面字段：

| 页面字段 | API 字段 |
|---|---|
| 测试类型 | `testType`、`testTypeName`，覆盖 1 至 6 |
| 日志类型 | `logType`、`logTypeName` |
| 执行动作 | `execAction`、`execActionName`，来源为 `opCode` |
| 上级事务编号 | `parentTxnId`，来源为 `order_id_lst`；`order_id` 是当前交互自身编号 |
| 接收时间 | `receiveTime`，来源为 `create_time` |
| 状态与按钮 | `status`、`statusName`、`canRetry`、`canDownloadFile`、`canReportFile` |

新增页面动作接口：

- `GET /api/test-data-interactions/{id}/request`、`GET .../{id}/response`：返回已脱敏 JSON，不返回密钥或本地绝对路径。
- `GET /api/test-data-interactions/{id}/files`：返回入站/出站文件清单和下载 URL；接口 20 必须能下载 VPT 文件。
- `POST /api/test-data-interactions/{id}/report-file`：只处理允许省侧上报文件的类型，返回逐文件状态。
- `GET /api/test-data-interactions/{id}/system-vulnerabilities`：支持详情页的漏洞筛选和分页。
- `POST .../{id}/system-vulnerabilities/refresh`、`POST .../{id}/system-vulnerabilities/associate`、`DELETE .../{id}/system-vulnerabilities/{vul_id}`、`POST .../{id}/report`：分别对应更新、关联、删除关联和页面上报。

接口 20 的验收至少包含业务报文先到、文件先到、重复报文、文件缺失超时、成功下载五条用例。联调先完成六类列表和详情，再完成文件动作，最后完成漏洞关联/上报与 retry。

## 4. 业务统计上报（P0-3）

### 4.1 产品与前端硬约束

- 产品入口是“漏洞上报管理 → 数据交互 → 业务统计上报”，主动作是“统计上报”。Axure 的业务统计上报状态位于 `_hub/docs/tmp/vul-design_offline/数据交互.html:29355` 附近；统计口径还可在 `常态化上报.html:1070-1099` 交叉核对。
- 产品列表要求上报时间、上报编号、本地系统漏洞数量、本地资产数量、本地通用漏洞数量、字典弱口令数量、排查处置资产数量、未排查原因及资产数量分布、上报人、下载文件。列字段证据：`常态化上报.html:1110-1182`；下载动作见同文件 `:1262` 附近。
- 前端增加“指令统计表上报”和“台账统计表上报”两个内层 Tab，并提供一个“统计上报”按钮。证据：`frontend/src/views/vulnreport/components/DeviceManagement/BusinessStatisticsReport.vue:49-85`。
- 查询条件是上报时间、上报编号、未排查原因；上报弹窗只要求选择时间段。证据：同文件 `:7-45`、`:104-134`。

### 4.2 当前已实现接口

`/api/miit-report/statistics` 资源族当前支持：创建 26/27 草稿、列表、详情、编辑、上报和人工对账。证据：`backend/app/api/statistics_report.py:24-146`。

但类型枚举只接受接口 26、27，创建 body 只有 `procTime`、`ctxCode` 和可选 `interfaceNo`；证据：`backend/app/schemas/statistics_report.py:10-49`。列表只接受 `interface_no`、`offset`、`limit`，并且只返回 `hasMore`，没有页面分页所需 `total`；证据：`backend/app/api/statistics_report.py:63-77`。

### 4.3 接口 25 不能遗漏

协议映射必须完整保留：

| 前端/产品语义 | 协议接口 | subtype | 核心对象 |
|---|---:|---:|---|
| 指令统计表上报 | **25** | 201 | `workOrderDataObj` |
| 台账统计表上报 | 26 | 202 | `tasStaObj` |
| 常态化上报本地系统漏洞 | 27 | 203 | 系统漏洞统计，场景 2/5/6 携带 `svcType=12` 文件 |

协议依据：`backend/docs/接口示例-字段注释.md:815-886`。当前 feature 只实现 26/27，因此前端“指令统计表上报”无法真实联调；接口 25 必须纳入统计资源、数据库状态和验收合同。

### 4.4 缺口

- 缺接口 25 的创建、列表、详情、上报、对账能力。
- 页面一次确认需要前端自行串联“创建草稿 → 上报”，旧接口暴露了过多后台阶段细节。
- 列表缺上报时间范围、上报编号、未排查原因和 `total`。
- 返回值没有直接给出页面列；`snapshot` 内部字段没有形成稳定页面合同，也没有 `reporter`。
- 没有统计制品下载接口。
- 前端两个 Tab 没有表达接口 27，但产品“常态化上报”要求不能丢。页面上报应把 25/26 与同周期的 27 结果形成可追踪的业务批次。

### 4.5 建议契约

先把当前 26/27 技术资源族扩展为 25/26/27，继续供详情和运维使用；同时可新增面向页面的一次性业务批次接口：

```text
POST /api/miit-report/statistics/report-runs
GET  /api/miit-report/statistics/report-runs
GET  /api/miit-report/statistics/report-runs/{run_id}
GET  /api/miit-report/statistics/report-runs/{run_id}/download
```

创建 body：

```json
{
  "statisticsType": "instruction",
  "startTime": "2026-07-01 00:00:00",
  "endTime": "2026-07-20 23:59:59"
}
```

`statisticsType=instruction` 对应接口 25，`ledger` 对应接口 26；同一 `run_id` 必须关联同周期接口 27 的常态化统计结果。响应中的 `protocolReports` 分别列出接口号、`orderID`、状态和失败原因，页面无需理解加密和阶段租约。

列表 query：`statistics_type`、`report_start`、`report_end`、`report_no`、`uninspect_reason`、`page`、`page_size`；响应固定含 `total`。

| 页面字段 | API 字段/来源 |
|---|---|
| 上报时间、编号 | `reportTime`、`reportNo`；`reportNo` 是业务批次号，不用协议 `orderID` 冒充 |
| 指令/台账对象 | `instructionObject` / `ledgerObject`，分别来自 25/26 快照 |
| 本地系统漏洞数量 | `localSysVulnCount`，来自 27 的 `numVulInfo` |
| 本地资产数量 | `localAssetCount`，来自 27 的 `astNum` |
| 本地通用漏洞数量 | `localCommonVulnCount`，来自 27 的 `vulNum` |
| 字典弱口令数量 | `dictWeakPwdCount`，来自 27 的 `pwdNum` |
| 排查处置资产数量 | `disposalAssetCount`，来自 27 的 `prcAstNum` |
| 未排查分布 | `uninspectReasonDistribution`，由 `exRsnLst` 与 `exRsnNumLst` 按固定中文枚举配对 |
| 上报人 | `reporter`，取当前登录用户并在后端落库 |
| 状态/下载 | `status`、`statusName`、`downloadable`、`lastError` |

上报必须返回真实状态：200 成功；202 显示“结果待确认”且禁止自动重试；409/423 显示“正在处理”；422 显示数据不满足上报条件；503 显示服务或密钥配置不可用。联调先完成接口 25 与页面批次列表，再完成一次性上报，最后完成接口 27 关联文件下载和不确定结果对账。

## 5. 文档交付要求

新版对接文档必须按“产品页面 → Tab → 页面动作 → API”组织，而不是从接口号开始。每个动作都要同时提供：中文功能说明、字段中文释义、带注释示例、可直接复制的合法 JSON、成功/失败响应、按钮状态和枚举表。接口 20、25 在总目录和对应 Tab 中都要显式出现，不能再沿用旧版五类测试数据和 26/27 两类统计的范围。
# 历史缺口说明

> 本文件记录最初缺口分析，已被 `PRIORITY_TABS_TARGET_API_GUIDE.md` 和后续 feature `ministry-test-deployment-fixes` 的接口定义取代。平台日志上报现按 `startTime`、`endTime` 发生时间闭区间选择日志；本文中的 `logIds`、`logReqNote` 和勾选批量上报方案不再有效。
