# 接口 5/6、7/8、15、24、29-32 前后端联调文档

- Feature: `zheng-protocol-interfaces-5-8-15-24-29-32`
- 后端交付分支: `codex/20260713/zheng-ministry-interfaces-3-4-11-12-17-19-21-22-26-27`
- 历史分析基线: `3883689`、`master@391e516`；当前可复跑版本由 [EVIDENCE](../EVIDENCE.md) 的 run ID 固定
- 前端技术栈: Vue 3 + Axios
- 后端技术栈: FastAPI
- 文档性质: 前端业务接口联调说明，不替代部侧协议文档，也不把本地验证描述为生产部侧联调。

## 0. 提供给前端的业务 API

前端只调用本节的普通业务 REST API。`/api/ministry/receive`、`/api/ministry/file`、协议直连接口和 `UPSTREAM_*_URL` 都由后端或联调模拟器负责，前端不直接调用。

### 0.1 状态定义

- **已有不动**：feature 开发前已经存在，本 feature 没有修改该前端 API 的路由和页面契约。
- **已有修改**：URL 原来已经存在，本 feature 修改了其实现，使其能够真实落库或向部侧上报。
- **本 feature 新增**：本 feature 新增的前端业务 URL。
- **缺失/待新增**：当前生产代码没有该页面动作，不能当作已交付能力。

### 0.2 每个部侧接口对应的前后端 API

| 部侧接口 | 页面动作 | 前端调用的后端 API | 状态 | 说明 |
| --- | --- | --- | --- | --- |
| 5 产品漏洞工单下发 | 列表读取 | `GET /api/work-orders` | **本 feature 新增** | 分页读取接口5落库的工单 |
| 5 产品漏洞工单下发 | 详情读取 | `GET /api/work-orders/{id}` | **本 feature 新增** | 一次返回工单、关联漏洞及处置结果 |
| 5 产品漏洞工单下发 | 保存 | `PUT /api/work-orders/{id}` | **本 feature 新增** | 一次保存工单及关联漏洞的处置结果 |
| 6 产品漏洞工单结果回传 | 上报 | `POST /api/work-orders/{id}/report` | **本 feature 新增** | 根据已保存处置结果组装并发送接口6 |
| 7 产品漏洞预警任务下发 | 列表读取 | `GET /api/tasks` | **已有不动** | 路由未改；feature 补齐接口7入站落库后，页面可读取新增数据 |
| 7 产品漏洞预警任务下发 | 详情读取 | `GET /api/tasks/{task_id}` | **已有不动** | 返回任务及关联业务数据 |
| 7 产品漏洞预警任务下发 | 查看原始请求 | `GET /api/tasks/{task_id}/request-payload` | **已有不动** | 可用于页面“请求”查看 |
| 7/8 任务处置 | 保存 | `PUT /api/tasks/{task_id}` | **已有不动** | 只保存任务字段，不等于已经向部侧回传接口8 |
| 8 产品漏洞预警任务回传 | 查看回传结果 | `GET /api/tasks/{task_id}/response-payload` | **已有不动** | feature 补齐回调字段落库，URL 本身未新增 |
| 8 产品漏洞预警任务回传 | 上报 | `POST /api/tasks/{task_id}/report` | **本 feature 新增** | 根据已保存任务处置结果组装并发送接口8 |
| 15 策略协商 | 读取当前策略 | `GET /api/miit-report/device-management/policy` | **已有不动** | 读取当前页面策略 |
| 15 策略协商 | 保存并上报 | `POST /api/miit-report/device-management/policy` | **已有修改** | URL 原有；feature 把原占位逻辑改为真实组装302报文并调用部侧出口 |
| 15 策略协商 | 读取历史 | `GET /api/miit-report/device-management/policy/history` | **已有不动** | 用于核对协商历史和 `order_id` |
| 24 安全设备指令 | 列表读取 | `GET /api/detection-tools/registered-search` | **已有不动** | 可查看部侧指令更新后的 `req_act` |
| 24 安全设备指令 | 详情读取 | `GET /api/detection-tools/{detection_tool_id}` | **已有不动** | 读取安全设备详情 |
| 24 安全设备指令 | 保存 | `PUT /api/detection-tools/{detection_tool_id}` | **已有不动** | 编辑设备记录；接口24部侧下发本身不要求页面再次上报 |
| 29 平台事件 | 列表读取 | `GET /api/miit-report/device-management/platform-events` | **已有不动** | 当前页面按列表读取事件 |
| 29 平台事件 | 填写并上报 | `POST /api/miit-report/device-management/platform-event` | **已有修改** | URL 原有；feature 把原占位逻辑改为创建记录后真实发送303报文，不单独保存草稿 |
| 30 平台状态 | 读取 | `GET /api/miit-report/device-management/monitor-data` | **已有不动** | 读取监控状态表单数据 |
| 30 平台状态 | 保存 | `POST /api/miit-report/device-management/monitor-data?is_report=0` | **已有不动** | 只保存，不上报 |
| 30 平台状态 | 上报 | `POST /api/miit-report/device-management/monitor-data?is_report=1` | **已有不动** | 使用同一请求体保存并上报接口30 |
| 31 平台日志 | 列表读取 | `GET /api/miit-report/device-management/platform-logs` | **本 feature 新增** | 分页读取日志，可按日志、指令和日志类型筛选 |
| 31 平台日志 | 批量上报 | `POST /api/miit-report/device-management/platform-logs/report` | **本 feature 新增** | 按日志 ID 批量组装并发送接口31；已入账日志不提供通用编辑 |
| 32 平台文件 | 列表读取 | `GET /api/miit-report/device-management/report-files` | **已有不动** | 查询待上报文件记录 |
| 32 平台文件 | 上传/保存 | `POST /api/miit-report/device-management/report-files/upload` | **已有修改** | 上传文件并按接口32协议规则保存文件记录 |
| 32 平台文件 | 删除 | `DELETE /api/miit-report/device-management/report-files/{report_file_id}` | **已有不动** | 删除待上报文件记录 |
| 32 平台文件 | 上报 | `POST /api/miit-report/device-management/report-files/{report_file_id}/report` | **已有修改** | URL 原有；feature 把原占位逻辑改为真实压缩、加密并发送文件分片 |

### 0.3 汇总结论

