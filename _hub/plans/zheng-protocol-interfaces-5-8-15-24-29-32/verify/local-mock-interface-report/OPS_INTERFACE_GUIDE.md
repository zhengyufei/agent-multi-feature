# 运维接口说明

本文档面向运维联调/上线核对，范围只包含本次开发接口和本次本地复测覆盖接口。完整测试结论见 [REPORT.md](REPORT.md)，测试命令结果见 [run-results.md](run-results.md)。对方提供的 Apifox 历史指令数据见 [historical-apifox-replay](historical-apifox-replay/README.md)。

## 1. 交付范围

| 类型 | 接口 | 说明 |
| --- | --- | --- |
| 本次开发交付 | 3-8、11-12、15、17-19、21-22、24、26-27、29-32 | 需要上线验证的完整 feature 目标接口。 |
| 本次复测回归 | 16、20、23、25、28、33 | 共享入口、路由、ACK、文件通道相关，随本次一起做本地回归自证。 |
| 负向保护 | 399 | unknown subtype，本地验证应明确拒绝，避免误入 fallback。 |

前端读取、编辑和上报只使用 [前后端业务 API 交付件](../frontend-business-api/URL_REQUEST_RESPONSE.md) 中的业务 URL；本文件以下 `/api/ministry/*` 和 `UPSTREAM_*` 均为后端与部侧之间的协议通道，不提供给浏览器前端调用。

## 2. 接口入口

### 2.1 普通报文入口

- Method: `POST`
- Path: `/api/ministry/receive`
- 用途: 接收工单、任务、策略、设备、统计、事件、状态、日志、文件元数据等普通部侧报文。
- 外层信封字段:
  - `orderID`: 路由 ID，格式按协议说明为 `一级指令-二级指令-19位随机整数`。
  - `orgCode`: 发送方机构编码。
  - `ispCode`: 运营商编码。
  - `ctxCode`: 上下文编码。
  - `reqMsgCnt`: 加密后的内层报文内容。
- 加密相关请求头:
  - `X-Enc-Key`
  - `X-Enc-Key-G`
  - `X-Enc-Nonce`
  - `X-Enc-Auth-Tag`
- 内层路由字段:
  - 工单/任务类使用 `orderType` + `orderSubType`。
  - 数据传输/统计类使用 `dataType` + `dataSubType`。
  - 内层路由字段必须和 `orderID` 前两段一致。

### 2.2 文件传输入口

- Method: `POST`
- Path: `/api/ministry/file`
- 用途: 接收真实文件分片/文件流。
- 表单文件字段: `fileChunk`
- 普通加密请求头同 `/api/ministry/receive`。
- 额外文件认证头:
  - `X-Enc-Auth-Tag-File`

### 2.3 生产出站配置

| 配置 | 默认路径 | 使用接口 |
| --- | --- | --- |
| `UPSTREAM_BASE_URL` | 无，必须由目标环境提供 | 所有省到部请求的基础地址 |
| `UPSTREAM_ORDER_URL` | `/provinceAPI/provisionOrderMiit` | 4、6、8、11、12 |
| `UPSTREAM_DEVICE_URL` | `/provinceAPI/deviceManagementMiit` | 16、29、30、31及32元数据 |
| `UPSTREAM_FILE_URL` | `/provinceAPI/fileMiit` | 11/12文件、19/21/22导出文件、27文件场景及32文件内容 |
| `UPSTREAM_STAT_URL` | `/provinceAPI/businessStatistics` | 26、27 |

接口32必须先向 `UPSTREAM_FILE_URL` 发送文件内容，成功后再向 `UPSTREAM_DEVICE_URL` 发送 `dataSubType=306` 元数据。接口19/21/22同时存在部到省查询请求和省到部导出文件两个方向，不能只配置接收入站路径。

## 3. 响应格式

所有成功/失败都返回部侧响应信封：

```json
{
  "orderID": "原请求 orderID",
  "statusCode": 0,
  "statusText": "success.",
  "rspMsgCnt": "加密后的内层响应"
}
```

