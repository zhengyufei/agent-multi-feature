# 漏洞上报管理三个高优先级 Tab：目标 API 对接文档

> 页面范围：`漏洞上报管理 → 数据交互 → 下级平台日志上报 / 测试数据交互 / 业务统计上报`
>
> 约束来源：本地 Axure 产品页 `数据交互.html` 与当前前端三个 Vue 页面。产品展示的字段、按钮和操作条件均进入目标契约；当前后端仅用于判断“已有、修改、新增或移出页面”，不能反向删减页面需求。
>
> 当前代码原貌见 [CURRENT_CODE_API_GUIDE.md](./CURRENT_CODE_API_GUIDE.md)。本文描述联调目标，标记为【新增】或【修改】的内容不代表当前后端已经实现。

---

## 一、依据、标记和接口总览

### 1、核对依据

| Tab | Axure 产品依据 | 前端代码依据 |
|------|------|------|
| 下级平台日志上报 | `vul-design_offline/数据交互.html` 中“下级平台日志上报”状态 | `SubPlatformLogReport.vue` |
| 测试数据交互 | `vul-design_offline/数据交互.html` 中“测试数据交互”状态 | `TestDataInteraction.vue`、`SelectSysVulnDialog.vue` |
| 业务统计上报 | `vul-design_offline/数据交互.html` 中“业务统计上报”状态 | `BusinessStatisticsReport.vue` |

### 2、变更标记

| 标记 | 含义 |
|------|------|
| **【保留】** | 当前接口和页面含义一致，可继续使用 |
| **【修改】** | 复用当前 URL，但必须调整参数、字段、响应或行为 |
| **【新增】** | 页面已有动作，当前后端没有对应路由 |
| **【移出页面】** | 后端可继续作为内部或运维能力，但产品页面不调用 |

### 3、通用约定

所有接口共用以下请求头；各接口章节不再重复列出：

| 中文名称 | 请求头参数 | 类型 | 必填 | 说明 |
|------|------|------|------|------|
| 登录令牌 | `Authorization` | string | 是 | 格式为 `Bearer <token>`；没有令牌或令牌失效时返回 `401` |

JSON 请求使用 `Content-Type: application/json`。文件下载直接返回文件流，不套 JSON envelope。

每个请求或响应字段只声明一种业务类型。协议枚举统一使用 `integer` 数字编码，前端按本文码表显示中文；`string[]` 表示字符串数组。文档中的 `string/null`、`integer/null` 等只表示该字段可为空，不表示前端可以在两种非空类型之间任选。

普通 JSON 响应统一为：

```json
{
  "code": 200,
  "msg": "success",
  "data": {}
}
```

普通 JSON 响应的外层字段含义如下；各接口章节中的“响应字段”主要继续说明 `data` 内的业务字段：

| 中文名称 | 响应字段 | 类型 | 说明 |
|------|------|------|------|
| 业务状态码 | `code` | integer | `200` 表示本次业务处理成功；其他值结合 HTTP 状态和 `msg` 判断 |
| 提示信息 | `msg` | string | 中文或通用结果说明，不能单独作为上报成功依据 |
| 响应数据 | `data` | object/null | 当前接口的业务数据；没有业务数据时可为 `null` |

本文所有接口均完整提供路径参数、查询参数或请求体参数、请求示例、响应字段和响应示例。参数表和响应表必须同时给出中文名称与代码字段名。URL 中 `{...}` 表示路径参数，例如 `{log_record_id}` 不是 Query 参数。

字段名按真实传输位置书写，不做隐式转换：路径参数和 Query 参数使用接口定义中的 `snake_case`，JSON 请求体和 JSON 响应使用文档列出的实际字段名（多数为 `camelCase`）。前端应直接按表格中的字段名传递和读取，不能只根据中文名称猜测代码字段。

上报类操作不能只根据 HTTP 200 或 `msg` 显示“成功”，必须读取 `data.status`、逐项结果和错误信息。HTTP 202 表示结果待确认，不能显示为上报成功。

**页面上报结果状态（非部委数字协议枚举）**

| 字符串 | 含义 |
|------|------|
| `completed` | 上级接收成功且本地结果已成功落库 |
| `partially_succeeded` | 批量操作中部分成功、部分失败 |
| `uncertain` | 已发送但结果暂时无法确认，需要对账 |
| `failed` | 明确失败 |

### 4、三个 Tab 的目标接口清单

本节统计的是唯一后端接口，不是前端操作数量。查询、重置、分页等不同操作允许复用同一个查询接口；展开、勾选、取消、关闭弹窗等纯前端操作不计入接口数量。三个 Tab 的全部前端操作及其接口判断分别列在对应章节。

#### 下级平台日志上报：4 个

| 序号 | 页面动作 | 目标接口 | 变更 |
|------|------|------|------|
| 1 | 查询 | `GET /api/miit-report/device-management/platform-logs` | 【修改】 |
| 2 | 详情 | `GET /api/miit-report/device-management/platform-logs/{log_record_id}` | 【新增】 |
| 3 | 下载文件 | `GET /api/miit-report/device-management/platform-logs/{log_record_id}/download` | 【新增】 |
| 4 | 上报 | `POST /api/miit-report/device-management/platform-logs/report` | 【修改】 |

#### 测试数据交互：10 个

| 序号 | 页面动作 | 目标接口 | 变更 |
|------|------|------|------|
| 1 | 查询交互记录 | `GET /api/test-data-interactions` | 【修改】 |
| 2 | 查看详情/下发参数 | `GET /api/test-data-interactions/{interaction_id}` | 【修改】 |
| 3 | 查看请求/响应 | `GET /api/test-data-interactions/{interaction_id}/request-response` | 【新增】 |
| 4 | 下载下发文件 | `GET /api/test-data-interactions/{interaction_id}/files/download` | 【新增】 |
| 5 | 上报文件 | `POST /api/test-data-interactions/{interaction_id}/files/report` | 【新增】 |
| 6 | 查询已关联系统漏洞 | `GET /api/test-data-interactions/{interaction_id}/system-vulnerabilities` | 【新增】 |
| 7 | 查询可关联存量漏洞 | `GET /api/test-data-interactions/{interaction_id}/system-vulnerabilities/candidates` | 【新增】 |
| 8 | 更新系统漏洞 | `POST /api/test-data-interactions/{interaction_id}/system-vulnerabilities/refresh` | 【新增】 |
| 9 | 关联存量漏洞 | `POST /api/test-data-interactions/{interaction_id}/system-vulnerabilities/associate` | 【新增】 |
| 10 | 解除漏洞关联 | `DELETE /api/test-data-interactions/{interaction_id}/system-vulnerabilities/{vulnerability_id}` | 【新增】 |

其中第 6 项查询当前已经关联的漏洞，第 7 项查询关联弹窗中可供选择的存量漏洞，属于两个不同的页面请求。

#### 业务统计上报：3 个

| 序号 | 页面动作 | 目标接口 | 变更 |
|------|------|------|------|
| 1 | 查询统计记录 | `GET /api/miit-report/statistics` | 【修改】仅覆盖接口 25/26 |
| 2 | 统计上报 | `POST /api/miit-report/statistics/{interface_no}/report` | 【新增】页面一次提交完成生成与上报 |
| 3 | 下载统计文件 | `GET /api/miit-report/statistics/{interface_no}/{record_id}/download` | 【新增】 |

### 5、从普通页面移出的当前后端接口

| 当前接口 | 处理 |
|------|------|
| `POST /api/test-data-interactions/{interaction_id}/retry` | 【移出页面】仅供失败任务运维重试，不能替代页面“上报” |
| `POST /api/miit-report/statistics/{interface_no}` | 【移出页面】草稿创建作为后端内部步骤；页面只有一次“统计上报”动作 |
| `GET/PUT /api/miit-report/statistics/{interface_no}/{record_id}` | 【移出页面】产品和前端没有详情、编辑入口 |
| `POST /api/miit-report/statistics/{interface_no}/{record_id}/report` | 【移出页面】由新的页面级统计上报接口在服务端编排 |
| `POST /api/miit-report/statistics/{interface_no}/{record_id}/reconcile` | 【移出页面】保留为受权运维对账接口 |

---

## 二、下级平台日志上报

### 1、页面动作依据

产品和前端共同要求“查询、上报、详情、下载文件”四个业务动作。本轮后端已按本章提供四个真实业务接口；当前 feature 前端已经调用查询和批量上报，详情和下载仍需在后续前端联调中接线。

### 2、前端操作判断清单（12 项）

