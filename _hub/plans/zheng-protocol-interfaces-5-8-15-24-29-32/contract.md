# 契约 - zheng-protocol-interfaces-5-8-15-24-29-32

## 数据结构

| 结构 | 所属接口 | 必要字段 | 说明 |
|---|---:|---|---|
| `ProdVulWorkOrderRequest` | 5 | `orderType=1`、`orderSubType=11/12`、`vulRange`、`vulTktReqParams`、`procTime` | 产品漏洞排查/修复验证工单请求 |
| `ProdVulWorkOrderResponse` | 6 | `orderType=1`、`orderSubType=21/22`、`vulTktRspParams.tktResult`、`dstVulStat`、`sucVulNum` | 产品漏洞工单回传 |
| `WarningTaskRequest` | 7 | `orderType=2`、`orderSubType=101`、任务范围、资产/目标、`procTime` | 产品漏洞预警任务下发 |
| `WarningTaskCallback` | 8 | `orderType=2`、`orderSubType=101`、结果统计、失败原因、日志数量 | 产品漏洞预警任务结果回调 |
| `PolicyNegotiation` | 15 | `dataType=2`、`dataSubType=302`、`polyReqParams` 或兼容 `policyReqParams` | 策略协商请求/响应，需输出 agreed 参数 |
| `SecurityDeviceCommand` | 24 | `dataType=2`、`dataSubType=309`、`registerReqParams`、`engHash`/`devHash`、指令动作 | 最小指令注册，不等于完整设备管理 |
| `PlatformEvent` | 29 | `dataType=2`、`dataSubType=303`、`eventInfoReqParams` | 平台事件证据 |
| `DeviceStatus` | 30 | `dataType=2`、`dataSubType=304`、`devInfoReqParams` | 平台状态证据 |
| `LedgerLog` | 31 | `dataType=2`、`dataSubType=305`、`logInfoReqParams.logInfo`、`dataFileID`、`hash/chainHash` | 台账日志证据，支持文件型日志 |
| `FileTransferRecord` | 32/33 | `dataType=2`、`dataSubType=306`、`data.fileInfoLst`、`fileChunk` | 业务文件元数据与文件通道分片记录 |

## Service 接口

| 接口 | Provider | Consumer | Request / Response | 兼容性 |
|---|---|---|---|---|
| `POST /api/ministry/receive` | `vul` | `cheng-mock-suite`、部侧平台 | 接收加密 envelope，解密后按 `orderType/orderSubType` 或 `dataType/dataSubType` 分发，返回 `rspMsgCnt` envelope | backward，复用 gate 的 envelope 与加密头 |
| `POST /api/ministry/file` | `vul` | `cheng-mock-suite`、部侧平台 | 接收文件 metadata + `fileChunk`，记录/合并/回执 | backward，复用 gate 的 `X-Enc-Auth-Tag-File` |
| `protocol-ministry-platform send cases` | `cheng-mock-suite` | `vul` | 发送接口5/7/15/24/29/30/31/32样例到后端，记录 response | backward，新增 case 不破坏旧 case |
| `protocol-ministry-platform receive cases` | `cheng-mock-suite` | `vul` | 接收接口6/8/29/30/31/32可能的省侧出站 payload，记录 evidence | backward |
| `ministry protocol acceptance suites` | `cheng-acceptance-tests` | `vul`、`cheng-mock-suite` | collect 默认通过；live/backend 依赖用例显式 marker | backward |

## Events / Messages

无 MQ 或异步消息契约。若实现阶段需要后台任务，只允许使用现有任务调度机制，并在 `ops.md` 记录。

## 共享字段

| 字段 | Object | Producer | Consumer | 默认行为 |
|---|---|---|---|---|
| `orderID` | outer envelope | 部侧或省侧 | dispatcher、audit、业务服务 | 幂等键，回传沿用原 19 位随机段 |
| `rspMsgCnt` | response envelope | dispatcher | 部侧/mock | 只由 dispatcher 加密一次 |
| `orderType/orderSubType` | workorder/task payload | 部侧或省侧 | registry、handlers | 工单/任务类分发字段 |
| `dataType/dataSubType` | data-transfer payload | 部侧或省侧 | registry、`RegisterHandler` | 数据类分发字段 |
| `polyReqParams` / `policyReqParams` | interface 15 | 部侧 | `DataTransferService` | implementation 需 dual-read，合同固定规范字段 |
| `registerReqParams` | interface 24 | 部侧 | `DataTransferService` | 缺少 hash 时返回明确错误 |
| `data.fileInfoLst` | interfaces 31/32/33 | 业务服务 | file service、mock | 与 `FileTransferRecord` 形成可追踪关系 |
| `hash/chainHash` | interface 31 | 省侧 | ledger log service、mock | 按规范排序或明确本地重算策略 |

## 兼容性备注

- 新字段：如需补充业务状态字段，优先放在现有 JSON/扩展字段；需要 DDL 时同步 `backend/sql/vul.sql`。
- Dual-read / dual-write：接口15 兼容历史 `policyReqParams`，同时支持规范字段；接口24 兼容 `devHash` 和 `engHash`。
- Versioning：不新增 URL 版本，使用合同测试和 mock fixture 固定行为。
- 所有 service 升级前的行为：未知 subtype 继续返回明确错误；已有 gate receive/file 合同不能回退。
