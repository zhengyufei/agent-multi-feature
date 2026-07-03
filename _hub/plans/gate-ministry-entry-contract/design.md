# 设计 - gate-ministry-entry-contract

## 摘要

本 feature 是所有郑宇飞接口类 feature 的前置 gate。核心不是实现具体业务，而是把工信部统一入口、文件入口、加密 envelope、路由分发、错误处理、幂等和 contract test 做成可信底座。

## 核心规则

1. 工信部入口验收以 `/api/ministry/receive` 和 `/api/ministry/file` 为准。
2. direct API 可以保留，但不能作为 row55、row56、row58、row61、row63、row74 的最终验收依据。
3. 分发必须同时识别两类协议字段：
   - 工单/任务类：`orderType/orderSubType`。
   - 数据传输类：`dataType/dataSubType`。
4. 未知或未注册的 subtype 必须返回明确错误，不允许 fallback 到同类第一个 handler。
5. 响应加密职责必须唯一：要么 handler/service 返回明文 inner response，由 dispatcher 统一加密；要么 handler/service 返回完整 encrypted response，dispatcher 不再二次加密。实现阶段二选一。
6. caller public key、group public key、platform private key 的语义必须分清。
7. 文件入口必须完整处理 `X-Enc-Key`、`X-Enc-Key-G`、nonce、auth tag、file auth tag。

## 流程草图

```mermaid
flowchart TD
  A["HTTP 请求 /api/ministry/receive"] --> B["解析 outer envelope 和 headers"]
  B --> C["解密 reqMsgCnt"]
  C --> D["解析 inner message"]
  D --> E{"字段类型"}
  E -->|"orderType/orderSubType"| F["任务/工单 handler"]
  E -->|"dataType/dataSubType"| G["数据传输 handler"]
  E -->|"未知"| H["明确错误 envelope"]
  F --> I["明文 inner response"]
  G --> I
  H --> I
  I --> J["统一签名/加密 rspMsgCnt"]
  J --> K["返回 outer response + X-Enc-* headers"]
```

## 数据和状态变化

- 数据模型：
  - 首选新增统一原始报文/幂等记录表，用于保存 outer body、headers、inner message、handler、response、错误、重放状态。
  - 若实现阶段不新增表，必须至少保证日志里能定位 orderID、dataType/dataSubType、orderType/orderSubType 和错误。
- Cache / queue / external state：无。
- 状态流转：
  - received -> decrypted -> dispatched -> handled -> encrypted -> responded。
  - failed_decrypt / failed_sign / unknown_subtype / handler_error 要有明确错误码和日志。

## Service 变更

| Service | 变更 | 备注 |
| --- | --- | --- |
| vul | `inbound.py` | 确认真实路径 `/api/ministry/receive`、`/api/ministry/file` |
| vul | `dispatcher.py` | 修正分发字段、fallback、响应加密层级 |
| vul | `registry.py` | 注册或抽象 `dataType/dataSubType` handler |
| vul | `register_handler.py` | 修正 `dataSubType` 读取、tuple 解包、caller public key |
| vul | `data_transfer_service.py` | 修正 response inner 字段、加密 key 语义 |
| vul | `file_services.py` | 修正 private/public key、`X-Enc-Key-G`、文件回执 |
| vul | tests | 新增 unified entry contract tests |

## 测试和 mock 支撑

当前 feature 同时准备两套外部验证支撑，但它们不改变后端对外 URL、request 或 response 契约。

1. `cheng-acceptance-tests` 轻量化为当前漏洞平台的部侧协议验收套，删除旧项目 staking/web3/actor/链上依赖，新增 `ministry` domain。默认 suite 必须能在无 PG/Redis 环境下运行；真实落库路径只作为 `requires_pg` 或 `integration` 用例存在，默认跳过。
2. `ministry-mock-suite` 作为独立本地 mock 套，模拟部侧监管平台的最小收发和请求记录。第一阶段只提供固定样例、固定响应、请求日志和发送工具，不实现完整部侧业务，也不模拟扫描器。
   - 当前 feature worktree 中已细分为 `mock_ministry/mocks/protocol_ministry_platform/`，用于承载“协议级部侧监管平台 mock”。
   - 该 mock 覆盖当前重构相关边界：后端入站 `/api/ministry/receive`、`/api/ministry/file` 的 fixture 发送，以及后端出站 `/ministry/receive`、`/ministry/file`、现有 `/api/v1/platformFileUpload` 的接收记录。
3. 两套支撑都以本 feature 的 `contract.md` 为准。若后续发现测试样例和协议文档冲突，修测试样例，不修改外部协议 URL。

## 决策

需要在实现前做一个小决策：

- 响应加密由 dispatcher 统一负责，还是由 service 负责。
- 建议：dispatcher 统一负责 outer response 加密；service/handler 返回明文 inner response 和业务状态。这样最少混乱，也避免二次加密。

## 风险和回滚

- 风险：加密 key 配置含义不清，需要和联调方确认 caller public key / group public key 来源。
- 风险：旧测试脚本使用 `/ministry/receive`，需要迁移到 `/api/ministry/receive`。
- 风险：如果新增原始报文表，需要部署 SQL。
- 回滚：保留 direct API，不影响内部调试；若统一入口变更失败，可回滚到原 handler，但不能作为正式验收通过。

## Gate 清单

- [ ] 与 `proposal.md` 一致
- [ ] 跨 service 契约已反映到 `contract.md`
- [ ] Runtime/config/deployment 变更已反映到 `ops.md`
- [ ] 任务已列入 `tasks.md`