1. **进入 Tab / 自动加载日志** — 需要后端；复用 `GET /api/miit-report/device-management/platform-logs`，默认传 `page=1` 和当前 `page_size`。当前 feature 前端已在进入页面时自动调用。
2. **展开或收起更多筛选条件** — 无需后端接口；只切换前端筛选区域的显示状态。
3. **点击“查询”** — 需要后端；复用日志查询接口，提交当前全部筛选条件并将 `page` 重置为 `1`。
4. **点击“重置”** — 需要后端；前端先清空筛选条件，再复用日志查询接口加载第一页；不新增重置接口。
5. **选择上报时间范围** — 无需新增后端接口；前端维护必填的开始时间和结束时间，开始时间必须早于结束时间。
6. **点击“上报”** — 需要后端；调用 `POST /api/miit-report/device-management/platform-logs/report`，提交 `startTime`、`endTime`，上报发生时间位于闭区间内的全部可上报且未成功上报日志。
7. **点击某行“详情”** — 需要后端；调用 `GET /api/miit-report/device-management/platform-logs/{log_record_id}`。列表只提供详情入口，详情接口根据该条 `ledger_log` 及其协议内容生成平台日志 JSON，并返回可展示原文。
8. **切换列表页码** — 需要后端；复用日志查询接口，只改变 `page`。
9. **修改每页数量** — 需要后端；复用日志查询接口，改变 `page_size` 并将 `page` 重置为 `1`。
10. **在详情中点击“下载文件”** — 需要后端；调用 `GET /api/miit-report/device-management/platform-logs/{log_record_id}/download` 返回与详情内容一致的 JSON 文件流，前端按 Blob 触发浏览器保存。
11. **在详情中点击“确定”** — 无需后端接口；只关闭详情弹窗。
12. **点击详情弹窗关闭图标** — 无需后端接口；与“确定”相同，只关闭弹窗。

### 3、查询日志【修改】

**GET** `/api/miit-report/device-management/platform-logs`

**查询参数**

| 中文名称 | 查询参数 | 类型 | 必填 | 说明 |
|------|------|------|------|------|
| 发生时间起点 | `occurrence_start` | datetime | 否 | 只返回发生时间大于或等于该值的日志 |
| 发生时间终点 | `occurrence_end` | datetime | 否 | 只返回发生时间小于或等于该值的日志 |
| 平台 IP | `platform_ip` | string | 否 | 按平台 IP 模糊查询 |
| 上报编号 | `report_code` | string | 否 | 模糊查询；与列表 `reportCode` 使用相同的“最新 attempt 优先、成功投影字段回退”语义 |
| 日志类型 | `log_type` | integer | 否 | 使用工信部接口 31 的 `logType` 数字枚举，见下方码表 |
| 日志执行动作 | `log_action` | integer | 否 | 使用协议附录 A.25 的 `opCode` 数字枚举，见下方码表 |
| 日志等级 | `log_level` | integer | 否 | 使用工信部接口 31 的 `logLvl` 数字枚举，见下方码表 |
| 日志执行结果 | `log_result` | integer | 否 | 使用工信部接口 31 的 `opRslt` 数字枚举，见下方码表 |
| 上级事务编号 | `parent_tx_id` | string | 否 | 模糊查询；兼容当前数据库字段 `order_id` |
| 上报时间起点 | `report_start` | datetime | 否 | 只返回上报时间大于或等于该值的日志 |
| 上报时间终点 | `report_end` | datetime | 否 | 只返回上报时间小于或等于该值的日志 |
| 页码 | `page` | integer | 否 | 默认 `1` |
| 每页数量 | `page_size` | integer | 否 | 默认 `20`，范围 `1..100` |

**日志类型枚举（`log_type` / `logType`）**

| 数值 | 含义 |
|------:|------|
| `1000` | 平台自定义系统日志 |
| `1010` | 漏管平台维护日志 |
| `1020` | 系统漏洞排查/弱口令扫描日志 |
| `1030` | 系统漏洞利用日志 |
| `1040` | 系统漏洞修复日志 |
| `1050` | 漏洞安全验证日志 |
| `1060` | 产品漏洞预警日志 |
| `1070` | 产品漏洞验证日志 |
| `1080` | 网络渗透测试日志 |
| `1090` | 产品漏洞挖掘日志 |

**日志执行动作枚举（`log_action` / `logAction` / `opCode`）**

| 数值 | 含义 |
|------:|------|
| `1` | 下发排查任务（系统漏洞排查、弱口令扫描、产品漏洞预警） |
| `2` | 获取任务进度 |
| `3` | 暂停/停止排查任务 |
| `4` | 恢复排查任务 |
| `5` | 获取任务结果（含人工排查） |
| `6` | 利用取证成功（系统漏洞利用） |
| `7` | 指派修复工单 |
| `8` | 修复完成上报（系统漏洞修复） |
| `9` | 下发验证任务（漏洞安全验证） |
| `10` | 获取验证任务结果 |
| `11` | 任务下发（产品漏洞挖掘/验证/分类） |
| `12` | 验证处置完毕（产品漏洞验证、产品漏洞分类） |
| `13` | 任务输入（网络渗透测试、产品漏洞挖掘、POC 开发验证） |
| `14` | 状态上报 |
| `15` | 结果输出 |
| `101` | 登录（漏管平台维护） |
| `102` | 登出 |
| `201` | 时钟事件（漏管平台运行） |

**日志等级枚举（`log_level` / `logLevel` / `logLvl`）**

| 数值 | 含义 |
|------:|------|
| `1` | 监测告警 |
| `2` | 运行事件 |
| `3` | 漏洞管理 |
| `255` | 其他/未知 |

**日志执行结果枚举（`log_result` / `logResult` / `opRslt`）**

| 数值 | 含义 |
|------:|------|
| `0` | 成功 |
| `1` | 失败 |

以上四个查询参数直接对应现有协议字段：`log_type → log_type/logType`、`log_action → op_code/opCode`、`log_level → log_lvl/logLvl`、`log_result → op_rslt/opRslt`。接口只传数字，中文名称由前端按照码表显示。

**请求示例**

```text
GET /api/miit-report/device-management/platform-logs?platform_ip=10.10.0.8&log_type=1020&log_action=1&log_level=3&log_result=0&page=1&page_size=20
```

**列表响应字段**

| 中文名称 | 响应字段 | 类型 | 说明 |
|------|------|------|------|
| 发生时间 | `occurrenceTime` | datetime | 协议日志发生时间 `timeStamp` |
| 日志编号 | `logId` | string | 协议日志编号 `logID` |
| 平台 Hash | `platformHash` | string | 平台唯一标识 `devHash` |
| 平台 IP | `platformIp` | string | 平台设备 IP `devIp` |
| 上级事务编号 | `parentTxId` | string/null | 驱动该日志的上级事务编号 `orderID` |
| 日志类型 | `logType` | integer | 协议 `logType`，按上方码表显示 |
| 日志等级 | `logLevel` | integer | 协议 `logLvl`，按上方码表显示 |
| 日志执行动作 | `logAction` | integer | 协议 `opCode`，按上方码表显示 |
| 日志结果 | `logResult` | integer | 协议 `opRslt`，按上方码表显示 |
| 上报时间 | `reportTime` | datetime/null | 最近一次成功上报时间 |
| 上报编码 | `reportCode` | string/null | 最近一次上报指令编号 |
| 日志内容 | `id` | integer | 日志记录ID，用于请求详情接口 |
| 日志内容 | `canViewDetail` | boolean | 为 `true` 时前端显示可点击的“详情”；列表不直接返回完整日志内容 |
| 下载文件 | `downloadable` | boolean | 为 `true` 时详情弹窗允许调用下载接口 |
| 上报 | `canReport` | boolean | 为 `true` 时该记录当前可上报，时间范围命中后可进入上报批次；已成功上报或当前不可上报时为 `false` |

**分页响应字段**

| 中文名称 | 响应字段 | 类型 | 说明 |
|------|------|------|------|
| 当前页记录 | `items` | object[] | 当前页日志记录，元素字段见上方“列表响应字段” |
| 总记录数 | `total` | integer | 符合条件的日志总数 |
| 当前页码 | `page` | integer | 当前页码 |
| 每页数量 | `pageSize` | integer | 每页数量 |

**响应示例**

```json
{
  "code": 200,
  "msg": "success",
  "data": {
    "items": [
      {
        "id": 101,
        "occurrenceTime": "2026-07-20T10:15:00",
        "logId": "LOG-001",
        "platformHash": "sha256...",
        "platformIp": "10.10.0.8",
        "parentTxId": "TX-20260720-001",
        "logType": 1020,
        "logLevel": 3,
        "logAction": 1,
        "logResult": 0,
        "reportTime": "2026-07-20T10:30:00",
        "reportCode": "2-305-202607200001",
        "canViewDetail": true,
        "downloadable": true,
        "canReport": false
      }
    ],
    "total": 1,
    "page": 1,
    "pageSize": 20
  }
}
```