- **已有不动**：接口7的任务读取，7/8任务保存和结果读取，接口15策略读取/历史，接口24设备读写，接口29事件列表，接口30全部页面动作，接口32列表/删除。
- **已有修改**：接口15策略保存并上报、接口29事件填写并上报、接口32上传和文件上报。
- **本 feature 新增前端业务 API：7 个。** 工单列表/详情/保存/上报 4 个、任务上报 1 个、平台日志读取/上报 2 个。
- **仍由前端补接**：页面需要调用上述新增 API；后端 URL 和业务实现已经存在。

### 0.4 当前 master 前端实际接入情况

本节以 `master` 提交 `391e516` 的 `frontend/src` 为准。这里区分“后端 URL 已存在”和“当前设备管理/任务/工单页面已经调用”，两者不能混为一谈。

| 部侧接口 | 前端实际情况 | 与 0.2 后端能力表是否匹配 |
| --- | --- | --- |
| 5/6 | 工单页面仍使用 `mockList` 或 `setTimeout`，尚未调用新增工单 API | **后端已就绪，前端待接入** |
| 7 | `TaskInstruction.vue` 调用 `GET /tasks`，`TaskInstructionDetail.vue` 调用 `GET /tasks/{id}` | **部分匹配**：列表和详情已接通 |
| 7/8 | 前端没有封装 `PUT /tasks/{id}`、`request-payload`、`response-payload` 和新增的 `POST /tasks/{id}/report` | **后端已就绪，前端待接入上报动作** |
| 15 | `SubPlatformPolicy.vue` 实际调用策略 GET、POST 和 history GET | **匹配**：读取、协商上报、历史均已接入；但接口15入站记录与页面当前策略仍是不同存储口径 |
| 24 | `PlatformDeviceRegister.vue` 只调用 `GET /detection-tools/registered-search`；注册按钮调用 `/ministry/register/security-device`，对应接口23，不是接口24 | **部分匹配**：页面能观察 `req_act`，但没有使用设备详情/编辑 API 处理接口24 |
| 29 | `SubPlatformEventReport.vue` 调用事件列表 GET 和事件上报 POST | **匹配** |
| 30 | `SubPlatformStatusReport.vue` 调用监控 GET，并分别以 `is_report=0/1` 保存和上报 | **匹配** |
| 31 | `SubPlatformLogReport.vue` 使用静态数组和 `setTimeout` 模拟查询、上报 | **后端已就绪，前端待接入** |
| 32 | `SubPlatformFileUpload.vue` 调用列表、上传、删除和上报四个 API | **匹配** |

因此，当前前端代码与后端结论不是完全匹配：**5/6、15、29、30、31、32的判断基本准确；7/8和24需要明确写成“后端已有部分能力，但当前目标页面未全部接入”。**

## 1. 联调 URL 清单

先区分生产业务方向和本地接收侧测试：部到省的报文进入本系统 `/api/ministry/receive`；省到部的回传/上报由页面或后台业务 API 组装报文，再发送到 `UPSTREAM_BASE_URL + UPSTREAM_*_URL`。不能把省到部报文重新送入本系统 `/api/ministry/receive` 当作生产回传完成。

### 1.1 生产业务链路 URL

| 方向 | 接口 | Method | 实际 URL | 当前代码用途 |
| --- | --- | --- | --- | --- |
| 部到省 | 5、7、15，以及接口24部侧下发场景 | `POST` | 本系统 `/api/ministry/receive` | 解密、路由、落库并返回 ACK |
| 省到部 | 6、8 | `POST` | `{UPSTREAM_BASE_URL}{UPSTREAM_ORDER_URL}`，默认路径 `/provinceAPI/provisionOrderMiit` | 页面分别调用工单/任务上报业务 API，后端发送协议结果 |
| 省到部/部到省 | 24 | `POST` | 出站使用 `{UPSTREAM_BASE_URL}{UPSTREAM_DEVICE_URL}`；入站使用本系统 `/api/ministry/receive` | 双向设备指令注册场景 |
| 省到部 | 29、30、31、32 文件元数据 | `POST` | `{UPSTREAM_BASE_URL}{UPSTREAM_DEVICE_URL}`，默认路径 `/provinceAPI/deviceManagementMiit` | 页面或后台主动上报设备管理数据 |
| 双向文件通道 | 32 关联文件内容/共享文件通道 | `POST` | 出站使用 `{UPSTREAM_BASE_URL}{UPSTREAM_FILE_URL}`，默认路径 `/provinceAPI/fileMiit`；入站使用本系统 `/api/ministry/file` | 加密文件分片传输 |

协议方向依据：接口5/7/15是部到省，接口6/8/29/30/31/32是省到部，接口24是双向。当前本地 contract 为了验证 handler，会把省到部样例也送入本系统接收入口；这只证明接收侧实现，不证明页面已经具备主动上报能力。

### 1.2 本系统接收侧与兼容调试 URL

本系统可接受的相关协议 URL 共 10 个。接收侧合同测试以两个统一入口为主；其余 8 个是兼容直连接口，用于单接口调试和回归，不应替代统一入口验收，也不是前端页面 API。

| 序号 | 级别 | Method | URL | 覆盖接口 | 联调用途 |
| --- | --- | --- | --- | --- | --- |
| 1 | 接收侧主入口，本地合同必测 | `POST` | `/api/ministry/receive` | 本地 handler 覆盖 5、6、7、8、15、24、29、30、31、32 | 普通加密报文统一接收入口；包含省到部报文的接收侧模拟 |
| 2 | 接收侧文件入口，文件场景必测 | `POST` | `/api/ministry/file` | 文件内容；同时回归共享文件通道 | 加密文件分片接收入口 |
| 3 | 兼容直连 | `POST` | `/api/prodVulOrder/request` | 5 | 产品漏洞工单下发单接口调试 |
| 4 | 兼容直连 | `POST` | `/api/prodVulOrder/response` | 6 | 产品漏洞工单结果回传单接口调试 |
| 5 | 兼容直连 | `POST` | `/api/policyNegotiation` | 15 | 策略协商单接口调试 |
| 6 | 兼容直连 | `POST` | `/api/securityDeviceCmd` | 24 | 安全设备指令单接口调试 |
| 7 | 兼容直连 | `POST` | `/api/platformEvent` | 29 | 平台事件单接口调试 |
| 8 | 兼容直连 | `POST` | `/api/platformStatus` | 30 | 平台状态单接口调试 |
| 9 | 兼容直连 | `POST` | `/api/platformLog` | 31 | 平台日志单接口调试 |
| 10 | 兼容直连 | `POST` | `/api/platformFileUpload` | 32 | 文件元数据单接口调试；真实文件内容仍走 `/api/ministry/file` |

