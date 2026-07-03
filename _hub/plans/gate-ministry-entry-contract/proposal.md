# 提案 - gate-ministry-entry-contract

## 问题 / 动机

- 当前郑宇飞功能列表中的接口类 feature 包括 row55 接口5/6、row56 接口7/8、row58 接口15、row61 接口29/30/31/32、row63 接口24、row74 测试数据交互。
- 这些接口最终都需要通过工信部统一入口或文件入口验收：`/api/ministry/receive`、`/api/ministry/file`。
- 现有后端存在统一入口分发字段、响应加密、签名、fallback、文件入口、contract test 等前置问题。若先做业务接口，容易出现“业务写完但联调不过”。

## 对应功能列表

本 feature 是公共前置 gate，本身不是 `功能列表` 中单独标给郑宇飞的业务行，但支撑以下郑宇飞功能：

| 行号 | 功能 | 本 gate 的关系 |
| --- | --- | --- |
| row55 | 接口5/6 | 提供统一入口合同测试与 envelope 验证 |
| row56 | 接口7/8 | 提供统一入口合同测试与 envelope 验证 |
| row58 | 接口15 | 修正 `dataSubType=302` 分发和响应字段 |
| row61 | 接口29/30/31/32 | 修正 `dataSubType=303/304/305/306` 分发、日志/文件入口基础 |
| row63 | 接口24 | 修正 `dataSubType=309` 分发和响应 envelope |
| row74 | 测试数据交互 | 修正 `dataSubType=307`、`tstType` 合同测试基础 |

## 目标

- 让 `/api/ministry/receive` 能按规范字段稳定分发。
- 让 `/api/ministry/file` 能按规范处理文件入口和响应。
- 统一响应加密、响应头、签名、错误 envelope。
- 建立可复用 contract test 模板，供后续郑宇飞接口 feature 验收。
- 明确 direct API 与 unified entry 的关系：direct API 可保留，但不能替代 unified entry 验收。

## 非目标 / 边界

- 不在本 feature 内完整实现 17-22、5/6、7/8、15、24、29-32 的业务逻辑。
- 不在本 feature 内补系统漏洞事实表、靶标资产、VPT、弱口令等业务闭环。
- 不做完整内部工单运营流程。
- 不处理 row82-85、row92 的历史数据验收。

## 用户或运维影响

- 用户可见变更：正常情况下无页面变化。
- 内部/运维变更：联调入口、加密响应、错误日志、原始报文留痕和 contract test 能力增强。
- 兼容策略：保留现有 direct API；统一入口修复应兼容规范 envelope，不再依赖旧 `/ministry/receive` 路径假设。

## 范围

| 项目 | 详情 |
| --- | --- |
| 类型 | C 基础设施或平台 gate |
| 变更 services | vul |
| API | `POST /api/ministry/receive`、`POST /api/ministry/file` |
| Contract | `MinistryEnvelope`、`MinistryRouting`、`MinistryFileTransfer` |
| Data | 可能新增原始报文/幂等/重放记录；实现阶段按实际决定 |
| 主要风险 | 加密 key 语义、dataSubType 分发、fallback 误路由、文件入口、合同测试样例 |

## 完成标准

- [ ] `/api/ministry/receive` 支持 `orderType/orderSubType` 与 `dataType/dataSubType` 正确分发。
- [ ] 201/202/203、301-309 不会错误 fallback 到 TicketHandler 或其他 handler。
- [ ] unknown subtype 返回明确错误并留痕。
- [ ] 响应只在一个明确层级加密，不出现 service 和 dispatcher 双重加密。
- [ ] `rspMsgCnt`、`X-Enc-Key`、`X-Enc-Key-G`、`X-Enc-Nonce`、`X-Enc-Auth-Tag` 字段语义正确。
- [ ] `/api/ministry/file` 处理 `X-Enc-Key-G`、分片、解密、回执。
- [ ] 建立 contract test 模板，至少覆盖 15、17、24、29、33 的最小成功路径和错误路径。