**变更说明**：修改前后端仅支持 `log_id/order_id/log_type/page/page_size`；本轮已补齐本节全部筛选项、稳定分页和页面响应字段。四个日志枚举直接使用工信部协议数字，不新增字符串转换层；前端按本文码表显示中文名称。查询、详情和下载均要求 `ministry_outbound:view` 权限。协议内容缺失时，`canViewDetail`、`downloadable` 和 `canReport` 均返回 `false`（允许空内容的 `logType=1010` 除外）；被部侧拒绝、结果待确认或正在上报的记录不能再次上报，只有未上报记录和明确标记为“未发送且可重试”的失败记录返回 `canReport=true`。

### 4、查看日志详情【新增】

**GET** `/api/miit-report/device-management/platform-logs/{log_record_id}`

**路径参数**

| 中文名称 | 路径参数 | 类型 | 必填 | 说明 |
|------|------|------|------|------|
| 日志记录ID | `log_record_id` | integer | 是 | 列表响应中的 `id`，用于定位一条本地日志记录；不是协议日志编号 `logId` |

**查询参数**：无。

**请求示例**

```text
GET /api/miit-report/device-management/platform-logs/101
```

**响应字段**

| 中文名称 | 响应字段 | 类型 | 说明 |
|------|------|------|------|
| 日志记录ID | `id` | integer | 本地日志记录ID |
| 日志编号 | `logId` | string | 工信部协议日志编号 `logID` |
| 文件名称 | `fileName` | string | 详情内容对应的 JSON 文件名称 |
| 文件大小 | `fileSize` | integer | UTF-8 JSON 文件的字节数 |
| 内容类型 | `contentType` | string | 当前为 `json` |
| 日志内容 | `content` | string | 已脱敏的完整平台日志 JSON 原文，前端可格式化后只读展示 |
| 是否可下载 | `downloadable` | boolean | 为 `true` 时前端显示“下载文件”按钮 |

**响应示例**

```json
{
  "code": 200,
  "msg": "success",
  "data": {
    "id": 101,
    "logId": "LOG-001",
    "fileName": "1-31-2042525720184205312_平台日志文件_20260420.json",
    "fileSize": 10240,
    "contentType": "json",
    "content": "{\n  \"vulRange\": \"(ip like \\\"192.168.%\\\" and vulLevel = 1) and (vulType = 1 or vulType = 6)\"\n}",
    "downloadable": true
  }
}
```

`content` 是后端根据该条 `ledger_log` 主记录和对应协议内容生成的完整平台日志 JSON 原文字符串，前端可在只读文本区中格式化展示。产品注释中的 `(ip like ...)` 是 JSON 内容示例，不是详情接口查询参数，后端不得将其直接拼接为 SQL 执行。日志制品生成时使用面向页面展示的严格脱敏策略，移除认证材料、令牌、口令、secret、密钥和本地绝对路径；详情不得返回原始敏感值。日志不存在返回 404；除规范允许空内容的 `logType=1010` 外，协议内容缺失或无法形成合法 JSON 返回 409。

详情接口和下载接口必须复用同一个 JSON 序列化方法，确保弹窗看到的 `content` 与下载文件的 UTF-8 字节内容完全一致。`log_content_file` 中的日志配套数据文件不等同于这里的平台日志 JSON 文件，不应替代本接口内容。

### 5、下载文件型日志【新增】

**GET** `/api/miit-report/device-management/platform-logs/{log_record_id}/download`

**路径参数**

| 中文名称 | 路径参数 | 类型 | 必填 | 说明 |
|------|------|------|------|------|
| 日志记录ID | `log_record_id` | integer | 是 | 列表响应中的 `id`；下载内容与同一记录详情接口的 `content` 一致 |

**查询参数**：无。

**请求示例**

```text
GET /api/miit-report/device-management/platform-logs/101/download
```

**成功响应字段**

| 中文名称 | 响应项 | 类型 | 说明 |
|------|------|------|------|
| 文件内容 | Body | binary | 与详情接口 `content` 对应的 UTF-8 JSON 字节 |
| 文件类型 | `Content-Type` | header | `application/json`；无法判断时使用 `application/octet-stream` |
| 下载文件名 | `Content-Disposition` | header | `attachment; filename*=UTF-8''<文件名>` |
| 文件字节数 | `Content-Length` | header | 返回文件的字节数 |

**响应示例**

```text
HTTP/1.1 200 OK
Content-Type: application/json
Content-Disposition: attachment; filename*=UTF-8''platform-log-101.json
Content-Length: 10240

<binary>
```

前端携带登录令牌并按 Blob 接收响应，从 `Content-Disposition` 取得文件名后触发浏览器保存，不解析文件内容。日志不存在返回 404；除 `logType=1010` 外协议内容缺失、或内容无法生成合法 JSON 返回 409；无权限返回 403。

### 6、按发生时间范围上报日志【修改】

**POST** `/api/miit-report/device-management/platform-logs/report`

**请求体参数**

| 中文名称 | 请求参数 | 类型 | 必填 | 说明 |
|------|------|------|------|------|
| 发生时间起点 | `startTime` | datetime | 是 | 选择范围的开始时间，包含该时刻 |
| 发生时间终点 | `endTime` | datetime | 是 | 选择范围的结束时间，包含该时刻；必须晚于 `startTime` |

两个时间必须同时使用“带时区”或“不带时区”的同一种格式。后端按 `ledger_log.time_stamp >= startTime AND ledger_log.time_stamp <= endTime` 选择未成功上报、未删除且当前允许上报的日志，不再接收 `logIds`、`logReqNote`，也不设置条数上限。该接口不上传新日志或附件，而是读取已存在的日志记录，组装工信部接口 31 报文并发送给上级平台。

**请求示例**

```json
{
  "startTime": "2026-07-20T00:00:00",
  "endTime": "2026-07-20T23:59:59"
}
```

**响应字段**

| 中文名称 | 响应字段 | 类型 | 说明 |
|------|------|------|------|
| 批量上报状态 | `status` | string | `completed`、`partially_succeeded`、`uncertain` 或 `failed` |
| 逐条上报结果 | `items` | object[] | 按发生时间、日志记录ID升序返回本次选中的日志处理结果 |
| 日志记录ID | `items[].id` | integer | 本次时间范围内被选中的日志数据库主键 |
| 单条上报状态 | `items[].status` | string | `completed`、`uncertain` 或 `failed` |
| 上报编码 | `items[].reportCode` | string/null | 成功上报后得到的上报指令编号 |
| 失败原因 | `items[].lastError` | string/null | 失败或待确认原因；成功时为 `null` |

**响应示例**

```json
{
  "code": 200,
  "msg": "部分日志上报成功",
  "data": {
    "status": "partially_succeeded",
    "items": [
      {"id": 101, "status": "completed", "reportCode": "2-305-001", "lastError": null},
      {"id": 102, "status": "failed", "reportCode": null, "lastError": "缺少平台标识"}
    ]
  }
}
```

本轮改为逐条返回成功、失败或待确认。协议内容缺失的记录按单条 `failed` 返回，不影响同批有效日志上报；已成功上报、已删除、正在上报或结果待确认的日志不会进入新批次。有效日志使用按时间范围和资源快照生成的稳定批次身份，重复或并发提交最多发送一次；并发中的另一请求返回同一结果或明确冲突。工信部报文 `procTime` 使用请求的 `startTime` 和 `endTime`，不再根据勾选记录推导。范围内没有可上报日志时返回业务码 `400` 和明确说明；只有上级接收成功且本地成功投影 `reportCode/reportTime` 的记录才返回 `completed`。

---

## 三、测试数据交互

### 1、产品测试类型和操作条件

| `testType` | 产品名称 | 对应接口 | 产品行操作 |
|---:|------|---:|------|
| `1` | 预警资产数据下发 | 17 | 下发文件 |
| `2` | VPT 系统漏洞定级数据下发 | 18 | 下发文件 |
| `3` | 漏管台账日志查询请求 | 19 | 详情、上报文件、请求/响应 |
| `4` | VPT 文件下发 | 20 | 下发文件 |
| `5` | 系统漏洞查询 | 21 | 详情、上报文件、请求/响应 |
| `6` | 系统漏洞组合查询 | 22 | 详情、上报文件、请求/响应 |

**测试数据处理状态（`status`）**

| 数值 | 含义 |
|------:|------|
| `0` | 待处理 |
| `1` | 已完成 |
| `2` | 失败 |
| `3` | 处理中 |

**系统漏洞状态（`vul_status` / `status` / `systemVulnerabilityStatus`，协议附录 A.8）**