接口 7/8 没有独立兼容直连 URL。接口7可通过本系统 `/api/ministry/receive` 做真实入站联调；接口8在生产中应发送到 `UPSTREAM_ORDER_URL`，把接口8样例发给本系统 `/api/ministry/receive` 只用于接收侧合同测试。`/api/ministry/upload` 是本地模拟上游接收端，`/api/ministry/register/security-device` 对应接口23主动注册，均不属于上表当前 feature 的入站联调 URL。

## 2. 各 URL Request / Response

### 2.1 通用加密报文约定

除 `/api/ministry/file` 外，上表其余 URL 使用同一套请求头和外层信封。

请求头：

```http
Content-Type: application/json
X-Enc-Key: <调用方用平台公钥封装的会话密钥>
X-Enc-Key-G: <组密钥相关密文>
X-Enc-Nonce: <SM4-GCM nonce，Base64>
X-Enc-Auth-Tag: <业务密文认证标签，Base64>
```

外层请求：

```json
{
  "orderID": "2-302-2026070500000000001",
  "orgCode": "MIIT",
  "ispCode": "CMCC",
  "ctxCode": 0,
  "reqMsgCnt": "<内层明文加密后的 Base64 密文>"
}
```

成功响应头：

```http
X-Enc-Key: <响应会话密钥密文>
X-Enc-Key-G: <响应组密钥密文>
X-Enc-Nonce: <响应 nonce>
X-Enc-Auth-Tag: <响应认证标签>
```

成功响应体：

```json
{
  "orderID": "2-302-2026070500000000001",
  "statusCode": 0,
  "statusText": "success.",
  "rspMsgCnt": "<加密后的响应业务数据>"
}
```

联调时必须校验 HTTP 响应、`statusCode`、响应加密头以及解密后的 `rspMsgCnt`，不能只检查 HTTP `200`。

### 2.2 `POST /api/ministry/receive`

用途：当前 feature 全部普通协议报文的主入口。

