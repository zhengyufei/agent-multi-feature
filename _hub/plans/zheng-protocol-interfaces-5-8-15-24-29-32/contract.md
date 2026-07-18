# 契约 - zheng-protocol-interfaces-5-8-15-24-29-32

## 数据结构

| 结构 | 所属接口 | 必要字段 | 说明 |
|---|---:|---|---|
| `ProdVulWorkOrderRequest` | 5 | `orderType=1`、`orderSubType=11/12`、`vulRange`、`vulTktReqParams`、`procTime` | 产品漏洞排查/修复验证工单请求 |
| `ProductVulVerifyWorkOrderReplyRequest` | 6 | `orderType=1`、`orderSubType=21/22`、`vulIdLst.vulNum/idLst`、`vulTktRspParams.srcTktRole/srcTktProcer/srcTktProcerDept/dstTktRole/prcVulNum/dstVulStat/sucVulNum/tktResult` | 产品漏洞工单回传；数值字段必须为 JSON integer，固定状态槽必须为11项，禁止数字字符串、布尔值和额外字段 |
| `WarningTaskRequest` | 7 | `orderType=2`、`orderSubType=101`、任务范围、资产/目标、`procTime` | 产品漏洞预警任务下发 |
| `WarningTaskCallback` | 8 | `orderType=2`、`orderSubType=101`、结果统计、失败原因、日志数量 | 产品漏洞预警任务结果回调 |
| `PolicyNegotiation` | 15 | `dataType=2`、`dataSubType=302`、`polyReqParams` 或兼容 `policyReqParams` | 策略协商请求/响应，需输出 agreed 参数 |
| `SecurityDeviceCommand` | 24 | `dataType=2`、`dataSubType=309`、`registerReqParams`、`engHash`/`devHash`、指令动作 | 最小指令注册，不等于完整设备管理 |
| `PlatformEvent` | 29 | `dataType=2`、`dataSubType=303`、`eventInfoReqParams` | 平台事件证据 |
| `DeviceStatus` | 30 | `dataType=2`、`dataSubType=304`、`devInfoReqParams` | 平台状态证据 |
| `LedgerLog` | 31 | `dataType=2`、`dataSubType=305`、`logInfoReqParams.logInfo`、`dataFileID`、`hash/chainHash` | 台账日志证据，支持文件型日志 |
| `FileTransferRecord` | 32/33 | `dataType=2`、`dataSubType=306`、`data.fileInfoLst`、`fileChunk` | 业务文件元数据与文件通道分片记录 |
| `SystemVulWorkOrderRequest/Response` | 3/4 | `orderType=1`、请求 subtype `31..34`、回传映射 `31->41`、`32->42`、`33->43`、`34->44`、`vulInfoRange`、可选 `pwDictRange` | 系统漏洞工单下发、处置和结果回传 |
| `ProductVulUploadTask` | 11 | `orderType=2`、`orderSubType=104`、上传周期/时段和文件信息 | 产品漏洞文件上传任务与回执 |
| `PasswordDictUploadTask` | 12 | `orderType=2`、`orderSubType=105`、口令字典文件信息 | 口令字典文件上传任务与回执 |
| `TestDataInteraction` | 17/18/19/21/22 | `dataType=2`、`dataSubType=307`、`tstType=1/2/3/5/6`、文件清单或查询范围 | 部侧文件导入、条件查询、冻结制品和文件上报 |
| `SituationStatistics` | 26 | `dataType=1`、`dataSubType=202`、统计上下文和时间范围 | 态势统计快照上报 |
| `SystemVulStatistics` | 27 | `dataType=1`、`dataSubType=203`、统计上下文和时间范围 | 系统漏洞统计快照上报 |

## Service 接口

| 接口 | Provider | Consumer | Request / Response | 兼容性 |
|---|---|---|---|---|
| `POST /api/ministry/receive` | `vul` | `cheng-mock-suite`、部侧平台 | 接收加密 envelope，解密后按 `orderType/orderSubType` 或 `dataType/dataSubType` 分发，返回 `rspMsgCnt` envelope | backward，复用 gate 的 envelope 与加密头 |
| `POST /api/ministry/file` | `vul` | `cheng-mock-suite`、部侧平台 | 接收文件 metadata + `fileChunk`，记录/合并/回执 | backward，复用 gate 的 `X-Enc-Auth-Tag-File` |
| `protocol-ministry-platform send cases` | `cheng-mock-suite` | `vul` | 发送接口3/5/7/15/17/18/19/21/22/24等部到省样例到后端，记录 response | backward，新增 case 不破坏旧 case |
| `protocol-ministry-platform receive cases` | `cheng-mock-suite` | `vul` | 接收接口4/6/8/11/12/19/21/22/26/27/29/30/31/32等省到部 payload，记录 evidence | backward |
| `ministry protocol acceptance suites` | `cheng-acceptance-tests` | `vul`、`cheng-mock-suite` | collect 默认通过；live/backend 依赖用例显式 marker | backward |

追加接口继续复用以上两个协议入口，不新增部侧 URL。接口3/4前端复用 `/api/work-orders` 资源；接口11/12复用 `/api/tasks` 上传任务资源；接口17-22使用测试数据交互资源；接口26/27使用统计报告资源。前后端业务 URL、必填字段和完整 Request/Response 统一见 [URL_REQUEST_RESPONSE.md](verify/frontend-business-api/URL_REQUEST_RESPONSE.md)；部侧协议方向、配置和部署步骤见 [OPS_INTERFACE_GUIDE.md](verify/local-mock-interface-report/OPS_INTERFACE_GUIDE.md)。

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
| `hash/chainHash` | interface 31 | 省侧 | ledger log service、mock | 入站值校验后保存为非权威协议断言；本地权威链在 PostgreSQL advisory lock 下串行重算 |

## 兼容性备注

- 新字段：如需补充业务状态字段，优先放在现有 JSON/扩展字段；需要 DDL 时同步 `backend/sql/vul.sql`。
- Dual-read / dual-write：接口15 兼容历史 `policyReqParams`，同时支持规范字段；接口24 兼容 `devHash` 和 `engHash`。
- Versioning：不新增 URL 版本，使用合同测试和 mock fixture 固定行为。
- 所有 service 升级前的行为：未知 subtype 继续返回明确错误；已有 gate receive/file 合同不能回退。