| 数值 | 含义 |
|------:|------|
| `0` | 潜在预警 |
| `1` | 初始发现 |
| `2` | 已验证有效 |
| `3` | 已验证误报 |
| `5` | 已修复 |
| `6` | 核验修复中 |
| `7` | 核验未修复 |
| `8` | 验证失败 |
| `9` | 修复失败 |
| `10` | 核验失败 |

数值 `4` 未在协议 A.8 中定义，前后端都不得把它当成合法状态。

**脆弱性级别（`vulnerabilityLevel`，协议附录 A.7）**

| 数值 | 含义 |
|------:|------|
| `0` | 无漏洞 |
| `1` | 提示 |
| `2` | 低 |
| `3` | 中 |
| `4` | 高 |
| `5` | 极高 |

Axure 使用上述六种类型；“其他”仅用于未知值兜底展示。当前前端的“漏洞扫描、弱口令扫描、Web 扫描”等静态枚举不是产品接口 17–22 的目标枚举。

当前前端暂时没有完整实现产品行操作。目标列表通过 `availableActions` 返回按钮能力，前端后续按产品条件显示“详情、下发文件、上报文件、请求/响应”，不能让无文件或错误方向的动作可点击。

### 2、前端操作判断清单（28 项）

1. **进入 Tab / 自动加载交互记录** — 需要后端；复用 `GET /api/test-data-interactions`，默认加载第一页。当前前端没有自动加载调用，联调时需要补上。
2. **根据测试类型显示行操作按钮** — 无需后端接口；前端直接依据列表查询返回的 `availableActions` 决定是否显示“详情、下发文件、上报文件、请求/响应”，不在渲染时再次请求后端。
3. **点击主列表“查询”** — 需要后端；复用测试交互查询接口，提交五个筛选条件并将 `page` 重置为 `1`。
4. **点击主列表“重置”** — 需要后端；前端清空条件后复用测试交互查询接口加载第一页，不新增重置接口。
5. **切换主列表页码** — 需要后端；复用测试交互查询接口，只改变 `page`。
6. **修改主列表每页数量** — 需要后端；复用测试交互查询接口，改变 `page_size` 并将 `page` 重置为 `1`。
7. **点击“详情”** — 需要后端；同时调用 `GET /api/test-data-interactions/{interaction_id}` 和 `GET /api/test-data-interactions/{interaction_id}/system-vulnerabilities`，分别加载详情/下发参数摘要和首屏已关联漏洞。
8. **点击“下发文件”** — 需要后端；调用 `GET /api/test-data-interactions/{interaction_id}/files/download` 返回文件流，仅对 `availableActions` 包含 `downloadFile` 的记录开放。
9. **点击“上报文件”** — 需要后端；调用 `POST /api/test-data-interactions/{interaction_id}/files/report`，由后端根据当前交互保存的测试类型上报已经生成并冻结的结果文件，不使用浏览器上传。该接口仅适用于测试类型 `3/5/6`。
10. **点击“请求/响应”** — 需要后端；调用 `GET /api/test-data-interactions/{interaction_id}/request-response`，一次读取脱敏后的请求和响应证据。
11. **点击详情中的“下发参数详情”** — 无需后端接口；点击时直接使用第 7 项详情响应中的 `parameters.detail` 打开二级弹窗，不再次请求后端。
12. **关闭“下发参数详情”弹窗** — 无需后端接口；只关闭二级弹窗。
13. **点击“更新系统漏洞”** — 需要后端；调用 `POST /api/test-data-interactions/{interaction_id}/system-vulnerabilities/refresh`，后端根据当前交互保存的上级任务编号读取任务管理中已经形成的系统漏洞结果；成功后复用已关联漏洞查询接口刷新列表。该操作不直接调用漏扫工具，也不重新执行检测任务。
14. **点击已关联漏洞列表“查询”** — 需要后端；复用 `GET /api/test-data-interactions/{interaction_id}/system-vulnerabilities`，提交当前漏洞筛选条件并回到第一页。
15. **点击已关联漏洞列表“重置”** — 需要后端；前端清空漏洞筛选条件后复用已关联漏洞查询接口加载第一页。
16. **切换已关联漏洞列表页码** — 需要后端；复用已关联漏洞查询接口，只改变 `page`。
17. **修改已关联漏洞列表每页数量** — 需要后端；复用已关联漏洞查询接口，改变 `page_size` 并回到第一页。
18. **点击已关联漏洞行“删除”** — 需要后端；调用 `DELETE /api/test-data-interactions/{interaction_id}/system-vulnerabilities/{vulnerability_id}`，仅解除关联；成功后复用已关联漏洞查询接口刷新当前页。
19. **点击“关联存量漏洞”打开弹窗** — 需要后端；打开弹窗后调用 `GET /api/test-data-interactions/{interaction_id}/system-vulnerabilities/candidates` 加载候选漏洞第一页。
20. **点击候选漏洞弹窗“查询”** — 需要后端；复用候选漏洞查询接口，提交弹窗筛选条件并回到第一页。
21. **点击候选漏洞弹窗“重置”** — 需要后端；前端清空弹窗条件后复用候选漏洞查询接口加载第一页。
22. **切换候选漏洞页码** — 需要后端；复用候选漏洞查询接口，只改变 `page`。
23. **修改候选漏洞每页数量** — 需要后端；复用候选漏洞查询接口，改变 `page_size` 并回到第一页。
24. **勾选、取消勾选或全选候选漏洞** — 无需后端接口；只在前端维护待关联的 `vulnerabilityIds`。
25. **点击候选漏洞弹窗“确认”** — 需要后端；调用 `POST /api/test-data-interactions/{interaction_id}/system-vulnerabilities/associate` 提交已选 `vulnerabilityIds`，成功后复用已关联漏洞查询接口刷新列表。
26. **点击候选漏洞弹窗“取消”或关闭图标** — 无需后端接口；清理选择状态并关闭弹窗。
27. **点击详情底部“上报”** — 需要后端；与主列表“上报文件”复用 `POST /api/test-data-interactions/{interaction_id}/files/report`，上报当前交互对应的冻结结果文件。前端使用响应中的 `data.reportTime` 更新“最后上报成功时间”，不额外查询。
28. **点击详情底部“取消”或关闭图标** — 无需后端接口；只关闭详情弹窗。

表格中的系统漏洞名称、产品漏洞编号和资产名称在 Axure 中没有点击行为，当前前端也没有点击处理，因此暂不列为页面操作；若产品后续确认蓝色文字代表详情链接，再复用对应业务模块的详情接口或补充新的契约。

### 3、查询测试数据交互【修改】

**GET** `/api/test-data-interactions`

**查询参数**

| 中文名称 | 查询参数 | 类型 | 必填 | 说明 |
|------|------|------|------|------|
| 测试类型 | `test_type` | integer | 否 | 取值为 `1..6`，见本章测试类型码表 |
| 查询日志时指定类型 | `log_type` | integer | 否 | 协议 `logType`；取值见“下级平台日志上报”的日志类型码表 |
| 查询日志时指定执行动作 | `exec_action` | integer | 否 | 协议 `opCode`；取值见“下级平台日志上报”的日志执行动作码表 |
| 上级事务编号 | `parent_tx_id` | string | 否 | 模糊查询 |
| 接收时间起点 | `received_start` | datetime | 否 | 只返回接收时间大于或等于该值的记录 |
| 接收时间终点 | `received_end` | datetime | 否 | 只返回接收时间小于或等于该值的记录 |
| 页码 | `page` | integer | 否 | 默认 `1` |
| 每页数量 | `page_size` | integer | 否 | 默认 `20`，范围 `1..100` |

**请求示例**

```text
GET /api/test-data-interactions?test_type=5&parent_tx_id=UPSTREAM-&page=1&page_size=20
```

**列表响应字段**

| 中文名称 | 响应字段 | 类型 | 说明 |
|------|------|------|------|
| 测试类型 | `testType` | integer | 使用上方 `1..6` 协议编码，前端按码表显示中文 |
| 查询日志时指定类型 | `logType` | integer | 使用平台日志类型数字枚举，前端按码表显示中文 |
| 查询日志时指定执行动作 | `execAction` | integer | 使用平台日志执行动作数字枚举，前端按码表显示中文 |
| 上级事务编号 | `parentTxnId` | string/null | 上级平台事务编号 |
| 接收时间 | `receiveTime` | datetime | 后端接收该测试数据的时间 |
| 操作 | `id` | integer | 测试数据交互记录ID，用于后续操作接口 |
| 操作 | `availableActions` | string[] | 前端按数组中的页面动作标识生成操作按钮 |

**操作枚举（`availableActions`）**

| 字符串 | 页面按钮 | 适用测试类型 |
|------|------|------|
| `detail` | 详情 | `3/5/6` |
| `downloadFile` | 下发文件 | `1/2/4` |
| `reportFile` | 上报文件 | `3/5/6` |
| `requestResponse` | 请求/响应 | `3/5/6` |