本地自证中：

- `statusCode=0`: 接口 mock/contract 验证通过。
- `statusCode=1`: unknown subtype 399 被明确拒绝，符合负向保护预期。

## 4. 本次开发接口

| 接口 | 路由字段 | 入口 | 覆盖等级 | 请求样例 | 响应样例 | 协议依据 |
| --- | --- | --- | --- | --- | --- | --- |
| 3 系统漏洞工单下发 | `orderType=1, orderSubType=31..34` | `/api/ministry/receive` | L4 closed loop | [request](additional-ministry-interfaces/requests/interface-03-subtype31-request.json) | [response](additional-ministry-interfaces/responses/interface-03-subtype31-response.json) | [追加接口协议](additional-ministry-interfaces/docs/ministry-protocol-v2.2-parsed.md#接口3系统漏洞排查验证修复核验工单请求) |
| 4 系统漏洞工单结果回传 | `orderType=1, orderSubType=41..44` | `UPSTREAM_ORDER_URL` | L4 closed loop | [request](additional-ministry-interfaces/requests/interface-04-subtype41-request.json) | [response](additional-ministry-interfaces/responses/interface-04-subtype41-response.json) | [追加接口协议](additional-ministry-interfaces/docs/ministry-protocol-v2.2-parsed.md#接口4系统漏洞排查验证修复核验工单回传) |
| 5 产品漏洞排查验证/修复验证工单请求 | `orderType=1, orderSubType=11` | `/api/ministry/receive` | L4 closed loop | [request](requests/prod_vul_workorder_5_request.json) | [response](responses/prod_vul_workorder_5_request.json) | [line 169](docs/基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md) |
| 6 产品漏洞排查验证/修复验证工单回传 | `orderType=1, orderSubType=21` | `UPSTREAM_ORDER_URL` | L4 closed loop | [request](requests/prod_vul_workorder_6_callback.json) | [response](responses/prod_vul_workorder_6_callback.json) | [line 180](docs/基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md) |
| 7 产品漏洞预警任务 | `orderType=2, orderSubType=101` | `/api/ministry/receive` | L4 closed loop | [request](requests/warning_task_7_request.json) | [response](responses/warning_task_7_request.json) | [line 191](docs/基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md) |
| 8 预警任务回调 | `orderType=2, orderSubType=101` | `UPSTREAM_ORDER_URL` | L4 closed loop | [request](requests/warning_task_8_callback.json) | [response](responses/warning_task_8_callback.json) | [line 202](docs/基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md) |
| 11 产品漏洞上传任务 | `orderType=2, orderSubType=104` | `UPSTREAM_ORDER_URL`，文件先走 `UPSTREAM_FILE_URL` | L4 closed loop | [request](additional-ministry-interfaces/requests/interface-11-request.json) | [response](additional-ministry-interfaces/responses/interface-11-response.json) | [追加接口协议](additional-ministry-interfaces/docs/ministry-protocol-v2.2-parsed.md#接口11产品漏洞上传任务) |
| 12 口令字典上传任务 | `orderType=2, orderSubType=105` | `UPSTREAM_ORDER_URL`，文件先走 `UPSTREAM_FILE_URL` | L4 closed loop | [request](additional-ministry-interfaces/requests/interface-12-request.json) | [response](additional-ministry-interfaces/responses/interface-12-response.json) | [追加接口协议](additional-ministry-interfaces/docs/ministry-protocol-v2.2-parsed.md#接口12口令字典上传任务) |
| 15 部侧发起策略协商 | `dataType=2, dataSubType=302` | `/api/ministry/receive` | L3 business evidence | [request](requests/policy_302.json) | [response](responses/policy_302.json) | [line 279](docs/基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md) |
| 17 预警资产测试数据下发 | `dataType=2, dataSubType=307, tstType=1` | `/api/ministry/receive`，延迟文件走 `/api/ministry/file` | L4 closed loop | [request](additional-ministry-interfaces/requests/interface-17-request.json) | [response](additional-ministry-interfaces/responses/interface-17-response.json) | [追加接口协议](additional-ministry-interfaces/docs/ministry-protocol-v2.2-parsed.md#接口17测试数据1-预警资产数据下发) |
| 18 VPT系统漏洞定级数据下发 | `dataType=2, dataSubType=307, tstType=2` | `/api/ministry/receive`，延迟文件走 `/api/ministry/file` | L4 closed loop | [request](additional-ministry-interfaces/requests/interface-18-request.json) | [response](additional-ministry-interfaces/responses/interface-18-response.json) | [追加接口协议](additional-ministry-interfaces/docs/ministry-protocol-v2.2-parsed.md#接口18测试数据2-vpt系统漏洞定级数据下发) |
| 19 台账日志查询导出 | `dataType=2, dataSubType=307, tstType=3` | 入站 `/api/ministry/receive`，导出走 `UPSTREAM_FILE_URL` | L4 closed loop | [request](additional-ministry-interfaces/requests/interface-19-request.json) | [response](additional-ministry-interfaces/responses/interface-19-response.json) | [追加接口协议](additional-ministry-interfaces/docs/ministry-protocol-v2.2-parsed.md#接口19测试数据3-漏管台账日志查询请求) |
| 21 系统漏洞查询导出 | `dataType=2, dataSubType=307, tstType=5` | 入站 `/api/ministry/receive`，导出走 `UPSTREAM_FILE_URL` | L4 closed loop | [request](additional-ministry-interfaces/requests/interface-21-request.json) | [response](additional-ministry-interfaces/responses/interface-21-response.json) | [追加接口协议](additional-ministry-interfaces/docs/ministry-protocol-v2.2-parsed.md#接口21测试数据5-系统漏洞查询) |
| 22 系统漏洞组合查询导出 | `dataType=2, dataSubType=307, tstType=6` | 入站 `/api/ministry/receive`，导出走 `UPSTREAM_FILE_URL` | L4 closed loop | [request](additional-ministry-interfaces/requests/interface-22-request.json) | [response](additional-ministry-interfaces/responses/interface-22-response.json) | [追加接口协议](additional-ministry-interfaces/docs/ministry-protocol-v2.2-parsed.md#接口22测试数据6-系统漏洞组合查询) |
| 24 平台安全设备指令注册 | `dataType=2, dataSubType=309` | `/api/ministry/receive` | L3 business evidence | [request](requests/device_cmd_309.json) | [response](responses/device_cmd_309.json) | [line 378](docs/基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md) |
| 26 台账统计表上报 | `dataType=1, dataSubType=202` | `UPSTREAM_STAT_URL` | L4 closed loop | [request](additional-ministry-interfaces/requests/interface-26-ctx0-request.json) | [response](additional-ministry-interfaces/responses/interface-26-ctx0-response.json) | [追加接口协议](additional-ministry-interfaces/docs/ministry-protocol-v2.2-parsed.md#接口26台账统计表上报) |
| 27 系统漏洞表上报 | `dataType=1, dataSubType=203` | `UPSTREAM_STAT_URL`，部分上下文先走 order/file URL | L4 closed loop | [request](additional-ministry-interfaces/requests/interface-27-ctx2-request.json) | [response](additional-ministry-interfaces/responses/interface-27-ctx2-response.json) | [追加接口协议](additional-ministry-interfaces/docs/ministry-protocol-v2.2-parsed.md#接口27系统漏洞表上报常态化上报) |
| 29 下级平台事件上报 | `dataType=2, dataSubType=303` | `UPSTREAM_DEVICE_URL` | L3 business evidence | [request](requests/platform_event_303.json) | [response](responses/platform_event_303.json) | [line 433](docs/基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md) |
| 30 下级平台状态消息上报 | `dataType=2, dataSubType=304` | `UPSTREAM_DEVICE_URL` | L3 business evidence | [request](requests/platform_status_304.json) | [response](responses/platform_status_304.json) | [line 444](docs/基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md) |
| 31 下级平台日志上报 | `dataType=2, dataSubType=305` | `UPSTREAM_DEVICE_URL` | L3 business evidence | [request](requests/platform_log_305.json) | [response](responses/platform_log_305.json) | [line 455](docs/基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md) |
| 32 下级平台文件上传 | `dataType=2, dataSubType=306` | 文件 `UPSTREAM_FILE_URL`，成功后元数据 `UPSTREAM_DEVICE_URL` | L3 business evidence | [request](requests/platform_file_306.json) | [response](responses/platform_file_306.json) | [line 514](docs/基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md) |

## 5. 本次复测回归接口

| 接口 | 路由字段 | 入口 | 覆盖等级 | 请求样例 | 响应样例 | 协议依据 |
| --- | --- | --- | --- | --- | --- | --- |
| 16 下级平台策略协商 | `dataType=2, dataSubType=302` | `UPSTREAM_DEVICE_URL` | L2 ACK | [request](requests/policy_302_interface_16.json) | [response](responses/policy_302_interface_16.json) | [line 290](docs/基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md) |
| 20 测试数据 4 VPT文件下发 | `dataType=2, dataSubType=307, tstType=4` | `/api/ministry/receive` | L2 ACK | [request](requests/test_data_307_tst_type_4.json) | [response](responses/test_data_307_tst_type_4.json) | [line 334](docs/基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md) |
| 23 平台安全设备注册 | `dataType=2, dataSubType=308` | `/api/ministry/receive` | L2 ACK | [request](requests/device_register_308.json) | [response](responses/device_register_308.json) | [line 367](docs/基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md) |
| 25 指令统计表上报 | `dataType=1, dataSubType=201` | `/api/ministry/receive` | L2 ACK | [request](requests/command_stat_201.json) | [response](responses/command_stat_201.json) | [line 389](docs/基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md) |
| 28 下级平台注册 | `dataType=2, dataSubType=301` | `/api/ministry/receive` | L2 ACK | [request](requests/platform_register_301.json) | [response](responses/platform_register_301.json) | [line 422](docs/基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md) |
| 33 文件传输通道 | `orderID=0-0-*` | `/api/ministry/file` | L2 ACK | [request](requests/file_103.json) | [response](responses/file_103.json) | [line 525](docs/基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md) |
| 399 unknown subtype | `dataType=2, dataSubType=399` | `/api/ministry/receive` | L1 route | [request](requests/unknown_subtype_399.json) | [response](responses/unknown_subtype_399.json) | [line 623](docs/基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md) |

## 6. 运维核对清单

1. 确认网关路径可访问：`/api/ministry/receive` 和 `/api/ministry/file`。
2. 确认请求头透传完整：`X-Enc-Key`、`X-Enc-Key-G`、`X-Enc-Nonce`、`X-Enc-Auth-Tag`，文件通道额外确认 `X-Enc-Auth-Tag-File`。
3. 确认 `orderID` 前两段和内层 `orderType/orderSubType` 或 `dataType/dataSubType` 一致。
4. 确认 success 响应符合信封格式，`statusCode=0` 且返回加密后的 `rspMsgCnt`。
5. 确认 unknown subtype 不被 fallback 误接收，本地负向样例期望 `statusCode=1`。
6. 确认 `UPSTREAM_BASE_URL` 与 order/device/file/stat 四类路径均指向目标部侧环境，禁止把本系统 `/api/ministry/receive` 当作生产回传地址。
7. 接口32确认“文件先行、元数据后发”；接口11/12、19/21/22及27文件场景确认文件通道成功后再发送业务报文。

## 7. 说明

- `requests/` 中是本地 mock 明文样例，真实联调时 `reqMsgCnt` 仍需按项目 SM2/SM4 流程加密。
- `responses/` 中是本地 contract/fixture 验证期望响应，不代表生产对端真实回包。
- 本文档和 [REPORT.md](REPORT.md) 一起使用：本文档看接口怎么对，主报告看本地测试结论和证据。
