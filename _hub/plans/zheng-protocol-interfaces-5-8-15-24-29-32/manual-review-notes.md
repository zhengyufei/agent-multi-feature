# Manual Review Notes - zheng-protocol-interfaces-5-8-15-24-29-32

本文件是当前 feature 的人工 review 入口。格式固定分两部分：

- **简说**：一行一个疑问或 review 点，用来快速扫全局。
- **详细解释**：保留展开说明、代码位置、判断过程和验证证据。简说里的链接会跳到这里。

## 简说

| 编号 | 疑问 / review 点 | 简短结论 | 等级 | 状态 | 详细 |
| --- | --- | --- | --- | --- | --- |
| R1 | `task_handler.py` 为什么改动很大，是不是把完整任务系统也塞进来了？ | 大改动主要服务接口7/8的“任务请求 + 回调 + ACK/replay”最小闭环，不是完整任务系统重构。 | P3 | 已复查 | [看详细](#r1-task-handler-scope) |
| R1.1 | 接口7请求是否只 ACK，没有真正落地任务？ | 合法接口7仍会保存 `Task`、创建 `DetectionTask`，并在 commit 后调度。 | P3 | 已复查 | [看详细](#r1-1-interface7-request) |
| R1.2 | 接口8回调是否会误创建新的检测任务？ | 回调只更新已有 `Task` 的结果字段和 `response_payload`，不创建 `DetectionTask`，不注册 scheduler。 | P3 | 已复查 | [看详细](#r1-2-interface8-callback) |
| R1.3 | malformed 接口7/8 payload 会不会被当成成功 ACK？ | 前置校验会返回明确错误 ACK；缺字段、类型错误、非法 `orderSubType` 不再进入业务落库。 | P3 | 已修复 | [看详细](#r1-3-validation-error-ack) |
| R1.4 | 重复请求、历史审计 replay、stale received audit 怎么处理？ | 优先 replay 历史终态 ACK；短时间处理中返回 still-processing；超时 stale 才抢占继续处理。 | P3 | 已复查 | [看详细](#r1-4-replay-and-stale-audit) |
| R1.5 | 并发唯一键冲突会不会造成双写或假成功？ | `IntegrityError` 后 rollback，再回查已有 `Task`，能 replay 已处理结果或补写 late-visible 回调。 | P3 | 已复查 | [看详细](#r1-5-integrity-race) |
| R1.6 | 接口8回调先于接口7请求到达，会不会生成 callback-only evidence？ | 已修复：找不到已有或 late-visible 请求任务时返回 `id_not_found`，不创建孤儿回调 evidence。 | P3 | 已修复 | [看详细](#r1-6-orphan-callback) |
| R1.7 | `orderSubType` 直接传非数字会不会抛 `ValueError`？ | 已修复：bool/非数字会返回 `param_decode_error`，且不打开 DB session。 | P3 | 已修复 | [看详细](#r1-7-order-sub-type) |
| R1.8 | 是否还有误导维护者的未使用 helper？ | 已修复：未调用的 `_claim_stale_received_audit_before_validation_ack()` 已删除。 | P3 | 已修复 | [看详细](#r1-8-unused-helper) |
| R1.9 | 这轮人工 review 的验证结果是什么？ | Round 28 复查未发现未解决 P0/P1/P2/P3；三套测试和 ruff 均通过。 | - | 已验证 | [看详细](#r1-9-verification) |
| R2 | `task_handler.py` 这么修改的目的是什么？ | 目的是把接口7/8从“能回 ACK”补成“真实联调可验收的请求、回调、错误、重试、并发闭环”。 | P3 | 已记录 | [看详细](#r2-change-purpose) |
| R3 | `ticket_handler.py` 和 base 对比改了什么？ | 从通用工单 ACK/DetectionTask 路径，扩展出接口5/6产品漏洞工单的 WorkOrder 请求、回调、校验、replay 和并发闭环。 | P3 | 已记录 | [看详细](#r3-ticket-handler-diff) |
| R3.1 | 接口5/6是否仍走通用 DetectionTask？ | 11/12/21/22 不再走通用 DetectionTask，改走 `WorkOrderService`；其他 subtype 仍走原通用工单路径。 | P3 | 已记录 | [看详细](#r3-1-product-route) |
| R3.2 | 接口5产品漏洞工单请求是否真正落库？ | 合法请求会构造 `ProdVulWorkOrderRequest` 并写入 `WorkOrder`，保存协议字段、范围、处理参数和原始 payload。 | P3 | 已记录 | [看详细](#r3-2-product-request) |
| R3.3 | 接口6回调如何关联接口5请求？ | 21/22 回调会映射到 11/12 请求 `orderID`，更新已有 `WorkOrder.response_payload` 和处理结果；找不到返回 `id_not_found`。 | P3 | 已记录 | [看详细](#r3-3-product-callback) |
| R3.4 | malformed 产品漏洞工单会不会假成功？ | 缺字段、参数对象类型错误、数字/list 字段错误会返回协议错误 ACK，尽量不打开业务 DB。 | P3 | 已记录 | [看详细](#r3-4-ticket-validation) |
| R3.5 | 重复、stale audit、唯一键 race 怎么处理？ | 新增历史 ACK replay、stale received audit claim 和 `IntegrityError` 后回查 `WorkOrder` 的幂等恢复。 | P3 | 已记录 | [看详细](#r3-5-ticket-idempotency) |
| R3.6 | 非接口5/6的旧工单路径有没有被替换？ | 保留旧路径，但重复检查从 `Task.order_id` 改为 `DetectionTask.ministry_order_id`，更贴合旧路径真实落表。 | P3 | 已记录 | [看详细](#r3-6-generic-ticket-fallback) |
| R4 | `11/12/21/22` 这些产品漏洞工单 subtype 裸数字是否应该枚举化？ | 项目已有 `app.core.constants.OrderSubType`，已复用并集中出产品漏洞工单 subtype 分组和回调映射，handler/audit/registry/service 改为引用。 | P3 | 已修复 | [看详细](#r4-product-workorder-subtype-enum) |
| R5 | `task_handler.py` 中默认的 `2/101` 是什么，是否也应该枚举化？ | `2` 是 `OrderType.TASK`，`101` 是 `OrderSubType.WARNING_TASK`；已在 `task_handler.py` 改为枚举常量并加保护测试。 | P3 | 已修复 | [看详细](#r5-warning-task-subtype-enum) |
| R6 | `ticket_handler.py` 中默认的 `1/0` 是否也应该枚举化？ | `1` 是 `OrderType.WORK_ORDER`，`0` 是缺省/未知 subtype；已补 `OrderSubType.UNKNOWN` 并在 `ticket_handler.py` 改为语义常量。 | P3 | 已修复 | [看详细](#r6-ticket-route-default-enum) |
| R7 | `order_id.split("-", 2)` 和 `len(parts) != 3` 里的 `2/3` 是什么？ | `2` 是 orderID 只切前两段路由，`3` 是 `{orderType}-{orderSubType}-{randomSeq}` 三段格式；已集中到 `OrderID.parse()` 格式常量，业务代码不再手写 split。 | P3 | 已修复 | [看详细](#r7-order-id-parse-magic-numbers) |
| R8 | 对比 `7c4496afd8cded03f97865712b65e1d9b0fe517c..当前`，本 feature 是否还散落协议敏感裸数字？ | 发现 dataSubType、orderType、statusCode、文件传输状态、日志默认值等多处裸数字；已收敛到 `OrderSubType`、`DataType`、`FileTransferStatus`、`L2ResponseCode` 等中心常量，并加扫描测试。 | P3 | 已修复 | [看详细](#r8-protocol-magic-number-sweep) |
| R9 | `constants.py` 新增常量集中后仍缺少中文注释，维护者不容易理解。 | 已按文件现有“类 docstring + 分组注释 + 行尾说明”风格，为新增枚举、集合、默认值、状态常量补中文注释。 | P3 | 已修复 | [看详细](#r9-constants-comment-clarity) |
| R10 | `OrderID.parse()` 里的 `0/1/2` 下标是否也应该常量化？ | 已去掉 `ORDER_ID_TYPE_PART_INDEX`、`ORDER_ID_SUBTYPE_PART_INDEX`、`ORDER_ID_SEQUENCE_PART_INDEX`；保留分隔符、split 次数、三段数量这些协议/格式常量。 | P3 | 已修复 | [看详细](#r10-order-id-index-constants) |
| R11 | orderID 三段格式的协议原文在哪里？ | 原文在接口示例 Word 抽取文本第 166-167 行：`orderID = 一级指令+二级指令+19位随机整数，通过“-”链接`；`maxsplit=2` 是从三段格式推导出的实现约束，不是协议原文直接写的数字。 | P3 | 已记录 | [看详细](#r11-order-id-format-source) |
| R12 | 当前项目有没有一个协议类定义集中地？ | 只有局部中心：`core/constants.py`、`enums/assessment.py`、`models/envelope.py`、schema、mock contract、acceptance cases 各管一段；没有一个可作为唯一事实源的 ministry protocol module。 | P2 | 已记录 | [看详细](#r12-protocol-definition-centralization) |
| R13 | `inbound.py` 是否属于当前 feature 的改动？ | 不属于。以当前 feature base `zheng/20260702/feature/gate-ministry-entry-contract` 对比，`inbound.py` 无差异；上一轮看到的是 gate 底座相对 master 的统一网关变化，不应算入本 feature review。 | - | 已记录 | [看详细](#r13-inbound-base-diff) |
| R14 | `services/audit.py` 相对当前 feature base 改了什么？ | 它在 gate 审计底座上补当前 feature 的审计范围、接口5/6和7/8回调响应审计容忍、非成功 ACK replay、接口32文件元数据/分片记录判重，并把协议数字收敛为常量。 | P3 | 已记录 | [看详细](#r14-audit-service-current-feature-diff) |
| R15 | `services/dispatcher.py` 改了什么？`is_data_route_idempotent` 是改了还是换 import？ | dispatcher 从直接 import/call `is_data_route_idempotent()` 改为 `is_receive_route_audit_required()`；前者仍在 audit.py 内并被后者复用。dispatcher 还加强 route 字段校验、记录 `innerAck`、用响应码枚举替代默认 `0`。 | P3 | 已记录 | [看详细](#r15-dispatcher-current-feature-diff) |
| R16 | `services/file_services.py` 为什么改动很大？`SAFE_FILE_ID_RE` 和 `\uXXXX` 消息常量为什么这样写？ | 大改是把 `/file` 分片通道补成可持久化、可 replay、可并发恢复的 `FileTransferRecord` 状态机。`SAFE_FILE_ID_RE` 收紧到 64 是对齐 DB，去掉 `_` 是避免和分片文件名 `_` 分隔符冲突；`\uXXXX` 只是 Unicode escape，不是协议要求，已按 review 口径改为英文提示。 | P3 | 已记录 | [看详细](#r16-file-service-current-feature-diff) |
| R17 | `/file` 的 `unpackMessage` 默认提示是否应继续用中文或 `\uXXXX`？ | 已统一运行期常量为英文：`unpack completed`、`waiting for more chunks`；测试 fixture 改为引用常量。注释/接口示例不纳入本次修改范围。 | P3 | 已修改 | [看详细](#r17-file-message-english) |
| R18 | 按 `cheng-backend-conventions` 复查当前 feature diff，还有哪些不符合新规范？ | 已整改：新增 logger `%s` 参数化日志改为 f-string；`register_handler.py` 裸成功码 `0` 改为 `L2ResponseCode.success.value`；测试 fixture 文件传输状态数字改为常量。 | P3 | 已修改 | [看详细](#r18-cheng-backend-conventions-diff-review) |
| R19 | 追加“注释尽量用中文”规范后，当前 feature 是否还有被改成英文的注释/docstring/logger？ | 已按 base 对比修正：解释性注释、docstring 和内部 logger 文案恢复/翻译为中文；协议 ACK、错误字段、`unpackMessage` 默认值继续保持英文。 | P3 | 已修改 | [看详细](#r19-chinese-comments-and-logs) |
| R20 | `data_type_for_subtype()` 里的统计类/传输类划分是否来自协议文档？ | 是，一级 `dataType` 和二级 `dataSubType` 分组来自协议/现有 schema；但代码名 `TRANSFER` 是工程命名，协议资料里也会写作“设备管理”或数据传输接口下的第二类。 | P3 | 已记录 | [看详细](#r20-data-type-protocol-source) |
| R21 | `ministry_conn/services/task_service.py` 改了什么，为什么 `Task` 写入字段变多？ | `Task` 模型字段不是本轮新增；本轮让 service 识别接口8回调并填充已有回调字段，把接口7请求和接口8回调落到同一条 `Task` evidence。 | P3 | 已记录 | [看详细](#r21-ministry-task-service-diff) |
| R22 | `create_ministry_task()` 里新增的 `vul_info_lst/tskRspParams` 赋值块怎么理解？ | 这组字段是接口8回调结果 evidence；已把构造器中的重复赋值移除，统一由 `_apply_task_callback_fields()` 写回调字段。 | P3 | 已修改 | [看详细](#r22-task-callback-field-block) |

| R23 | `data_transfer_service.py` 相对 base 为什么改动很大？ | 主要是把接口15/24/29/30/31/32从“宽松落库 + 默认成功 ACK”收紧为“协议字段校验 + 错误 ACK + 成功后落库”，并把 dataSubType、状态码、日志枚举、文件状态等协议数字改为常量/枚举引用。 | P3 | 已记录 | [看详细](#r23-data-transfer-service-diff) |
| R24 | `work_order_service.py` 改了什么，`handle_prod_vul_order_response()` 前后是否等义？ | 不完全等义。base 版找不到 `WorkOrder` 也返回成功 ACK；当前版会把接口6回调映射回接口5请求 orderID，找不到关联请求时返回 `id_not_found`，避免孤儿回调假成功。 | P3 | 已记录 | [看详细](#r24-work-order-service-diff) |
| R25 | `backend/sql/vul.sql` 里的新增是什么？ | 不是新增文件，只改两处：接口32文件分块唯一键改成按 `order_id` 隔离；接口31给 `ledger_log` 补 `protocol_hash/protocol_chain_hash`。已把 `ledger_log` 补丁移到 `log.sql`，并为旧 `uk_file_chunk` 约束补显式迁移。 | P2 | 已修复 | [看详细](#r25-vul-sql-diff) |
| R26 | `tests/ministry_contract_templates.py` 为什么增加很多内容？ | 它是接收接口的协议样例仓库，不是业务实现。新增主要是把当前 feature 的接口5/6/7/8/15/24/29/30/31/32标准 payload 集中放到 `receive_contract_cases()`，供路由合同测试和业务最小闭环测试复用。 | P3 | 已记录 | [看详细](#r26-ministry-contract-templates-diff) |
| R27 | “主入口落库 → 页面查询/编辑 → 其他路径上报”在当前代码中是否完整？ | 只部分成立：接口5/7入站能落库，但5/6没有页面业务 API，接口7页面只可查询且101不可编辑，接口6/8没有页面主动回传出口；接口15入站表与页面查询表不同。 | P0 | 验收阻断，已记录 | [看详细](#r27-ui-query-edit-report-flow) |
| R28 | 当前 master 前端代码是否与前后端 API 清单完全匹配？ | 不完全匹配：5/6和31确为静态页面，15/29/30/32已真实调用；7/8只接列表/详情，24只接设备列表，不能把后端已有写成前端已接。 | P0 | 验收边界，已记录 | [看详细](#r28-frontend-api-actual-usage) |
| R29 | 复用优先的前端业务 API 开发首轮 review 发现了什么？ | 发现并修正接口6回传 orderID subtype、接口31新旧日志枚举冲突、策略 key 枚举序列化、接口31 content 字符串解析和接口32协议裸数字；7个新增 URL 已注册。 | P0 | 已修复，待复杂验证 | [看详细](#r29-frontend-business-api-first-review) |

## 详细解释

<a id="r1-task-handler-scope"></a>

### R1. `task_handler.py` 大改动边界

代码位置：

- `D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\vul\backend\app\integrations\ministry_conn\handlers\task_handler.py`

关联文件：

- `D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\vul\backend\app\integrations\ministry_conn\services\task_service.py`
- `D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\vul\backend\app\integrations\ministry_conn\formatters\to_detection_task.py`
- `D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\vul\backend\tests\test_zheng_protocol_business_minimum.py`
- `D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\vul\backend\tests\test_ministry_audit_replay.py`

人工 review 的原始疑问：

1. `task_handler.py` 为什么从原来的轻量 handler 变成大文件？
2. 它到底是在做接口7/8，还是把完整任务调度系统也扩进来了？
3. 回调、重复请求、审计 replay、并发唯一键冲突分别怎么处理？
4. 有没有把 malformed callback 误落库，或把 ACK 通过但业务没落地？

当前判断：

这个文件的大改动主要服务接口7/8的“产品漏洞预警任务请求 + 回调”最小闭环，不是完整任务系统重构。旧逻辑基本只有：

```text
收到 orderType=2/orderSubType=101
-> 查 order_id 是否已存在
-> create_ministry_task
-> create_task_task
-> after_commit 调度
-> ACK
```

新逻辑把它扩成：

```text
先校验接口7/8 payload
-> 如果是重复/历史审计，尽量 replay 已有 ACK
-> 如果是新请求，保存 Task + 创建 DetectionTask + commit 后调度
-> 如果是回调，更新/保存 Task.response_payload 和结果字段，不创建 DetectionTask
-> 如果并发插入撞唯一键，回查已有 task 后 replay 或补写回调
```

所以它的体积变大，是因为接口7/8从“ACK + 创建任务”扩展到“请求、回调、审计 replay、幂等、并发幂等”的闭环处理。没有看到它把完整任务系统、完整设备管理或真实扫描器硬塞进来；真实调度仍只在合法请求任务 commit 成功后触发。

<a id="r1-1-interface7-request"></a>

### R1.1 接口7请求落地闭环

合法接口7请求路径仍然保留业务落地：

```text
create_ministry_task()
ministry_payload_to_task()
create_task_task(register_scheduler=False)
after_commit -> schedule_task_task(task)
```

这里的关键边界是：`create_task_task()` 只创建任务记录，调度动作放在 `PendingCommitResponse.after_commit`。也就是说，只有 DB commit 和 response audit 成功后才启动 scheduler，避免“ACK 或审计失败但后台任务已经跑起来”的错位。

review 结论：接口7不是只有 ACK。合法请求会落 `Task` 和 `DetectionTask`，并在事务后触发调度；非法请求会在前置校验阶段返回错误 ACK，不进入业务落库。

<a id="r1-2-interface8-callback"></a>

### R1.2 接口8回调边界

接口8回调识别到合法 `tskRspParams` 后，不走 `create_task_task()`，只更新已有 `Task` 的回调证据：

```text
Task.response_payload
Task.result fields
accepted ACK
```

这符合当前 feature 的边界：接口8只做最小 callback evidence，不强制真实扫描器闭环，也不额外创建检测任务。

review 结论：回调路径没有把完整任务调度系统扩进来；它只补齐部委协议侧需要的回调证据。

<a id="r1-3-validation-error-ack"></a>

### R1.3 malformed payload 和错误 ACK

接口7请求字段校验：

```text
tskReqParams
vulInfoRange
procTime
```

接口8回调字段校验：

```text
tskProcIndication
prcVulNum
prcPwNum
toPrcAstNum
prcAstNum
exRsnLst
exRsnNumLst
logNum
```

数量类字段必须是 `int`，原因列表字段必须是 `list[int]`。缺字段或类型不对会返回明确错误 ACK，不再落到默认 accepted ACK。

`_error_ack()` 使用 `build_plain_ack_response()` 返回 inner ACK，并写入：

```text
ackMsg
statusCode
statusText
```

这样 malformed 请求可以进入统一响应/审计链路，而不是抛异常或假成功。

review 结论：这块解决的是“协议 ACK 过了，但业务没落地”或“错误 payload 被误认为 accepted”的风险。

<a id="r1-4-replay-and-stale-audit"></a>

### R1.4 历史 ACK replay 和 stale received audit

`_prior_inner_ack()` 和 `_prior_terminal_error_ack()` 会从 `MinistryMessageAudit.response_body` 取历史 ACK。用途是：同一个 `orderID` 曾经因为 malformed payload 得到错误 ACK 时，后续重试如果命中终态审计，优先 replay 原错误，不重复做业务 work。

`_claim_stale_received_audit_before_work()` 处理“上一条 audit 还停在 received”的情况：

```text
非 stale -> 认为仍在处理中，返回 still processing
stale -> claim 到当前 request_id，再继续业务处理
terminal error -> replay 旧错误 ACK
```

review 结论：这块不是额外业务能力，而是为了让接口7/8在 dispatcher/audit 残留、重复请求、处理中重试时保持幂等和可恢复。

<a id="r1-5-integrity-race"></a>

### R1.5 并发唯一键冲突恢复

当两个相同 `orderID` 并发进入时，一个请求可能先插入成功，另一个撞唯一键。当前逻辑在 `IntegrityError` 后会：

```text
rollback
-> 回查 Task.order_id
-> 已有请求任务：replay already processed
-> 已有任务但回调还没记录：补写回调字段并 accepted
-> 没有找到已有任务：重新抛出
```

review 结论：这个处理比旧逻辑更稳。它避免了双写，也避免了并发 callback 在唯一键冲突后直接失败或错误 replay stale ACK。

<a id="r1-6-orphan-callback"></a>

### R1.6 orphan callback-only evidence

人工 review 发现的问题：

接口8回调如果先于接口7请求到达，旧实现有可能调用 `create_ministry_task()` 创建 callback-only `Task` evidence。这会把“没有请求任务”的回调伪装成已落库业务证据。

修复后逻辑：

```text
先查已有 Task
-> 没有则尝试 claim stale audit / late-visible request
-> 二次回查仍然没有请求任务
-> 返回 id_not_found
-> 不创建 callback-only Task evidence
```

补充测试：

- `test_task_handler_rejects_orphan_warning_callback_without_creating_task`
- `test_task_handler_applies_warning_callback_after_late_visible_request`

review 结论：已修复。接口8回调必须关联已有或 late-visible 的接口7请求任务，否则返回 `id_not_found`。

<a id="r1-7-order-sub-type"></a>

### R1.7 非数字 `orderSubType`

人工 review 发现的问题：

`_validation_error()` 直接转换 `orderSubType` 时，直接调用 handler 的测试或内部调用如果传入 bool/非数字值，可能抛 `ValueError`，没有返回协议错误 ACK。

修复后逻辑：

```text
bool 或非数字 orderSubType
-> param_decode_error
-> invalid orderSubType
-> 不打开 DB session
```

补充测试：

- `test_task_handler_rejects_non_numeric_order_sub_type_without_db`

review 结论：已修复。非法 subtype 现在走协议错误 ACK，不会抛 Python 异常，也不会进入业务 DB。

<a id="r1-8-unused-helper"></a>

### R1.8 未使用 stale-audit helper

人工 review 发现的问题：

`_claim_stale_received_audit_before_validation_ack()` 没有实际调用。它和真正使用的 `_claim_stale_received_audit_before_work()` 名字接近，容易误导后续维护者，以为 validation ACK 前也有 stale audit claim。

处理结果：

已删除未使用 helper，只保留实际调用路径。

review 结论：已修复。文档和代码行为不再出现“看起来有一条额外 stale claim 路径，但实际不会跑”的歧义。

<a id="r1-9-verification"></a>

### R1.9 验证结果

本轮 review 后，Round 28 结论：

```text
Stop: no unresolved P0/P1/P2/P3 issues found in Round 28.
```

已运行验证：

```text
vul: 358 passed, 2 third-party deprecation warnings
cheng-mock-suite: 55 passed
cheng-acceptance-tests: 24 passed, 4 explicitly skipped integration/PG-gated tests
ruff: all listed checks passed
```

详细 review loop 记录：

- `D:\work\multi-feature_cheng\_hub\plans\zheng-protocol-interfaces-5-8-15-24-29-32\verify\REVIEW_LOOP.md`

当前人工 review 结论：

`task_handler.py` 的大改不是随意扩开，而是围绕接口7/8补齐最小闭环：合法请求落库并调度、合法回调记录 evidence、非法 payload 明确错误 ACK、重复/并发/审计残留可 replay 或恢复。当前未发现 P0/P1/P2/P3 遗留问题。

<a id="r2-change-purpose"></a>

### R2. `task_handler.py` 这么修改的目的

人工 review 疑问：

`task_handler.py` 和 base 对比增加了很多校验、replay、回调和并发处理，这些修改的目的是什么？是不是为了扩功能，还是为了补验收闭环？

当前判断：

这次修改的核心目的，是把接口7/8从“能回 ACK”补成“验收时站得住的闭环”。base 里的逻辑偏简单：收到任务后落库、创建检测任务、返回 ACK。它能跑通正向 happy path，但对部委联调常见情况不够稳。

base 逻辑的主要风险：

1. 请求字段缺失时，可能没有明确协议错误 ACK。
2. 回调先来时，可能误造一条 callback-only evidence。
3. 同一个 `orderID` 重复推送时，可能重复处理或 replay 不准。
4. audit 卡在 `received` 时，不知道该等待、恢复还是重做。
5. 并发请求撞唯一键时，可能直接异常，而不是恢复成幂等结果。
6. 接口8回调到底是“更新已有任务结果”，还是“新建任务”，边界不够清楚。

本次修改对应的目标：

1. 协议层更可控。

   malformed payload 返回明确 `statusCode/statusText`，不假成功、不裸抛异常。

2. 业务层真的落地。

   接口7合法请求仍然创建 `Task + DetectionTask`，commit 后再调度，避免“ACK 过了但业务没落地”。

3. 回调边界收紧。

   接口8只更新已有任务的回调 evidence，不创建检测任务；没有对应请求任务就返回 `id_not_found`。

4. 幂等和重试更稳。

   重复请求、历史错误 ACK、stale audit、并发唯一键冲突，都有明确处理路径。

5. 验收证据更可信。

   不是页面或日志看起来有 ACK，而是请求、回调、错误、重复、并发这些联调风险都有测试覆盖和可解释行为。

review 结论：

这次改动不是为了扩完整任务系统，也不是为了引入完整设备管理；它服务的是接口7/8在真实联调和验收里的可靠性。换句话说，目标不是“功能看起来能跑”，而是“ACK、落库、回调、错误、重试、并发这些边界都能被解释和验证”。

<a id="r3-ticket-handler-diff"></a>

### R3. `ticket_handler.py` 和 base 对比改了什么

代码位置：

- `D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\vul\backend\app\integrations\ministry_conn\handlers\ticket_handler.py`

对比基线：

- base branch: `zheng/20260702/feature/gate-ministry-entry-contract`
- current branch: `zheng/20260705/feature/zheng-protocol-interfaces-5-8-15-24-29-32`
- diff 规模：`466 insertions, 2 deletions`

base 里的 `TicketHandler` 基本只有两段：

```text
_ack()
handle()
  查重复
  ministry_payload_to_task()
  create_ticket_task()
  after_commit schedule_ticket_task()
  accepted ACK
```

当前版本在保留通用工单路径的同时，新增了产品漏洞工单专用路径：

```text
orderType=1, orderSubType=11/12 -> 接口5产品漏洞工单请求 -> WorkOrder
orderType=1, orderSubType=21/22 -> 接口6产品漏洞工单回调 -> 更新 WorkOrder
其他 orderSubType -> 保留原通用 DetectionTask 工单路径
```

review 结论：

这个文件的大改不是单纯重构 handler，而是把接口5/6从“只有 ACK/通用任务”的处理，补成产品漏洞工单的最小业务闭环：请求落 `WorkOrder`，回调更新 `WorkOrder`，非法 payload 返回错误 ACK，重复/审计残留/并发冲突可 replay 或恢复。

<a id="r3-1-product-route"></a>

### R3.1 产品漏洞工单路由

新增 subtype 分组：

```text
_PRODUCT_WORKORDER_REQUEST_SUBTYPES = {11, 12}
_PRODUCT_WORKORDER_RESPONSE_SUBTYPES = {21, 22}
```

`handle()` 入口先取 `orderSubType`。如果命中 11/12/21/22，就进入 `_handle_product_workorder()`；否则继续走旧的通用工单路径。

这表示当前 feature 只把接口5/6纳入产品漏洞工单闭环，没有把所有 `orderType=1` 工单都改成 `WorkOrder` 模型。

review 结论：

路由边界是清楚的：接口5/6走产品漏洞工单专用逻辑，其他工单仍保留旧逻辑。

<a id="r3-2-product-request"></a>

### R3.2 接口5产品漏洞工单请求落库

接口5请求 subtype 是 11/12。当前 handler 会：

```text
校验 vulTktReqParams / vulRange / procTime
校验 vulTktReqParams 中 procMethod、角色、优先级、SLA、漏洞数量等字段
构造 ProdVulWorkOrderRequest
调用 WorkOrderService.handle_prod_vul_order_request()
返回 PendingCommitResponse(response_payload, db)
```

`WorkOrderService.handle_prod_vul_order_request()` 会写入 `WorkOrder`，保留：

```text
order_id
order_type / order_sub_type
vul_range
proc_time
priority
handle_method
src_tkt_role / dst_tkt_role
dst_vul_stat
local_product_vul_count
timeout_ratio
dispatch_params
original_payload
api_time_stamp / sign
```

review 结论：

接口5不是只 ACK。合法请求会真正形成产品漏洞工单 `WorkOrder` evidence，并保留协议关键字段，便于后续回调和验收追溯。

<a id="r3-3-product-callback"></a>

### R3.3 接口6回调关联接口5请求

接口6回调 subtype 是 21/22。回调 `orderID` 和请求 `orderID` 的 subtype 不同，所以新增 `_prod_vul_request_order_ids_for_response()` 做关联：

```text
1-21-xxxx -> 1-11-xxxx
1-22-xxxx -> 1-12-xxxx
```

处理回调时会先查关联的 `WorkOrder`：

```text
找不到 -> id_not_found / correlated product workorder not found
已记录 response_payload -> replay already processed
找到且未记录回调 -> WorkOrderService.handle_prod_vul_order_response()
```

`handle_prod_vul_order_response()` 会更新：

```text
status = 2
handle_result
dst_vul_stat
suc_vul_num
order_desc
response_payload
```

review 结论：

接口6被收紧成“必须关联已有接口5请求”的回调更新，不会凭空生成一条回调工单。

<a id="r3-4-ticket-validation"></a>

### R3.4 产品漏洞工单校验和错误 ACK

新增 `_error_ack()`，错误 ACK 会带：

```text
ackMsg
statusCode
statusText
```

接口5请求校验：

```text
vulTktReqParams
vulRange
procTime
vulTktReqParams.procMethod
vulTktReqParams.srcTktRole
vulTktReqParams.dstTktRole
vulTktReqParams.dstVulStat
vulTktReqParams.tktPriority
vulTktReqParams.tktSLA
vulTktReqParams.tktVulNum
```

接口6回调校验：

```text
vulTktRspParams
vulTktRspParams.tktResult
vulTktRspParams.dstVulStat
vulTktRspParams.sucVulNum
```

其中请求侧数字字段必须是 `int`，回调侧结果列表必须是 `list[int]`。缺字段返回 `missing_required_param`，类型或结构错误返回 `param_decode_error`。

review 结论：

这块是为了防止 malformed 产品漏洞工单进入业务落库，也防止错误请求被包装成 accepted ACK。

<a id="r3-5-ticket-idempotency"></a>

### R3.5 重复、stale audit 和唯一键 race

新增的幂等和恢复路径包括：

```text
_prior_inner_ack()
_prior_terminal_error_ack()
_replay_existing_product_before_validation()
_claim_stale_received_audit_before_work()
_claim_stale_received_audit_before_validation_ack()
_replay_product_duplicate_after_integrity()
```

主要覆盖三类场景：

1. 同一个 `orderID` 已经处理过。

   replay 历史 ACK 或返回 `already processed`，不重复创建 `WorkOrder`。

2. audit 卡在 `received`。

   未超时认为仍在处理中；超时则 claim 到当前 request 后继续业务处理。

3. 并发插入撞唯一键。

   `IntegrityError` 后 rollback，再回查 `WorkOrder`；找到已成功写入的记录后 replay，避免直接把并发 race 暴露成失败。

review 结论：

这部分和 `task_handler.py` 的思路一致：不是扩业务功能，而是保证部委重试、dispatcher 残留、并发请求下的接口5/6行为可恢复、可解释。

<a id="r3-6-generic-ticket-fallback"></a>

### R3.6 非接口5/6的通用工单 fallback

非 11/12/21/22 subtype 仍走原来的通用工单路径：

```text
ministry_payload_to_task(payload, envelope_data, is_task=False)
create_ticket_task(..., register_scheduler=False)
after_commit -> schedule_ticket_task(task)
```

这里有一个小但重要的修正：重复检查从 base 的 `Task.order_id` 改成了 `DetectionTask.ministry_order_id`。

原因是通用工单路径实际创建的是 `DetectionTask`，不是 `Task`。用 `DetectionTask.ministry_order_id` 查重更符合真实落表位置，也避免旧逻辑查错表导致重复工单。

review 结论：

旧通用路径没有被删除；只是重复检查更正到了真实业务表。接口5/6则走新加的 `WorkOrder` 闭环。

<a id="r4-product-workorder-subtype-enum"></a>

### R4. 产品漏洞工单 subtype 裸数字枚举化

人工 review 疑问：

`ticket_handler.py` 里 `11, 12, 21, 22` 这些数字很难一眼看出含义。需要先确认项目里是否已经有定义；如果有就复用，如果没有再放到合适位置新增枚举。

核查结果：

项目里已经存在 `D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\vul\backend\app\core\constants.py`，其中 `OrderSubType` 已定义：

```text
PROD_VUL_VERIFY_REQ = 11
PROD_VUL_FIX_VERIFY_REQ = 12
PROD_VUL_VERIFY_RSP = 21
PROD_VUL_FIX_VERIFY_RSP = 22
```

所以本次没有新建重复枚举，而是在 `app.core.constants` 里基于已有 `OrderSubType` 补充集中分组和映射：

```text
PRODUCT_VUL_WORKORDER_REQUEST_SUBTYPES
PRODUCT_VUL_WORKORDER_RESPONSE_SUBTYPES
PRODUCT_VUL_WORKORDER_SUBTYPES
PRODUCT_VUL_WORKORDER_RESPONSE_TO_REQUEST_SUBTYPE
```

代码调整范围：

1. `ticket_handler.py`

   `_PRODUCT_WORKORDER_REQUEST_SUBTYPES` / `_PRODUCT_WORKORDER_RESPONSE_SUBTYPES` 改为引用 `app.core.constants` 中的枚举分组；`21 -> 11`、`22 -> 12` 的回调关联改为使用 `PRODUCT_VUL_WORKORDER_RESPONSE_TO_REQUEST_SUBTYPE`，不再写裸数字分支。

2. `work_order_service.py`

   和 handler 保持同一套回调映射，避免 service 层另写 `(21, 22)` 和 `"11"/"12"`。

3. `audit.py`

   产品漏洞工单 receive audit 判定和产品漏洞回调 replay 判定改为引用 `OrderType`、`OrderSubType`、`PRODUCT_VUL_WORKORDER_*` 常量。

4. `registry.py`

   注册表中的工单、任务、统计、数据传输 subtype 列表改为引用 `OrderSubType` / `OrderType`，避免注册表继续维护另一套魔法数字。

5. `test_zheng_protocol_business_minimum.py`

   新增 `test_product_workorder_subtypes_use_protocol_enum`，保护 `ticket_handler` 的产品漏洞工单 subtype 集合必须由 `OrderSubType` 枚举成员组成。

保留裸数字的位置：

协议 payload fixture、测试用例的 `orderID` 示例、文档说明里的 `11/12/21/22` 没有全部替换，因为这些地方是在表达部委协议原始值；完全替换成枚举反而会弱化报文样例的直观性。生产逻辑判断里的裸数字已经收敛到枚举/常量。

验证记录：

```text
先跑新增测试，确认红灯：
test_product_workorder_subtypes_use_protocol_enum -> failed，因为集合元素还是裸 int

修改后：
test_product_workorder_subtypes_use_protocol_enum -> passed
test_zheng_protocol_business_minimum.py -> 157 passed, 2 warnings
test_data_route_idempotency_policy_covers_t4_required_subtypes + test_zheng_target_interface_routes_are_registered -> 2 passed, 2 warnings
ruff check 相关文件 -> All checks passed
git diff --check -> no whitespace errors
```

review 结论：

这条反馈成立，已修复。当前产品漏洞工单的 11/12/21/22 语义来源统一到已有 `OrderSubType`，并额外提供产品漏洞工单分组/映射，避免 handler、service、audit、registry 各自维护一套难读的数字集合。

<a id="r5-warning-task-subtype-enum"></a>

### R5. `task_handler.py` 中 `2/101` 裸数字枚举化

人工 review 疑问：

`task_handler.py` 里这些默认值含义不直观：

```python
payload.get("orderType", 2)
payload.get("orderSubType", 101)
```

含义确认：

```text
2   = OrderType.TASK
101 = OrderSubType.WARNING_TASK
```

也就是接口7/8共用的产品漏洞预警任务请求/回调路线。

处理结果：

1. `task_handler.py` 引入已有枚举：

   ```python
   from app.core.constants import OrderSubType, OrderType
   ```

2. 在文件内定义语义常量：

   ```python
   _TASK_ORDER_TYPE = OrderType.TASK
   _WARNING_TASK_SUBTYPE = OrderSubType.WARNING_TASK
   ```

3. 将 ACK、错误 ACK、validation、audit replay、stale audit claim、重复 replay 中的默认 `2/101` 改为 `_TASK_ORDER_TYPE` / `_WARNING_TASK_SUBTYPE`。

4. 新增测试：

   ```text
   test_warning_task_route_defaults_use_protocol_enum
   ```

   先跑红灯，确认旧代码没有显式枚举常量；再改实现后变绿。

保留裸数字的位置：

文档字符串里的 `orderType=2` 没有改，因为它是协议说明文字，不是业务判断或默认值。测试 payload 里的 `101` 也保留为部委报文原始值。

验证记录：

```text
新增测试红灯：
test_warning_task_route_defaults_use_protocol_enum -> failed，task_handler 没有 _TASK_ORDER_TYPE

修改后：
test_warning_task_route_defaults_use_protocol_enum -> passed
ruff check task_handler.py + test_zheng_protocol_business_minimum.py -> All checks passed
```

review 结论：

这条反馈成立，已修复。`task_handler.py` 的任务类型和预警任务 subtype 已经从裸数字改为现有协议枚举，后续维护者不需要再猜 `2/101` 的含义。

<a id="r6-ticket-route-default-enum"></a>

### R6. `ticket_handler.py` 中 `1/0` 裸数字枚举化

人工 review 疑问：

`task_handler.py` 里的 `2/101` 已经枚举化后，`ticket_handler.py` 仍有类似默认值：

```python
payload.get("orderType", 1)
payload.get("orderSubType", 0)
```

含义确认：

```text
1 = OrderType.WORK_ORDER
0 = 缺省/未知 orderSubType，用于 payload 缺字段时构造错误 ACK 或 replay fallback
```

项目已有 `OrderType.WORK_ORDER`，但 `OrderSubType` 原先没有 `0` 的语义名。因此本轮在 `app.core.constants.OrderSubType` 中补充：

```python
UNKNOWN = 0
```

处理结果：

1. `ticket_handler.py` 引入 `OrderType`，并定义：

   ```python
   _WORK_ORDER_TYPE = OrderType.WORK_ORDER
   _UNKNOWN_ORDER_SUBTYPE = OrderSubType.UNKNOWN
   ```

2. 将 ACK、错误 ACK、产品漏洞工单 replay、stale audit claim、通用工单 replay 中默认的 `1/0` 改为上述语义常量。

3. 新增测试：

   ```text
   test_ticket_handler_route_defaults_use_protocol_enum
   ```

   先跑红灯，确认旧代码没有 `_WORK_ORDER_TYPE`；再改实现后变绿。

保留裸数字的位置：

`ticket_handler.py` docstring 里的 `orderType=1` 是协议说明文字；`ctxCode` 默认 `0` 不是 route subtype，不属于本次问题。

验证记录：

```text
新增测试红灯：
test_ticket_handler_route_defaults_use_protocol_enum -> failed，ticket_handler 没有 _WORK_ORDER_TYPE

修改后：
test_ticket_handler_route_defaults_use_protocol_enum -> passed
ruff check constants.py + ticket_handler.py + test_zheng_protocol_business_minimum.py -> All checks passed
```

review 结论：

这条反馈成立，已修复。`ticket_handler.py` 的工单大类和缺省 subtype fallback 已经从裸数字改为协议枚举/语义常量，和 `task_handler.py` 的处理方式保持一致。

<a id="r7-order-id-parse-magic-numbers"></a>

### R7. orderID split 中 `2/3` 裸数字说明和收敛

人工 review 疑问：

产品漏洞工单回调关联里有这段逻辑：

```python
parts = order_id.split("-", 2)
if len(parts) != 3:
    return [order_id]
correlated = f"{parts[0]}-{request_sub_type.value}-{parts[2]}"
```

这里的数字含义不直观：

```text
2 = maxsplit，只切出 orderType、orderSubType、randomSeq 三段
3 = orderID 期望段数，格式为 {orderType}-{orderSubType}-{randomSeq}
```

核查结果：

项目里已有统一解析模型：

```text
app.integrations.ministry_conn.models.envelope.OrderID
```

因此不应该在 `ticket_handler.py` 和 `work_order_service.py` 里重复手写 `split("-", 2)`。

处理结果：

1. 在 `models/envelope.py` 中补充 orderID 格式常量：

   ```python
   ORDER_ID_PART_SEPARATOR = "-"
   ORDER_ID_ROUTE_SPLIT_COUNT = 2
   ORDER_ID_EXPECTED_PART_COUNT = 3
   ```

2. `OrderID.parse()` 对分隔符、split 次数、期望段数使用格式常量；读取三段内容时直接使用 `parts[0]`、`parts[1]`、`parts[2]`，避免把普通 list 下标过度常量化。

3. `ticket_handler.py` 的 `_prod_vul_request_order_ids_for_response()` 改为：

   ```python
   parsed_order_id = OrderID.parse(order_id)
   correlated = f"{parsed_order_id.order_type}-{request_sub_type.value}-{parsed_order_id.random_seq}"
   ```

4. `work_order_service.py` 的同名关联逻辑同步改为调用 `OrderID.parse()`。

5. 新增测试：

   ```text
   test_order_id_parser_exposes_named_format_constants
   ```

   先跑红灯，确认 parser 中没有命名常量；再改实现后变绿。

保留行为：

如果 `order_id` 不是三段格式，或者 route 段不能转成整数，仍然返回 `[order_id]`，保持之前 fallback 行为。

验证记录：

```text
新增测试红灯：
test_order_id_parser_exposes_named_format_constants -> failed，models.envelope 没有 ORDER_ID_ROUTE_SPLIT_COUNT

修改后：
test_order_id_parser_exposes_named_format_constants -> passed
ruff check envelope.py + ticket_handler.py + work_order_service.py + test_zheng_protocol_business_minimum.py -> All checks passed
```

review 结论：

这条反馈成立，已修复。orderID 三段格式的数字含义现在集中在 `OrderID.parse()` 的命名常量里；handler/service 业务逻辑只表达“解析 orderID，再替换 subtype 形成关联请求 orderID”。

<a id="r8-protocol-magic-number-sweep"></a>

### R8. `7c4496..当前` 协议敏感裸数字排查和收敛

人工 review 疑问：
当前 feature 是协议型改动，数字本身就是协议含义。对比 base commit：
```text
7c4496afd8cded03f97865712b65e1d9b0fe517c..当前工作区
```
需要确认本 feature 修改范围内没有继续散落 `orderType`、`orderSubType`、`dataType`、`dataSubType`、`statusCode`、文件传输状态、日志枚举默认值等裸数字。

排查方式：
1. 用 `git diff --unified=0 7c4496... -- backend/app` 扫描新增数字行。
2. 用 targeted grep 查高风险模式，例如 `payload.get("orderType", 2)`、`_make_inner_rsp(302)`、`statusCode=0`、`transfer_status=0/1/2`、`order_id.split("-", 2)`。
3. 新增保护测试 `test_protocol_sensitive_values_are_named_in_feature_business_code`，禁止这些模式回流。

发现的问题：
1. `data_transfer_service.py` 里直接使用 `302/303/304/305/306/307/308/309` 构造 ACK，`201/202/203` 推导 dataType。
2. `register_handler.py` 和 `audit.py` 里重复维护 `201..309` 的列表、映射和幂等判断。
3. `pwd_dict_sync_handler.py`、`vul_sync_handler.py`、`task_service.py` 里还有 `2/102/103/101/1061` 等任务路由默认值。
4. API/base/dispatcher/service 层里还有成功码 `0`。
5. 文件上传路径里有 `transfer_status=0/1/2`、`direction=0`、`svc_type=-1`。
6. 日志/设备/测试数据路径里有 `1020/3/1/0`、`cmdRslt=0/2`、`tstProcRslt=0`。

处理结果：
1. 在 `app.core.constants` 中集中补充 `DataType`、`STATISTICS_DATA_SUBTYPES`、`DATA_TRANSFER_SUBTYPES`、`data_type_for_subtype()`、`FileTransferStatus`、`FileTransferDirection`、平台日志默认值、任务/工单本地状态、设备指令结果、`UNKNOWN_PROTOCOL_COUNT`、`DEFAULT_CONTEXT_CODE` 等常量。
2. `data_transfer_service.py`、`register_handler.py`、`audit.py`、102/103 同步 handler、任务/工单 service、API/base/dispatcher、formatter/ticket ctxCode 默认值均改为引用中心常量。
3. `audit.py` 中再次手写的 `order_id.split("-", 2)` 已改为复用 `OrderID.parse()`，和 R7 保持一致。

保留说明：
1. `register_handler.py` docstring 中保留接口清单数字，用作协议说明文字，不参与运行逻辑。
2. targeted grep 仍能扫到未改动历史文件如 `register_service.py`、`statistics_report_service.py`、`api/file_transfer.py` 的裸数字；这些不在本次 `7c4496..当前` 修改文件清单内，未并入本 feature 修复范围。
3. 普通长度/容量/数量配置，例如 `MINISTRY_FILE_MAX_*`、`PROTOCOL_HASH_LENGTH=64`、文件大小限制，不属于本次协议路由数字收敛范围。

TDD/验证记录：
```text
新增测试红灯：
test_protocol_sensitive_values_are_named_in_feature_business_code -> failed，列出 dataSubType/statusCode/transfer_status/orderID split 等裸数字模式

第一轮修复后：
test_protocol_sensitive_values_are_named_in_feature_business_code -> passed

扩展扫描范围后再次红灯：
test_protocol_sensitive_values_are_named_in_feature_business_code -> failed，补充发现 API/base/audit/102/103 handler 等模式

第二轮修复后：
test_protocol_sensitive_values_are_named_in_feature_business_code -> passed
ruff check 相关文件 -> All checks passed
git diff --check -> 通过，仅 Windows LF/CRLF 提示
```

review 结论：
这条反馈成立，已修复。当前 feature 修改范围内的协议敏感裸数字已经集中到 `app.core.constants` 或既有协议枚举中；生产代码表达的是协议语义名称，而不是散落数字。后续如果继续新增接口，应复用这套中心定义，并让 `test_protocol_sensitive_values_are_named_in_feature_business_code` 兜住回归。

<a id="r9-constants-comment-clarity"></a>

### R9. `constants.py` 新增集中常量补中文注释

人工 review 疑问：
R8 已经把协议敏感数字集中到 `app.core.constants`，但部分新增常量不是枚举，且没有中文说明。虽然数字不再散落，维护者仍然需要回查协议或调用点才能理解含义。

核查结果：
`constants.py` 现有风格主要是：
```text
类 docstring
分组 # 注释
枚举成员行尾注释
```

处理结果：
1. `DataType` 改为中文 docstring，并给 `STATISTICS/TRANSFER` 标注对应 dataSubType 范围。
2. 给产品漏洞工单 subtype 集合、回调映射、dataType 反推映射增加分组注释。
3. 给 `UNKNOWN_PROTOCOL_COUNT`、`DEFAULT_CONTEXT_CODE`、策略协商默认值、设备指令结果、本地 Task/WorkOrder 状态补中文说明。
4. 给 `FileTransferStatus`、`FileTransferDirection`、`PlatformLogType`、`PlatformLogLevel`、`PlatformLogResult` 补中文 docstring 和枚举成员说明。
5. 给文件传输终态/持久状态集合、接口32单分片元数据常量、接口31日志默认值增加分组注释。

验证记录：
```text
ruff check backend/app/core/constants.py -> All checks passed
python -m py_compile backend/app/core/constants.py -> passed
```

review 结论：
这条反馈成立，已修复。集中常量现在不仅“数字统一”，也能从 `constants.py` 直接看出协议语义和本地业务语义。

<a id="r10-order-id-index-constants"></a>

### R10. orderID 解析 index 常量回退

人工 review 疑问：
`ORDER_ID_TYPE_PART_INDEX`、`ORDER_ID_SUBTYPE_PART_INDEX`、`ORDER_ID_SEQUENCE_PART_INDEX` 这类 index 常量反而降低直观性。协议类数字应该保留集中常量，但普通数组下标不需要常量化。

判断：
这条反馈成立。`ORDER_ID_PART_SEPARATOR = "-"`、`ORDER_ID_ROUTE_SPLIT_COUNT = 2`、`ORDER_ID_EXPECTED_PART_COUNT = 3` 描述的是 orderID 协议/格式约束，应继续保留；`0/1/2` 只是 `split()` 后本地 list 的位置，直接写 `parts[0]`、`parts[1]`、`parts[2]` 更容易读。

处理结果：
1. 删除 `ORDER_ID_TYPE_PART_INDEX`、`ORDER_ID_SUBTYPE_PART_INDEX`、`ORDER_ID_SEQUENCE_PART_INDEX`。
2. `OrderID.parse()` 改为直接读取 `parts[0]`、`parts[1]`、`parts[2]`。
3. 测试 `test_order_id_parser_exposes_named_format_constants` 增加保护：确认只导出 orderID 格式常量，不再导出下标常量。

TDD/验证记录：
```text
新增测试红灯：
test_order_id_parser_exposes_named_format_constants -> failed，失败点为 ORDER_ID_TYPE_PART_INDEX 仍存在

修复后：
test_order_id_parser_exposes_named_format_constants -> passed
ruff check envelope.py/test_zheng_protocol_business_minimum.py -> All checks passed
python -m py_compile envelope.py -> passed
git diff --check -> 通过，仅 LF/CRLF 提示
```

review 结论：
这条反馈成立，已修复。当前保留的是协议格式常量，去掉的是实现细节下标常量，符合“协议数字敏感、实现下标直写更清楚”的边界。

<a id="r11-order-id-format-source"></a>

### R11. orderID 三段格式协议出处

人工 review 疑问：
`ORDER_ID_PART_SEPARATOR = "-"`、`ORDER_ID_ROUTE_SPLIT_COUNT = 2`、`ORDER_ID_EXPECTED_PART_COUNT = 3` 的协议原文在哪里，哪些是协议直接给出的，哪些是实现推导？

协议出处：
1. 原始 Word 文档：`D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\vul\backend\docs\基础电信企业安全漏洞管理平台接口示例2025-V2.2(1)_1776952398_2.docx`
2. 对应抽取文本：`D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\vul\backend\docs\平台接口示例_text.txt:166`

关键原文：
```text
166: orderID（解释性、规范性问题）
167: 使用orderID = 一级指令+二级指令+19位随机整数，通过“-”链接
```

辅助整理文档：
1. `D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\vul\backend\docs\下级平台操作手册.md:37`：`orderID` 格式为 `一级指令-二级指令-19位随机数`。
2. `D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\vul\backend\docs\接口-SQL映射文档.md:41`：`orderID` 说明为 `{orderType}-{orderSubType}-{19位随机}`。
3. `D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\vul\backend\docs\接口示例-字段注释.md:53`：示例注释写明 `orderType-orderSubType-19位随机数`。

判断：
1. `ORDER_ID_PART_SEPARATOR = "-"` 直接来自“通过 `-` 链接”。
2. `ORDER_ID_EXPECTED_PART_COUNT = 3` 来自“一级指令 + 二级指令 + 19位随机整数”三段结构。
3. `ORDER_ID_ROUTE_SPLIT_COUNT = 2` 不是协议原文直接写的数字，而是为了按三段结构解析时只切前两个分隔符得到三段内容的实现约束。

review 结论：
这条记录用于补足 R10 的出处说明。保留 `-` 和三段数量有直接协议依据；`maxsplit=2` 是从协议三段格式推导出的解析实现，后续如果觉得它比直写更绕，可以再把 `ORDER_ID_ROUTE_SPLIT_COUNT` 回退为局部直写。

<a id="r12-protocol-definition-centralization"></a>

### R12. 协议定义是否已有集中地

人工 review 疑问：
当前项目里协议相关定义看起来分散，例如 orderID 格式来自文档原文，`orderType/orderSubType/dataType/dataSubType/statusCode/envelope` 又分散在不同代码文件里。需要确认是否已有一个“协议类集中定义”的位置。

核查结果：
目前只有局部集中，没有单一协议事实源。

1. `backend/app/core/constants.py`
   - 当前 feature 新增/复用的主要运行时协议数字中心。
   - 包含 `OrderType`、`DataType`、`OrderSubType`、产品漏洞工单 subtype 分组、dataType 反推、文件传输状态、平台日志默认值等。
   - 问题：它叫 `core/constants.py`，不只服务部委协议，也混有本地业务状态常量；从命名上看不像“协议规范中心”。

2. `backend/app/enums/assessment.py`
   - 更像历史协议附录码表。
   - `L2ResponseCode` 对应 A.2 响应码表。
   - `InterfaceCommandCode` 对应 A.3 接口指令码表，已经包含 11/12/21/22/101/201/301~309 等值。
   - 问题：当前 feature 的运行时代码主要用 `core.constants.OrderSubType`，这和 `InterfaceCommandCode` 存在语义重叠。

3. `backend/app/integrations/ministry_conn/models/envelope.py`
   - 当前统一入口实际使用的外层 envelope 和 orderID 解析模型。
   - 包含 `MinistryEnvelope`、`MinistryResponseEnvelope`、`OrderID.parse()` 以及 orderID 格式常量。
   - 问题：只覆盖信封/解析，不覆盖完整接口码表、字段表、文件传输约束。

4. `backend/app/schemas/common.py` 和 `backend/app/schemas/miit_response.py`
   - 也定义了外层请求/响应或 L2 响应结构。
   - 问题：与 `ministry_conn.models.envelope` 有概念重叠，容易形成多套外层结构。

5. `backend/app/schemas/device_management/report.py`
   - 数据传输请求/响应模型使用 `InterfaceCommandCode`。
   - 问题：属于某一批 schema，不是全局协议中心。

6. `cheng-mock-suite/mock_ministry/mocks/protocol_ministry_platform/contracts.py`
   - mock 侧维护路径和已知 subtype 覆盖范围。
   - 问题：这是外部 mock 的 contract，不是 backend 可直接复用的事实源。

7. `cheng-acceptance-tests/tests/common/ministry/cases.py` 和 `backend/tests/ministry_contract_templates.py`
   - 验收/测试样例里也维护接口号、orderID、payload 示例。
   - 问题：这些是测试契约样例，不适合作为生产代码唯一来源。

判断：
这说明当前项目已经有一些“协议定义岛”，但没有一个清晰的 `ministry protocol contract` 层。当前 feature 只是把本次修改范围内最危险的裸数字收敛到 `core/constants.py`，还没有解决全项目协议定义分散的问题。

建议：
后续适合单独开一个小型协议治理 feature，不和当前接口实现混在一起。目标可以是建立一个明确的协议模块，例如：
```text
backend/app/integrations/ministry_conn/protocol/
  codes.py        # orderType/dataType/orderSubType/statusCode 等协议码表
  envelope.py     # 外层信封、orderID 格式、加解密头字段名
  routes.py       # 接口号、方向、route family、handler 映射元数据
  file_contract.py# 文件上传字段、svcType、文件名/对象关联约束
```

迁移策略应保守：
1. 先确定 `InterfaceCommandCode` 与 `OrderSubType` 谁是最终事实源，避免继续双写。
2. 再让 backend、mock、acceptance tests 从同一份定义或生成物读取。
3. 最后再清理旧 schema/envelope 的重复定义。

review 结论：
当前没有一个真正的统一协议定义中心。这是 P2 级维护风险：短期不一定阻塞当前 feature，但后续继续做 307、设备管理、文件传输、运行证据接口时，重复码表和重复 envelope 定义会持续增加校对成本。

<a id="r13-inbound-base-diff"></a>

### R13. `inbound.py` 当前 feature base 差异复核

人工 review 疑问：
上一轮查看 `inbound.py` 时，用了 `origin/master...HEAD` 口径，可能把 `gate-ministry-entry-contract` 自己的统一网关底座变化也比较进来了。当前 feature 的 review 应该只看相对 base 的差异。

核查口径：

```text
当前 feature: zheng/20260705/feature/zheng-protocol-interfaces-5-8-15-24-29-32
当前 feature base: zheng/20260702/feature/gate-ministry-entry-contract
文件: backend/app/integrations/ministry_conn/routers/inbound.py
```

执行复核：

```text
git diff -- backend/app/integrations/ministry_conn/routers/inbound.py
git diff zheng/20260702/feature/gate-ministry-entry-contract...HEAD -- backend/app/integrations/ministry_conn/routers/inbound.py
git diff --stat zheng/20260702/feature/gate-ministry-entry-contract...HEAD -- backend/app/integrations/ministry_conn/routers/inbound.py
```

结果：
三条检查均无输出，说明 `inbound.py` 在当前 feature 工作区没有未提交改动，也没有相对当前 feature base 的提交差异。

review 结论：
`inbound.py` 不属于 `zheng-protocol-interfaces-5-8-15-24-29-32` 当前 feature 的改动项。上一轮描述的 caller public key、`X-Enc-Key-G`、统一加密 envelope、`X-Enc-Auth-Tag-File` 等内容，是 `gate-ministry-entry-contract` 底座相对 `master` 的变化；在本 feature review 里只能作为已存在 base 行为，不应作为本 feature 新增内容或问题来审。

<a id="r14-audit-service-current-feature-diff"></a>

### R14. `services/audit.py` 当前 feature 差异

人工 review 疑问：
`D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\vul\backend\app\integrations\ministry_conn\services\audit.py` 相对当前 feature base 改了什么？是否把 gate 统一网关内容也混进来了？

核查口径：

```text
base: zheng/20260702/feature/gate-ministry-entry-contract
当前工作区: zheng/20260705/feature/zheng-protocol-interfaces-5-8-15-24-29-32
文件: backend/app/integrations/ministry_conn/services/audit.py
diff: 174 insertions, 19 deletions
```

主要改动：

1. 协议数字收敛。
   - `DATA_ROUTE_IDEMPOTENCY_SUBTYPES` 从手写 `[201, 202, 203, 301...309]` 改为 `STATISTICS_DATA_SUBTYPES | DATA_TRANSFER_SUBTYPES`。
   - `_ORDER_ID_MODELS_BY_SUBTYPE` 从 `201: CommandStatistics` 这类裸数字改为 `OrderSubType.COMMAND_STAT: CommandStatistics`。
   - `is_data_route_idempotent()` 从 `order_type == 1/2` 和 `range(301, 310)` 改为 `OrderType`、`OrderSubType`、集中 subtype 集合。

2. 扩大当前 feature 需要强审计 reservation 的 `/receive` 路由。
   - 新增 `is_receive_route_audit_required()`。
   - 除原有 201/202/203 和 301-309 数据类幂等路由外，新增覆盖接口5/6产品漏洞工单 subtype 组，以及接口7/8预警任务 `OrderSubType.WARNING_TASK`。
   - 这个函数被 dispatcher 调用，用来决定 audit reservation 失败时是否 fail-closed，避免“业务执行了但审计/幂等记录没抢到”。

3. 允许关联回调响应写回 audit，但不抢走原 request owner。
   - 新增 `_is_correlated_task_callback_response()`：识别接口7/8预警任务的回调/回调尝试。
   - 新增 `_is_correlated_product_callback_response()`：识别接口5/6产品漏洞工单回调 subtype。
   - `_upsert_audit()` 以前遇到 `STATUS_RESPONDED` 且 `request_id` owner moved 就直接 `AuditOwnershipLost`；现在对“关联回调响应”放行，并保留原 `request_id`。
   - 目的：回调阶段可以更新响应审计内容，但不会把原请求阶段的审计 owner 改掉，避免并发或重试时误判。

4. 允许重复的非成功 ACK 更新响应体，但不偷 owner。
   - 新增 `_response_status_code()` 和 `_is_non_success_response()`。
   - 当旧响应和新响应都是非成功 `statusCode` 时，允许响应审计写入最新 response body，同时保留原 request owner。
   - 目的：malformed payload 或 validation error 的重复请求可以 replay/记录错误 ACK，不会因为 owner moved 让响应审计失败。

5. 接口32文件上传业务记录判重更细。
   - `data_route_has_existing_business_record()` 对 `OrderSubType.FILE_UPLOAD` 单独处理。
   - 如果只存在 `/file` 分片通道留下的 chunk-only `FileTransferRecord`，即 `svc_type == SvcType.OTHER`、`object_id is None`、`received_chunks` 是列表，则不把它当成接口32业务已完成记录。
   - 这样接口32的文件元数据请求可以继续补齐文件业务信息，不会被分片占位记录误判成 duplicate。

review 判断：

- 这个文件的改动属于当前 feature 的审计/幂等支撑，不是 `gate-ministry-entry-contract` 里的统一网关入口改动。
- 改动服务的接口范围正好对应当前 feature：接口5/6产品漏洞工单、接口7/8预警任务、接口29-32运行证据/文件通道中的 306 文件元数据。
- 当前生产代码里没有继续散落 `11/12/21/22/101/201...309/306` 这类协议敏感裸数字；剩下的 `rowcount != 1`、`limit(1)`、`replay_count + 1` 是普通实现计数，不属于协议码表问题。

<a id="r15-dispatcher-current-feature-diff"></a>

### R15. `services/dispatcher.py` 当前 feature 差异

人工 review 疑问：
`D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\vul\backend\app\integrations\ministry_conn\services\dispatcher.py` 改了什么？`is_data_route_idempotent` 是修改了还是换了 import？

核查口径：

```text
base: zheng/20260702/feature/gate-ministry-entry-contract
当前工作区: zheng/20260705/feature/zheng-protocol-interfaces-5-8-15-24-29-32
文件: backend/app/integrations/ministry_conn/services/dispatcher.py
diff: 43 insertions, 7 deletions
```

主要改动：

1. 审计策略函数从 `is_data_route_idempotent()` 换成 `is_receive_route_audit_required()`。
   - base 中 dispatcher import 的是 `is_data_route_idempotent`。
   - 当前 dispatcher import 的是 `is_receive_route_audit_required`。
   - 调用点从：

   ```python
   if is_data_route_idempotent(order_type, order_sub_type) and not audit_received:
   ```

   改成：

   ```python
   if is_receive_route_audit_required(order_type, order_sub_type) and not audit_received:
   ```

   - 结论：dispatcher 这里是换 import 和调用点，不是直接修改 `is_data_route_idempotent()`。不过 `is_data_route_idempotent()` 本身在 `audit.py` 里也被改成基于 `OrderType/OrderSubType` 和集中集合实现，并被新的 `is_receive_route_audit_required()` 继续复用。

2. fail-closed 范围扩大。
   - 旧逻辑只对 data route 幂等接口要求 audit reservation 成功。
   - 新逻辑对当前 feature 的 receive 路由也要求 audit reservation 成功：接口5/6产品漏洞工单、接口7/8预警任务，以及原有数据类路由。
   - 目的：避免这些会落业务闭环的接口在 audit 预占失败时仍然执行业务，造成无法 replay、无法去重或审计缺口。

3. 路由字段校验变严格。
   - 新增 `_strict_route_value()`：路由字段必须是真正的 `int`，不能靠 `int(value)` 静默转换字符串、bool 或其他类型。
   - 新增 `_ensure_matching_route_aliases()`：如果 payload 同时传 `orderType/dataType` 或 `orderSubType/dataSubType`，两边必须一致。
   - 新增 `_ensure_payload_matches_envelope_route()`：inner payload 的路由必须和外层 `orderID` 解析出的路由一致。
   - 这些失败会走 `param_decode_error`，不会错误分发到 handler。

4. 响应审计内容增加 `innerAck`。
   - 新增 `_audit_response_content(response, ack)`。
   - response audit 以前只记录加密后的 outer response body。
   - 当前会额外把 handler 明文 ACK 放到 `innerAck`，用于后续 duplicate/replay 能恢复业务 ACK，而不是只能看到 `rspMsgCnt`。

5. 成功码默认值从裸 `0` 改成枚举。
   - `_build_encrypted_response()` 中：

   ```python
   statusCode=ack.get("statusCode", L2ResponseCode.success.value)
   ```

   替代 base 的 `ack.get("statusCode", 0)`，符合本轮协议数字收敛要求。

review 判断：

- `is_data_route_idempotent` 没有从系统消失，也不是在 dispatcher 内被改逻辑；dispatcher 只是换成了更高一层的 `is_receive_route_audit_required`。
- 这个替换是为了把“数据类幂等路由”扩展成“当前 feature 所有需要强审计 reservation 的 receive 路由”。
- dispatcher 的其余改动主要是路由校验和 audit replay 质量提升，不是新增业务接口处理逻辑。

<a id="r16-file-service-current-feature-diff"></a>

### R16. `services/file_services.py` 当前 feature 差异

人工 review 疑问：
`D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\vul\backend\app\integrations\ministry_conn\services\file_services.py` 改动非常大，具体改了什么？`SAFE_FILE_ID_RE` 为什么改？`UNPACK_SUCCESS_MESSAGE` 和 `PENDING_CHUNKS_MESSAGE` 为什么写成 `\uXXXX`？

核查口径：

```text
base: zheng/20260702/feature/gate-ministry-entry-contract
当前工作区: zheng/20260705/feature/zheng-protocol-interfaces-5-8-15-24-29-32
文件: backend/app/integrations/ministry_conn/services/file_services.py
diff: 680 insertions, 107 deletions
```

主要改动：

1. 从“只落磁盘的分片上传”扩成“磁盘 + 数据库状态”的文件通道。
   - 新增 `FileTransferRecord` 落库。
   - 每个分片按 `(order_id, file_id, file_chunk_id)` 记录 pending/completed/failed 状态、已接收分片、解压结果和文件路径。
   - 对齐 SQL 里的唯一约束 `uk_file_chunk UNIQUE (order_id, file_id, file_chunk_id)`。

2. 新增文件传输状态机 helper。
   - `_record_file_transfer_state()`：创建或更新分片状态，处理 insert race，完成时同步所有相关分片行。
   - `_get_completed_file_transfer_record()`、`_get_failed_file_transfer_record()`、`_get_pending_file_transfer_chunk_record()`：支持重复请求 replay。
   - `_get_durable_file_transfer_chunk_ids()`：确认哪些分片已经有 durable DB 状态。
   - `_get_complete_durable_pending_chunks()`：已有 pending 状态但重试触发时，确认是否可以直接继续合并。

3. 分片文件发布改为不覆盖。
   - 新增 `_publish_chunk_without_overwrite()`。
   - 优先用 hard link，失败后用 `O_EXCL` 创建，保证同一个 chunk 已经存在时不会被后来的重复请求覆盖。
   - 遇到并发 winner 已发布的情况，会 replay 已有 pending 状态；遇到磁盘上有旧 part 但没有 durable DB 状态，会标记失败，避免把不可信旧文件当成本次上传。

4. receive 主流程变成幂等/可恢复。
   - 签名失败返回统一常量 `SIGNATURE_VERIFY_FAILED_MESSAGE`。
   - 解析 filename 只做一次，避免旧逻辑先 `_parse_chunk_filename()` 又手写 split 一遍。
   - 使用 `(orderID, fileID)` 级别锁，避免同一个文件同一时间并发处理。
   - 完成态重试直接 replay completed，不再读/覆盖分片。
   - 失败态局部重试直接 replay failed；单分片完整重试允许重新开始。
   - 收齐所有分片前返回 pending ACK。
   - 收齐后先确认 durable DB 分片状态，再 merge/decrypt/unpack；失败写 failed，成功写 completed。

5. 和接口32文件元数据打通。
   - 接口32会在 `DataTransferService.handle_platform_file_upload()` 里写 `FileTransferRecord` 元数据。
   - `/file` 分片通道现在能更新已有 metadata row 的 `received_chunks/unpack_status/unpack_message/file_path`，同时保留 `svc_type/object_id/reserved` 等接口32业务字段。
   - audit 侧也因此能区分“只有 chunk-only 占位记录”和“接口32业务元数据已完成记录”。

`SAFE_FILE_ID_RE` 的变化：

base 是：

```python
SAFE_FILE_ID_RE = re.compile(r"^[A-Za-z0-9][A-Za-z0-9._-]{0,127}$")
```

当前是：

```python
SAFE_FILE_ID_RE = re.compile(r"^[A-Za-z0-9][A-Za-z0-9.-]{0,63}$")
```

变化有两个目的：

1. 长度从最多 128 收紧到最多 64。
   - `FileTransferRecord.file_id` 模型是 `max_length=64`。
   - SQL 是 `file_id VARCHAR(64)`。
   - 接口32也显式检查 `len(file_id) > 64` 返回错误。
   - 所以 `/file` 分片文件名里的 `fileID` 也必须提前限制到 64，避免文件落盘成功但 DB 记录失败。

2. 去掉 `_`。
   - `/file` 文件名协议是 `{fileID}_{fileName}_{fileTotalChunk}_{fileChunkID}.tar.gz.bin`，下划线是字段分隔符。
   - 如果允许 fileID 本身包含 `_`，例如 `file_001_payload_1_1.tar.gz.bin`，现有解析会把 `fileID` 解析成 `file`，而不是 `file_001`，产生截断/碰撞风险。
   - 所以当前策略是：fileID 不允许 `_`，发现 `file_001` 这类值时要么解析为 `file`，要么在接口32元数据里直接拒绝。测试已覆盖 `file_001` 和 `_bad`。

`UNPACK_SUCCESS_MESSAGE` 和 `PENDING_CHUNKS_MESSAGE` 的 `\uXXXX`：

```python
UNPACK_SUCCESS_MESSAGE = "\u89e3\u538b\u6210\u529f"
PENDING_CHUNKS_MESSAGE = "\u7b49\u5f85\u66f4\u591a\u5206\u7247"
```

这不是 UTF-16 存储，也不是协议要求；这是 Python 的 Unicode escape 写法，改动前运行时值分别还是：

```text
解压成功
等待更多分片
```

从上下文看，写成 escape 的动机更像是避免历史中文字符串在 Windows/编码转换下出现乱码。它虽然运行结果正确，但可读性差；当前 review 口径已改成“这类运行期提示先统一用英文，真有需求再按产品要求改中文”，因此后续不再建议改回中文直写。

review 判断：

- 这个文件的大改动不是扩完整设备管理，而是为接口29-32里的文件通道/接口32元数据建立最小可靠闭环。
- `SAFE_FILE_ID_RE` 收紧是合理的：64 对齐 DB，去掉 `_` 避免协议文件名分隔符歧义。
- `\uXXXX` 消息常量不是错误，但不是协议要求；已在 R17 中改为英文默认提示。

<a id="r17-file-message-english"></a>

### R17. `/file` 默认提示改为英文

人工 review 反馈：

- `UNPACK_SUCCESS_MESSAGE = "\u89e3\u538b\u6210\u529f"`
- `PENDING_CHUNKS_MESSAGE = "\u7b49\u5f85\u66f4\u591a\u5206\u7247"`
- 这类提示统一用英文，代码更好阅读，确有需求时再按产品要求改中文。

处理结果：

1. `file_services.py` 默认提示已改为英文。

```python
UNPACK_SUCCESS_MESSAGE = "unpack completed"
PENDING_CHUNKS_MESSAGE = "waiting for more chunks"
```

2. `test_ministry_file_endpoint.py` 里原先直写中文或直写 pending 英文的 fixture/断言，已改为引用 `file_services.UNPACK_SUCCESS_MESSAGE` / `file_services.PENDING_CHUNKS_MESSAGE`。

3. `inbound.py` 的 `/file` 响应示例属于注释/展示文本，不纳入本次修改范围；刚才误扩大的示例改动已还原。

review 判断：

- 这是运行期默认消息常量的可读性调整，不改变 `unpackStatus` 的协议状态值，也不改变 `/file` 分片状态机逻辑。
- 如果后续产品/部委联调要求中文展示，应在统一协议翻译/映射层集中处理，而不是在业务流程里散落字符串。

<a id="r18-cheng-backend-conventions-diff-review"></a>

### R18. 按 `cheng-backend-conventions` 复查当前 feature diff

人工 review 目标：

以当前 feature base `zheng/20260702/feature/gate-ministry-entry-contract` 为基准，只看当前 feature 新增/修改的 backend diff，并按新建的 `cheng-backend-conventions` 检查：

1. 是否新增 `\uXXXX` human-readable 字符串。
2. 是否新增 `.format(...)` 或 `% (...)` 字符串格式化。
3. 是否新增协议相关裸数字且没有集中到协议/常量模块。

扫描结论：

1. 新增行未发现 `\uXXXX`。

```text
git diff --unified=0 ... -- backend | rg '^\+[^+].*\\u[0-9a-fA-F]{4}'
无命中
```

2. 新增行未发现 `.format(...)` 或 `% (...)` 操作符。

```text
git diff --unified=0 ... -- backend | rg '^\+[^+].*\.format\('
无命中

git diff --unified=0 ... -- backend | rg '^\+[^+].*%\s*\('
无命中
```

3. 发现新增 logger `%s` 参数化日志。按 Python logging 习惯这通常可接受，但新 skill 没给 logging 开例外；因此本 feature 应按 f-string 规范整改。

代表性位置：

- `backend/app/integrations/ministry_conn/services/audit.py:612`
- `backend/app/integrations/ministry_conn/services/audit.py:628`
- `backend/app/integrations/ministry_conn/services/dispatcher.py:531`
- `backend/app/integrations/ministry_conn/services/file_services.py:528`
- `backend/app/integrations/ministry_conn/services/file_services.py:642`
- `backend/app/integrations/ministry_conn/services/file_services.py:902`
- `backend/app/integrations/ministry_conn/services/file_services.py:1026`

判断：P3。运行行为不坏，但不符合新约定“string 等 format 使用 f 和 `{}` 表达式”。

处理结果：已改为英文 f-string，仅处理当前 feature 新增/改动的日志，不处理 base 遗留日志。

4. `dispatcher.py` 里仍有一个 `.format(...)`，但不是当前 feature 新增。

位置：

- `backend/app/integrations/ministry_conn/services/dispatcher.py:359`

核查结果：base 分支同一位置已有这段 `.format(...)`，当前 diff 没新增它。本轮不算当前 feature 新增违规；后续如做全量后端规范清理，可以单独处理。

5. 生产代码里发现一个当前 feature 新增的协议裸成功码 `0`。

位置：

- `backend/app/integrations/ministry_conn/handlers/register_handler.py:119`

当前代码：

```python
if status_code == 0:
    return None
```

判断：P3。`statusCode=0` 是协议成功码，应改为 `L2ResponseCode.success.value` 或等价集中常量，避免裸协议数字回流。

处理结果：已改为：

```python
if status_code == L2ResponseCode.success.value:
    return None
```

6. 测试 fixture 里仍有文件传输协议状态裸数字。

代表性位置：

- `backend/tests/test_ministry_file_endpoint.py:2058`
- `backend/tests/test_ministry_file_endpoint.py:2113`
- `backend/tests/test_ministry_audit_replay.py:925`
- `backend/tests/test_ministry_audit_replay.py:928`
- `backend/tests/test_zheng_protocol_business_minimum.py:2397`
- `backend/tests/test_zheng_protocol_business_minimum.py:2403`
- `backend/tests/test_zheng_protocol_business_minimum.py:2404`

这些主要是：

```text
svc_type=-1
transfer_status=0
direction=0
```

判断：P3。测试代码不会影响运行，但新 skill 明确把 tests 也纳入“协议数字不散落”的范围，应改为 `SvcType.OTHER`、`FileTransferStatus.PENDING`、`FileTransferDirection.RECEIVE` 等常量。

处理结果：已将实际测试 fixture/断言中的文件传输状态、方向、svcType 改为：

```text
SvcType.OTHER
SvcType.PLATFORM_LOG
FileTransferStatus.PENDING
FileTransferDirection.RECEIVE
```

复查说明：`test_zheng_protocol_business_minimum.py` 中仍保留少量 `"transfer_status=0"`、`"svc_type=-1"` 字符串，这是“禁止旧坏味道”的扫描清单本身，不是 fixture 或业务值，不能改掉。

review 结论：

- 当前 feature 新增代码已经没有 `\uXXXX` 遗留。
- 当前 feature 新增代码没有 `.format(...)` 或 `% (...)` 操作符；base 遗留 `.format(...)` 单独记录，不算本 feature 新增。
- 本轮发现的三类 P3 已修改：新增 logger `%s` 参数化日志、`register_handler.py` 的裸成功码 `0`、测试 fixture 的文件传输协议状态裸数字。

<a id="r19-chinese-comments-and-logs"></a>

### R19. 追加“注释尽量用中文”规范后的文案复查

人工 review 反馈：
`cheng-backend-conventions` 追加“注释尽量用中文”后，需要回看当前 feature 相对 base 的改动，把被我改成英文的解释性注释、docstring 和内部日志还原/翻译成中文。用户点名的例子包括：

- `FileService` 类 docstring 不应从“文件上传（分块传输）服务。”改成英文。
- `logger.error(f"解压 tar.gz 失败: {e}", exc_info=True)` 这类内部日志不应被改成英文。

核查边界：

- 对比基准：`zheng/20260702/feature/gate-ministry-entry-contract`。
- 检查范围：当前 feature 新增或修改的 `backend/app` diff 中的注释、docstring、内部 logger 文案。
- 保留英文的范围：协议 ACK 字段、`statusText/errorMsg/ackMsg`、`unpackMessage` 默认值等对外或协议响应文本。此前 R17 已确定 `/file` 默认运行期提示用英文，避免和本轮注释规范互相打架。

处理结果：

1. `backend/app/integrations/ministry_conn/services/file_services.py`
   - 模块/类/方法 docstring 恢复或改为中文。
   - 分片接收、解析、合并、解密、解压、清理相关注释改为中文。
   - 本轮新增/改动的内部 logger 文案改为中文。
   - `UNPACK_SUCCESS_MESSAGE = "unpack completed"`、`PENDING_CHUNKS_MESSAGE = "waiting for more chunks"` 保持英文，这是运行期协议响应文本，不按注释规则处理。

2. `backend/app/integrations/ministry_conn/services/audit.py`
   - 新增的 replay 检查失败日志改为中文：`部委业务重放检查失败`。

3. `backend/app/integrations/ministry_conn/services/dispatcher.py`
   - 新增的 receive route 审计预占失败日志改为中文：`部委接收路由审计预占失败`。

4. `backend/app/integrations/ministry_conn/handlers/task_handler.py`
   - 新增的接口8回调已记录日志改为中文。

5. `backend/app/integrations/ministry_conn/services/task_service.py`
   - 新增的回调更新已有任务日志改为中文。

6. `backend/app/services/data_transfer_service.py`
   - 新增段落注释 `Policy negotiation`、`Lower platform file upload` 改回中文标题。

复查命令：

```text
git diff --unified=0 zheng/20260702/feature/gate-ministry-entry-contract -- backend/app | Select-String -Pattern '^\+[^+].*logger\.'
git diff --unified=0 zheng/20260702/feature/gate-ministry-entry-contract -- backend/app | Select-String -Pattern '^\+[^+].*#'
git diff --unified=0 zheng/20260702/feature/gate-ministry-entry-contract -- backend/app | Select-String -Pattern '^\+[^+].*"""'
git diff --unified=0 zheng/20260702/feature/gate-ministry-entry-contract -- backend/app/integrations/ministry_conn/services/audit.py backend/app/integrations/ministry_conn/services/dispatcher.py | Select-String -Pattern '^\+[^+].*(部委业务重放检查失败|部委接收路由审计预占失败|Ministry business replay|Ministry audit reservation)'
```

review 结论：
- 当前 feature 新增/改动的解释性注释和 docstring 已按项目维护习惯使用中文。
- 当前 feature 新增/改动的内部 logger 文案已改为中文。
- 保留英文的字符串主要是协议响应、错误字段和此前已确认的 `/file` 默认提示，不属于“注释尽量用中文”的整改范围。
- `git diff --check` 未报 whitespace 错误；bundled Python `py_compile` 已通过本轮触碰的 6 个 Python 文件。

<a id="r20-data-type-protocol-source"></a>

### R20. `data_type_for_subtype()` 的协议来源

人工 review 疑问：
`register_handler.py` 中从裸判断：

```python
1 if order_sub_type in (201, 202, 203) else 2
```

改为：

```python
data_type_for_subtype(order_sub_type)
```

那么这里的“统计类”和“传输类”是否是协议文档中定好的？

核查结论：
是，`dataType` 的一级分类和 `dataSubType` 的二级分组来自协议/现有 schema，不是当前 feature 临时发明的规则。

核查依据：

1. 当前项目已有协议 schema 写明 `dataType` 是“一级数据类别”，说明为 `1- 业务统计,2-设备管理`。
   - `backend/app/schemas/device_management/report.py:110`

2. 协议示例抽取文本的接口列表把 `数据传输接口` 下分成：
   - `业务统计指令`：指令统计表上报、台账统计表上报、系统漏洞表上报，对应当前代码里的 `201/202/203`。
   - `设备管理` 以及后续平台注册、策略协商、事件、状态、日志、文件、测试数据、安全设备注册/查询等，对应当前代码里的 `301~309`。
   - `backend/docs/asset_text.txt:2`

3. 当前代码集中表达为：
   - `DataType.STATISTICS = 1`
   - `DataType.TRANSFER = 2`
   - `STATISTICS_DATA_SUBTYPES = {201, 202, 203}`
   - `DATA_TRANSFER_SUBTYPES = {301, 302, 303, 304, 305, 306, 307, 308, 309}`
   - `backend/app/core/constants.py:12`

命名说明：
代码里的 `TRANSFER` 是工程侧命名，用来表示 `dataType=2` 这一组数据传输/设备管理相关子类型。协议资料中这组有时写作“设备管理”，有时处在“数据传输接口”大类下；后续协议中心化 feature 应该统一翻译命名，避免 `TRANSFER` 和“设备管理”两个说法让维护者困惑。

review 结论：
`data_type_for_subtype()` 等价于原来的 `201/202/203 -> 1，其他 -> 2` 判断，并且更符合协议数字集中定义规范。需要注意的只是命名可读性：`DataType.TRANSFER` 可以在后续协议中心化时考虑改成更贴近原文的名字或补 alias。

<a id="r21-ministry-task-service-diff"></a>

### R21. `ministry_conn/services/task_service.py` 当前 feature 差异

人工 review 疑问：
`backend/app/integrations/ministry_conn/services/task_service.py` 改了什么？为什么看起来 `Task` 增加了很多内容？

核查口径：

```text
base: zheng/20260702/feature/gate-ministry-entry-contract
文件: backend/app/integrations/ministry_conn/services/task_service.py
diff: 61 insertions, 7 deletions
```

关键结论：
`backend/app/models/task.py` 相对 base 没有 diff。`tsk_proc_indication`、`prc_vul_num`、`prc_pw_num`、`to_prc_ast_num`、`prc_ast_num`、`ex_rsn_lst`、`ex_rsn_num_lst`、`log_num`、`vul_info_lst`、`response_payload` 这些字段在 base 的 `Task` 模型里已经存在。本轮不是新增表字段，而是 service 开始在接口8回调场景填这些已有字段。

主要改动：

1. 协议数字改为常量。
   - `-1` 改为 `UNKNOWN_PROTOCOL_COUNT`。
   - 默认 `orderType=2` 改为 `OrderType.TASK`。
   - 默认 `orderSubType=0` 改为 `OrderSubType.UNKNOWN`。
   - 默认 `ctxCode=0` 改为 `DEFAULT_CONTEXT_CODE`。
   - 默认本地状态 `"0"` 改为 `LOCAL_TASK_STATUS_PENDING`。

2. 新增回调识别 helper。
   - `is_task_callback_attempt(payload)`：只要 payload 带 `tskRspParams` 或 `vulInfoLst`，就认为它尝试走接口8回调语义。
   - `is_task_callback_payload(payload)`：当前真正落回调字段时要求 `tskRspParams` 有值。

3. 新增 `_apply_task_callback_fields()`。
   该函数把接口8回调 payload 写回已有 `Task`：
   - `vulInfoLst` -> `Task.vul_info_lst`
   - `tskRspParams.tskProcIndication`
   - `prcVulNum`
   - `prcPwNum`
   - `toPrcAstNum`
   - `prcAstNum`
   - `exRsnLst`
   - `exRsnNumLst`
   - `logNum`
   - `response_payload`
   - `status = LOCAL_TASK_STATUS_COMPLETED`
   - `update_time = now`

4. `create_ministry_task()` 现在遇到已有 `orderID` 时，如果本次是接口8回调，会更新已有 `Task`，而不是只返回 existing。
   这和 `task_handler.py` 的逻辑配合：接口8必须关联已有接口7请求任务，不能创建孤儿 callback-only evidence。

5. 新建 `Task` 时也会读取 `tskRspParams` 字段。
   这是为了兼容 handler 内部的 late-visible/并发路径；但正常接口8回调如果找不到已有接口7任务，会在 `task_handler.py` 里返回 `id_not_found`，不会靠这里新建孤儿回调。

review 判断：
- 改动边界属于接口7/8最小闭环：接口7请求仍落 `Task + DetectionTask`，接口8回调只更新已有 `Task` evidence。
- `Task` 字段看起来变多，是因为原本已有的回调字段现在被填充，不是本轮新增模型字段。
- 这类字段是协议回调 evidence，放在 `Task` 行里能让同一个 `orderID` 的请求、回调、审计 replay 关系更清楚。

<a id="r22-task-callback-field-block"></a>

### R22. `create_ministry_task()` 中新增回调字段赋值块

人工 review 疑问：
下面这段在 `Task(...)` 构造参数中是新增的，应该怎么理解？

```python
vul_info_lst=payload.get("vulInfoLst"),
tsk_proc_indication=rsp_params.get("tskProcIndication"),
prc_vul_num=rsp_params.get("prcVulNum", UNKNOWN_PROTOCOL_COUNT),
prc_pw_num=rsp_params.get("prcPwNum", UNKNOWN_PROTOCOL_COUNT),
to_prc_ast_num=rsp_params.get("toPrcAstNum", UNKNOWN_PROTOCOL_COUNT),
prc_ast_num=rsp_params.get("prcAstNum", UNKNOWN_PROTOCOL_COUNT),
ex_rsn_lst=rsp_params.get("exRsnLst"),
ex_rsn_num_lst=rsp_params.get("exRsnNumLst"),
log_num=rsp_params.get("logNum", UNKNOWN_PROTOCOL_COUNT),
```

字段语义：
这些字段不是接口7请求任务本身的调度字段，而是接口8回调结果字段：

- `vulInfoLst`：回调携带的漏洞数据快照。
- `tskProcIndication`：任务处理指示。
- `prcVulNum`：已处理产品漏洞数量。
- `prcPwNum`：已处理弱口令数量。
- `toPrcAstNum`：待处理资产数量。
- `prcAstNum`：已处理资产数量。
- `exRsnLst` / `exRsnNumLst`：未排查原因及数量分布。
- `logNum`：日志数量。

普通接口7请求：
payload 通常只有 `tskReqParams`，没有 `tskRspParams` / `vulInfoLst`。这段赋值会得到 `None` 或 `UNKNOWN_PROTOCOL_COUNT(-1)`，等价于模型默认值，不改变请求任务语义。

接口8回调：
payload 会带 `tskRspParams`，这些字段会被写入 `Task`，用于保留回调 evidence。正常路径下，`task_handler.py` 会要求回调先关联已有接口7请求任务，找不到已有任务时返回 `id_not_found`，避免创建孤儿回调 evidence。

可读性判断：
当前代码曾经在构造器赋值和下面的 `_apply_task_callback_fields(task, payload)` 里重复写回调字段。语义上可以理解为双保险，但维护上更清晰的写法是把回调字段集中到 `_apply_task_callback_fields()`，`Task(...)` 构造器只保留请求字段和默认状态。当前已按这个方向收敛。

review 结论：
- 这段新增字段是为了保存接口8回调 evidence，不是新增 `Task` 模型字段。
- 对普通接口7请求，现在只依赖 `Task` 模型默认空值/无效值，不再在构造器里显式写回调字段。
- 接口8回调字段统一只在 `_apply_task_callback_fields()` 中写入，减少重复赋值。

<a id="r23-data-transfer-service-diff"></a>

### R23. `data_transfer_service.py` 当前 feature 差异

人工 review 疑问：`backend/app/services/data_transfer_service.py` 相对 base 大幅改动，具体改了什么，是否属于当前 feature 的接口范围？

核查口径：
```text
base: zheng/20260702/feature/gate-ministry-entry-contract
文件: backend/app/services/data_transfer_service.py
diff: 780 insertions, 134 deletions
```

整体判断：
这次大改主要集中在当前 feature 的数据传输接口闭环，尤其是接口15、24、29、30、31、32。base 版很多处理是“字段不存在也给默认值、落库后直接成功 ACK”；当前版改成“先按协议字段校验，缺字段/类型错/枚举错返回错误 ACK，成功后才落库”，同时把协议数字从裸值改为 `OrderSubType`、`L2ResponseCode`、日志枚举、文件状态等常量/枚举。

主要改动：
1. 公共响应与校验能力
   - `_make_inner_rsp()` 从硬编码 `201/202/203 -> dataType=1，否则 dataType=2` 改为 `data_type_for_subtype()`。
   - 新增 `_make_inner_error_rsp()`，支持 `missing_required_param`、`param_decode_error` 等错误 ACK。
   - 新增协议字符串、hash、时间戳、日志枚举校验 helper，减少各接口重复手写。

2. 接口15 策略协商
   - 支持 `polyReqParams`，并兼容旧字段 `policyReqParams`。
   - `reptPerd/sycPerd/reptNum/sycNum` 必须存在且为整数，不合法直接错误 ACK。
   - 协商值会按本地边界收敛，并写入/更新 `PolicyNegotiation`。
   - `business_scene/status/perdType` 等裸数字改为常量。

3. 接口24 安全设备指令
   - base 版只要有 `devHash` 且查到设备，就把 `req_act` 固定写成 `1`，最后总是成功 ACK。
   - 当前版要求 `registerReqParams` 为对象，`engHash/devHash` 存在，`reqAct` 存在且落在协议允许集合中。
   - 查不到设备时返回带 `cmdRslt=device not found` 的业务响应；查到设备才更新 `DetectionTool.req_act`。

4. 接口29 事件上报
   - base 版会从 `inner_msg` 或 `eventInfoReqParams` 里兜底取值，缺字段也用 `outer.orgCode`、`platform event` 等默认值落库。
   - 当前版要求 `eventInfoReqParams`、`eventID/eventType/eventSource/eventDescription/devHash` 等关键字段有效。
   - `eventType` 会用 `EventType` 校验；`eventArgs` 有值时和 `eventID` 一起 JSON 化保存，便于保留原始协议信息。

5. 接口30 状态上报
   - base 版允许空 `devHash` 落 `DeviceStatus`。
   - 当前版先校验 `devInfoReqParams` 类型和 `devHash`，合法后才保存设备状态。

6. 接口31 日志上报
   - base 版缺 `logID` 会生成 UUID，时间戳解析失败会用当前时间，缺 `devHash` 会生成本平台 hash，日志类型/级别/结果是裸数字默认值。
   - 当前版要求 `dataFileID`、`logInfo`、`hash`、`chainHash`、`timeStamp`、`logID`、`devHash` 等协议字段有效。
   - 校验日志枚举和长度后，再调用 `LedgerLogService.record()`；`protocol_hash/protocol_chain_hash` 也会保存。

7. 接口32 文件上传元数据
   - base 版会在缺 `fileID` 时用 `orderID/index/fileName` 生成 hash 型内部 `file_id`，并直接新增 `FileTransferRecord`。
   - 当前版要求 `data.fileInfoLst` 非空，逐项校验 `fileName`、协议 `fileID`，复用 `/file` 通道的 `_validate_file_id()`，同一请求内重复 fileID 会报错。
   - 文件元数据改为按 `order_id + file_id + first_chunk_id` upsert，状态/方向/分块数使用集中常量，与真实 `/file` 分块上传记录对齐。
   - `_platform_file_record_id()` 不再生成 hash 内部 ID，而是返回协议 fileID，方便和 `/file` 通道、审计记录、联调报文对账。

review 结论：
- 这次改动属于当前 feature 的接口范围，不是在这里塞完整设备管理。
- 改动的核心价值是把 15/24/29/30/31/32 从“宽松成功”变成“协议可验收、错误可定位、数据可追溯”。
- 文件确实变长，后续协议中心化 feature 可以把这些协议校验 helper 进一步拆到 `ministry_conn/protocol/` 之类的集中路径，但当前 feature 里至少已经避免了新增协议数字继续散落。

<a id="r24-work-order-service-diff"></a>

### R24. `work_order_service.py` 当前 feature 差异

人工 review 疑问：`backend/app/services/work_order_service.py` 改了什么？`handle_prod_vul_order_response()` 修改前后是否等义？尤其 base 版看起来无论 `wo` 是否存在，最后都会统一给 `inner_rsp` 成功 ACK。

核查口径：
```text
base: zheng/20260702/feature/gate-ministry-entry-contract
文件: backend/app/services/work_order_service.py
diff: 109 insertions, 31 deletions
```

整体改动：
1. 协议数字收敛。
   - `order_type=1` 改为 `OrderType.WORK_ORDER`。
   - 本地工单状态 `0/2` 改为 `LOCAL_WORK_ORDER_STATUS_PENDING/COMPLETED`。
   - ACK 成功码 `0` 改为 `L2ResponseCode.success.value`。

2. 产品漏洞工单新增公共响应 helper。
   - 新增 `_prod_vul_inner_rsp()`，统一生成接口5/6产品漏洞工单 ACK。
   - 该 helper 支持传入 `status_code/status_text/extra`，所以既能生成成功 ACK，也能生成 `id_not_found` 等错误 ACK。

3. 接口5请求落库增强。
   - `handle_prod_vul_order_request()` 新增重复 `orderID` 检查；重复请求直接返回成功 ACK，不重复插入 `WorkOrder`。
   - 新增保存 `dispatch_params` 和 `original_payload`，用于保留接口5原始请求 evidence。

4. 接口6回调关联逻辑改变。
   - base 版只按 `outer.orderID` 查 `WorkOrder`。
   - 当前版通过 `_prod_vul_request_order_ids_for_response()` 把接口6回调 subtype 映射回接口5请求 subtype。例如回调 `21/22` 会映射到请求 `11/12`，并拼出关联请求 orderID 一起查询。
   - 这样能处理“接口6回调用回调 orderID，但业务上要更新接口5请求工单”的场景。

5. 接口6回调落库增强。
   - 找到关联 `WorkOrder` 后，除了更新 `status/handle_result/dst_vul_stat/suc_vul_num/order_desc`，还会写入 `response_payload`，保留接口6原始回调 evidence。

等义判断：
不完全等义。差异就在用户指出的 `inner_rsp` 分支上。

base 版逻辑是：
```python
wo = result.scalar_one_or_none()
if wo:
    更新 WorkOrder

inner_rsp = success ACK
return inner_rsp
```

所以 base 版无论 `wo` 是否存在，都会成功 ACK；找不到工单时不会落库，也不会告诉对方 ID 不存在。

当前版逻辑是：
```python
wo = result.scalar_one_or_none()
if not wo:
    return id_not_found ACK

更新 WorkOrder
flush()
return success ACK
```

也就是说：
- 找到关联接口5请求工单：语义基本延续，并额外保存 `response_payload`。
- 找不到关联接口5请求工单：语义发生变化，从“静默成功”改为 `id_not_found` 错误 ACK。

review 结论：
- 这不是机械等义重构，而是接口5/6闭环修复的一部分。
- 之前的“无论 `wo` 是否存在都成功 ACK”会造成协议 ACK 通过但业务没有落地，属于这轮 review 里反复提到的假成功风险。
- 当前版通过 `21/22 -> 11/12` 关联请求 orderID，并在找不到请求时返回 `id_not_found`，更符合“接口6回调必须关闭/更新已有接口5工单”的验收目标。

<a id="r25-vul-sql-diff"></a>

### R25. `backend/sql/vul.sql` 当前 feature 差异

人工 review 疑问：`backend/sql/vul.sql` 这个新增是什么？

核查口径：
```text
base: zheng/20260702/feature/gate-ministry-entry-contract
文件: backend/sql/vul.sql
diff: 12 insertions, 1 deletion
```

先纠正口径：这不是新增文件。`vul.sql` 在 base 已存在，当前 feature 只改了两处。

第一处：`file_transfer_record` 唯一键。
```sql
- CONSTRAINT uk_file_chunk UNIQUE (file_id, file_chunk_id)
+ CONSTRAINT uk_file_chunk UNIQUE (order_id, file_id, file_chunk_id)
```

用途：
- 服务当前接口32和 `/file` 分块上传闭环。
- 当前代码按 `orderID + fileID + fileChunkID` 查询和 upsert `FileTransferRecord`。
- 协议里的 `fileID` 是文件维度标识，不能假设全平台永久唯一；不同 `orderID` 下可能复用同一个 `fileID/chunk`。
- 所以唯一键需要带上 `order_id`，否则不同接口32/文件上传事务可能互相冲突。

对应代码：
- `backend/app/integrations/ministry_conn/services/file_services.py` 按 `order_id/file_id/file_chunk_id` 查找和写入分块记录。
- `backend/app/services/data_transfer_service.py` 的接口32文件元数据也按同一组键 upsert。
- `backend/tests/test_zheng_protocol_business_minimum.py` 有字符串断言确保 SQL 约束是 order-scoped。

第二处：给 `ledger_log` 补接口31协议 hash 字段。
```sql
DO $$
BEGIN
    IF to_regclass('public.ledger_log') IS NOT NULL THEN
        ALTER TABLE ledger_log ADD COLUMN IF NOT EXISTS protocol_hash VARCHAR(64);
        ALTER TABLE ledger_log ADD COLUMN IF NOT EXISTS protocol_chain_hash VARCHAR(64);
        COMMENT ON COLUMN ledger_log.protocol_hash IS 'Interface31 inbound protocol hash assertion';
        COMMENT ON COLUMN ledger_log.protocol_chain_hash IS 'Interface31 inbound protocol chainHash assertion';
    END IF;
END $$;
```

用途：
- 接口31入站日志报文自带 `hash` / `chainHash`。
- 本地 `LedgerLogService` 仍会计算自己的 `hash` / `chain_hash`，用于本地链式台账。
- 新增 `protocol_hash/protocol_chain_hash` 是为了把部委入站报文里的断言值原样保存下来，方便联调排错和审计对账。

对应代码：
- `backend/app/models/ledger_log.py` 新增 `protocol_hash/protocol_chain_hash` 字段。
- `backend/app/services/ledger_log.py` 的 `record()` 新增同名参数并写入 `LedgerLog`。
- `backend/app/services/data_transfer_service.py` 的接口31解析 `logInfo.hash/chainHash` 后传入 `LedgerLogService.record()`。

review 风险与修复：
1. 既有库迁移风险。
   - 修改 `CREATE TABLE file_transfer_record` 的唯一约束只影响新建表。
   - 如果目标库已经有旧约束 `uk_file_chunk UNIQUE(file_id, file_chunk_id)`，单靠这里不会自动 drop/recreate。
   - 已修复：`vul.sql` 在 `file_transfer_record` 定义后新增迁移 DO block，检查 `uk_file_chunk` 当前列集合；如果不是 `order_id,file_id,file_chunk_id`，会先 drop 旧约束再创建新约束。

2. SQL 文件归属风险。
   - `ledger_log` 主表定义在 `backend/sql/log.sql`，但这次字段补丁放在 `backend/sql/vul.sql` 末尾。
   - 如果执行顺序是 `log.sql -> vul.sql`，这个 DO block 能补字段。
   - 如果执行顺序是 `vul.sql -> log.sql`，DO block 当时找不到 `ledger_log` 会跳过，后续 `log.sql` 创建出的 `ledger_log` 仍然没有这两个字段。
   - 已修复：删除 `vul.sql` 末尾的 `ledger_log` DO block；在 `log.sql` 的 `ledger_log` 主表定义、已建表迁移段和列注释里统一维护 `protocol_hash/protocol_chain_hash`。

回归保护：
- `backend/tests/test_zheng_protocol_business_minimum.py` 增加断言，要求 `vul.sql` 同时包含 order-scoped 唯一约束和旧约束迁移逻辑。
- 同一测试文件增加断言，要求 `ledger_log.protocol_hash/protocol_chain_hash` 只由 `log.sql` 维护，不再放回 `vul.sql`。

review 结论：
- 这两处改动分别服务接口32文件闭环和接口31日志审计闭环，属于当前 feature 范围。
- 当前已补齐数据库结构表达：新建库和既有库都能得到 order-scoped 文件分块唯一键；`ledger_log` 入站协议 hash 字段回到 `log.sql` 所属位置。

<a id="r26-ministry-contract-templates-diff"></a>

### R26. `tests/ministry_contract_templates.py` 当前 feature 差异

人工 review 疑问：`backend/tests/ministry_contract_templates.py` 增加了很多内容，整体用途不清楚。

核查口径：
```text
base: zheng/20260702/feature/gate-ministry-entry-contract
文件: backend/tests/ministry_contract_templates.py
diff: 206 insertions, 13 deletions
```

整体判断：
这个文件不是业务实现，也不是 handler/service。它是测试用的“协议样例仓库”：把部委入站接口的最小合法 payload 集中放在 `receive_contract_cases()`，让多组测试复用同一份标准样例，避免每个测试函数自己手写一份报文。

结构说明：
1. `ReceiveContractCase`
   - 表示一个 `/api/ministry/receive` 入站接口样例。
   - 保存接口号、endpoint、payload、orderID，以及期望响应字段。
   - 本次新增 `type_field/sub_type_field/route_type/route_sub_type`，是因为当前 feature 同时有两类协议路由字段：
     - 接口5/6/7/8 使用 `orderType/orderSubType`。
     - 接口15/24/29/30/31/32 使用 `dataType/dataSubType`。
   - base 版只按 `dataType/dataSubType` 写死，无法覆盖接口5/6/7/8。

2. `ContractHandler`
   - 这是测试 fake handler，不是真实业务 handler。
   - 它只是把收到的 type/subType 回显成 inner ACK，帮助测试 dispatcher 是否按正确路由调用 handler。
   - 本次同步改成兼容 `orderType/orderSubType` 和 `dataType/dataSubType`。

3. `receive_contract_cases()`
   - 这是文件新增最多的地方，主要是一组标准 payload。
   - 每个 case 都是当前 feature 某个接口的最小合法报文。

新增/调整的 case：
- 接口5：`interface_5_product_vul_workorder_request_11`
  产品漏洞工单请求，走 `orderType=1/orderSubType=11`。
- 接口6：`interface_6_product_vul_workorder_callback_21`
  产品漏洞工单回调，走 `orderType=1/orderSubType=21`。
- 接口7：`interface_7_warning_task_request_101`
  预警任务请求，走 `orderType=2/orderSubType=101`。
- 接口8：`interface_8_warning_task_callback_101`
  预警任务回调，走 `orderType=2/orderSubType=101`，携带 `tskRspParams/vulInfoLst`。
- 接口15：`interface_15_policy_302`
  策略协商标准字段 `polyReqParams`。
- 接口15兼容样例：`interface_15_policy_302_legacy_field`
  旧字段名 `policyReqParams`，用于确认兼容逻辑。
- 接口24：`interface_24_device_command_309`
  安全设备指令，当前实现要求 `registerReqParams.engHash/reqAct`。
- 接口29：`interface_29_platform_event_303`
  平台事件上报，补齐 `eventType/devHash` 等必填字段。
- 接口30：`interface_30_platform_status_304`
  平台状态上报，携带 `devInfoReqParams`。
- 接口31：`interface_31_platform_log_305`
  平台日志上报，携带 `logInfo.hash/chainHash`，用于验证入站协议 hash 保存。
- 接口32：`interface_32_platform_file_306`
  文件元数据上报，携带 `data.fileInfoLst`。

一个容易混淆的变化：
base 里有 `interface_17_test_data_307_tst_type_1`，当前这里移除了。原因是当前 feature 目标不是 307 测试数据交互，而是接口5/6/7/8/15/24/29/30/31/32。307 属于前面讨论过的另一个 feature/主线，不应继续混在这个 contract matrix 里。

这些样例被谁使用：
- `backend/tests/test_ministry_contract_templates.py`
  用它们做路由合同测试：确认 `/api/ministry/receive` 能按 type/subType 找到 handler，并返回加密 ACK。
- `backend/tests/test_zheng_protocol_business_minimum.py`
  用 `_case_payload(case_id)` 取同一份 payload，测试真实 service/handler 的最小业务闭环。

review 结论：
- 文件变大主要是协议样例数据变多，不是新增复杂逻辑。
- 这里保留协议字面值是有意的：它模拟外部部委报文，方便肉眼和协议原文对照；业务代码里的协议数字仍应走常量/枚举。
- 可读性确实一般，后续可以按接口分段加注释或拆 builder，但当前内容本身属于当前 feature 测试范围。

<a id="r27-ui-query-edit-report-flow"></a>

### R27. 主入口落库、页面编辑与主动回传链路

对接人员描述的目标流程：

```text
部侧下发 -> /api/ministry/receive -> 本地 DB
-> 前端列表/详情查询 -> 页面编辑处置
-> 通过另一条后端业务 API 主动回传部侧
```

协议方向核对：

- 接口5：部到省，产品漏洞工单请求。
- 接口6：省到部，产品漏洞工单结果回传。
- 接口7：部到省，产品漏洞预警任务。
- 接口8：省到部，预警任务结果回调。
- 接口15：部到省，部侧发起策略协商。
- 接口29/30/31/32：省到部，属于页面或后台主动上报，不应以本地 `/api/ministry/receive` 作为生产起点。

代码链路判断：

1. 接口5/6产品漏洞工单
   - `/api/ministry/receive` 能把接口5保存到 `work_order`，接口6能关联接口5并回写完成状态和结果。
   - `backend/app/api/work_order.py` 只有四个协议直连接口，没有 `WorkOrder` 列表、详情、编辑、关联漏洞或上报业务 API。
   - `WorkOrderInstruction.vue`、`WorkOrderVulnDisposal.vue` 使用 `mockList`；`WorkOrderDetail.vue` 的保存、生成文件和上报仅延时后提示成功，没有 HTTP 请求。
   - 结论：入口落库成立；页面查询、编辑和接口6主动回传均未接通。当前把接口6报文再次送入本地接收 handler，只能验证“接收回调后更新”，不能证明省侧能主动发送接口6。

2. 接口7/8产品漏洞预警任务
   - 接口7入站会写 `task`，创建 `detection_task`，并在事务提交后注册调度。
   - 前端通过 `GET /api/tasks` 和 `GET /api/tasks/{id}` 查询真实数据，这一段成立。
   - 后端已有 `PUT /api/tasks/{id}`，但前端未封装或调用；页面 `canEdit()` 只允许 `order_sub_type=104/105`，接口7的 `101` 不可编辑。
   - 页面“上报”调用 `/api/ministry/upload/product-vul` 或 `/api/ministry/upload/pwd-dict`，对应接口11/12，不是接口8。
   - 代码存在接口8 schema 和接收/落库逻辑，但未找到从页面处置结果组装接口8并调用 `push_to_ministry()` 的业务路由。
   - 结论：入口落库和页面查询成立；接口7页面编辑、处置结果保存及接口8主动回传未闭环。

3. 接口15策略协商
   - 接口15入站 `handle_policy_negotiation()` 写 `policy_negotiation` 表。
   - 前端策略页面的 GET/POST 使用 `key_value_store` 中的策略 key，未查询 `policy_negotiation`。
   - 页面 POST 会主动向部侧发送 302 并写协商历史，但它没有读取并编辑接口15刚落下的那条记录。
   - 结论：协议入站和页面策略能力分别存在，但存储口径未打通，不能形成“部侧下发 -> 页面打开并编辑”链路。

4. 接口24
   - 入站会按 `engHash` 找 `detection_tool` 并更新 `req_act`。
   - 前端安全设备查询可以观察设备状态，但没有指令历史、详情和处理回传页面。
   - 结论：可见性部分成立，完整页面处置链不成立。

5. 接口29/30/31/32
   - 协议方向是省到部，生产流程应从页面或后台任务发起，不是先由本地统一入口接收。
   - 接口29页面 POST 会创建 `PlatformEvent` 并调用上游；但成功后没有把生成的 `order_id`、`report_time` 写回事件记录。
   - 接口30页面 `is_report=1` 会组装 304 并调用上游，成功后保存本地监控数据和最后上报时间，链路基本存在。
   - 接口31只有协议 handler 和 `LedgerLog` 落库，没有前端日志查询/编辑/主动上报业务 API。
   - 接口32页面上报调用 `compress_and_upload()` 直接走文件分片通道；没有先发送 306 文件元数据，因此更接近接口33文件通道，不是完整接口32+文件分片链路。

整体结论：

- 对接人员描述的流程方向是正确的，但当前代码只完成“统一入口接收、协议校验、业务落库和本地模拟回调处理”。
- 真正通过前端闭环验收时，阻断点是接口5/6、7/8和15；接口31也缺页面业务层，接口32页面路径缺306元数据步骤。
- 本地 contract 把省到部报文送进 `/api/ministry/receive` 可以验证接收侧 handler，不等同当前系统已经具备从页面主动发送这些报文的能力。

<a id="r28-frontend-api-actual-usage"></a>

### R28. 当前 master 前端对业务 API 的实际调用

核对版本：

- 仓库：`D:\work\multi-feature_cheng\features\zheng-device-management\vul`
- 分支：`master`
- 提交：`391e516`

核对范围：

- `frontend/src/assets/api/vulnreport/`
- `frontend/src/views/vulnreport/WorkOrder*.vue`
- `frontend/src/views/vulnreport/TaskInstruction*.vue`
- `frontend/src/views/vulnreport/components/DeviceManagement/`

逐接口结论：

1. 接口5/6：工单列表和关联漏洞使用 `mockList`，详情保存和上报使用 `setTimeout` 模拟成功，没有业务 API import 或 HTTP 调用。
2. 接口7/8：列表调用 `GET /tasks`，详情调用 `GET /tasks/{id}`；前端未封装/调用后端已有的任务 PUT、request-payload、response-payload。现有上报按钮调用接口11/12，不是接口8。
3. 接口15：策略页面真实调用 GET、POST、history GET，页面接入成立；但入站接口15记录与页面当前策略的数据源仍未贯通。
4. 接口24：设备管理页面只调用 registered-search；注册/注销按钮调用接口23的安全设备注册路径，没有接口24专用处置动作。
5. 接口29：事件列表和新增上报均真实调用后端。
6. 接口30：监控读取、保存和上报均真实调用后端。
7. 接口31：日志列表和批量上报全部为静态数据与延时提示，没有 API 调用。
8. 接口32：文件列表、上传、删除、上报均真实调用后端。

review 结论：

- 后端 API 清单描述“后端能够提供什么”基本正确，但不能直接代表前端已经完成调用。
- 前端真实闭环状态应以 GUIDE 的“0.4 当前 master 前端实际接入情况”为准。
- 这次只修正交付资料和验收边界，不修改前端或后端生产代码。

<a id="r29-frontend-business-api-first-review"></a>

### R29. 复用优先的前端业务 API 首轮开发 review

开发基线：本地 `master@391e516`，feature 分支 `codex/20260709/zheng-protocol-interfaces-test-report`。

本轮新增 URL 严格限制为7个：工单4个、任务回传1个、平台日志2个。接口15、24、29、30、32继续使用已有 URL。

首轮 review 发现并处理：

1. 接口6不能使用接口5原 `1-11/12-*` orderID直接上报，已按协议转换为同随机序列的 `1-21/22-*`，并保存 `report_order_id`。
2. 接口31数据库和当前协议常量使用1000/1010/.../1090，但旧出站 schema 引用了100/101系列枚举，合法日志无法构造。已统一引用 `PlatformLogType`。
3. 接口31协议 `content` 是JSON字符串，入站 service 原先直接交给期望字典的 ledger service。已增加JSON解析和非法内容错误ACK。
4. 接口15策略 key 原先可能使用枚举字符串，已明确使用 `perd_type.value`，确保与现有 `sync_policy_{数字}` GET数据源一致。
5. 接口32元数据中的 `dataType=2` 已改为 `DataType.TRANSFER`；306元数据和文件分片复用同一 `file_id`。
6. 接口29只有部侧成功后才提交 `status/order_id/report_time`；失败事务回滚。
7. 工单原始部委报文和页面漏洞利用Payload不再共用字段，避免页面保存覆盖协议证据。

第一轮验证证据：

- `tests/test_frontend_ministry_business_api.py`: 4 passed。
- `tests/test_zheng_protocol_business_minimum.py`: 162 passed。
- 新增文件 ruff: passed。
- `git diff --check`: passed。

当前状态：本轮 URL/request/response 交付件已生成；完整 PostgreSQL API 集成、mock suite、acceptance suite 和多轮 review loop 按用户要求暂缓，等待交付件确认。

## 简说（2026-07-11 补充）

| 编号 | 疑问 / review 点 | 简短结论 | 等级 | 状态 | 详细 |
| --- | --- | --- | --- | --- | --- |
| R31 | 去年真实 `order.txt` 能否通过当前后端、本地 DB 做系统级重放？ | 第三条独立测试线最终 `10 passed, 3 failed`；接口 7、15、307 通过，接口 5 和 24 暴露真实兼容问题；生产代码未修改。 | P1 | 已记录，待产品/协议决策 | [看详细](#r31-historical-order-system-replay) |

<a id="r31-historical-order-system-replay"></a>

### R31. 去年真实 order 日志系统重放

人工 review 目标：不使用 mock 明文，不修改生产代码，直接启动当前 feature 后端，连接本地 PostgreSQL，把老系统日志中的完整 `X-Enc-*` 头和加密外层报文 POST 到 `/api/ministry/receive`，同时核对 HTTP、审计和业务表。

来源核对：

- 原始文件：`D:/work/multi-feature_cheng/_hub/docs/order.txt`，只读未修改。
- 大小：`46,333,559` bytes；SHA-256：`95f66648b5d13dde4d85185f2e290fa13b8bbb5705cfa167e33637d7bf3f2e35`。
- 流式解析得到 `713` 条唯一完整加密请求；当前私钥可解密全部请求。
- 当前 feature 可直接重放接口 5、7、15、24，并以 307 验证共享入口回归；接口 6、8、29-32 缺完整历史入站 body，只登记历史证据，不声明原样重放。

系统实测发现：

1. **P1，接口 5 历史兼容失败。** 子类型 11 的历史 `tktSLA` 为浮点 `1.0`，子类型 12 缺少该字段；当前实现强制必填且必须为 int，返回 `statusCode=7`，没有 `work_order` 落库。
2. **P1，接口 24 历史兼容失败。** 去年 `2-309` 报文使用 `devHash/devIp`，当前实现要求 `engHash/reqAct`，返回 `statusCode=6` 和 `missing registerReqParams.reqAct`。
3. **P1，数据库升级风险。** 初始本地库缺 `work_order` 4 列和 `task` 5 列，导致接口 5/7 返回 133；本地补列后接口 7 完整通过。`task` 已有库补列需要在生产手工 SQL 中单独确认。
4. 接口 7 真实密文完成解密、验签、路由、HTTP 成功、审计 `responded` 和 `task` 落库。
5. 接口 15 完成 HTTP、审计和 `policy_negotiation` 落库；307 完成共享入口和 `test_data_interaction` 回归。

测试线 review 修正：

- 长参数化 nodeid 原先可能被 48 字符截断到同一证据目录，已改为“可读前缀 + SHA-256 短后缀”，并增加回归测试。
- 失败响应也会先归档审计快照和空业务表结果，再执行成功断言，避免失败用例只有 pytest 栈而没有业务证据。
- SQL 值使用统一转义；业务表名只来自静态映射；普通 pytest 默认不连接真实服务/PG。
- 307 的结论只写“共享入口和业务记录回归”，不夸大为接口 17-22 六类全部成功。

最终验证：

- 历史系统线：`10 passed, 3 failed`，3 个失败即上述生产兼容问题。
- acceptance 全量默认回归：`70 passed, 11 skipped`；skip 为显式 integration/PG 开关用例。
- `uvx ruff check .`：通过。
- `git diff --check`：通过。
- `vul` 生产仓 `git status --short`：为空，本轮生产代码零改动。
- 独立交付包：`verify/local-mock-interface-report/historical-order-log-replay/`。

## 简说（2026-07-11 全接口系统矩阵）

| 编号 | 疑问 / review 点 | 简短结论 | 等级 | 状态 | 详细 |
| --- | --- | --- | --- | --- | --- |
| R32 | 项目组所说“改个 ID 就可以”能否覆盖本 feature 全部接口？ | 当前协议模板配套修改关联 ID 后，接口 5/6/7/8/15/24/29/30/32 系统测试通过；接口 31 因 aware datetime 写入无时区列返回 133。历史加密报文不能直接改 ID。 | P1 | 9/10 通过，接口31待修复 | [看详细](#r32-current-feature-system-matrix) |

<a id="r32-current-feature-system-matrix"></a>

### R32. 当前协议全接口 HTTP + PostgreSQL 系统矩阵

人工 review 结论：

1. “只改 orderID”不够。接口 5/6 要共享 19 位序列并保持 11→21 映射；接口 7/8 使用同一 `2-101-*`；事件、设备、日志和文件业务 ID 也要同步唯一化或保持关联。
2. `order.txt` 中的历史加密报文不能直接改 ID，因为 orderID 参与签名；当前矩阵使用 `DEBUG=true` 下的当前协议明文模板，不冒充历史原始报文。
3. 接口 5、6、7、8、15、24、29、30、32 均实际通过本地 HTTP、审计和业务表断言。
4. 接口 31 完成解析和 handler 路由，但生成带 UTC 时区的 datetime 后写入 `TIMESTAMP WITHOUT TIME ZONE`，asyncpg 返回 `can't subtract offset-naive and offset-aware datetimes`，协议 `statusCode=133`，`ledger_log` 为空。等级 P1。
5. 接口 32 在接口 31 失败后仍继续执行并成功写入 `file_transfer_record`，证明矩阵没有因前一项失败而漏测后续接口。
6. 接口 24 使用本地 DB 最小设备前置。接口 23 注册路径另行发现 `eng_type` 整数写入字符串列的问题，等级 P2，但它不属于本 feature 的 10 个目标接口。
7. 本地库必须具备 `work_order`、`task`、`ledger_log` 当前模型字段；未执行 feature DDL 时接口会返回 133。最终运行已保存 schema 前置证据，但不代表生产库已执行。

review 对测试本身的修正：

- 首轮错误要求入站接口 6 填写 `report_order_id`；核对后确认接口 6 已正确更新完成状态和 `response_payload`，`report_order_id` 属于页面主动发送路径，测试断言已修正。
- 接口 23 准备失败后不修改生产代码，改用显式 DB 前置隔离验证接口 24。
- 场景改为收集全部接口失败后统一判定，确保接口 31 失败不会跳过接口 32。
- 每个接口均先写 request、response、audit、business evidence，再执行成功断言，避免失败时丢证据。

最终交付包：`verify/local-mock-interface-report/current-feature-system-matrix/`。

<a id="r30-ministry-replay-log-unredacted"></a>

### R30. 部委接口日志取消脱敏并支持重放

背景：项目组当前联调阶段要求从日志中获得完整请求和响应数据，以便直接重放，不接受本 feature 先前增加的脱敏和字段裁剪。

Git 历史核对结论：

1. `3883689` 新增的 `services/audit.py` 会把 Authorization、Cookie、`X-Enc-*` Header、外层 `reqMsgCnt` 和内层 `sign` 替换为 `<redacted>`。
2. 同一提交把原有完整解密报文及 `payload/body` 日志改成只记录路由和 `payload_keys`。
3. `391e516` 将认证请求和包含 accessToken 的部侧响应改成 `request and response bodies omitted`。
4. 普通出站调用只记录 HTTP 和协议状态，未记录完整请求 Header/Body、原始响应 Header/Body；文件分片通道也只记录状态。

本轮处理：

- 审计表保存完整请求 Header、外层信封、解密后业务对象、签名、响应 Header、加密响应和明文 inner ACK。
- `/api/ministry/receive` 以 INFO 记录完整 Header、外层 Body、解密明文、解析后 payload、响应 Header 和响应 Body。
- 部侧认证以 INFO 记录完整认证请求和包含 accessToken 的原始响应。
- 普通出站及401重试以 INFO 记录 Authorization、`X-Enc-*`、请求 Body和部侧原始响应。
- 接口32文件分片出站记录完整加密 Header、multipart 表单、文件名、密文Base64和原始响应。
- 不修改协议校验、加解密、路由、幂等、事务或业务数据处理。

验证证据：

- 新增/修改的4个 RED 测试在修改实现前均按预期失败，修改后全部通过。
- 审计、分发、认证、配置、文件通道、协议最小回归和前端业务 API 共 `326 passed`。
- Ruff：通过。
- 脱敏残留扫描：未发现 `<redacted>`、`payload_keys`、字段白名单或 `bodies omitted`。
- `git diff --check`：通过，仅有工作区既有 LF/CRLF 提示。

## 简说（2026-07-11 接口 31 协议时间修复）

| 编号 | 疑问 / review 点 | 简短结论 | 等级 | 状态 | 详细 |
| --- | --- | --- | --- | --- | --- |
| R33 | 接口 31 的 Unix 时间戳为什么无法写入本地生产脱库，应该修改协议、数据库还是代码边界？ | 原始协议要求 UTC/GMT Unix 秒；本地 PG 的 feature 表均为无时区列，并以北京时间墙上时间保存。新增集中双向转换后，接口 31 HTTP、ACK、审计和 `ledger_log` 全部通过，矩阵提升为 10/10。 | P1 | 已修复 | [看详细](#r33-interface-31-protocol-time-boundary) |

<a id="r33-interface-31-protocol-time-boundary"></a>

### R33. 接口 31 协议时间与数据库时间边界

协议核对：

- 原始规范 PDF 第 89 页表 12 将 `timeStamp` 定义为从 `1970-01-01 UTC/GMT` 开始的 Unix 秒级字符串。
- PDF 第 113 页表 53 将接口 31 `logInfo[].timeStamp` 定义为必填的日志发生时间。
- 整理后的接口 31 示例使用 `"timeStamp": "1661256723"`，因此测试值 `1783274400` 合法，不应修改为 `yyyyMMddHHmmss`。

本地 PostgreSQL 核对：

- public schema 中有 132 个 `timestamp without time zone`，只有 `warning_asset.create_time/update_time` 两个 `timestamptz`。
- 当前 feature 涉及的 `work_order`、`task`、`policy_negotiation`、`detection_tool`、`platform_event`、`device_status`、`ledger_log` 和 `file_transfer_record` 时间字段全部不带时区。
- 数据库 session timezone 为 `Asia/Shanghai`。用 `task.api_time_stamp` 与 `dispatch_time` 交叉验证，370 条可比较记录中 364 条按北京时间解释可在 60 秒内匹配，按 UTC 解释匹配数为 0。

修复设计：

1. 协议 Unix 秒先按 UTC aware datetime 解析。
2. 写入现有无时区列前，显式转换为 `Asia/Shanghai` 并移除 `tzinfo`，不依赖服务器本地时区。
3. 从数据库构造接口 31 出站报文时，将 naive datetime 显式解释为 `Asia/Shanghai` 后还原 Unix 秒。
4. 当前协议时间使用 `datetime.now(timezone.utc)` 生成；数据库当前时间通过同一边界转换为北京时间 naive datetime。
5. 不修改数据库结构，也不处理当前 feature 之外的全局时间模型。

代码范围：

- 新增 `app/integrations/ministry_conn/protocol/time.py` 集中维护双向转换。
- `data_transfer_service.py` 的接口 31 入站时间使用协议到数据库转换。
- `platform_log_report_service.py` 的接口 31 出站时间、周期和上报时间使用集中转换。
- `ledger_log.py` 的接口 31 日志创建时间使用明确的数据库时间转换。

验证证据：

- 时间转换和接口 31 定向测试：`6 passed`。
- backend 全量：`502 passed, 8 skipped`。
- acceptance 默认回归：`73 passed, 12 skipped`。
- 最终真实 HTTP + 本地 PG 矩阵：`4 passed`，覆盖 10 个目标接口，10/10 全部通过。
- 接口 31：HTTP 200、`statusCode=0`，`ledger_log.time_stamp=2026-07-06 02:00:00`，协议输入仍为 `1783274400`。
- Ruff：通过；`git diff --check`：通过。

## 简说（2026-07-12 第三条线验收报告）

| 编号 | 疑问 / review 点 | 简短结论 | 等级 | 状态 | 详细 |
| --- | --- | --- | --- | --- | --- |
| R34 | 老系统 `order.txt` 真实密文第三条线能否作为当前版本的历史兼容验收依据？ | 最新重跑 `10 passed, 3 failed`；接口 7、15、共享 307 通过，接口 5 子类型 11/12 和接口 24 失败。测试工具链通过，但“去年报文全部原样兼容”总体判定为 FAIL。 | P1 | 已出具独立验收报告 | [看详细](#r34-third-line-acceptance-report) |

<a id="r34-third-line-acceptance-report"></a>

### R34. 第三条历史 order 日志系统重放验收

验证基线：当前 feature 后端、`ENV_FILE=.env.dev.local`、`SCHEDULER_ENABLED=false`、本地生产脱库 PostgreSQL、本地 Redis，真实 HTTP 入口为 `POST /api/ministry/receive`。

最新运行结果：

- 原始 `order.txt` 指纹保持不变：`46,333,559` bytes，SHA-256=`95f66648b5d13dde4d85185f2e290fa13b8bbb5705cfa167e33637d7bf3f2e35`。
- 解析与库存测试 6 项通过，schema 前置检查 1 项通过。
- 真实 HTTP 重放场景中，接口 7、15、共享 307 通过。
- 接口 5 子类型 11/12 均返回 `statusCode=7`，inner ACK 为 `malformed vulTktReqParams.tktSLA`，没有 `work_order` 业务记录。
- 接口 24 返回 `statusCode=6`，inner ACK 为 `missing registerReqParams.reqAct`。
- pytest 最终为 `10 passed, 3 failed in 6.66s`；失败是历史字段兼容问题，不是测试脚本、网络、解密、验签或数据库连接异常。
- 接口 6、8、29、30、31、32 因历史日志缺少完整入站请求体，第三条线标记 NOT RUN，不写成 PASS。

验收边界：当前协议模板全接口矩阵 10/10 与历史报文兼容性 FAIL 是两项不同结论；前者证明当前模板可运行，后者证明去年接口 5/24 报文不能无需调整地原样重放。

独立交付件：`verify/local-mock-interface-report/historical-order-log-replay/ACCEPTANCE_REPORT.md`。

## 简说（2026-07-12 当前十接口扩展评估）

| 编号 | 疑问 / review 点 | 简短结论 | 等级 | 状态 | 详细 |
| --- | --- | --- | --- | --- | --- |
| R35 | 如何基于第三条测试线和 `order.txt` 扩展验证当前 feature 的 10 个接口？ | 历史密文保持只读；复用真实 HTTP/审计/DB 验证方法，使用当前协议模板和联动生成 ID 补齐十接口。fresh 运行 10/10，通过且未修改生产代码。 | P1 | 已完成评估报告 | [看详细](#r35-current-feature-expanded-matrix-report) |

<a id="r35-current-feature-expanded-matrix-report"></a>

### R35. 基于第三条线扩展的当前十接口评估

范围澄清：该矩阵不是修改 `order.txt` 历史密文。历史 orderID 参与签名和加密，且日志缺少接口 6、8、29、30、31、32 的完整入站请求，因此历史原样重放和当前协议扩展矩阵必须保持两条独立结论。

数据方法：

1. 复用第三条线的真实 `/api/ministry/receive`、统一审计和 PostgreSQL 业务表验证方法。
2. 从当前 `RECEIVE_CASES` 深拷贝 10 个协议模板，不手写另一套业务报文。
3. 每轮生成 19 位序列；5/6 共用序列并保持 11→21，7/8 共用完整 `2-101-*` orderID。
4. 联动更新 eventID、设备 hash、logID、dataFileID、fileID 和 objectID，避免只改 orderID 造成伪闭环或唯一键冲突。
5. 每个接口均保存 request、response、audit 和 business 四类证据，并收集全部失败后统一判定。

本轮结果：序列 `1783809208250264500`；构造器 3 项和系统场景 1 项共 `4 passed in 5.02s`。接口 5/6/7/8/15/24/29/30/31/32 均为 HTTP 200、`statusCode=0`、审计 `responded`，业务查询各返回 1 条记录。

问题闭环：早期矩阵发现接口 31 将 UTC aware datetime 写入 PostgreSQL 无时区字段时返回 133。既有修复在协议/数据库边界执行 UTC → `Asia/Shanghai` naive 转换，并支持反向还原 Unix 秒；本轮 `ledger_log.time_stamp=2026-07-06T02:00:00`，接口 31 通过。

边界：29–32 证明当前后端入站处理和落库，不代表省侧主动外呼部侧；32 只验证 306 元数据；历史 5/24 兼容失败仍保留在第三条线报告中。

交付件：`verify/local-mock-interface-report/current-feature-system-matrix/ACCEPTANCE_REPORT.md`。本轮未生成 ZIP。

## 简说（2026-07-13 时间语义复核）

| 编号 | 问题 / review 点 | 简短结论 | 等级 | 状态 | 详细 |
| --- | --- | --- | --- | --- | --- |
| R36 | 测试 PG session 为 UTC，接口 31 单独按北京时间写入 `ledger_log`是否错误？ | 不能用测试库的空表推翻本地生产脱库的数据证据：371 条任务中 364 条仅在按 `Asia/Shanghai` 还原协议 Unix 秒时匹配，按 UTC 匹配为 0。但测试环境的 DB 默认为 UTC，与生产脱库语义存在环境漂移风险，上线前必须做接口 31 实测。 | P1 | 待测试环境闭环验证 | [查看详细](#r36-time-semantics-cross-environment-audit) |

<a id="r36-time-semantics-cross-environment-audit"></a>

### R36. 本地生产脱库与测试 PG 的时间语义交叉审计

协议事实：原始规范将 `timeStamp` 定义为 UTC/GMT Unix 秒级字符串；接口 31 的 `logInfo[].timeStamp` 是日志发生时间。

本地生产脱库证据：

- 使用 `task.api_time_stamp` 的 10 位 Unix 秒与 `task.dispatch_time` 交叉比对，共 371 条可比较记录。
- 364 条在 `UTC -> Asia/Shanghai -> naive timestamp` 后与 `dispatch_time` 相差不超过 60 秒；按 `UTC -> naive timestamp` 解释的匹配数为 0。
- 结论：该脱库中的业务无时区时间存量按北京时间墙上时间解释。接口 31 在 `protocol/time.py` 做 UTC 与 `Asia/Shanghai` 的显式双向转换，与该存量语义一致。

已严格确认的现存北京时间无时区字段：

| 表 / 字段 | 确认方法 | 现存证据 |
| --- | --- | --- |
| `task.dispatch_time` | 与同行 `api_time_stamp` 的 Unix 秒进行双时区对照 | 371 条可比较，364 条按北京时间在 60 秒内匹配，按 UTC 匹配 0 条 |
| `task.update_time` | 与同行 `api_time_stamp` 的 Unix 秒进行双时区对照 | 95 条可比较，93 条按北京时间在 60 秒内匹配 |
| `ledger_log.time_stamp` | 接口 31 系统矩阵使用已知协议 Unix 秒 `1783274400` 与落库值对照 | 当前库有 3 条验证记录，均为 `2026-07-06 02:00:00`；对应 UTC `2026-07-05 18:00:00` / 北京 `2026-07-06 02:00:00` |
| `ledger_log.create_time` | 接口 31 创建路径显式调用 `ministry_db_now()` | 函数从 UTC 显式转为 `Asia/Shanghai` 后写入；已有 3 条接口 31 验证记录 |

其他表或字段在当前本地库没有可与原始 Unix 秒一一对照的证据；它们不应被标记为“已确认北京时间”。

VPN 测试库证据：

- 以 `postgres` 连接时 `SHOW TimeZone` 为 `Etc/UTC`。
- `task` 、 `work_order` 、 `policy_negotiation` 、 `device_status` 、 `file_transfer_record` 、 `test_data_interaction` 等表的部分无时区列配置了 `CURRENT_TIMESTAMP` 默认值；如果 INSERT 真正省略该列，它将依该连接的 UTC session 生成 UTC 墙上时间。
- `platform_event.create_time` 即使配置了默认值，现有记录仍为 NULL，证明 ORM/SQL 路径可显式写入 NULL，不能仅依赖 schema 默认值推断实际语义。
- 测试库 `ledger_log` 为 0 行，且大部分本 feature 业务表为 0 行；无法用现有测试数据证明接口 31 时间语义。

写入路径分类：

| 表 / 字段 | 当前主要写入方式 | 时间语义结论 |
| --- | --- | --- |
| `ledger_log.time_stamp` 及接口 31 产生的创建/上报时间 | `protocol_epoch_to_db_datetime()` / `ministry_db_now()` | 显式北京时间 naive datetime |
| `task.dispatch_time/report_time` 、UI 路径的 `create_time/update_time` | `datetime.now()` | 依赖后端进程时区，代码未统一设置 |
| `work_order` 创建/更新/上报时间 | `datetime.now()` 与 DB 默认值混用 | 依赖具体路径 |
| `policy_negotiation` 、`device_status` 、`file_transfer_record` 、`test_data_interaction` 、`platform_registration` 创建时间 | 主要依赖 DB `CURRENT_TIMESTAMP` | 依赖实际连接 session；VPN 测试库默认为 UTC |
| `report_file_record.upload_time/report_time/create_time` | API 显式 `datetime.now()` | 依赖后端进程时区 |
| `platform_event.create_time/update_time/report_time` | DB 默认与显式 `datetime.now()` 混用 | 依赖具体路径；测试库已见 NULL 反例 |
| `warning_asset.create_time/update_time` | `timestamptz` | 绝对时间，不存在 naive 语义歧义 |

风险与结论：

- 不能因为 VPN 测试库的查询 session 是 UTC，便直接把接口 31 的北京时间转换判定为错误；该转换的依据是生产脱库存量与协议时间戳的交叉证据。
- 但环境之间没有统一时间语义，是真实的上线风险。上线前应在 VPN 测试环境发送一条可追踪的接口 31 报文，核对 `ledger_log.time_stamp` 与输入 Unix 秒的双向还原。

## R1 后两个 Tab 的响应字段文档化

- Target / range: `verify/frontend-business-api/PRIORITY_TABS_TARGET_API_GUIDE.md` 中“测试数据交互”和“业务统计上报”。
- Status: fixed
- Evidence: 产品页面列表列名、当前前端操作，以及已确认的接口动作清单。
- Human decision and rationale: 列表响应必须与页面展示列对应；后两个 Tab 也要采用“下级平台日志上报”的格式，明确响应字段、类型和用途。
- Scope / ownership: 仅调整本 feature 的前后端接口契约文档；不修改前端或后端代码。
- Action: 测试数据交互列表补充 `logTypeName/execActionName`，统一使用 `availableActions` 表示操作；两个 Tab 的列表、详情、业务写入及文件流接口均补充响应字段表。
- Verification: Markdown 结构、代码围栏和 scoped `git diff --check` 检查。

## R2 协议枚举响应统一使用数字类型

- Target / range: `verify/frontend-business-api/PRIORITY_TABS_TARGET_API_GUIDE.md` 中后两个 Tab 的请求和响应字段类型。
- Status: fixed; supersedes R1 中新增 `logTypeName/execActionName` 的决定
- Evidence: `integer、string` 原为两个字段合并描述，容易被理解成单字段联合类型；协议已定义数字枚举。
- Human decision and rationale: 一个接口字段必须只有一个明确业务类型；协议枚举统一返回数字，由前端按码表显示中文。
- Scope / ownership: 仅调整接口契约文档；不修改代码。
- Action: 删除测试列表和详情中的协议名称字段；将系统漏洞状态、脆弱性级别、未排查原因等枚举声明为 `integer`；将合并字段拆清或改为单一字段。`availableActions` 保留 `string[]`，因为它是页面动作标识，不是协议枚举。
- Verification: 联合类型扫描为 0；15 个 JSON 示例全部可解析；38 个代码围栏成对；尾随空格为 0。

## R3 为数字枚举补充权威码表

- Target / range: `verify/frontend-business-api/PRIORITY_TABS_TARGET_API_GUIDE.md` 中三个 Tab 共用约定、测试数据交互和业务统计上报。
- Status: fixed
- Evidence: `app/core/constants.py` 的 `TestType/TestDataStatus`，以及 `app/enums/assessment.py` 的 `SysVulnStatus/ProductVulnLevel/UnscreenedReason`。
- Human decision and rationale: 既然接口使用数字枚举，文档必须同时给出允许值和中文含义，前端才能正确筛选和展示。
- Scope / ownership: 仅更新接口契约文档；不修改前后端代码。
- Action: 补充测试类型、测试处理状态、系统漏洞状态、脆弱性级别和未排查原因码表；明确数值 `4` 不是合法系统漏洞状态；将页面上报结果字符串状态单独标记为非部委数字协议枚举。
- Verification: 通过运行时导入核对五组枚举值，并检查文档 JSON、代码围栏、联合类型和尾随空格。

## R4 精简测试数据交互详情响应

- Target / range: `GET /api/test-data-interactions/{interaction_id}` 的响应契约。
- Status: fixed
- Evidence: 产品详情页只展示资产范围、产品漏洞范围、系统漏洞状态、下发参数详情和最后上报成功时间；系统漏洞列表由独立分页区域加载。
- Human decision and rationale: 不向前端返回页面不需要的数据库字段，避免增加联调理解和维护成本。
- Scope / ownership: 仅更新接口契约文档；不修改前后端代码。
- Action: 删除详情响应中的 `id/orderId/parentTxnId/testType/status/lastError`；将 `vulnerabilityScope` 更名为 `productVulnerabilityScope`；明确下发参数状态 `-1` 表示未限定；明确系统漏洞列表使用独立接口。
- Verification: 15 个 JSON 示例全部可解析；38 个代码围栏成对；尾随空格为 0；旧字段 `parameters.vulnerabilityScope` 残留为 0。

## R5 合并测试数据交互的请求/响应接口

- Target / range: 测试数据交互的“请求/响应”页面动作及接口数量。
- Status: fixed
- Evidence: 产品将“请求/响应”表现为一个组合动作；当前前端详情也在一次加载中同时展示 `data_content` 和 `result_data`。
- Human decision and rationale: 一次页面操作应通过一个接口同时取得请求和响应，避免无意义的两次联调调用。
- Scope / ownership: 仅更新接口契约文档；不修改前后端代码。
- Action: 将 `/request` 和 `/response` 合并为 `GET /request-response`；响应改为 `request/response` 两个对象；动作标识合并为 `requestResponse`；前端操作数由 29 改为 28，测试接口数由 12 改为 11，总页面接口数由 19 改为 18。
- Verification: 旧拆分端点残留为 0；操作编号 `1..28` 连续；15 个 JSON 示例全部可解析；38 个代码围栏成对；尾随空格为 0。

## R6 明确“更新系统漏洞”为任务管理适配接口

- Target / range: `POST /api/test-data-interactions/{interaction_id}/system-vulnerabilities/refresh`。
- Status: implemented and verified; supersedes“更新本地漏洞库”或“按钮直接调用漏扫工具”的早期理解。
- Evidence: 产品详情页存在“更新系统漏洞”动作；业务方补充说明为“收到任务指令后对接任务管理，任务管理再对接漏扫工具，更新是获取任务的更新”。
- Human decision and rationale: 页面接口应保持稳定，但后端只做薄适配：使用交互记录中保存的 `orderIDLst` 定位 `Task.order_id` 或 `DetectionTask.ministry_order_id`，读取现有 `TaskSysVul` 任务结果。扫描器调度继续由存量任务管理负责，避免页面动作复制检测任务、工具管理和扫描执行逻辑。
- Scope / ownership: 新增后端只读适配服务、页面接口、响应模型及测试；不修改前端、不新增数据库字段或迁移、不直接调用扫描器、不修改系统漏洞主数据。
- Action: 仅允许测试类型 `5/6`；上级任务不存在、已软删除或尚未进入任务管理时返回 `409`；任务存在但尚无漏洞结果时成功返回 `total=0`；成功后前端复用已关联系统漏洞查询接口刷新页面。
- Verification: 单元/路由测试、真实 PostgreSQL 关联查询、代码规范检查及独立规格/质量审查。

## R7 合并测试数据交互的“上报文件”和详情“上报”

- Target / range: 测试数据交互主列表“上报文件”、详情底部“上报”及目标接口数量。
- Status: fixed; supersedes R5 中“测试接口数 11、页面接口总数 18”的数量结论，以及独立 `/report` 接口设计。
- Evidence: 两个按钮都针对当前 `interaction_id` 的查询结果；现有测试数据处理按 `testType=3/5/6` 生成并上传冻结结果文件。协议 `tstProcRslt` 是接收接口 307 时立即返回的处理 ACK，不是详情页稍后上报的独立对象。
- Human decision and rationale: 同一交互、同一冻结制品不应提供两个语义重叠的上报接口。测试类型由交互记录确定，前端无需再次提交；类型 `3` 上报日志及附件，类型 `5` 上报系统漏洞，类型 `6` 上报组合结果。
- Scope / ownership: 仅调整目标接口契约和人工 review 记录；不修改前端或后端代码。
- Action: 删除 `POST /api/test-data-interactions/{interaction_id}/report`；主列表和详情统一复用 `POST /api/test-data-interactions/{interaction_id}/files/report`；测试接口数由 11 改为 10，页面接口总数由 18 改为 17。
- Verification: 检查旧端点和 `reportedVulnerabilityCount` 残留、接口数量、Markdown 代码围栏与 scoped `git diff --check`。

## R8 对齐“关联存量漏洞”候选查询字段

- Target / range: `GET /api/test-data-interactions/{interaction_id}/system-vulnerabilities/candidates` 的查询参数和列表响应。
- Status: fixed。
- Evidence: 产品弹窗的筛选项为系统漏洞名称、漏洞地址、归属部门、影响资产、系统漏洞状态、产品漏洞编码；列表处置人展示格式为 `账号/姓名`。
- Human decision and rationale: 页面支持按资产名称模糊搜索，不能把影响资产限定为数据库整数ID；产品漏洞编码是业务编号 `ProductVulnerability.vul_id`，不能用容易误解为数据库主键的 `product_vul_id`；处置人必须给前端可直接展示的组合文本。
- Scope / ownership: 仅调整目标接口契约和人工 review 记录；候选查询及确认关联的后端实现仍待开发。
- Action: `impact_asset: integer` 改为 `asset_name: string`；`product_vul_id` 改为 `product_vul_no: string`；`handlerName` 明确返回 `账号/姓名`，姓名为空时回退为账号。
- Verification: 第二个 Tab 章节旧字段扫描、接口数量、JSON 示例、代码围栏及尾随空格检查。

## R9 对齐指令统计列表展示字段

- Target / range: `GET /api/miit-report/statistics?interface_no=25` 的列表响应契约。
- Status: superseded by R10
- Evidence: 产品页面展示列为上报时间、上报编号、指令对象、四类本地数量、排查处置资产数量、未排查原因及资产数量分布、上报人和操作。
- Human decision and rationale: 响应字段名和说明必须与产品页面逐列对应；“操作”是前端按钮，不是业务响应字段。
- Scope / ownership: 仅调整目标接口契约和人工 review 记录；不修改前端或后端代码。
- Action: 接口 25 将 `statisticsObject` 改为 `instructionObject`，接口 26 使用 `ledgerObject`，并修正三个页面列名；删除逐行 `interfaceNo/downloadable`，仅保留技术字段 `id` 供下载接口使用，并明确前端复用当前子 Tab 的 `interface_no`。
- Verification: JSON 示例解析、旧字段残留和 Markdown 结构检查。

## R10 统一指令和台账对象的页面响应字段

- Target / range: `GET /api/miit-report/statistics` 的接口 25/26 列表响应契约。
- Status: fixed
- Evidence: 产品两个子 Tab 的对象列虽然分别命名为“指令对象”和“台账对象”，但都展示后端生成的汇总文本；查询参数 `interface_no` 已能确定当前类型。
- Human decision and rationale: 页面无需为相同用途维护 `instructionObject/ledgerObject` 两套取值逻辑，统一字段能降低前后端联调复杂度。
- Scope / ownership: 仅调整目标接口契约和人工 review 记录；协议内部的指令对象、台账对象结构保持不变。
- Action: 两个子 Tab 统一返回字符串字段 `statisticsObject`；前端根据当前 `interface_no` 决定列标题，后端分别从接口 25/26 的协议快照生成对应展示文本。
- Verification: JSON 示例解析、旧字段残留和 Markdown 结构检查。

## R11 实现业务统计上报第三个 Tab 后端

- Target / range: `GET /api/miit-report/statistics`、`POST /api/miit-report/statistics/{interface_no}/report`、`GET /api/miit-report/statistics/{interface_no}/{record_id}/download`，仅覆盖页面接口 25/26。
- Status: implemented and verified；已完成一轮独立代码 Review，未进入 review loop。
- Evidence: 产品与前端只有指令统计、台账统计两个子 Tab；目标文档已确认统一 `statisticsObject`、产品分页、页面一次上报及冻结文件下载。
- Human decision and rationale: 新增页面适配层复用存量统计资源服务的快照、租约、传输和对账能力；显式 `offset/limit` 继续走旧资源列表以兼容当前调用；接口 27 保持在独立页面。
- Scope / ownership: 新增统计页面服务、请求响应模型、三个页面行为及测试；接口 26 复用同周期任务公共统计；不修改前端、不新增数据库字段或迁移。
- Review fixes: 未排查原因筛选同时校验协议码及对应数量大于 0；列表和下载增加 `ministry_outbound:view`；列表不读取无关的请求、响应和阶段证据大 JSON；A.22 聚合拒绝小数并限制最多读取 10001 行用于硬上限检测；部侧明确拒绝保持 422。
- Deferred decisions: 相同统计周期的跨请求幂等规则需产品定义后再做；传输预检继续保持在记录 claim 前；新增生产索引需结合实际数据量与 `EXPLAIN` 单独形成部署迁移。
- Verification: scoped Ruff 通过；最终业务契约组合测试 `276 passed, 5 skipped`；最终 PostgreSQL 项目入口验证 `212 passed, 5 skipped`；仅有既有 SQLModel/Pydantic 弃用警告。