**分页响应字段**

| 中文名称 | 响应字段 | 类型 | 说明 |
|------|------|------|------|
| 当前页记录 | `items` | object[] | 当前页测试数据交互记录，元素字段见上方“列表响应字段” |
| 总记录数 | `total` | integer | 符合条件的总记录数 |
| 当前页码 | `page` | integer | 当前页码 |
| 每页数量 | `pageSize` | integer | 每页数量 |

**响应示例**

```json
{
  "code": 200,
  "msg": "success",
  "data": {
    "items": [
      {
        "id": 301,
        "testType": 5,
        "logType": 1020,
        "execAction": 1,
        "parentTxnId": "UPSTREAM-20260720-01",
        "receiveTime": "2026-07-20 10:00:00",
        "availableActions": ["detail", "reportFile", "requestResponse"]
      }
    ],
    "total": 1,
    "page": 1,
    "pageSize": 20
  }
}
```

当前后端只支持 `status/page/page_size`，并直接返回数据库记录；目标接口需支持页面五个筛选项、六种产品枚举和条件化操作能力。协议枚举字段只返回数字编码，前端按本文码表显示中文。`availableActions` 是“操作”列的唯一展示依据，不再同时返回语义重复的 `can*` 字段；后端仍须在每个操作接口再次校验当前记录是否允许执行该动作。

### 4、查看详情和下发参数【修改】

**GET** `/api/test-data-interactions/{interaction_id}`

**路径参数**

| 中文名称 | 路径参数 | 类型 | 必填 | 说明 |
|------|------|------|------|------|
| 测试数据交互记录ID | `interaction_id` | integer | 是 | 主列表响应中的 `id`，用于定位一条测试数据交互记录 |

**查询参数**：无。

**请求示例**

```text
GET /api/test-data-interactions/301
```

**响应示例**

```json
{
  "code": 200,
  "msg": "success",
  "data": {
    "parameters": {
      "assetScope": "资产地址在列表 (...) 或 网络位置 = 互联网",
      "productVulnerabilityScope": "上级漏洞编号在列表 (...)",
      "systemVulnerabilityStatus": -1,
      "detail": "完整下发参数说明"
    },
    "lastReportTime": "2025-03-23 12:23:12"
  }
}
```

**响应字段**

| 中文名称 | 响应字段 | 类型 | 说明 |
|------|------|------|------|
| 下发参数 | `parameters` | object | 当前交互的下发参数说明对象 |
| 资产范围说明 | `parameters.assetScope` | string/null | 产品详情页显示的资产范围说明 |
| 产品漏洞范围说明 | `parameters.productVulnerabilityScope` | string/null | 产品详情页显示的产品漏洞范围说明 |
| 系统漏洞状态 | `parameters.systemVulnerabilityStatus` | integer/null | `-1` 表示本次未限定状态，其他值使用协议 A.8 码表 |
| 下发参数详情 | `parameters.detail` | string/null | “下发参数详情”弹窗直接展示的完整说明 |
| 最后上报成功时间 | `lastReportTime` | datetime/null | 当前交互最近一次成功上报时间 |

`id` 已经出现在请求路径中，`orderId`、`parentTxnId`、`testType`、处理状态和最近错误均不在该详情页展示，因此不在响应中重复返回。“下发参数详情”由 `parameters.detail` 提供，不额外制造一个只返回同一数据的接口。下方“系统漏洞列表”由独立的分页查询接口返回，不塞入本详情响应。

### 5、查看请求/响应【新增】

**GET** `/api/test-data-interactions/{interaction_id}/request-response`

一次返回同一条测试数据交互的脱敏请求证据和响应证据：

**路径参数**

| 中文名称 | 路径参数 | 类型 | 必填 | 说明 |
|------|------|------|------|------|
| 测试数据交互记录ID | `interaction_id` | integer | 是 | 主列表响应中的 `id`；仅适用于 `availableActions` 包含 `requestResponse` 的记录 |

**查询参数**：无。

**请求示例**

```text
GET /api/test-data-interactions/301/request-response
```

**响应示例**

```json
{
  "code": 200,
  "msg": "success",
  "data": {
    "request": {
      "dataSubType": 307,
      "tstReqParams": {"tstType": 5}
    },
    "response": {
      "tstResParams": {"tstProcRslt": 0}
    }
  }
}
```

**响应字段**

| 中文名称 | 响应字段 | 类型 | 说明 |
|------|------|------|------|
| 部侧请求 | `request` | object/null | 已脱敏的部侧请求内容，保持原始 JSON 对象层级 |
| 部侧接口子类型 | `request.dataSubType` | integer | 示例中为测试数据交互接口子类型 `307`；实际值保持原始请求内容 |
| 测试请求参数 | `request.tstReqParams` | object | 工信部测试数据请求参数对象，内部字段随测试类型变化 |
| 测试类型 | `request.tstReqParams.tstType` | integer | 测试类型数字编码 `1..6` |
| 本地响应 | `response` | object/null | 已脱敏的本地响应或处理结果，保持原始 JSON 对象层级 |
| 测试响应参数 | `response.tstResParams` | object | 本地对测试数据请求的处理响应对象 |
| 测试处理结果 | `response.tstResParams.tstProcRslt` | integer | `0` 表示处理成功；非 `0` 表示处理失败，具体含义按协议响应说明处理 |

产品将其表现为一个“请求/响应”组合动作；当前前端详情也同时读取 `data_content` 和 `result_data`，因此目标只保留一个读取接口，不拆成两次请求。

### 6、下发文件【新增】

**GET** `/api/test-data-interactions/{interaction_id}/files/download`

适用于 `testType=1/2/4`。单文件直接返回原文件；多文件返回 ZIP。没有已完成文件记录返回 404，文件仍在接收或校验中返回 409。

**路径参数**

| 中文名称 | 路径参数 | 类型 | 必填 | 说明 |
|------|------|------|------|------|
| 测试数据交互记录ID | `interaction_id` | integer | 是 | 主列表响应中的 `id`；仅适用于 `availableActions` 包含 `downloadFile` 的记录 |

**查询参数**：无。

**请求示例**

```text
GET /api/test-data-interactions/301/files/download
```

**成功响应字段**

| 中文名称 | 响应项 | 类型 | 说明 |
|------|------|------|------|
| 文件内容 | Body | binary | 单文件原始字节，或多文件 ZIP 字节 |
| 文件类型 | `Content-Type` | header | 单文件 MIME 类型；多文件为 `application/zip` |
| 下载文件名 | `Content-Disposition` | header | `attachment` 及 UTF-8 文件名 |
| 文件字节数 | `Content-Length` | header | 返回文件的字节数 |

**响应示例**

```text
HTTP/1.1 200 OK
Content-Type: application/zip
Content-Disposition: attachment; filename*=UTF-8''test-data-301.zip
Content-Length: 20480

<binary>
```

### 7、上报文件【新增】

**POST** `/api/test-data-interactions/{interaction_id}/files/report`

无浏览器上传文件参数。页面没有文件选择器；后端应使用当前交互已经生成并冻结的出站制品执行文件上报。

**路径参数**

| 中文名称 | 路径参数 | 类型 | 必填 | 说明 |
|------|------|------|------|------|
| 测试数据交互记录ID | `interaction_id` | integer | 是 | 主列表响应中的 `id`；仅适用于 `availableActions` 包含 `reportFile` 的记录 |

**请求体参数**：无。前端不得上传文件，也不得重复提交 `testType`。

**请求示例**

```text
POST /api/test-data-interactions/301/files/report
```

主列表“上报文件”和详情底部“上报”均复用本接口。测试类型由 `interaction_id` 对应的交互记录确定，前端不得重复提交 `testType`：

| 测试类型 | 含义 | 本次上报内容 |
|------:|------|------|
| `3` | 台账/日志查询 | 平台日志及日志附件结果文件 |
| `5` | 系统漏洞查询 | 系统漏洞结果文件 |
| `6` | 组合查询 | 平台日志、日志附件及系统漏洞结果文件 |

测试类型 `1/2/4` 属于下发类交互，不允许调用本接口。协议字段 `tstProcRslt` 是接收测试数据指令时立即返回的处理 ACK，不是详情页再次上报的独立对象。

**响应示例**

```json
{
  "code": 200,
  "msg": "文件上报成功",
  "data": {
    "status": "completed",
    "fileCount": 2,
    "reportTime": "2026-07-20 11:00:00",
    "lastError": null
  }
}
```

**响应字段**

