# 设计 - zheng-protocol-interfaces-5-8-15-24-29-32

## 摘要

本 feature 是一个聚合型协议闭环，不是完整设备管理或完整漏洞管理大重构。原范围包括接口5/6/7/8、15/24、29/30/31/32；本次在同一条部侧协议主线上追加接口3/4、11/12、17/18/19/21/22、26/27。所有业务实现必须走 `gate-ministry-entry-contract` 已修好的 `/api/ministry/receive`、`/api/ministry/file`、响应加密和 `ministry_message_audit`。

追加范围分为两条业务链：接口3/4完成系统漏洞工单下发、页面处置和结果回传；接口11/12完成产品漏洞与口令字典文件上报。接口17/18/19/21/22完成 `dataSubType=307` 五类测试数据交互；接口26/27完成态势和系统漏洞统计快照上报。每条链均同时提供部侧 mock、验收测试、前端资源接口和本地 PostgreSQL 系统证据。

## 规则 / 流程

### 1. Baseline and contract first

先不写业务实现，先记录当前行为：

- `/api/ministry/receive` 对接口5/6相关 `orderType=1` 工单 subtype 的路由状态。
- `/api/ministry/receive` 对接口7/8 `orderType=2, orderSubType=101` 的路由状态。
- `/api/ministry/receive` 对 302/303/304/305/306/309 的 route、ACK、落库、审计状态。
- `/api/ministry/file` 对接口32/33文件关联的已有能力。

随后补合同测试。合同测试必须先暴露当前缺口，再进入实现。

### 2. 接口5/6：产品漏洞工单

接口号不是 subtype。产品漏洞工单请求使用 `orderType=1`、`orderSubType=11/12`，回传使用 `orderType=1`、`orderSubType=21/22`；最终 registry 已显式注册 `11/12/21/22`，并由路由、未知 subtype 和回归测试固定。最小闭环：

- 接收产品漏洞工单请求，保留 `vulRange`、`vulTktReqParams`、`procTime`、outer envelope。
- 写入或更新本地 `WorkOrder`/统一任务表示，状态为 pending/processing。
- 支持产品漏洞工单回传，更新 `vulTktRspParams` 中的 `tktResult`、`dstVulStat`、`sucVulNum`、说明字段。
- 对缺少 `vulRange`、缺少 `vulTktReqParams`、非法 `orderSubType` 返回明确错误，不走 fallback ACK。

### 3. 接口7/8：产品漏洞预警任务

接口7/8 使用 `orderType=2, orderSubType=101`。最小闭环：

- 接收预警任务，保存任务范围、资产/目标字段、处理时间、outer envelope。
- 使用当前 `Task`/`DetectionTask` 相关模型做最小状态记录；不强制真实扫描器执行。
- 支持回调结果入库或生成回调 payload 证据，回调 `orderID` 复用原任务的 19 位随机段。
- 若扫描器不可用，提供 deterministic fixture 结果并在 evidence 中标注降级策略。

### 4. 接口15/24：策略协商与安全设备指令

接口15 对应 `dataType=2,dataSubType=302`。最终实现以 `polyReqParams` 为规范字段，同时 dual-read 兼容历史 `policyReqParams`；合同测试固定两种输入及 agreed 参数响应。协商规则最小化为：

- 请求周期不得小于本地最小周期。
- 请求数量不得大于本地最大数量。
- 不符合时返回平台调整后的 agreed 参数，而不是无条件接受。

接口24 对应 `dataType=2,dataSubType=309`。它不是完整设备管理，本期只做指令注册必需能力：

- 读取 `registerReqParams`/设备 hash/指令动作。
- 关联 `DetectionTool`，保留 `engHash`、设备类型、指令动作、处理结果。
- 响应包含规范成功/失败结果；缺设备 hash 或未知设备时返回明确错误或可解释降级。

### 5. 接口29/30/31/32：运行证据链