请求头：使用 [2.1 通用加密报文约定](#21-通用加密报文约定)。

请求体：外层使用通用信封，`reqMsgCnt` 解密后的内层路由必须与 `orderID` 前两段一致。

| 接口 | `orderID`/内层路由 | Request 明文样例 | Response 样例 |
| --- | --- | --- | --- |
| 5 | `1-11-*` / `orderType=1, orderSubType=11` | [request](requests/prod_vul_workorder_5_request.json) | [response](responses/prod_vul_workorder_5_request.json) |
| 6 | `1-21-*` / `orderType=1, orderSubType=21` | [request](requests/prod_vul_workorder_6_callback.json) | [response](responses/prod_vul_workorder_6_callback.json) |
| 7 | `2-101-*` / `orderType=2, orderSubType=101` | [request](requests/warning_task_7_request.json) | [response](responses/warning_task_7_request.json) |
| 8 | `2-101-*` / `orderType=2, orderSubType=101`，以回调业务结构区分 | [request](requests/warning_task_8_callback.json) | [response](responses/warning_task_8_callback.json) |
| 15 | `2-302-*` / `dataType=2, dataSubType=302` | [request](requests/policy_302.json) | [response](responses/policy_302.json) |
| 24 | `2-309-*` / `dataType=2, dataSubType=309` | [request](requests/device_cmd_309.json) | [response](responses/device_cmd_309.json) |
| 29 | `2-303-*` / `dataType=2, dataSubType=303` | [request](requests/platform_event_303.json) | [response](responses/platform_event_303.json) |
| 30 | `2-304-*` / `dataType=2, dataSubType=304` | [request](requests/platform_status_304.json) | [response](responses/platform_status_304.json) |
| 31 | `2-305-*` / `dataType=2, dataSubType=305` | [request](requests/platform_log_305.json) | [response](responses/platform_log_305.json) |
| 32 | `2-306-*` / `dataType=2, dataSubType=306` | [request](requests/platform_file_306.json) | [response](responses/platform_file_306.json) |

接口 15 的完整 HTTP 请求示例：

```http
POST /api/ministry/receive HTTP/1.1
Content-Type: application/json
X-Enc-Key: <enc-key>
X-Enc-Key-G: <enc-key-g>
X-Enc-Nonce: <nonce>
X-Enc-Auth-Tag: <auth-tag>

{
  "orderID": "2-302-2026070500000000001",
  "orgCode": "MIIT",
  "ispCode": "CMCC",
  "ctxCode": 0,
  "reqMsgCnt": "<encrypted-policy-inner-json>"
}
```

其中 `reqMsgCnt` 解密后：

```json
{
  "dataType": 2,
  "dataSubType": 302,
  "timeStamp": "20260705100000",
  "polyReqParams": {
    "reptPerd": 12,
    "sycPerd": 12,
    "reptNum": 100,
    "sycNum": 100,
    "perdType": 1
  },
  "sign": ""
}
```

响应示例：

```json
{
  "orderID": "2-302-2026070500000000001",
  "statusCode": 0,
  "statusText": "success.",
  "rspMsgCnt": "cipher-response"
}
```

### 2.3 `POST /api/ministry/file`

用途：接收对端发来的加密文件分片。接收方向的元数据和文件可能按任一顺序到达，后端按 `orderID/fileID` 关联；这不是页面向部侧上报时的发送顺序。页面出站链路是文件阶段成功后再发送306元数据。

请求头：

```http
Content-Type: multipart/form-data
X-Enc-Key: <enc-key>
X-Enc-Key-G: <enc-key-g>
X-Enc-Nonce: <nonce>
X-Enc-Auth-Tag: <业务参数认证标签>
X-Enc-Auth-Tag-File: <文件分片认证标签>
X-Request-ID: <可选链路追踪 ID>
```

FormData：

| 字段 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `orderID` | string | 是 | 文件通道指令 ID |
| `orgCode` | string | 是 | 调用方机构编码 |
| `ispCode` | string | 是 | 运营商编码 |
| `ctxCode` | string | 是 | FormData 中按字符串传输 |
| `reqMsgCnt` | string | 是 | 加密后的文件分片业务参数 |
| `fileChunk` | binary | 是 | 加密后的 `.tar.gz.bin` 分片 |

`reqMsgCnt` 解密后至少包含文件 ID、文件名、总分片数和当前分片号。示意：

```json
{
  "fileID": "file001",
  "fileName": "platform-log.tar.gz",
  "fileTotalChunk": 1,
  "fileChunkID": 1
}
```

成功响应：

```json
{
  "orderID": "0-0-2026070500000000001",
  "statusCode": 0,
  "statusText": "success.",
  "rspMsgCnt": "<加密后的分片接收结果>"
}
```

`rspMsgCnt` 解密后示意：

```json
{
  "fileTotalChunk": 1,
  "fileChunkID": 1,
  "receivedChunks": [1],
  "unpackStatus": "completed",
  "unpackMessage": "unpack completed"
}
```

响应还应返回 `X-Enc-Key`、`X-Enc-Key-G`、`X-Enc-Nonce`、`X-Enc-Auth-Tag`；文件场景同时兼容 `X-Enc-Auth-Tag-File`。

### 2.4 `POST /api/prodVulOrder/request`

覆盖接口 5。请求头、外层信封和响应加密头同 [2.1](#21-通用加密报文约定)。

请求体：

```json
{
  "orderID": "1-11-2026070500000000001",
  "orgCode": "MIIT",
  "ispCode": "CMCC",
  "ctxCode": 0,
  "reqMsgCnt": "<encrypted-interface-5-inner-json>"
}
```

`reqMsgCnt` 解密后的完整字段见 [接口 5 request](requests/prod_vul_workorder_5_request.json)。核心结构为 `vulTktReqParams`。

响应：

```json
{
  "orderID": "1-11-2026070500000000001",
  "statusCode": 0,
  "statusText": "success.",
  "rspMsgCnt": "cipher-response"
}
```

完整验证结果见 [接口 5 response](responses/prod_vul_workorder_5_request.json)。

### 2.5 `POST /api/prodVulOrder/response`

覆盖接口 6。请求头、外层信封和响应加密头同 [2.1](#21-通用加密报文约定)。

请求体：

```json
{
  "orderID": "1-21-2026070500000000001",
  "orgCode": "MIIT",
  "ispCode": "CMCC",
  "ctxCode": 0,
  "reqMsgCnt": "<encrypted-interface-6-inner-json>"
}
```

`reqMsgCnt` 解密后包含 `vulTktRspParams` 和 `vulIdLst`，完整字段见 [接口 6 request](requests/prod_vul_workorder_6_callback.json)。接口 6 必须使用可关联到接口 5 的 `orderID` 序列部分。

响应：

```json
{
  "orderID": "1-21-2026070500000000001",
  "statusCode": 0,
  "statusText": "success.",
  "rspMsgCnt": "cipher-response"
}
```

完整验证结果见 [接口 6 response](responses/prod_vul_workorder_6_callback.json)。

### 2.6 `POST /api/policyNegotiation`

覆盖接口 15。请求头、外层信封和响应加密头同 [2.1](#21-通用加密报文约定)。

```json
{
  "orderID": "2-302-2026070500000000001",
  "orgCode": "MIIT",
  "ispCode": "CMCC",
  "ctxCode": 0,
  "reqMsgCnt": "<encrypted-policy-inner-json>"
}
```

解密后的请求必须使用 `dataType=2`、`dataSubType=302` 和 `polyReqParams`；完整字段见 [接口 15 request](requests/policy_302.json)。成功响应与 2.2 示例一致，完整结果见 [接口 15 response](responses/policy_302.json)。

### 2.7 `POST /api/securityDeviceCmd`

覆盖接口 24。请求头、外层信封和响应加密头同 [2.1](#21-通用加密报文约定)。

```json
{
  "orderID": "2-309-2026070500000000001",
  "orgCode": "MIIT",
  "ispCode": "CMCC",
  "ctxCode": 0,
  "reqMsgCnt": "<encrypted-device-command-inner-json>"
}
```

解密后的请求必须包含 `registerReqParams.engHash` 和整数 `registerReqParams.reqAct`；完整字段见 [接口 24 request](requests/device_cmd_309.json)。成功时响应业务参数包含对应 `engHash` 和 `cmdRslt`；完整外层结果见 [接口 24 response](responses/device_cmd_309.json)。

### 2.8 `POST /api/platformEvent`

覆盖接口 29。请求头、外层信封和响应加密头同 [2.1](#21-通用加密报文约定)。

```json
{
  "orderID": "2-303-2026070500000000001",
  "orgCode": "MIIT",
  "ispCode": "CMCC",
  "ctxCode": 0,
  "reqMsgCnt": "<encrypted-platform-event-inner-json>"
}
```

解密后的请求使用 `dataType=2`、`dataSubType=303` 和 `eventInfoReqParams`；完整字段见 [接口 29 request](requests/platform_event_303.json)。成功响应见 [接口 29 response](responses/platform_event_303.json)。

### 2.9 `POST /api/platformStatus`

覆盖接口 30。请求头、外层信封和响应加密头同 [2.1](#21-通用加密报文约定)。

```json
{
  "orderID": "2-304-2026070500000000001",
  "orgCode": "MIIT",
  "ispCode": "CMCC",
  "ctxCode": 0,
  "reqMsgCnt": "<encrypted-platform-status-inner-json>"
}
```

解密后的请求使用 `dataType=2`、`dataSubType=304` 和 `devInfoReqParams`；完整字段见 [接口 30 request](requests/platform_status_304.json)。成功响应见 [接口 30 response](responses/platform_status_304.json)。

### 2.10 `POST /api/platformLog`

覆盖接口 31。请求头、外层信封和响应加密头同 [2.1](#21-通用加密报文约定)。

```json
{
  "orderID": "2-305-2026070500000000001",
  "orgCode": "MIIT",
  "ispCode": "CMCC",
  "ctxCode": 0,
  "reqMsgCnt": "<encrypted-platform-log-inner-json>"
}
```

解密后的请求使用 `dataType=2`、`dataSubType=305` 和 `logInfoReqParams`。每条日志的 `hash`、`chainHash` 必须是符合协议要求的 64 位十六进制字符串；完整字段见 [接口 31 request](requests/platform_log_305.json)。成功响应见 [接口 31 response](responses/platform_log_305.json)。

### 2.11 `POST /api/platformFileUpload`

覆盖接口 32 的文件元数据。请求头、外层信封和响应加密头同 [2.1](#21-通用加密报文约定)。

```json
{
  "orderID": "2-306-2026070500000000001",
  "orgCode": "MIIT",
  "ispCode": "CMCC",
  "ctxCode": 0,
  "reqMsgCnt": "<encrypted-platform-file-metadata-inner-json>"
}
```

解密后的请求使用 `dataType=2`、`dataSubType=306`，并在 `data.fileInfoLst` 中提供文件元数据；完整字段见 [接口 32 request](requests/platform_file_306.json)。成功响应见 [接口 32 response](responses/platform_file_306.json)。

本 URL 不承载文件二进制内容；真实加密分片必须继续调用 `/api/ministry/file`。

### 2.12 `POST {UPSTREAM_BASE_URL}/provinceAPI/provisionOrderMiit`

这是当前默认的省到部工单/任务出站 URL，对应配置 `UPSTREAM_ORDER_URL`。当前 feature 中需要由页面处置触发的接口6、接口8应发送到这里，而不是发送回本系统 `/api/ministry/receive`。

请求头和外层信封遵循 [2.1](#21-通用加密报文约定)。接口6内层业务体参考 [接口6 request](requests/prod_vul_workorder_6_callback.json)，接口8内层业务体参考 [接口8 request](requests/warning_task_8_callback.json)。

预期响应：

```json
{
  "orderID": "<与请求一致>",
  "statusCode": 0,
  "statusText": "success.",
  "rspMsgCnt": "<部侧加密响应>"
}
```

工单和任务业务路由已经负责组装接口6/8业务体并调用协议出口；前端只需调用 `/api/work-orders/{id}/report` 或 `/api/tasks/{id}/report`。

### 2.13 `POST {UPSTREAM_BASE_URL}/provinceAPI/deviceManagementMiit`

这是当前默认的省到部设备管理出站 URL，对应配置 `UPSTREAM_DEVICE_URL`。接口24双向场景以及接口29、30、31、32文件元数据使用该出口。

请求头、外层信封和响应格式遵循 [2.1](#21-通用加密报文约定)。各内层业务体参考：

- 接口24：[request](requests/device_cmd_309.json) / [response](responses/device_cmd_309.json)
- 接口29：[request](requests/platform_event_303.json) / [response](responses/platform_event_303.json)
- 接口30：[request](requests/platform_status_304.json) / [response](responses/platform_status_304.json)
- 接口31：[request](requests/platform_log_305.json) / [response](responses/platform_log_305.json)
- 接口32元数据：[request](requests/platform_file_306.json) / [response](responses/platform_file_306.json)

接口29、30已有页面调用；接口31后端已提供日志列表和批量上报 API，页面待接入；接口32先发送文件分片，文件阶段成功后再发送306元数据。

### 2.14 `POST {UPSTREAM_BASE_URL}/provinceAPI/fileMiit`

这是当前默认的省到部文件分片出站 URL，对应配置 `UPSTREAM_FILE_URL`。请求采用 `multipart/form-data`，字段、加密头和响应结构与 [2.3 `/api/ministry/file`](#23-post-apiministryfile) 相同，区别是调用方向相反：本 URL 是本系统向部侧发送，本系统 `/api/ministry/file` 是接收对方发送。

页面文件上报会先通过 `compress_and_upload()` 压缩、加密并分片发送到该 URL；文件阶段成功后，再通过 `UPSTREAM_DEVICE_URL` 发送306文件元数据。两阶段都成功才标记完成。

## 3. 接口变化与前端结论

前端不直接构造或解析部侧加密信封。浏览器调用 `/api/*` 业务接口，后端负责部侧协议收发、加解密、ACK、持久化和回调关联。

本节覆盖当前 feature 的全部 10 个目标接口：`5、6、7、8、15、24、29、30、31、32`。表中的“之前已有”以提交 `3883689` 的父提交为基线；“本 feature 新增”描述新增能力，并单独标明是否新增前端 REST API。

| 部侧接口 | 业务含义 | 之前已有 | 本 feature 修改/补齐 | 本 feature 新增 | 当前前端对接结论 |
| --- | --- | --- | --- | --- | --- |
| 5 | 产品漏洞工单下发 | `/api/prodVulOrder/request` 等协议入口已经存在，但产品工单在统一入口中偏 ACK，页面仍使用 mock | 补齐产品工单参数解析、`WorkOrder` 持久化、幂等处理、审计证据和事务提交 | 新增工单落库闭环及列表、详情、保存业务 API | 后端已就绪，页面需替换 mock |
| 6 | 产品漏洞工单结果回传 | `/api/prodVulOrder/response` 已存在，但关联工单更新和关闭不完整 | 补齐请求/响应 `orderID` 关联、工单不存在错误、完成状态、处理结果、成功漏洞数和响应报文回写 | 新增工单上报 API | 与接口5共用工单资源，页面需接入上报动作 |
| 7 | 产品漏洞预警任务下发 | `/api/tasks` 列表、详情、关联 API 和任务页面已经存在 | 补齐统一入口任务路由、字段映射、任务与检测任务落库、幂等、审计和提交后调度 | 新增可靠的协议入站与业务证据；**新增前端 API：无** | 可复用现有任务列表和详情；“请求”按钮仍需调用已有 payload API |
| 8 | 产品漏洞预警任务回调 | 任务表、任务业务 API 和页面已经存在，回调字段处理不完整 | 补齐处理指示、处理数量、异常原因、日志数量及响应参数的持久化和关联更新 | 新增完整回调结果证据及任务上报 API | 页面需接入上报和响应查看动作 |
| 15 | 策略协商 | `/api/policyNegotiation` 协议入口以及策略保存、读取、历史查询业务 API 已存在 | 统一响应加密边界，补齐 302 路由、参数处理、ACK、持久化、幂等和审计 | 新增协议闭环可靠性和业务证据；**新增前端 API：无** | 可复用策略页面；当前 `master` 的真实页面出站能力由后续设备管理提交继续完善 |
| 24 | 平台安全设备指令注册 | `/api/securityDeviceCmd` 已存在；前端已有安全设备注册/查询，但注册按钮对应接口 23，不是接口 24 | 补齐 `engHash`、`reqAct` 校验，设备查找，`req_act` 更新，以及设备不存在/成功业务结果 | 新增 309 指令真实落地能力；**新增前端 API：无** | 可复用设备列表观察 `req_act`，没有独立指令历史和详情 API |
| 29 | 下级平台事件上报 | 平台事件创建、列表业务 API 和页面调用已经存在 | 补齐 303 统一路由、事件业务记录、ACK、幂等、审计和重放保护 | 新增协议侧业务证据；**新增前端 API：无** | 可复用平台事件页面；当前 `master` 的页面真实出站由后续设备管理提交继续完善 |
| 30 | 下级平台状态上报 | 监控数据保存、读取业务 API 和页面调用已经存在 | 补齐 304 统一路由、设备状态记录、ACK、幂等、审计和重放保护 | 新增协议侧状态证据；**新增前端 API：无** | 可复用监控状态页面；当前 `master` 的页面真实出站由后续设备管理提交继续完善 |
| 31 | 下级平台日志上报 | 有日志模型基础，但没有前端日志查询/上报业务 API | 补齐 305 统一路由、`LedgerLog` 落库、协议 hash/chainHash 证据、ACK、幂等和审计 | 新增日志列表和批量上报 API | 后端已就绪，页面需增加列表和上报动作 |
| 32 | 下级平台文件上传 | 文件上传、列表、删除、上报业务 API 和页面调用已经存在，部侧文件协议链路不完整 | 补齐 306 文件元数据处理、文件记录关联、加密分片 ACK、完整性校验、幂等和审计 | 新增文件元数据与文件通道协议闭环；**新增前端 API：无** | 可复用文件页面；需区分 OSS 上传成功与部侧文件上报成功 |

按前端工作量归类：

- **本 feature 针对原 10 个接口新增前端 REST API：7 个。** 工单 4 个、任务上报 1 个、平台日志 2 个。
- **之前已有业务 API，可复用联调：接口 7、8、15、29、30、32。** 其中 7/8 的“请求/响应”按钮还没有接已有 payload API。
- **之前部分具备：接口 24。** 现有设备列表可以观察 `req_act`，但缺少指令历史和详情。
- **后端业务 API 已交付、前端页面待接入：接口 5、6、8、31。** 不能把“页面未接入”写成“后端 URL 缺失”。
- `master` 中晚于 `3883689` 的设备管理提交对接口 15、29、30、32 的页面出站链路有继续完善；这些后续修改不计入当前 feature 的新增范围。

## 4. 环境、鉴权与通用响应

### 4.1 基础地址

前端 Axios 的 `baseURL` 来自 `VITE_APP_BASE_API`。本文后续 URL 均按 `/api` 为后端基础路径书写。

测试环境示例：

```text
VITE_APP_BASE_API=/vul-api
浏览器请求 /vul-api/tasks
网关转发到后端 /api/tasks
```

实际转发规则以测试环境网关配置为准。后端 Swagger 开启时访问：

```text
http://<backend-host>/api/docs
http://<backend-host>/api/openapi.json
```

### 4.2 鉴权

前端统一从本地存储读取 token，并发送：

```http
Authorization: Bearer <token>
```

HTTP `401` 会清理登录信息并跳转门户登录页；`403` 表示当前用户没有操作权限。

### 4.3 普通响应

```json
{
  "code": 200,
  "msg": "success",
  "data": {}
}
```

分页响应：

```json
{
  "code": 200,
  "msg": "success",
  "data": {
    "items": [],
    "total": 0,
    "page_no": 1,
    "page_size": 20
  }
}
```

前端应同时判断 HTTP 状态和业务字段 `code`，不能只以 HTTP `200` 判断业务成功。

### 4.4 部侧协议入口边界

[第 1 节联调 URL 清单](#1-联调-url-清单)中的 10 个入口用于部侧、Apifox 或协议模拟器，不是页面业务 API。前端不得向这些入口提交页面表单，也不需要理解 `reqMsgCnt`、`rspMsgCnt` 或 `X-Enc-*` 请求头。

## 5. 页面闭环总流程

```text
Apifox/部侧模拟器
  -> POST /api/ministry/receive
  -> 后端解密、路由、落库并返回 ACK
  -> 前端通过普通 REST API 查询业务数据
  -> 用户在页面查看或处置
  -> 后端更新业务状态并按协议需要发起出站调用
  -> 前端刷新状态和结果
```

联调时至少保留四类证据：部侧模拟请求、协议 ACK、前端业务 API 响应、页面截图或操作结果。

## 6. 接口 5/6：产品漏洞工单

### 6.1 当前后端能力

接口 5 请求能够创建本地 `WorkOrder`，保存工单参数和原始请求；接口 6 能按关联 `orderID` 找到工单，更新为完成状态并写入处理结果、成功漏洞数和响应报文。

对应协议证据：

- [接口 5 输入](requests/prod_vul_workorder_5_request.json)
- [接口 5 输出](responses/prod_vul_workorder_5_request.json)
- [接口 6 输入](requests/prod_vul_workorder_6_callback.json)
- [接口 6 输出](responses/prod_vul_workorder_6_callback.json)

### 6.2 当前后端业务契约

后端已经提供以下 URL。`WorkOrderInstruction.vue` 和 `WorkOrderVulnDisposal.vue` 仍使用页面内 `mockList`，前端需要改为调用这些真实接口。

| Method | Path | 页面用途 |
| --- | --- | --- |
| `GET` | `/api/work-orders` | 分页读取工单列表 |
| `GET` | `/api/work-orders/{id}` | 一次返回工单、关联漏洞和已保存处置结果 |
| `PUT` | `/api/work-orders/{id}` | 一次保存工单及关联漏洞的处置编辑结果 |
| `POST` | `/api/work-orders/{id}/report` | 处置确认后组装并回传接口6 |

列表支持 `order_id`、`order_sub_type`、`priority`、`status`、`handle_method`、`page` 和 `page_size` 查询参数。详情返回 `id`、`order_id`、`order_sub_type`、`priority`、`handle_method`、`proc_time`、`status`、`dispatch_time`、`report_time` 和关联漏洞；字段命名以后端 OpenAPI 模型为准。

### 6.4 验收步骤

1. 使用 [接口 5 输入](requests/prod_vul_workorder_5_request.json) 模拟下发。
2. 协议入口返回 `statusCode=0`。
3. 工单列表出现同一 `orderID`，状态为待处理。
4. 打开详情，字段与接口 5 明文业务参数一致。
5. 提交处置或模拟接口 6 回传。
6. 刷新详情，状态、处理结果、成功漏洞数和响应参数同步更新。

前端改用上述真实 API 后，才能宣称页面闭环通过；当前后端本地系统测试已经覆盖协议、数据库和上报链路。

## 7. 接口 7/8：产品漏洞预警任务

### 7.1 已存在接口

| Method | Path | 页面用途 | 前端状态 |
| --- | --- | --- | --- |
| `GET` | `/api/tasks` | 任务分页列表 | 已调用 |
| `GET` | `/api/tasks/{task_id}` | 任务详情 | 已调用 |
| `PUT` | `/api/tasks/{task_id}` | 部分更新任务 | 后端已存在，当前页面未统一封装 |
| `GET` | `/api/tasks/{task_id}/request-payload` | 查看原始请求参数 | 后端已存在，按钮未调用 |
| `GET` | `/api/tasks/{task_id}/response-payload` | 查看回调/响应参数 | 后端已存在，按钮未调用 |
| `POST` | `/api/tasks/{task_id}/report` | 根据已保存处置结果回传接口8 | 本 feature 新增，页面待调用 |
| `GET` | `/api/tasks/{task_id}/associated-product-vuls` | 关联产品漏洞列表 | 已调用 |
| `POST` | `/api/tasks/{task_id}/associate/product-vul` | 关联产品漏洞 | 已调用 |
| `DELETE` | `/api/tasks/{task_id}/associate/product-vul/{vul_id}` | 解除产品漏洞关联 | 已调用 |

### 7.2 列表查询参数

| 字段 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `order_id` | string | 否 | 指令 ID，模糊查询 |
| `tsk_priority` | string | 否 | 任务优先级 |
| `order_sub_type` | string | 否 | 任务子类型 |
| `tsk_scn` | string | 否 | 任务场景 |
| `task_source` | string | 否 | 任务来源 |
| `reported` | boolean | 否 | 是否已上报 |
| `status` | string | 否 | 上报状态 |
| `proc_method` | string | 否 | 处置方式 |
| `dispatch_time_start/end` | string | 否 | 下发时间范围，ISO 时间 |
| `report_time_start/end` | string | 否 | 上报时间范围，ISO 时间 |
| `page` | integer | 否 | 默认 1 |
| `page_size` | integer | 否 | 默认 20，最大 500 |

请求示例：

```http
GET /api/tasks?order_id=2-7-&order_sub_type=7&page=1&page_size=20
Authorization: Bearer <token>
```

### 7.3 请求/响应按钮补接方式

前端 API 模块增加两个调用，并让现有“请求”“响应”按钮打开 JSON 查看弹窗：

```javascript
export function getTaskRequestPayload(taskId) {
  return request.get(`/tasks/${taskId}/request-payload`)
}

export function getTaskResponsePayload(taskId) {
  return request.get(`/tasks/${taskId}/response-payload`)
}
```

空数据不是网络错误。后端会返回 `code=200`，并通过 `msg` 表示“未记录请求参数”或“未记录响应参数”，前端应显示空态。

### 7.4 验收步骤

1. 使用 [接口 7 输入](requests/warning_task_7_request.json) 模拟下发。
2. 任务列表按 `orderID` 查询到记录。
3. 打开详情，核对优先级、任务场景、处置方式和下发时间。
4. 点击“请求”，显示保存的接口 7 业务参数。
5. 使用 [接口 8 输入](requests/warning_task_8_callback.json) 模拟回调。
6. 刷新列表和详情，核对处理指示、处理数量、异常原因、日志数量及响应参数。

## 8. 接口 15：策略协商

### 8.1 已存在接口

| Method | Path | 说明 |
| --- | --- | --- |
| `GET` | `/api/miit-report/device-management/policy` | 读取当前策略 |
| `POST` | `/api/miit-report/device-management/policy` | 保存策略并向部侧发起协商 |
| `GET` | `/api/miit-report/device-management/policy/history` | 分页查询协商历史 |

POST 请求体：

```json
{
  "perd_type": 1,
  "syc_perd": 24,
  "syc_num": 100,
  "rept_perd": 12,
  "rept_num": 100
}
```

| 字段 | 类型 | 说明 |
| --- | --- | --- |
| `perd_type` | integer | 协商业务类型，以 Swagger 枚举为准 |
| `syc_perd` | integer | 同步周期，范围 0-7200 |
| `syc_num` | integer | 每周期同步数量上限 |
| `rept_perd` | integer | 上报周期，范围 0-3600 |
| `rept_num` | integer | 每周期上报数量上限 |

前置条件：平台设备信息已保存并注册，且后端已配置可访问的部侧上游地址与加密参数。POST 返回成功后，再通过历史接口核对 `order_id` 和协商时间。

对应协议证据：[接口 15 输入](requests/policy_302.json)、[接口 15 输出](responses/policy_302.json)。

## 9. 接口 24：平台安全设备指令注册

### 9.1 当前能力

接口 24 通过部侧协议入口接收 `dataSubType=309`。后端按 `engHash` 查找检测工具，校验 `reqAct`，找到设备后更新检测工具的 `req_act` 字段；找不到设备时返回业务结果 `device not found`。

现有前端安全设备页面可以通过以下接口查询设备状态：

```http
GET /api/detection-tools/registered-search
```

但前端现有主动操作：

```http
POST /api/ministry/register/security-device
```

对应的是接口 23/308 的安全设备注册或注销，不是接口 24/309。前端不能把这个按钮标成接口 24。

### 9.2 页面联调方式

1. 确认测试设备已经存在，并记录 `device_hash`。
2. 将 [接口 24 输入](requests/device_cmd_309.json) 中的 `engHash` 改为该设备 hash 后模拟下发。
3. 协议 ACK 返回成功。
4. 刷新安全设备列表，核对目标设备的 `req_act` 已更新。

当前没有安全设备指令历史列表、详情或单独的处理结果查询 API。若验收要求展示每次部侧指令，需要另行增加指令记录模型和业务查询接口；本 feature 当前只能证明设备状态更新和协议 ACK。

## 10. 接口 29：下级平台事件

### 10.1 已存在接口

| Method | Path | 页面用途 |
| --- | --- | --- |
| `POST` | `/api/miit-report/device-management/platform-event` | 创建并上报平台事件 |
| `GET` | `/api/miit-report/device-management/platform-events` | 分页查询平台事件 |

POST 请求体：

```json
{
  "dev_hash": "<已注册平台设备 hash>",
  "event_id": 1,
  "event_source": "local-platform",
  "event_description": "local integration event",
  "event_args": "{}"
}
```

创建接口会同步调用上游。上游失败时返回 `code=500`，前端应保留表单内容并展示失败信息，不应提示“已上报”。

列表支持 `order_id`、`event_type`、`start_time`、`end_time`、`page`、`page_size`。对应协议证据：[接口 29 输入](requests/platform_event_303.json)、[接口 29 输出](responses/platform_event_303.json)。

## 11. 接口 30：下级平台状态

### 11.1 已存在接口

| Method | Path | 页面用途 |
| --- | --- | --- |
| `GET` | `/api/miit-report/device-management/monitor-data` | 读取监控数据和最后上报时间 |
| `POST` | `/api/miit-report/device-management/monitor-data?is_report=0` | 仅保存监控数据 |
| `POST` | `/api/miit-report/device-management/monitor-data?is_report=1` | 保存并向部侧上报状态 |

请求体结构：

```json
{
  "monitor_data": {
    "device_status": 1,
    "cpu_info": 30.5,
    "cf_card_info": 20,
    "flow_info": 1024,
    "device_type": "vul-platform",
    "memory_info": 45.5,
    "disk_info": 60,
    "other_info": "local integration"
  },
  "interface_flows": [
    {
      "nic_name": "eth0",
      "avg_rx_packets": 10,
      "avg_tx_packets": 8,
      "stat_time_period": "2026-07-11T10:00:00/2026-07-11T10:05:00",
      "interval_rx_bytes": 1000,
      "interval_tx_bytes": 800,
      "interval_rx_packets": 50,
      "interval_tx_packets": 40,
      "avg_rx_bits": 1600,
      "avg_tx_bits": 1280
    }
  ]
}
```

`is_report=1` 前必须先保存平台设备信息；接口会使用第一条 `interface_flows` 组装上报数据，因此页面提交上报时至少需要一条网卡流量记录。

对应协议证据：[接口 30 输入](requests/platform_status_304.json)、[接口 30 输出](responses/platform_status_304.json)。

## 12. 接口 31：下级平台日志

接口 31 的 `dataSubType=305` 协议处理、`LedgerLog` 落库和前端业务 API 均已提供：

| Method | Path | 页面用途 |
| --- | --- | --- |
| `GET` | `/api/miit-report/device-management/platform-logs` | 分页读取，可选 `log_id`、`order_id`、`log_type`、`page`、`page_size` |
| `POST` | `/api/miit-report/device-management/platform-logs/report` | 传入日志 ID 列表和上报备注，批量发送接口31 |

已入账日志不提供通用编辑接口。前端需要增加列表和批量上报动作。

对应协议证据：[接口 31 输入](requests/platform_log_305.json)、[接口 31 输出](responses/platform_log_305.json)。

## 13. 接口 32：下级平台文件

### 13.1 已存在接口

| Method | Path | 说明 |
| --- | --- | --- |
| `GET` | `/api/miit-report/device-management/report-files` | 文件记录分页查询 |
| `POST` | `/api/miit-report/device-management/report-files/upload` | `multipart/form-data` 上传文件到 OSS |
| `DELETE` | `/api/miit-report/device-management/report-files/{id}` | 删除文件记录 |
| `POST` | `/api/miit-report/device-management/report-files/{id}/report` | 压缩并通过部侧文件通道上报 |

上传表单：

| 字段 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `file` | file | 是 | 要上传的文件 |
| `svc_type` | integer | 是 | 文件业务类型，以 Swagger 枚举为准 |
| `reserved` | string | 否 | 扩展字段 |
| `data_type` | `json`/`xml`/`txt`/`file` | 否 | 协议数据类型；省略时由扩展名推导 |
| `object_id` | string | 条件必填 | 关联对象 ID；靶标部署场景必须为 `2-306-orderID` |

条件规则：

- `svc_type=-1`：`reserved` 必填；仅 `reserved=bsxx` 时 `object_id` 必填且必须为 `2-306-19位序列`。
- `svc_type=1、3、4、5、6、8、9、11、12、13`：`object_id` 必填，`reserved` 必须为空。
- `svc_type=2、7、10`：`object_id` 可省略，`reserved` 必须为空。
- `data_type` 省略时按扩展名推导；显式填写时必须与扩展名一致。文件名最长255字符。
- 单文件默认上限100 MiB，由 `MINISTRY_FILE_MAX_EXTRACTED_ENTRY_BYTES` 配置；超限在持久化前返回 HTTP 413。

前端必须使用 `FormData`，不能发送 JSON。上报成功后刷新列表，核对 `order_id`、`report_time` 和上报人。

接口 32 包含文件元数据协议和真实文件通道两个层次。页面文件上传成功只证明 OSS 入库；只有 `/{id}/report` 成功并产生部侧 `order_id`，才能说明文件上报链路执行成功。

对应协议证据：[接口 32 输入](requests/platform_file_306.json)、[接口 32 输出](responses/platform_file_306.json)。

## 14. 前端实施顺序

| 优先级 | 工作 | 原因 |
| --- | --- | --- |
| P0 | 接入接口 5/6 的工单业务 REST API，替换工单页面 mock | 后端已提供完整 URL，页面尚未调用 |
| P0 | 接入接口 31 的日志列表和批量上报 API | 后端已提供完整 URL，页面尚未调用 |
| P1 | 接通任务“请求”“响应”和接口8上报按钮 | 后端接口已存在，前端改动较小 |
| P1 | 明确接口 24 是否只验收设备状态更新，还是必须展示指令历史 | 决定是否需要新增模型和 API |
| P2 | 在测试环境复测接口 15、29、30、32 的真实上游失败提示和成功状态 | 页面和业务 API 已具备基础调用链 |

## 15. 联调验收清单

- 后端测试环境使用上述交付分支的最终提交，并与 [EVIDENCE](../EVIDENCE.md) 中的验证版本一致，且已应用该 feature 所需 SQL。
- 前端 `VITE_APP_BASE_API` 指向该后端实例。
- 登录 token 可正常访问 `/api/tasks` 和设备管理 API。
- 部侧模拟报文使用本包 `requests/` 输入，协议结果与 `responses/` 对照。
- 页面显示的数据来自真实 REST API，不再来自组件内 `mockList`。
- 页面状态、业务数据库状态和协议 ACK/回调状态三者一致。
- 上游不可达时，页面明确显示失败，不把本地保存描述为部侧成功。
- 文件场景区分“上传到 OSS”和“上报到部侧”。
- 接口 23 的安全设备注册按钮不冒充接口 24。
- 验收结论区分本地模拟、测试环境前后端联调和生产部侧联调。

## 16. 相关交付件

- [本地接口模拟测试报告](REPORT.md)
- [运维接口说明](OPS_INTERFACE_GUIDE.md)
- [测试执行结果](run-results.md)
- [部侧协议解析文档](docs/基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md)
- [Apifox 历史回放线](historical-apifox-replay/README.md)