| 中文名称 | 响应字段 | 类型 | 说明 |
|------|------|------|------|
| 上报状态 | `status` | string | 页面结果状态，取值为 `completed`、`uncertain`、`failed` |
| 文件数量 | `fileCount` | integer | 本次上报的冻结文件数量 |
| 上报时间 | `reportTime` | datetime/null | 成功上报时间；未完成时为 `null` |
| 失败原因 | `lastError` | string/null | 失败或待确认原因 |

### 8、查询已关联系统漏洞【新增】

**GET** `/api/test-data-interactions/{interaction_id}/system-vulnerabilities`

**路径参数**

| 中文名称 | 路径参数 | 类型 | 必填 | 说明 |
|------|------|------|------|------|
| 测试数据交互记录ID | `interaction_id` | integer | 是 | 详情接口对应的交互记录ID；仅适用于测试类型 `5/6` |

**查询参数**

| 中文名称 | 查询参数 | 类型 | 必填 | 说明 |
|------|------|------|------|------|
| 系统漏洞名称 | `vul_name` | string | 否 | 模糊查询 |
| 资产名称 | `asset_name` | string | 否 | 模糊查询 |
| 产品漏洞名称 | `product_vul_name` | string | 否 | 模糊查询 |
| 系统漏洞状态 | `vul_status` | integer | 否 | 数字编码，取值见协议 A.8 码表 |
| 基线化外部发布编号 | `external_publish_id` | string | 否 | 模糊查询漏洞的基线化外部发布编号 |
| 页码 | `page` | integer | 否 | 默认 `1` |
| 每页数量 | `page_size` | integer | 否 | 默认 `20`，范围 `1..100` |

**请求示例**

```text
GET /api/test-data-interactions/301/system-vulnerabilities?vul_status=1&page=1&page_size=20
```

**列表响应字段**

| 中文名称 | 响应字段 | 类型 | 说明 |
|------|------|------|------|
| 系统漏洞名称 | `vulnerabilityName` | string | 系统漏洞名称 |
| 产品漏洞编号 | `productVulnerabilityNo` | string/null | 关联的产品漏洞编号 |
| 资产名称 | `assetName` | string/null | 受影响资产名称 |
| 漏洞的基线化外部发布编号 | `externalPublishId` | string/null | 外部发布编号 |
| 系统漏洞来源 | `sourceName` | string/null | 漏洞来源中文名称 |
| 检出系统漏洞的安全设备 | `securityDeviceNames` | string[] | 检出该漏洞的安全设备名称 |
| 系统漏洞状态 | `status` | integer | 取值见协议 A.8 码表，前端按码表显示中文 |
| 状态变更时间 | `statusChangedAt` | datetime/null | 最近状态变更时间 |
| 操作 | `id` | integer | 系统漏洞ID，用于解除关联 |

**分页响应字段**

| 中文名称 | 响应字段 | 类型 | 说明 |
|------|------|------|------|
| 当前页记录 | `items` | object[] | 当前页已关联系统漏洞，元素字段见上方“列表响应字段” |
| 总记录数 | `total` | integer | 符合条件的已关联漏洞总数 |
| 当前页码 | `page` | integer | 当前页码 |
| 每页数量 | `pageSize` | integer | 每页数量 |

**响应示例**

```json
{
  "code": 200,
  "msg": "success",
  "data": {
    "items": [
      {
        "id": 9001,
        "vulnerabilityName": "OpenSSL 安全漏洞",
        "productVulnerabilityNo": "MVM-2026-0001",
        "assetName": "业务服务器01",
        "externalPublishId": "CVE-2026-0001",
        "sourceName": "漏扫工具",
        "securityDeviceNames": ["扫描器01"],
        "status": 1,
        "statusChangedAt": "2026-07-20 10:30:00"
      }
    ],
    "total": 1,
    "page": 1,
    "pageSize": 20
  }
}
```

### 9、查询可关联存量漏洞【新增】

**GET** `/api/test-data-interactions/{interaction_id}/system-vulnerabilities/candidates`

**路径参数**

| 中文名称 | 路径参数 | 类型 | 必填 | 说明 |
|------|------|------|------|------|
| 测试数据交互记录ID | `interaction_id` | integer | 是 | 当前详情对应的交互记录ID；候选结果会排除该交互已经关联的漏洞 |

**查询参数**

| 中文名称 | 查询参数 | 类型 | 必填 | 说明 |
|------|------|------|------|------|
| 系统漏洞名称 | `vul_name` | string | 否 | 模糊查询 |
| 漏洞地址 | `vul_address` | string | 否 | 模糊查询 |
| 归属部门 | `department` | integer | 否 | 归属部门ID，精确查询 |
| 影响资产 | `asset_name` | string | 否 | 影响资产名称，支持模糊查询；前端下拉选中后也提交资产名称 |
| 系统漏洞状态 | `vul_status` | integer | 否 | 数字编码，取值见协议 A.8 码表 |
| 产品漏洞编码 | `product_vul_no` | string | 否 | 模糊匹配 `ProductVulnerability.vul_id` |
| 页码 | `page` | integer | 否 | 默认 `1` |
| 每页数量 | `page_size` | integer | 否 | 默认 `20`，范围 `1..100` |

**请求示例**

```text
GET /api/test-data-interactions/301/system-vulnerabilities/candidates?vul_name=OpenSSL&vul_status=1&page=1&page_size=20
```

候选列表必须排除已经关联的记录。

**列表响应字段**

| 中文名称 | 响应字段 | 类型 | 说明 |
|------|------|------|------|
| 选择 | `id` | integer | 系统漏洞ID，确认时放入 `vulnerabilityIds` |
| 系统漏洞名称 | `vulnerabilityName` | string | 系统漏洞名称 |
| 产品漏洞编号 | `productVulnerabilityNo` | string/null | 产品漏洞编码 |
| 影响资产 | `impactAsset` | string/null | 影响资产名称或摘要 |
| 漏洞地址 | `vulnerabilityAddress` | string/null | 漏洞地址 |
| 归属部门 | `departmentName` | string/null | 归属部门名称 |
| 来源 | `sourceName` | string/null | 漏洞来源 |
| 来源方式 | `sourceMethodName` | string/null | 来源方式 |
| 最近发现时间 | `lastFoundTime` | datetime/null | 最近一次发现时间 |
| 状态 | `status` | integer | 取值见协议 A.8 码表，前端按码表显示中文 |
| 脆弱性级别 | `vulnerabilityLevel` | integer | 取值见协议 A.7 码表，前端按码表显示中文 |
| 处置人 | `handlerName` | string/null | 当前处置人，格式为 `账号/姓名`，例如 `admin/王红`；姓名为空时只返回账号 |
| 处置时间 | `handledAt` | datetime/null | 最近处置时间 |

`sourceName` 和 `sourceMethodName` 返回可直接展示的中文名称，不返回数据库内部代码；历史未知代码返回 `null`。`sourceMethodName` 的数字值按协议 A.10 来源方式码表转换。

**分页响应字段**

| 中文名称 | 响应字段 | 类型 | 说明 |
|------|------|------|------|
| 当前页记录 | `items` | object[] | 当前页可关联存量漏洞，元素字段见上方“列表响应字段” |
| 总记录数 | `total` | integer | 符合条件且尚未关联的漏洞总数 |
| 当前页码 | `page` | integer | 当前页码 |
| 每页数量 | `pageSize` | integer | 每页数量 |

**响应示例**

```json
{
  "code": 200,
  "msg": "success",
  "data": {
    "items": [
      {
        "id": 9002,
        "vulnerabilityName": "OpenSSL 安全漏洞",
        "productVulnerabilityNo": "MVM-2026-0002",
        "impactAsset": "业务服务器02",
        "vulnerabilityAddress": "https://10.10.0.2:443",
        "departmentName": "集团/信息中心",
        "sourceName": "众测",
        "sourceMethodName": "本地发现",
        "lastFoundTime": "2026-07-20 10:00:00",
        "status": 1,
        "vulnerabilityLevel": 2,
        "handlerName": "admin/王红",
        "handledAt": "2026-07-20 11:00:00"
      }
    ],
    "total": 1,
    "page": 1,
    "pageSize": 20
  }
}
```

### 10、更新系统漏洞【新增】

**POST** `/api/test-data-interactions/{interaction_id}/system-vulnerabilities/refresh`

无请求体。仅适用于测试类型 `5`（系统漏洞查询）和 `6`（组合查询）。

**路径参数**

| 中文名称 | 路径参数 | 类型 | 必填 | 说明 |
|------|------|------|------|------|
| 测试数据交互记录ID | `interaction_id` | integer | 是 | 当前详情对应的交互记录ID；后端据此读取保存的上级任务编号 |

**请求体参数**：无。

**请求示例**

```text
POST /api/test-data-interactions/301/system-vulnerabilities/refresh
```