接口29-32 在规范里是“下级平台上报”，容易和当前 inbound receive 测试路径混淆。本 feature 采用两个验收层：

- Backend contract 层：`/api/ministry/receive` 能解析、验证、落库并返回规范 ACK，用于本地合同和 mock 回放。
- 联调 evidence 层：`cheng-mock-suite` 支持省侧向部侧 mock 发送或记录这些 payload，证明出站形态可以被部侧 mock 接收。

接口31要求入站 `hash`/`chainHash` 为64位十六进制字符串，并分别保存为 `protocol_hash`/`protocol_chain_hash` 非权威协议断言。本地 ledger `hash/chainHash` 为权威值，在 PostgreSQL transaction advisory lock 下串行读取前序并重算；合同和并发测试固定该行为。

接口32 文件上传必须与接口33文件通道形成追踪关系：业务报文中的 `data.fileInfoLst` 对应 `FileTransferRecord`，真实文件分片通过 `/api/ministry/file` 的 `fileChunk` 和 `X-Enc-Auth-Tag-File` 验证。

## 数据和状态变化

- 数据模型：优先复用 `WorkOrder`、`Task`/`DetectionTask`、`PolicyNegotiation`、`DetectionTool`、`PlatformEvent`、`DeviceStatus`、`LedgerLog`、`FileTransferRecord`、`MinistryMessageAudit`。
- Cache / queue / external state：不新增缓存。真实扫描器、周期调度、外部部侧平台不作为本期硬依赖。
- 状态流转：
  - 工单：received -> processing -> callback_recorded。
  - 任务：received -> queued_or_fixture_ready -> callback_recorded。
  - 策略：requested -> accepted 或 adjusted。
  - 指令：received -> linked_to_detection_tool 或 rejected_with_reason。
  - 运行证据：received/sent -> audited -> file_linked。

## Service 变更

| Service | 变更 | 备注 |
|---|---|---|
| `vul` | 补 unified entry 合同、路由、字段校验、业务落库、前端资源闭环、审计幂等、统计快照和文件通道关联 | 不写完整设备管理 |
| `cheng-mock-suite` | 覆盖原接口及追加接口3/4、11/12、17/18/19/21/22、26/27的 fixtures、runner cases 和 evidence | 覆盖 send_to_backend 和必要 receive_from_backend |
| `cheng-acceptance-tests` | 增加郑宇飞协议接口 suite，默认 collect，依赖后端/DB 的用例显式标记 | 不阻塞默认骨架 |

## 决策

- D1：追加需求纳入 `dataSubType=307` 的 `tstType=1/2/3/5/6`；`tstType=4`（原接口20）不在本次追加清单内。
- D2：接口24 只做协议指令最小闭环，不做完整设备管理产品模块。
- D3：29-32 同时保留 inbound contract 验证和 outbound mock evidence，避免方向争议。
- D4：优先合同测试和 mock evidence，再做业务实现。
- D5：接口17/18为部侧下发文件导入，接口19/21/22为部侧查询后生成冻结制品并通过共享文件通道上报；接口26/27使用事务快照、租约和 fencing token 防止并发重复上报。

必要时把后续新增决策记录到 `decisions/`。

## 风险和回滚

- 风险：接口5/6产品漏洞工单 subtype 与接口号混淆；接口15字段名 `policyReqParams`/`polyReqParams` 不一致；接口31链式 hash 排序和文件型日志边界不清；接口32文件元数据和真实分片记录脱节。
- 回滚：所有改动限定在本 feature worktree；业务 schema 若需要变更，必须通过 `backend/sql/vul.sql` 单点记录，回滚时撤销该 SQL 和对应模型字段。

## Gate 清单

- [x] 与 `proposal.md` 一致
- [x] 跨 service 契约已反映到 `contract.md`
- [x] Runtime/config/deployment 变更已反映到 `ops.md`
- [x] 任务已列入 `tasks.md`