后端读取当前交互保存的 `tstReqParams.orderIDLst`（数据库字段 `order_id_lst`，多个编号以英文逗号分隔），并按以下规则适配存量任务管理：

1. 使用上级任务编号匹配有效（未软删除）的协议任务 `Task.order_id` 或检测任务 `DetectionTask.ministry_order_id`。
2. 对匹配到的协议任务，读取已经保存在 `TaskSysVul` 中的任务—系统漏洞关联，并按系统漏洞ID去重计数。
3. 接口只读取当前任务结果，不直接调用漏扫工具、不重新执行检测任务、不解析新的扫描报告，也不修改系统漏洞主数据。
4. 成功后前端复用“查询已关联系统漏洞”接口刷新列表。

当前交互不存在时返回 `404`；测试类型不适用、缺少上级任务编号，或对应任务尚未进入本地任务管理时返回 `409`。任务已存在但暂时没有关联漏洞时仍返回成功，`total=0`。

**响应字段**

| 中文名称 | 响应字段 | 类型 | 说明 |
|------|------|------|------|
| 刷新完成时间 | `refreshedAt` | datetime | 本次从存量任务管理读取结果的完成时间 |
| 系统漏洞总数 | `total` | integer | 当前关联任务已产生的系统漏洞去重总数；没有结果时为 `0` |

**响应示例**

```json
{
  "code": 200,
  "msg": "系统漏洞更新完成",
  "data": {
    "refreshedAt": "2026-07-20 11:30:00",
    "total": 12
  }
}
```

### 11、关联存量漏洞【新增】

**POST** `/api/test-data-interactions/{interaction_id}/system-vulnerabilities/associate`

**路径参数**

| 中文名称 | 路径参数 | 类型 | 必填 | 说明 |
|------|------|------|------|------|
| 测试数据交互记录ID | `interaction_id` | integer | 是 | 当前详情对应的交互记录ID |

**请求体参数**

| 中文名称 | 请求参数 | 类型 | 必填 | 说明 |
|------|------|------|------|------|
| 系统漏洞ID列表 | `vulnerabilityIds` | integer[] | 是 | 候选列表中勾选的系统漏洞正整数 `id`，单次最多 100 个；后端只建立关联，不修改漏洞主数据 |

**请求示例**

```json
{
  "vulnerabilityIds": [9001, 9002]
}
```

**响应示例**

```json
{
  "code": 200,
  "msg": "关联成功",
  "data": {"associatedIds": [9001, 9002], "total": 2}
}
```

**响应字段**

| 中文名称 | 响应字段 | 类型 | 说明 |
|------|------|------|------|
| 已关联漏洞ID列表 | `associatedIds` | integer[] | 本次成功关联的系统漏洞ID |
| 关联后总数 | `total` | integer | 当前交互关联的系统漏洞总数 |

### 12、解除系统漏洞关联【新增】

**DELETE** `/api/test-data-interactions/{interaction_id}/system-vulnerabilities/{vulnerability_id}`

该动作只解除当前交互与存量漏洞的关联，不能删除系统漏洞主数据。

**路径参数**

| 中文名称 | 路径参数 | 类型 | 必填 | 说明 |
|------|------|------|------|------|
| 测试数据交互记录ID | `interaction_id` | integer | 是 | 当前详情对应的交互记录ID |
| 系统漏洞ID | `vulnerability_id` | integer | 是 | 已关联漏洞列表中的 `id`；只解除该漏洞与当前交互的关联 |

**请求体参数**：无。

**请求示例**

```text
DELETE /api/test-data-interactions/301/system-vulnerabilities/9001
```

**响应字段**

| 中文名称 | 响应字段 | 类型 | 说明 |
|------|------|------|------|
| 已解除关联的漏洞ID | `disassociatedId` | integer | 已解除关联的系统漏洞ID |
| 解除后总数 | `total` | integer | 当前交互剩余的系统漏洞总数 |

**响应示例**

```json
{
  "code": 200,
  "msg": "解除关联成功",
  "data": {
    "disassociatedId": 9001,
    "total": 1
  }
}
```

---

## 四、业务统计上报

### 1、页面范围纠正

产品和前端只有两个子页签：

| 前端 Tab | 协议接口 | 页面对象 |
|------|---:|------|
| 指令统计表上报 | `25` | 指令对象 |
| 台账统计表上报 | `26` | 台账对象 |

接口 27 是“系统漏洞表上报（常态化上报）”，属于独立产品页面，不计入本“业务统计上报”Tab，也不进入本节接口。

页面只有“查询、统计上报、下载文件”三个业务动作。当前后端的详情、编辑草稿和人工对账不是页面需求。

### 2、前端操作判断清单（11 项）

1. **进入 Tab / 自动加载统计记录** — 需要后端；复用 `GET /api/miit-report/statistics`，默认以接口 25 加载第一页。
2. **切换“指令统计表上报 / 台账统计表上报”子 Tab** — 需要后端；复用统计查询接口，分别传 `interface_no=25` 或 `interface_no=26` 并回到第一页。当前前端切换后没有重新加载，联调时需要补上。
3. **点击“查询”** — 需要后端；复用统计查询接口，提交当前子 Tab、筛选条件和第一页参数。
4. **点击“重置”** — 需要后端；前端清空筛选条件后复用统计查询接口加载当前子 Tab 第一页。
5. **切换统计列表页码** — 需要后端；复用统计查询接口，只改变 `page`。
6. **修改统计列表每页数量** — 需要后端；复用统计查询接口，改变 `page_size` 并回到第一页。
7. **点击“统计上报”打开弹窗** — 无需后端接口；只初始化表单并打开弹窗。
8. **选择统计时间段** — 无需后端接口；只修改前端表单值并进行必填校验。
9. **点击上报弹窗“取消”或关闭图标** — 无需后端接口；关闭弹窗并清理校验状态。
10. **点击上报弹窗“确定”** — 需要后端；调用 `POST /api/miit-report/statistics/{interface_no}/report`，提交当前子 Tab 对应的 `interface_no` 和时间范围；成功后复用统计查询接口刷新第一页。
11. **点击某行“下载文件”** — 需要后端；调用 `GET /api/miit-report/statistics/{interface_no}/{record_id}/download` 返回该次统计上报的冻结文件。

### 3、查询统计记录【修改】

**GET** `/api/miit-report/statistics`

**查询参数**

| 中文名称 | 查询参数 | 类型 | 必填 | 说明 |
|------|------|------|------|------|
| 统计接口编号 | `interface_no` | integer | 是 | `25` 表示指令统计，`26` 表示台账统计 |
| 上报时间起点 | `report_start` | datetime | 否 | 只返回上报时间大于或等于该值的记录 |
| 上报时间终点 | `report_end` | datetime | 否 | 只返回上报时间小于或等于该值的记录 |
| 上报编号 | `report_no` | string | 否 | 模糊查询 |
| 未排查原因 | `uninspect_reason` | integer | 否 | 数字编码；只匹配该原因对应资产数量大于 `0` 的记录 |
| 页码 | `page` | integer | 否 | 默认 `1` |
| 每页数量 | `page_size` | integer | 否 | 默认 `20`，范围 `1..100` |

**未排查原因枚举（`uninspect_reason`，协议附录 A.22）**

| 数值 | 含义 |
|------:|------|
| `0` | 业务连续性（升级中、保障中等） |
| `1` | 资产白名单 |
| `2` | 未上线 |
| `3` | 网络波动 |
| `4` | 防护设备隔离 |
| `5` | 权限不足 |
| `6` | 扫描资源不足 |
| `99` | 其他 |

**请求示例**

```text
GET /api/miit-report/statistics?interface_no=25&report_start=2026-07-01%2000:00:00&page=1&page_size=20
```

**列表响应字段**

| 中文名称 | 响应字段 | 类型 | 说明 |
|------|------|------|------|
| 上报时间 | `reportTime` | datetime/null | 最近一次成功上报时间 |
| 上报编号 | `reportNo` | string/null | 本次统计上报编号 |
| 指令对象/台账对象 | `statisticsObject` | string | `interface_no=25` 时为指令对象汇总文本，`interface_no=26` 时为台账对象汇总文本 |
| 本地系统漏洞数量 | `localSysVulnCount` | integer | 本地系统漏洞总数 |
| 本地资产数量 | `localAssetCount` | integer | 本地资产总数 |
| 本地通用漏洞数量 | `localCommonVulnCount` | integer | 本地通用漏洞总数 |
| 字典弱口令数量 | `dictWeakPwdCount` | integer | 字典弱口令总数 |
| 排查处置资产数量 | `disposalAssetCount` | integer | 已完成排查处置的资产总数 |
| 未排查原因及资产数量分布 | `uninspectReasonDistribution` | string/null | 未排查原因及对应资产数量的页面展示文本 |
| 上报人 | `reporter` | string/null | 发起本次统计上报的用户名称 |

前端根据当前子 Tab 设置列名：`interface_no=25` 显示“指令对象”，`interface_no=26` 显示“台账对象”；两种列表统一读取 `statisticsObject`，不需要两套字段映射。

**操作列说明**

“操作”不是业务响应字段。前端为每条记录固定渲染“下载文件”按钮，并使用响应中的技术字段 `id` 组成下载接口路径；`interface_no` 直接复用当前子 Tab 的值，不需要每行重复返回。列表项除上述页面展示字段外，仅需额外返回：

| 中文名称 | 响应字段 | 类型 | 说明 |
|------|------|------|------|
| 统计记录ID | `id` | integer | 作为下载接口的 `record_id` |

**分页响应字段**

| 中文名称 | 响应字段 | 类型 | 说明 |
|------|------|------|------|
| 当前页记录 | `items` | object[] | 当前页统计记录，元素字段见上方“列表响应字段” |
| 总记录数 | `total` | integer | 符合条件的总记录数 |
| 当前页码 | `page` | integer | 当前页码 |
| 每页数量 | `pageSize` | integer | 每页数量 |

**响应示例**

```json
{
  "code": 200,
  "msg": "success",
  "data": {
    "items": [
      {
        "id": 501,
        "reportTime": "2026-07-20 11:30:00",
        "reportNo": "1-201-202607200000000001",
        "statisticsObject": "产品漏洞验证工单请求-无场景分类：32",
        "localSysVulnCount": 120,
        "localAssetCount": 85,
        "localCommonVulnCount": 36,
        "dictWeakPwdCount": 12,
        "disposalAssetCount": 70,
        "uninspectReasonDistribution": "资产白名单：5；网络波动：3",
        "reporter": "张三"
      }
    ],
    "total": 1,
    "page": 1,
    "pageSize": 20
  }
}
```

当前后端只允许接口 26/27，采用 `offset/limit/hasMore`，且缺少页面筛选和摘要字段；目标需改为接口 25/26 和产品分页结构。

### 4、统计上报【新增页面级接口】

**POST** `/api/miit-report/statistics/{interface_no}/report`

**路径参数**

| 中文名称 | 路径参数 | 类型 | 必填 | 说明 |
|------|------|------|------|------|
| 统计接口编号 | `interface_no` | integer | 是 | `25` 表示指令统计，`26` 表示台账统计 |

**请求体参数**

| 中文名称 | 请求参数 | 类型 | 必填 | 说明 |
|------|------|------|------|------|
| 统计开始时间 | `startTime` | datetime | 是 | 页面“选择时间段”的开始时间，必须早于结束时间 |
| 统计结束时间 | `endTime` | datetime | 是 | 页面“选择时间段”的结束时间，必须晚于开始时间 |

**请求示例**

```json
{
  "startTime": "2026-07-01 00:00:00",
  "endTime": "2026-07-20 23:59:59"
}
```

**响应示例**

```json
{
  "code": 200,
  "msg": "统计上报成功",
  "data": {
    "id": 501,
    "interfaceNo": 25,
    "reportNo": "1-201-202607200000000001",
    "status": "completed",
    "statusName": "上报成功",
    "reportTime": "2026-07-20 11:30:00",
    "lastError": null
  }
}
```

**响应字段**

| 中文名称 | 响应字段 | 类型 | 说明 |
|------|------|------|------|
| 统计记录ID | `id` | integer | 本次创建并上报的统计记录ID |
| 统计接口编号 | `interfaceNo` | integer | `25` 表示指令统计，`26` 表示台账统计 |
| 上报编号 | `reportNo` | string/null | 上级返回或本地投影的上报编号 |
| 上报状态 | `status` | string | 页面结果状态，取值为 `completed`、`uncertain`、`failed` |
| 上报状态名称 | `statusName` | string | 与 `status` 对应的中文名称 |
| 上报时间 | `reportTime` | datetime/null | 成功上报时间 |
| 失败原因 | `lastError` | string/null | 失败或待确认原因；成功时为 `null` |

页面一次点击“确定”只调用一个业务接口。后端可在内部完成草稿创建、快照冻结和协议上报，不要求浏览器先创建草稿、取得 ID、再调用第二个接口。

HTTP 202 返回 `status=uncertain`；409/423 表示冲突或占用；422 表示数据或部委校验不通过；503 表示外部服务不可用。前端不得把这些状态统一显示为成功。

### 5、下载统计文件【新增】

**GET** `/api/miit-report/statistics/{interface_no}/{record_id}/download`

仅允许接口 25/26。成功返回“下载文件”按钮对应的统计制品；制品不存在返回 404，尚未生成返回 409，无权限返回 403。

**路径参数**

| 中文名称 | 路径参数 | 类型 | 必填 | 说明 |
|------|------|------|------|------|
| 统计接口编号 | `interface_no` | integer | 是 | `25` 表示指令统计，`26` 表示台账统计 |
| 统计记录ID | `record_id` | integer | 是 | 统计列表响应中的 `id`，用于定位该次上报的冻结制品 |

**查询参数**：无。

**请求示例**

```text
GET /api/miit-report/statistics/25/501/download
```

**成功响应字段**

| 中文名称 | 响应项 | 类型 | 说明 |
|------|------|------|------|
| 文件内容 | Body | binary | 冻结统计文件的原始字节 |
| 文件类型 | `Content-Type` | header | 当前为 `application/json`；无法判断时为 `application/octet-stream` |
| 下载文件名 | `Content-Disposition` | header | `attachment` 及下载文件名 |
| 文件字节数 | `Content-Length` | header | 返回文件的字节数 |

**响应示例**

```text
HTTP/1.1 200 OK
Content-Type: application/json
Content-Disposition: attachment; filename="statistics-25-1-201-202607200000000001.json"
Content-Length: 4096

<binary>
```

---

## 五、后端调整汇总

### 1、页面接口数量

| 变更 | 数量 | 内容 |
|------|---:|------|
| 【修改】 | 5 | 日志查询/上报、测试查询/详情、统计查询 |
| 【新增】 | 12 | 日志详情/下载，测试 8 个页面动作接口，统计上报/下载 |
| 页面接口合计 | 17 | 日志 4、测试 10、统计 3 |

### 2、关键行为调整

- 日志四个按钮全部有真实后端行为；批量上报返回逐条结果。
- 测试类型固定为协议接口 17–22 的 `testType=1..6`，按钮按产品类型条件返回。
- 测试“上报文件”使用后端已生成的冻结制品，不让浏览器上传任意文件。
- 测试“更新系统漏洞”是任务管理适配接口：按交互中的上级任务编号读取现有任务结果，不更新漏洞库，也不直接触发漏扫工具。
- 系统漏洞的删除操作只解除关联，不删除漏洞主数据。
- 业务统计只覆盖接口 25/26；接口 27 保留在常态化上报页面。
- 统计页面一次提交完成生成与上报，草稿、租约和对账留在后端内部。
- 查询参数必须真实进入数据库筛选；不能继续返回固定 mock 数据。
- 查询和响应中的协议枚举字段统一使用数字编码，不接受或返回中文枚举字符串；前端按本文码表显示中文名称。内部工作流状态和 `availableActions` 等非协议字段继续使用文档明确规定的字符串类型。

### 3、数据与存储

- 日志类型、执行动作、日志等级和执行结果复用现有协议数字字段；上报状态和最后错误复用持久化 outbound attempt，详情/下载由日志主记录与协议内容确定性生成，不新增页面展示字段或平台日志主文件关联。
- 测试交互需要保存文件方向、请求/响应脱敏证据、系统漏洞关联、冻结结果和最后上报时间。
- 统计资源需要补齐接口 25，并保存产品表格摘要、上报人和可下载制品。
- 所有新增字段和索引通过正式数据库迁移交付，不能依赖启动时临时建表。

### 4、本轮不做

- 不修改前端代码。
- 不把前端静态提示或 mock 数据当作联调成功。
- 不让浏览器直接调用部委统一入口、分片文件入口或加密协议接口。
- 不删除运维重试、草稿资源和对账接口，只将它们移出普通页面契约。

---

## 六、建议实施顺序

1. 先完成三个查询接口的筛选、分页和产品字段；日志筛选直接使用协议数字枚举。
2. 实现日志详情/下载以及测试请求/响应、下发文件、系统漏洞关联查询。
3. 补齐测试上报文件/处理结果和接口 25 的统计数据链。
4. 实现页面级接口 25/26 统计上报及统计文件下载。
5. 最后验证部分失败、202 待确认、409/423 占用、422 拒绝和 503 外部失败，确保页面不再统一提示成功。
