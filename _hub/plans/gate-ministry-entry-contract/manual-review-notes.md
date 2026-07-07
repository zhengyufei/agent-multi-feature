# gate-ministry-entry-contract 人工 Review 记录

本文用于人工 review 当前 feature 相对 base 的差异。结构分为两部分：

- `简说`：快速浏览所有疑问、结论和 review 点。
- `详细解释`：保留每一项的背景、代码位置、判断过程和待确认事项。

## 简说

| 编号 | 文件 | Review 点 | 当前判断 | 详细 |
| --- | --- | --- | --- | --- |
| R1 | `backend/app/api/data_transfer.py` | `_build_response` 是否额外加强了响应加密？协议是否真的要求响应加密？ | 是加强；不是多余加密。原 base 已尝试加密，但职责放在 service，且 key 语义存在风险；当前 feature 改为 API 边界统一加密，符合协议资料中除认证接口外 `reqMsgCnt/rspMsgCnt` 均加密的口径。 | [查看详细解释](#r1-datatransfer-_build_response-响应加密职责收敛) |
| R2 | `backend/app/api/work_order.py` | 变更是否也是响应加密？它和 `data_transfer.py` 的方向分别是什么？ | 是同类加密 envelope 收敛。`work_order.py` 覆盖工单指令类接口 3-6；`data_transfer.py` 覆盖数据传输/设备管理类接口 15-32。两者都把 service 层加密改为 API 边界统一加密。 | [查看详细解释](#r2-workorder-工单指令响应加密职责收敛) |
| R3 | `backend/app/config.py` | 新增的 const 做什么用？是否是业务配置？ | 主要是协议入口的运维/安全配置，不是业务字段。包括 `/api/ministry/file` 豁免鉴权、文件请求/分片/解压大小限制，以及审计记录 `received` 状态的租约时间。 | [查看详细解释](#r3-config-协议文件入口安全阈值和审计租约配置) |
| R4 | `backend/app/integrations/ministry_conn/formatters/to_detection_task.py` | `ctxCode` 从字符串改成整数，是修 bug 还是只是不规范？`_to_int` 是否应抽通用工具？ | 更接近 bug 修正。`DetectionTask.ministry_ctx_code` 是 `SmallInteger`，formatter 旧代码把 `ctxCode` 固定转成字符串；已按 review 将局部 `_to_int` 抽为通用 `app.utils.coerce.safe_int`。 | [查看详细解释](#r4-todetectiontask-ctxcode-类型修正) |
| R5 | `backend/app/integrations/ministry_conn/handlers/pwd_dict_sync_handler.py` | 口令字典同步 handler 为什么改成 `PendingCommitResponse`？ | 这是统一入口事务/审计修正，不是口令字典解析逻辑变化。旧代码在 handler 内部保存 task 后直接关闭事务并返回普通 dict；新代码把提交延迟到 dispatcher 记录加密响应审计之后，保证业务写入、响应构造、审计记录能一起成功或回滚。 | [查看详细解释](#r5-pwddictsynchandler-口令字典同步的事务和审计边界) |
| R6 | `backend/app/integrations/ministry_conn/handlers/register_handler.py` | 这个文件为什么改动很大？是否只是注册 handler？ | 它实际上是统一 receive 入口的数据传输 handler，不只是“注册”。本次把 201-203、301-309 路由、dataSubType 兼容、幂等 replay、stale received 恢复、业务记录查重、PendingCommitResponse 事务边界全部收敛进来。 | [查看详细解释](#r6-registerhandler-数据传输入口分发幂等和事务边界重构) |
| R7 | `backend/app/integrations/ministry_conn/handlers/task_handler.py` | 任务 handler 为什么改成 `PendingCommitResponse`，还把调度延后？ | 这是任务下发入口的事务/审计/调度顺序修正。新任务先写 `Task` 和 `DetectionTask`，但不立即 commit，也不立即注册 scheduler；dispatcher 写完加密响应审计并 commit 后，再执行 after_commit 调度，避免未提交任务被 scheduler 拉起。 | [查看详细解释](#r7-taskhandler-任务下发的事务审计和调度顺序) |
| R8 | `backend/app/integrations/ministry_conn/handlers/ticket_handler.py` | 工单 handler 的改动和 task handler 有什么区别？ | 同样是事务/审计/调度顺序修正。区别是 `TicketHandler` 处理 `orderType=1` 工单，直接把工单 payload 转为本地 `DetectionTask`，不额外创建上级 `Task` 记录；重复 order 走 replay ACK，新任务的 scheduler 注册延后到 commit 后。 | [查看详细解释](#r8-tickethandler-工单下发的事务审计和调度顺序) |
| R9 | `backend/app/integrations/ministry_conn/handlers/vul_sync_handler.py` | 产品漏洞同步 handler 只是规范化吗？ | 不只是规范化。它仍是 `orderSubType=102` 产品漏洞同步入口，但现在 task 记录、ACK 加密审计和后台同步启动形成正确顺序：先 flush 记录，dispatcher 加密响应并写 audit，commit 成功后才启动后台 `sync_ministry_vul`。 | [查看详细解释](#r9-vulsynchandler-产品漏洞同步后台任务启动顺序) |
| R10 | `backend/app/integrations/ministry_conn/routers/inbound.py` | inbound router 的改动是什么？ | `/receive` 仍主要转 dispatcher；大改集中在 `/file`。文件入口现在查调用方公钥、传入 `X-Enc-Key-G` 和 caller key 给 FileService，并使用统一 `_build_encrypted_response/_build_error_response` 返回加密 envelope，同时补齐 `X-Enc-Auth-Tag-File` 和 `X-Request-ID`。 | [查看详细解释](#r10-inbound-router-文件入口统一加密响应和调用方公钥) |
| R11 | `backend/app/integrations/ministry_conn/services/audit.py` | 新增 audit service 做什么用？ | 这是统一部级入口的审计、幂等和重放底座。它记录 received/responded/failed/replayed 状态，脱敏保存请求和响应，支持重复 orderID 直接 replay ACK，并处理“已 received 但进程中断”的 stale 租约恢复。 | [查看详细解释](#r11-audit-service-统一入口审计幂等和重放底座) |
| R12 | `backend/app/integrations/ministry_conn/services/dispatcher.py` | dispatcher 为什么改动很大？ | 它从“解密后调用 handler 的薄分发器”变成统一 receive 编排器：负责解密 fallback、路由字段归一、签名校验、caller 公钥解析、统一加密响应、失败审计、response audit、PendingCommitResponse 提交/回滚和 replay 分支处理。 | [查看详细解释](#r12-dispatcher-统一-receive-入口编排器) |
| R13 | `backend/app/integrations/ministry_conn/services/file_services.py` | 文件服务为什么增加很多辅助函数？ | 主要是把文件入口的安全和协议细节补齐：文件名/路径校验、分片数量和大小限制、同文件分片并发锁、临时文件原子替换、`X-Enc-Key-G` 解密 fallback、调用方公钥验签、解压落盘路径保护和更完整的分片 ACK。 | [查看详细解释](#r13-fileservice-文件分片入口安全加固和-group-key-兼容) |
| R14 | `backend/app/integrations/ministry_conn/services/task_service.py` | 任务服务改了什么？ | 主要把 DB 写入、commit 和 scheduler 注册解耦。`create_task_task()` 不再内部 commit/refresh，改为 flush；新增 `register_scheduler` 开关和 `schedule_task_task()`，让 TaskHandler 可以在 dispatcher 写完响应审计并 commit 后再注册调度。 | [查看详细解释](#r14-taskservice-任务创建和调度注册解耦) |
| R15 | `backend/app/integrations/sm/file_encrypt.py` | 文件加解密工具做了什么加固？ | 主要加固 tar.gz 解压：新增安全 basename 提取、解压文件数限制、单文件大小限制、总解压大小限制，并从 `settings.MINISTRY_FILE_MAX_EXTRACTED_*` 读取默认阈值，防止路径穿越和压缩包膨胀攻击。 | [查看详细解释](#r15-fileencrypt-targz-解压安全加固) |
| R16 | `backend/app/middleware/ministry_file_size.py` | 文件大小中间件做什么？ | 它只作用于 `/api/ministry/file`，在进入 multipart 解析和 FileService 前限制整个 HTTP body：优先用 `Content-Length` 快速拒绝，缺失时包一层 ASGI receive 流式累计，超限返回 413 加密错误 envelope，并补 `X-Enc-Auth-Tag-File`。 | [查看详细解释](#r16-ministryfilesize-文件入口请求体大小前置限制) |
| R17 | `backend/app/models/ministry_audit.py` | 这是新增表吗？ | 是，新增 SQLModel 表 `ministry_message_audit`，用于统一入口审计和幂等 replay。字段包括 `order_id` 唯一键、入口路径、请求跟踪 ID、路由类型、脱敏请求/响应 JSON、状态、错误信息、重放次数和时间戳。 | [查看详细解释](#r17-ministrymessageaudit-统一入口审计表) |
| R18 | `backend/app/services/data_transfer_service.py` | 数据传输 service 改了什么？ | 主要把响应加密职责移出 service，改为返回明文 inner payload，由 API/dispatcher 统一加密；同时 ACK 字段改为 `dataType/dataSubType`，sign 文本统一为 `success.`，并增强 308 设备注册 upsert、303 事件兼容、306 文件记录 ID 生成和事务 flush 边界。 | [查看详细解释](#r18-datatransferservice-数据传输业务落库和响应职责收敛) |
| R19 | `backend/app/services/work_order_service.py` | 工单 service 改了什么？TODO 为什么还在？ | 同样是协议边界收敛：移除 service 内响应加密，改为返回明文 inner ACK，由 API 统一加密；sign 文本统一为 `success.`。`product_vul_id=0` 的 TODO 是旧逻辑遗留，本次只显式标注，没有展开 vulID 到产品漏洞主键的匹配规则。 | [查看详细解释](#r19-workorderservice-工单响应职责收敛和-vulid-关联-todo) |
| R20 | `backend/app/integrations/ministry_conn/handlers/vul_sync_handler.py` | 相对 base 改了什么？协议数字是否仍散落？ | 相对 base 主要改为 PendingCommitResponse、replay ACK 和 after_commit 后台同步；本轮已把 `orderType=2/orderSubType=102` 和 Task.status `"1"/"2"/"3"` 收敛到语义常量，并加保护测试。 | [查看详细解释](#r20-vulsynchandler-协议数字收敛) |

## 详细解释

### R1 data_transfer `_build_response` 响应加密职责收敛

代码位置：

- `D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\api\data_transfer.py`
- 重点函数：`_encrypted_value`、`_response_recipient_public_key`、`_build_response`、`_handle`
- 相关 service：`D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\services\data_transfer_service.py`
- 相关请求解密依赖：`D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\api\deps.py`

人工 review 疑问：

1. `_build_response` 是否做了额外加强？
2. 之前 `handle` 是否直接返回了未加密响应？
3. 加密是否是协议要求？
4. 有没有可能这些数据传输接口其实不需要加密，当前 feature 反而加错了？

当前结论：

`_build_response` 的确做了加强，但不是额外加了一层不需要的加密。它把响应加密职责从 service 层收敛到 API 边界层，目标是避免 service、dispatcher、work order 等入口各自加密导致 key 语义和响应头不一致。

base 中旧逻辑大致是：

```text
_handle()
  -> DataTransferService.handle_xxx()
       -> _encrypt_response()
            -> 返回 OuterResponse + encrypt_headers
  -> api._build_response()
       -> 直接把 OuterResponse 和 headers 包成 JSONResponse
```

所以旧代码不是完全没有加密。问题在于加密动作放在 `DataTransferService._encrypt_response()` 里，且 key 语义有风险：

```python
encrypted = encrypt_with_sm2_and_sm4(
    plaintext,
    settings.SM2_PUBLIC_KEY,
    settings.SM2_GROUP_PRIVATE_KEY,
)
```

这里至少有两个风险：

- 响应是发给调用方或上级平台的，理论上应该用调用方公钥或部/集团公钥加密，让对方能解；旧代码用了本平台自己的 `SM2_PUBLIC_KEY`，可能导致“本平台能解，对方不能解”。
- `encrypt_with_sm2_and_sm4()` 的第三个 key 参数语义是集团公钥路径，旧代码传入 `SM2_GROUP_PRIVATE_KEY`，把私钥当公钥使用，语义明显不稳。

当前 feature 改为：

```text
DataTransferService.handle_xxx()
  -> 返回明文业务 payload dict

api._build_response()
  -> 使用 caller_public_key 或 SM2_GROUP_PUBLIC_KEY 加密 payload
  -> 生成 OuterResponse
  -> 返回 rspMsgCnt 和 X-Enc-* headers
```

因此，`handle` 返回明文只发生在 Python 内部调用链，不是 HTTP 对外裸返回。真正对外响应仍由 `_build_response()` 加密后返回。

协议依据：

- 项目拆解文档中明确说明，真实业务字段不直接暴露在外层，而是在 `reqMsgCnt` 或 `rspMsgCnt` 解密后的 JSON 中。
- 除认证接口 1、2 外，其余业务接口都要加密。
- 请求和响应均使用 `SM4-GCM` 加密业务体，并使用 `SM2` 加密临时 SM4 密钥。
- 响应应包含 `rspMsgCnt`，并配套 `X-Enc-Key`、`X-Enc-Key-G`、`X-Enc-Nonce`、`X-Enc-Auth-Tag`。

当前实现里的测试兼容点：

`verify_platform_token()` 中仍保留了无 `X-Enc-Key` 时直接 `json.loads(reqMsgCnt)` 的分支。这更像本地 mock/test 明文模式，不应被理解为生产协议不需要加密。当前 feature 的选择是：请求可以为了测试兼容明文进来，但响应仍按协议壳加密出去，从而让 contract 更严格。

Review 判断：

- 当前 `_build_response` 加强方向合理。
- service 返回明文 payload 是内部职责拆分，不是协议降级。
- 当前 feature 修复了旧实现中 response recipient key 和 group key 语义不稳定的问题。
- 后续如联调方明确要求某些测试环境响应也允许明文，应通过显式 mock/test 开关处理，而不是让生产 API 默认裸返回。

仍可向维护人员确认的问题：

1. 旧系统生产联调时，数据传输类响应是否始终携带 `X-Enc-Key`、`X-Enc-Key-G`、`X-Enc-Nonce`、`X-Enc-Auth-Tag`？
2. 旧系统是否曾允许“请求明文、响应加密”这种测试模式？
3. `X-Enc-Key` 的响应接收方公钥到底取调用方平台公钥、部侧公钥，还是集团公钥？
4. `X-Enc-Key-G` 是否为强制字段，还是集团侧要求时才强制？

### R2 work_order 工单指令响应加密职责收敛

代码位置：

- `D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\api\work_order.py`
- 重点函数：`_encrypted_value`、`_response_recipient_public_key`、`_build_response`
- 相关 service：`D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\services\work_order_service.py`

人工 review 疑问：

1. `work_order.py` 的变更是否和 `data_transfer.py` 一样，也是为了加密？
2. 这两个文件分别代表什么方向？
3. 是否存在重复改造或多余改造？

当前结论：

`work_order.py` 和 `data_transfer.py` 的方向一致，都是把响应加密和 outer envelope 构造收敛到 API 边界层。区别在于它们覆盖的业务入口不同：

- `work_order.py`：覆盖工单指令类接口，主要是系统漏洞工单和产品漏洞工单，对应接口 3、4、5、6。
- `data_transfer.py`：覆盖数据传输和设备管理类接口，主要是策略协商、测试数据交互、设备注册、设备指令、统计、平台注册、事件、状态、日志、文件上传等，对应接口 15-32 的后端入口。

base 中 `work_order.py` 的旧逻辑和 `data_transfer.py` 类似：

```text
api endpoint
  -> WorkOrderService.handle_xxx()
       -> _encrypt_response()
            -> 返回 OuterResponse + encrypt_headers
  -> api._build_response()
       -> 直接搬运 OuterResponse 和 headers
```

旧 service 中同样存在 key 语义风险：

```python
encrypted = encrypt_with_sm2_and_sm4(
    plaintext,
    settings.SM2_PUBLIC_KEY,
    settings.SM2_GROUP_PRIVATE_KEY,
)
```

这会带来和 R1 相同的问题：

- 响应接收方可能拿不到可解密的 `rspMsgCnt`，因为旧代码使用了本平台自己的公钥，而不是调用方或部/集团侧公钥。
- `SM2_GROUP_PRIVATE_KEY` 被传入需要公钥的位置，`X-Enc-Key-G` 语义不正确。
- service 层直接返回 `OuterResponse + encrypt_headers`，导致加密职责散落在业务 service 中，后续不同接口容易出现响应头、statusText、签名文本和 key 选择不一致。

当前 feature 改为：

```text
WorkOrderService.handle_xxx()
  -> 校验并保存工单业务数据
  -> 返回明文 inner response payload dict

work_order._build_response()
  -> 使用 caller_public_key 或 SM2_GROUP_PUBLIC_KEY 加密 payload
  -> 构造 OuterResponse
  -> 返回 rspMsgCnt 和 X-Enc-* headers
```

具体 endpoint 变化：

- `/sysVulOrder/request`
- `/sysVulOrder/response`
- `/prodVulOrder/request`
- `/prodVulOrder/response`

这些 endpoint 现在都执行同一条响应路径：

```python
response_payload = await service.handle_xxx(...)
return _build_response(response_payload, request_data.orderID, caller_public_key)
```

和 `data_transfer.py` 的关系：

| 文件 | 业务方向 | 当前 feature 的改造重点 |
| --- | --- | --- |
| `work_order.py` | 指令交互 / 工单类接口 3-6 | 系统漏洞、产品漏洞工单收发后的响应 envelope 统一加密 |
| `data_transfer.py` | 数据传输 / 设备管理类接口 15-32 | 策略、测试数据、设备、统计、状态、日志、文件元数据等响应 envelope 统一加密 |

Review 判断：

- 这不是重复改造，而是同一协议壳在两个业务入口上的一致化。
- `work_order.py` 的 service 返回明文 payload 也是内部职责拆分，不是 HTTP 裸返回。
- 当前方向符合 `gate-ministry-entry-contract` 这个 feature 的定位：先把统一入口、响应加密、header 和 contract 底座修稳，再让后续具体接口 feature 复用。

仍可向维护人员确认的问题：

1. 旧系统工单类接口 3-6 的响应是否也始终要求加密 `rspMsgCnt`？
2. 工单类接口的 `statusText` 签名文本到底使用 `success` 还是 `success.`？
3. 工单类接口和数据传输类接口是否共用同一套部/集团公钥配置？
4. 旧系统是否允许工单类接口在本地联调时明文请求，但加密响应？

### R3 config 协议文件入口安全阈值和审计租约配置

代码位置：

- `D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\config.py`
- 相关 middleware：`D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\middleware\ministry_file_size.py`
- 相关 file service：`D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\integrations\ministry_conn\services\file_services.py`
- 相关解压工具：`D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\integrations\sm\file_encrypt.py`
- 相关 audit：`D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\integrations\ministry_conn\services\audit.py`

人工 review 疑问：

1. `config.py` 中新加的一批 const 是做什么用的？
2. 它们是业务配置，还是协议/运维配置？
3. 为什么文件相关限制分成这么多项？

当前结论：

这些新增项主要是协议入口的运维和安全配置，不是业务字段。它们服务于两个方向：

- `/api/ministry/file` 文件传输入口的请求体、分片、总量和解压安全限制。
- 工信部统一入口审计记录的 `received` 状态租约时间，用于判断卡住的接收记录是否可恢复。

本次 `config.py` 变更可分为四类。

第一类：格式化和 lint。

```python
# ruff: noqa: E501
SM2_PUBLIC_KEY = (
    "..."
    "..."
)
```

`SM2_PUBLIC_KEY` 只是被拆成多行，值本身没有改变。`ruff: noqa: E501` 是因为文件中仍有长密钥、长注释，避免 ruff 行长规则把密钥配置类文件反复报错。

第二类：文件入口加入免认证路径。

```python
EXEMPT_URLS = [
    ...
    "/api/ministry/receive",
    "/api/ministry/file",
]
```

`/api/ministry/file` 是工信部文件传输入口，和 `/api/ministry/receive` 类似，认证方式不走普通用户 JWT，而是走协议层的 SM2/SM4 header、`reqMsgCnt`、文件分片和 audit 逻辑。因此它被加入普通鉴权豁免列表。

Review 判断：方向合理，但需要确认生产网关层是否还有额外 IP 白名单、mTLS 或上级平台认证策略。这里的“免认证”不是免协议校验，而是不走后台用户登录鉴权。

第三类：文件传输安全阈值。

```python
MINISTRY_FILE_MAX_CHUNKS = 100
MINISTRY_FILE_MAX_CHUNK_BYTES = 10 * 1024 * 1024
MINISTRY_FILE_MAX_TOTAL_BYTES = 1024 * 1024 * 1024
MINISTRY_FILE_MAX_REQUEST_BYTES = 12 * 1024 * 1024
MINISTRY_FILE_MAX_EXTRACTED_FILES = 100
MINISTRY_FILE_MAX_EXTRACTED_ENTRY_BYTES = 100 * 1024 * 1024
MINISTRY_FILE_MAX_EXTRACTED_TOTAL_BYTES = 1024 * 1024 * 1024
```

这些配置不是为了改变业务语义，而是防止文件入口成为无限上传、无限分片、压缩包炸弹或超大请求体攻击面。

对应使用点：

- `MINISTRY_FILE_MAX_REQUEST_BYTES`：在 `ministry_file_size.py` 中限制 `/api/ministry/file` 单次 HTTP 请求体大小。超过限制返回 `413`，并带加密错误 envelope。
- `MINISTRY_FILE_MAX_CHUNKS`：在 file service 中限制一个文件事务允许的最大分片数。
- `MINISTRY_FILE_MAX_CHUNK_BYTES`：限制单个文件分片大小。
- `MINISTRY_FILE_MAX_TOTAL_BYTES`：限制所有分片累计大小。
- `MINISTRY_FILE_MAX_EXTRACTED_FILES`：限制 tar.gz 解压后的文件条目数量。
- `MINISTRY_FILE_MAX_EXTRACTED_ENTRY_BYTES`：限制解压后单个文件大小。
- `MINISTRY_FILE_MAX_EXTRACTED_TOTAL_BYTES`：限制解压后总大小。

为什么有 `FILE_CHUNK_SIZE = 100MB`，又有 `MINISTRY_FILE_MAX_CHUNK_BYTES = 10MB`：

- `FILE_CHUNK_SIZE` 是项目原有通用文件存储或普通上传概念。
- `MINISTRY_FILE_MAX_CHUNK_BYTES` 是工信部协议文件入口专用限制。
- 当前 feature 明确给协议入口单独配置，避免普通上传参数影响高风险的加密分片入口。

第四类：审计 `received` 租约。

```python
MINISTRY_AUDIT_RECEIVED_LEASE_SECONDS = 600
```

该配置在 `audit.py` 的 `is_received_audit_stale()` 中使用。语义是：如果某条工信部报文审计记录长期停留在 `received` 状态，超过 600 秒后可被认为是“接收中卡住或处理未完成”，后续逻辑可以判断它是否过期并允许恢复或重放。

Review 判断：

- 文件大小/分片/解压限制是必要的防护配置，属于协议入口安全增强。
- `/api/ministry/file` 加入普通鉴权豁免是为了让协议认证路径接管，不代表文件入口不校验。
- `MINISTRY_AUDIT_RECEIVED_LEASE_SECONDS` 是幂等和重放恢复相关配置，避免审计记录永久卡在 `received`。

仍可向维护人员确认的问题：

1. 工信部文件分片单片大小是否有正式上限？当前 10MB 是否符合联调要求？
2. 协议文档提到超过 100MB 分片，当前项目限制单片 10MB 是否会影响部侧上传样例？
3. 生产环境是否需要通过环境变量覆盖这些阈值？
4. `/api/ministry/file` 在生产入口是否还有网关鉴权、IP 白名单或证书校验？
5. 审计记录停留 `received` 超过 600 秒后，是否应该自动重试、允许重放，还是只做人工排查提示？

### R4 to_detection_task `ctxCode` 类型修正

代码位置：

- `D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\integrations\ministry_conn\formatters\to_detection_task.py`
- 目标模型：`D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\models\detection_task.py`
- 调用方：`task_handler.py`、`ticket_handler.py` 通过 `ministry_payload_to_task()` 将部委 payload 转成本地 `DetectionTask` 创建数据。

人工 review 疑问：

1. 之前的写法有什么问题？
2. 这是实质 bug，还是只是代码不规范？

当前 diff 很小：

```python
- "ministry_ctx_code": str(envelope.get("ctxCode", "0")),
+ "ministry_ctx_code": _to_int(envelope.get("ctxCode", 0)),
```

并新增了容错转换函数：

```python
def _to_int(value: Any, default: int = 0) -> int:
    try:
        return int(value)
    except (TypeError, ValueError):
        return default
```

同时删除了未使用的 import 和未使用变量：

- `from app.config import settings`
- `_build_task_name()` 中未使用的 `time_stamp`

当前判断：

这不只是“不规范”，更接近一个小 bug 修正。原因是 `DetectionTask` 模型中：

```python
ministry_ctx_code: Optional[int] = Field(default=None, sa_type=SmallInteger)
```

也就是说本地数据库字段语义是整数。旧 formatter 把 `ctxCode` 固定变成字符串，会导致 formatter 产出的数据和模型字段类型不一致。

影响范围：

- 工单入口 `ticket_service.py` 里有 `_coerce_task_data()`，会把 `ministry_ctx_code` 再转一次 int，所以这条路径可能被兜底修正。
- 任务入口 `task_service.py` 中直接 `DetectionTask(**task_data)`，没有同样的 `_coerce_task_data()` 兜底；如果 formatter 返回字符串，就依赖 SQLModel/Pydantic/数据库驱动隐式转换。真实 PostgreSQL 下这类隐式转换不应作为稳定合同。

为什么需要 `_to_int()` 而不是直接 `int(...)`：

- 协议外层 `ctxCode` 可能来自 JSON 数字，也可能来自字符串。
- 本地明文 mock 或旧系统样例可能传 `"0"`。
- 如果缺失、为空或非法，当前实现降级到 `0`，避免 formatter 直接抛异常导致整条任务创建失败。

Review 判断：

- 这是字段类型一致性修正，不改变业务含义。
- 删除未使用 import/变量是顺带清理。
- 修正后 formatter 源头输出更接近 `DetectionTask` 模型要求，也让 task/ticket 两条入口行为更一致。
- 原局部 `_to_int` 可以工作，但复用性一般。Python 标准库没有一个“带默认值、吞异常、安全转 int”的专门函数，通常就是 `try/except int(...)`；Pydantic 可以在 schema 边界做类型转换，但这里是 formatter 输出 dict 给 SQLModel，不完全处在 schema 校验边界。
- 已按人工 review 建议新建通用工具：`backend/app/utils/coerce.py`，提供 `safe_int(value, default=0)`。
- `to_detection_task.py` 已改为 `from app.utils.coerce import safe_int`，并使用 `safe_int(envelope.get("ctxCode", 0))`。
- 后续如果继续遇到类似字段，可以在同一文件中继续补充 `safe_optional_int` 等安全转换函数，避免每个 formatter 各写一个私有 `_to_int`。

仍可向维护人员确认的问题：

1. `ctxCode` 在协议中是否固定为数字？是否可能出现空字符串或非数字枚举？
2. `ctxCode` 缺失或非法时是否应该默认 `0`，还是应该判定为协议错误？
3. 旧系统是否把 `ctxCode` 当字符串保存过？如果有历史数据，查询条件是否需要兼容字符串形式？

### R5 PwdDictSyncHandler 口令字典同步的事务和审计边界

代码位置：

- `D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\integrations\ministry_conn\handlers\pwd_dict_sync_handler.py`
- 相关基类/响应工具：`D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\integrations\ministry_conn\handlers\base.py`
- 统一 dispatcher：`D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\integrations\ministry_conn\services\dispatcher.py`
- 下游 task 创建：`D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\integrations\ministry_conn\services\task_service.py`

人工 review 疑问：

1. 这个 handler 的变更是做什么？
2. 是否改变了口令字典同步业务？
3. 为什么不继续在 handler 内部 `async with async_session()` 后直接返回？

当前结论：

该改动主要是统一入口的事务和审计边界修正，不是口令字典文件解析或同步入库逻辑变化。口令字典同步任务的业务语义仍然是：部侧下发 `orderType=2/orderSubType=103` 后，平台先记录一条任务并 ACK；真正口令字典文件通过 `/api/ministry/file` 分片上传，文件收齐后再同步到 `weak_password_dict`。

base 中旧逻辑大致是：

```text
PwdDictSyncHandler.handle()
  -> async with async_session() as db
  -> 判断 order_id 是否已存在
  -> create_ministry_task()
  -> 退出 session 上下文
  -> 返回普通 dict: {orderID, statusCode, statusText}
```

旧逻辑的问题：

- handler 自己管理 session 生命周期，和统一 dispatcher 的 response 加密、审计记录不在同一个事务窗口。
- 如果 task 已写入，但后续 dispatcher 构造加密响应或写 response audit 失败，业务数据可能已经落库，审计/响应却不完整。
- 重复 order 的 ACK 是普通 dict，没有走统一的 replay audit 语义。
- 返回体还是 `orderID/statusCode/statusText` 这种外层思路，而不是统一的 inner ack payload，由 dispatcher 再加密成 outer response。

当前 feature 改为：

```text
PwdDictSyncHandler.handle()
  -> 打开 db session，但不在 handler 内提交
  -> 新 order: create_ministry_task() + flush()
  -> 返回 PendingCommitResponse(ack, db)

dispatcher
  -> 统一加密 ack
  -> 在同一 session 中写 response audit
  -> audit 写入成功后 commit
  -> response 构造失败则 rollback
```

这对应 dispatcher 中的处理：

```text
handler_result is PendingCommitResponse
  -> _build_encrypted_response()
  -> record_ministry_message_response_in_session()
  -> pending_response.commit()
```

因此，新逻辑的核心收益是：

- 业务 task 写入、响应构造、response audit 记录可以作为一组动作提交。
- 如果响应构造或审计失败，可以 rollback 掉 handler 中未提交的 task 写入，避免“业务已接收但响应/审计缺失”的半成功状态。
- 重复消息走 `replay_ack_response()`，可以标记为 replay/duplicate ACK，审计语义更清楚。

`_ack()` 的变化：

```python
return build_plain_ack_response(
    payload.get("orderType", 2),
    payload.get("orderSubType", 103),
    envelope_data.get("orderID", ""),
    envelope_data.get("_caller_public_key", ""),
    {"ackMsg": message},
)
```

它构建的是明文 inner ack payload，包含：

- `orderType`
- `orderSubType`
- `timeStamp`
- `sign`
- `ackMsg`

最终 HTTP 响应仍由 dispatcher 统一加密成 `OuterResponse.rspMsgCnt` 和 `X-Enc-*` headers。

Review 判断：

- 这是和 `ticket_handler`、`task_handler`、`vul_sync_handler` 一致的统一入口模式。
- 没有改变“口令字典文件通过 `/file` 上传后再同步”的业务流程。
- 主要修复的是事务完整性、重复 ACK 审计和响应 envelope 一致性。

仍可向维护人员确认的问题：

1. `orderSubType=103` 重复下发时，旧系统是直接 ACK、返回错误，还是重新覆盖任务？
2. ACK 内层字段是否应该使用 `ackMsg`，还是旧系统有固定字段名？
3. 口令字典同步任务记录成功但文件迟迟未上传时，是否需要超时状态或人工处理入口？
4. `/api/ministry/file` 回调同步 `weak_password_dict` 时，是否需要校验该文件必须关联已存在的 `103` task？

### R6 RegisterHandler 数据传输入口分发、幂等和事务边界重构

代码位置：

- `D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\integrations\ministry_conn\handlers\register_handler.py`
- 下游 service：`D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\services\data_transfer_service.py`
- 相关 audit helper：`D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\integrations\ministry_conn\services\audit.py`
- 统一 dispatcher：`D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\integrations\ministry_conn\services\dispatcher.py`

人工 review 疑问：

1. 为什么这个文件改动很多？
2. 它是否只是处理“注册”？
3. 新增的 replay、stale received、business duplicate 判断是否必要？
4. 和前面 `data_transfer.py` 的关系是什么？

当前结论：

`RegisterHandler` 的名字有历史误导性。它现在承担的是 `/api/ministry/receive` 统一入口中“数据传输类消息”的 handler，不只是平台注册或设备注册。它负责把解密后的 data-transfer payload 分发给 `DataTransferService`，并处理幂等、重复请求、审计恢复和事务提交边界。

base 旧逻辑大致是：

```text
RegisterHandler.handle()
  -> 从 payload 取 orderSubType
  -> 只支持 301-309
  -> 用 Task 表按 order_id 做去重
  -> async with async_session() as db
  -> DataTransferService(db)
  -> 调用具体 handler
  -> db.commit()
  -> 返回 OuterResponse 的字段给 dispatcher
```

旧逻辑主要问题：

- 名义上叫注册 handler，但实际承接数据传输类接口，旧注释和代码都容易让人误解。
- 只看 `orderSubType`，没有兼容数据传输消息里更自然的 `dataSubType`。
- 只覆盖 301-309，漏掉 201、202、203 三个统计类数据传输 subtype。
- 用 `Task` 表做幂等查重不准确；很多数据传输业务根本不会写 `Task` 表，而是写 `PolicyNegotiation`、`PlatformRegistration`、`PlatformEvent`、`DeviceStatus`、`LedgerLog`、`FileTransferRecord`、`TestDataInteraction` 等业务表。
- handler 内部提前 commit，和 dispatcher 的响应加密、response audit 记录不在同一事务窗口。
- service 旧返回外层 `OuterResponse`，handler 再透传，容易和当前统一“service 返回明文 payload、dispatcher 加密 outer response”的方向冲突。

本次主要改动一：扩展和规范 route map。

```python
_SUBTYPE_HANDLER_MAP = {
    201: "handle_command_statistics",
    202: "handle_tas_statistics",
    203: "handle_sys_vul_statistics",
    301: "handle_platform_register",
    302: "handle_policy_negotiation",
    303: "handle_platform_event",
    304: "handle_platform_status",
    305: "handle_platform_log",
    306: "handle_platform_file_upload",
    307: "handle_test_data_interaction",
    308: "handle_security_device_register",
    309: "handle_security_device_cmd",
}
```

这让统一入口能覆盖统计类和设备管理/数据传输类 subtype。`handle()` 中也从：

```text
payload["orderSubType"]
```

改为兼容：

```text
payload["orderSubType"] or payload["dataSubType"]
```

并根据 subtype 推导 `dataType`：201-203 是 `dataType=1`，301-309 是 `dataType=2`。

本次主要改动二：统一 ACK payload。

新增 `_ack()`，使用 `build_plain_ack_response()` 构造明文 inner ack：

```text
dataType / dataSubType / timeStamp / sign / ackMsg
```

这和 `work_order.py`、`data_transfer.py` 的方向一致：handler/service 只产出明文 inner response，最终 outer response 由 dispatcher 统一加密成 `rspMsgCnt + X-Enc-*`。

本次主要改动三：数据传输 route 的幂等 replay。

新增 `_replay_ack_if_duplicate()` 和 `_replay_ack_if_duplicate_locked()`。它做几层判断：

- route 是否属于幂等数据传输范围。
- 是否已有 completed/responded/replayed audit。
- 是否存在同 order_id 的业务记录。
- 是否有其他 request 正在处理同一个 order_id。
- 是否有卡在 `received` 状态但已经超过租约时间的旧 audit。

对应 audit helper 中的数据传输幂等范围：

```python
DATA_ROUTE_IDEMPOTENCY_SUBTYPES = [201, 202, 203, 301, 302, 303, 304, 305, 306, 307, 308, 309]
```

以及业务记录映射：

```text
201 -> CommandStatistics
202 -> TasStatistics
203 -> SysVulStatistics
301 -> PlatformRegistration
302 -> PolicyNegotiation
303 -> PlatformEvent
304 -> DeviceStatus
305 -> LedgerLog
306 -> FileTransferRecord
307 -> TestDataInteraction
```

这里比旧的 `Task` 表查重更准确。

本次主要改动四：处理并发重复和 stale received。

新增 `InFlightDuplicateOrderError`。如果同一个 `orderID` 已经有别的请求正在处理，且还没有业务记录，新请求不会再跑一遍 service，而是标记 replay/in-progress 后拒绝重入。

如果发现旧 audit 卡在 `received`，且超过租约时间：

- 如果没有业务记录，可以尝试 claim 这条 stale audit，继续处理。
- 如果已经有业务记录，则返回 replay ACK，避免重复写业务。
- 如果 claim 被其他请求抢走，则抛 `InFlightDuplicateOrderError`，避免两个请求同时恢复同一条 stale 记录。

本次主要改动五：使用 `PendingCommitResponse`。

旧代码在 handler 中 `db.commit()`。新代码改为：

```python
response_payload = await handler(payload, outer_mock)
return PendingCommitResponse(response_payload, db)
```

由 dispatcher 统一：

```text
构造加密 response
-> 写 response audit
-> commit handler session
-> 如果失败则 rollback
```

这样可以避免业务记录已写入，但响应加密或审计失败时出现半成功状态。

和 `data_transfer.py` 的关系：

| 文件 | 场景 | 作用 |
| --- | --- | --- |
| `api/data_transfer.py` | 直接调用具体 data-transfer API path | HTTP endpoint 层统一加密响应 |
| `handlers/register_handler.py` | `/api/ministry/receive` 统一入口分发 | 解密后按 `dataSubType/orderSubType` 分发到 `DataTransferService`，并负责幂等、replay、事务交给 dispatcher |

也就是说，两者都走 `DataTransferService`，但入口不同。`data_transfer.py` 是显式 FastAPI 路由；`register_handler.py` 是统一 receive dispatcher 下的内部 handler。

Review 判断：

- 这个改动大，但方向符合本 feature 的目标：统一入口、加密 envelope、幂等审计和事务边界先修稳。
- 不是新增具体业务 feature，而是修正数据传输类接口进入系统的基础合同。
- `RegisterHandler` 名字已经不太准确，长期看可以考虑改名为 `DataTransferHandler`，但当前如果 registry、测试、历史引用都叫 RegisterHandler，本 feature 先不做大范围重命名是保守的。

后续 TODO：

- `RegisterHandler` 当前职责已经更接近 `DataTransferHandler`。以后做低风险整理时，可以单独评估重命名文件、类名、registry 引用和测试引用；当前 feature 不展开，避免在协议底座修正中混入大范围命名 churn。

仍可向维护人员确认的问题：

1. 统一 receive 入口中，201-203 是否确实应该由这个 handler 处理，还是应独立为 statistics handler？
2. `dataSubType` 和 `orderSubType` 在旧系统中是否都可能出现？优先级是否应以 `dataSubType` 为准？
3. 重复 `orderID` 的旧系统行为是返回原 ACK、返回“已处理”、还是报错？
4. 卡在 `received` 的消息超过多久允许重放或恢复？当前使用 600 秒租约。
5. 308/309 安全设备类因为业务记录不是简单 `order_id` 映射，是否需要更精细的 duplicate 判断？

### R7 TaskHandler 任务下发的事务、审计和调度顺序

代码位置：

- `D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\integrations\ministry_conn\handlers\task_handler.py`
- formatter：`D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\integrations\ministry_conn\formatters\to_detection_task.py`
- service：`D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\integrations\ministry_conn\services\task_service.py`
- dispatcher：`D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\integrations\ministry_conn\services\dispatcher.py`

人工 review 疑问：

1. `TaskHandler` 的改动方向是什么？
2. 为什么返回 `PendingCommitResponse`？
3. 为什么 `create_task_task(..., register_scheduler=False)`，再把调度放到 `after_commit`？

当前结论：

`TaskHandler` 处理部侧任务下发，例如 `orderType=2/orderSubType=101/1061` 一类任务。它本次改造和 `PwdDictSyncHandler` 类似，核心是统一入口的事务、审计和 ACK envelope；但它额外修了一个调度顺序问题：不要在数据库事务提交前就把任务注册到 scheduler。

base 旧逻辑大致是：

```text
TaskHandler.handle()
  -> async with async_session() as db
  -> Task 表查重
  -> create_ministry_task()
  -> ministry_payload_to_task()
  -> create_task_task()
       -> 创建 DetectionTask
       -> 如果可调度，立即 schedule_task_task()
  -> session 结束
  -> 返回普通 dict: {orderID, statusCode, statusText}
```

旧逻辑的问题：

- handler 自己提交/关闭 session，和 dispatcher 的 response 加密、response audit 不在同一个事务窗口。
- 重复 order 只是普通 ACK，没有 replay audit 语义。
- `create_task_task()` 可能在数据库事务提交前就调用 scheduler 注册任务。如果后续响应构造或审计失败导致事务需要回滚，scheduler 可能已经拿到了一个还未稳定提交的 task。

当前 feature 改为：

```text
TaskHandler.handle()
  -> 打开 db session，但不在 handler 内 commit
  -> Task 表查重
  -> 重复 order：replay_ack_response()
  -> 新 order：
       create_ministry_task()
       ministry_payload_to_task()
       create_task_task(register_scheduler=False)
  -> 如果 task_type 可调度，把 schedule_task_task(task) 放入 after_commit
  -> 返回 PendingCommitResponse(ack, db, after_commit)

dispatcher
  -> 统一加密 ACK
  -> 写 response audit
  -> commit
  -> commit 成功后执行 after_commit 调度
```

这里的关键点是：

```python
task = await create_task_task(db, task_create_data, envelope_data, register_scheduler=False)
```

配合：

```python
after_commit = []
if task.task_type in SCHEDULABLE_TASK_TYPES:
    after_commit.append(lambda: schedule_task_task(task))
```

`PendingCommitResponse.commit()` 中会先 `session.commit()`，再执行 `after_commit` 回调。这样 scheduler 只会看到已经提交成功的任务。

响应变化：

旧版返回：

```text
orderID/statusCode/statusText
```

新版 `_ack()` 返回明文 inner ACK：

```text
orderType/orderSubType/timeStamp/sign/ackMsg
```

最终由 dispatcher 加密为 `OuterResponse.rspMsgCnt` 和 `X-Enc-*`。

Review 判断：

- 这是合理的事务顺序修正，尤其对自动调度任务很重要。
- 没有改变“收到部侧任务后创建本地 Task + DetectionTask”的业务目标。
- `register_scheduler=False` 不是禁用调度，而是把调度延后到 commit 成功之后。

仍可向维护人员确认的问题：

1. 任务重复下发时，旧系统是否直接 ACK，还是需要返回原任务状态？
2. `ackMsg` 文本是否需要固定中文，如“任务已接收，省侧处理中”，还是英文/任意文本均可？
3. 哪些 `orderSubType` 应自动注册 scheduler？当前依赖 `task.task_type in SCHEDULABLE_TASK_TYPES`。
4. 如果 response audit 成功但 after_commit 调度失败，是否需要任务状态标记为“待重试调度”？

### R8 TicketHandler 工单下发的事务、审计和调度顺序

代码位置：

- `D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\integrations\ministry_conn\handlers\ticket_handler.py`
- formatter：`D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\integrations\ministry_conn\formatters\to_detection_task.py`
- service：`D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\integrations\ministry_conn\services\ticket_service.py`

人工 review 疑问：

1. `TicketHandler` 的改动是什么？
2. 和 `TaskHandler` 有什么不同？
3. 为什么也要延后 scheduler 注册？

当前结论：

`TicketHandler` 和 `TaskHandler` 是同一类改造：统一 ACK envelope、重复请求 replay、事务提交交给 dispatcher、scheduler 注册延后到 commit 后。区别是业务入口不同：

- `TaskHandler` 处理 `orderType=2` 的任务类消息，通常会写上级 `Task` 表，再创建本地 `DetectionTask`。
- `TicketHandler` 处理 `orderType=1` 的工单类消息，直接把工单 payload 转成本地 `DetectionTask`。

base 旧逻辑大致是：

```text
TicketHandler.handle()
  -> async with async_session() as db
  -> Task 表查重
  -> ministry_payload_to_task(is_task=False)
  -> create_ticket_task()
       -> 创建 DetectionTask
       -> 如果可调度，立即 schedule_ticket_task()
  -> session 结束
  -> 返回普通 dict: {orderID, statusCode, statusText}
```

旧逻辑的问题和 `TaskHandler` 类似：

- handler 自己管理 session，和 dispatcher 的加密响应、response audit 不在同一个事务窗口。
- 重复 order 只是普通 ACK，没有 replay audit 语义。
- `create_ticket_task()` 可能在事务提交前就注册 scheduler。如果后续 response audit 或加密响应失败，调度器可能已经拿到未稳定提交的任务。

当前 feature 改为：

```text
TicketHandler.handle()
  -> 打开 db session，但不 commit
  -> Task 表查重
  -> 重复 order：replay_ack_response()
  -> 新 order：
       ministry_payload_to_task(is_task=False)
       create_ticket_task(register_scheduler=False)
  -> 如果 task_type 可调度，把 schedule_ticket_task(task) 放入 after_commit
  -> 返回 PendingCommitResponse(ack, db, after_commit)

dispatcher
  -> 加密 ACK
  -> 写 response audit
  -> commit
  -> commit 成功后执行 after_commit 调度
```

这里的关键点是：

```python
task = await create_ticket_task(db, task_create_data, envelope_data, register_scheduler=False)
```

以及：

```python
if task.task_type in SCHEDULABLE_TASK_TYPES:
    after_commit.append(lambda: schedule_ticket_task(task))
```

所以 `register_scheduler=False` 不是禁用工单调度，而是把调度注册挪到事务成功提交后。

响应变化：

旧版返回外层风格：

```text
orderID/statusCode/statusText
```

新版 `_ack()` 返回明文 inner ACK：

```text
orderType/orderSubType/timeStamp/sign/ackMsg
```

最终仍由 dispatcher 加密为 `rspMsgCnt` 和 `X-Enc-*` headers。

Review 判断：

- 该改动与 `TaskHandler` 保持一致，方向合理。
- 没有改变“工单转本地 DetectionTask”的业务目标。
- 调度延后到 commit 后，可以避免数据库事务失败后 scheduler 仍拿到任务。

仍可向维护人员确认的问题：

1. 工单重复下发时，旧系统是否返回原 ACK、返回“已处理”，还是返回错误？
2. 工单类 `orderSubType=11/21/33/43` 是否都应该转成本地 `DetectionTask`，还是部分只做记录不调度？
3. 哪些工单类型应该自动进入 scheduler？当前依赖转换后的 `task.task_type`。
4. 如果 after_commit 调度失败，工单是否需要单独状态标记或重试机制？

### R9 VulSyncHandler 产品漏洞同步后台任务启动顺序

代码位置：

- `D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\integrations\ministry_conn\handlers\vul_sync_handler.py`
- 下游同步服务：`D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\integrations\ministry_conn\services\sync_vul_service.py`
- task 记录服务：`D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\integrations\ministry_conn\services\task_service.py`

人工 review 疑问：

1. 这个改动是否只是规范化？
2. 产品漏洞同步业务有没有变化？
3. 为什么后台同步要放到 `after_commit`？

当前结论：

这不只是注释和 ACK 规范化。`VulSyncHandler` 仍然处理 `orderType=2/orderSubType=102` 产品漏洞同步，业务目标没有变：先记录一条上级同步任务，然后后台执行 `sync_ministry_vul()` 把部侧产品漏洞数据同步进本地产品漏洞表。核心变化是把后台任务启动顺序放到事务提交之后。

base 旧逻辑大致是：

```text
VulSyncHandler.handle()
  -> async with async_session() as db
  -> Task 表查重
  -> create_ministry_task()
  -> db.commit()
  -> asyncio.create_task(_sync_vul_background(...))
  -> 返回普通 dict: {orderID, statusCode, statusText}
```

旧逻辑的问题：

- handler 自己 commit，和 dispatcher 的加密响应、response audit 不在同一个事务窗口。
- 如果业务 task 已提交，但 dispatcher 后续响应加密或审计失败，会出现业务已接收但响应/审计不完整。
- 后台同步启动发生在 dispatcher 确认响应和审计之前；如果后续响应构造失败，后台同步可能已经开始改产品漏洞数据。
- 重复 order 只是普通 ACK，没有 replay audit 语义。

当前 feature 改为：

```text
VulSyncHandler.handle()
  -> 打开 db session，但不 commit
  -> Task 表查重
  -> 重复 order：replay_ack_response()
  -> 新 order：
       create_ministry_task()
       db.flush()
  -> 返回 PendingCommitResponse(ack, db, after_commit=[start_background_sync])

dispatcher
  -> 加密 ACK
  -> 写 response audit
  -> commit
  -> commit 成功后执行 start_background_sync()
```

关键代码：

```python
async def start_background_sync() -> None:
    asyncio.create_task(
        _sync_vul_background(order_id, payload, envelope_data),
        name=f"vul-sync-{order_id}",
    )
```

这样能保证：

- `Task` 记录已提交。
- response audit 已记录。
- 加密 ACK 已构造成功。
- 后台同步才开始执行。

这和 `TaskHandler/TicketHandler` 延后 scheduler 注册是同一个原则：副作用大的异步动作应在当前请求的核心事务成功后再启动。

响应变化：

旧版返回外层风格：

```text
orderID/statusCode/statusText
```

新版 `_ack()` 返回明文 inner ACK：

```text
orderType/orderSubType/timeStamp/sign/ackMsg
```

最终由 dispatcher 统一加密。

Review 判断：

- 该改动方向合理，不是单纯规范化。
- 产品漏洞同步业务本身没有改变，主要修复事务、审计、后台任务启动顺序。
- 如果后台同步失败，仍由 `_sync_vul_background()` 把 `Task.status` 更新为失败状态；这部分业务语义保持原样。

仍可向维护人员确认的问题：

1. 产品漏洞同步 `102` 是否要求 ACK 后异步处理，还是必须同步处理完成后再返回？
2. 如果后台同步失败，旧系统是否会通知部侧，还是只在本地任务状态里标失败？
3. 重复 `102` 同一个 `orderID` 时，旧系统是 replay ACK，还是重新同步覆盖？
4. 如果 response audit 成功但 after_commit 启动后台任务失败，是否需要补偿任务或人工重试入口？

### R10 Inbound Router 文件入口统一加密响应和调用方公钥

代码位置：

- `D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\integrations\ministry_conn\routers\inbound.py`
- 文件服务：`D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\integrations\ministry_conn\services\file_services.py`
- dispatcher 响应工具：`D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\integrations\ministry_conn\services\dispatcher.py`

人工 review 疑问：

1. inbound router 这次改了什么？
2. `/receive` 和 `/file` 分别受影响吗？
3. 为什么文件入口也要查 caller public key 并返回加密 envelope？

当前结论：

`/api/ministry/receive` 的路由本身变化很小，仍然只是调用 `dispatch(request)`。大改集中在 `/api/ministry/file` 文件传输入口。旧版文件入口走 `_exception_response()` 返回普通响应；新版改为和统一 receive 一样，使用 `_build_encrypted_response()` 或 `_build_error_response()` 构造加密 outer envelope，并补齐文件响应所需 header。

base 旧逻辑大致是：

```text
receive_file()
  -> 设置 X-Request-ID
  -> FileService.receive(...)
       只传 enc_key，不传 enc_key_g / caller_public_key
  -> _exception_response(order_id, statusCode, statusText)
```

旧逻辑的问题：

- 文件入口响应没有统一走 dispatcher 的加密 envelope 构造，和 `/receive` 成功/错误响应不一致。
- 没有把 `X-Enc-Key-G` 传入 FileService，导致文件解密缺少 group key fallback 路径。
- 没有查调用方公钥，响应加密无法明确使用对方可解的公钥。
- 文件响应需要 `X-Enc-Auth-Tag-File`，旧逻辑没有系统性补齐。

当前 feature 新增了几个小 helper：

```python
_file_ack_payload(result)
_with_request_id(response, request_id)
_with_file_auth_tag(response)
```

`_file_ack_payload()` 做的事情是把 `FileService.receive()` 返回的 `MinistryResponseEnvelope` 转成明文 inner ACK payload：

```text
statusCode/statusText + 文件接收细节
```

如果 `result.statusText` 是 JSON 字符串，就解析后合并到 payload 中，例如：

```text
fileTotalChunk
fileChunkID
receivedChunks
unpackStatus
unpackMessage
```

最终再由：

```python
_build_encrypted_response(order_id, _file_ack_payload(result), caller_public_key)
```

统一加密成 `rspMsgCnt` 和 `X-Enc-*` headers。

调用方公钥变化：

文件入口现在先调用：

```python
caller_public_key = await _lookup_caller_public_key(
    {"orgCode": org_code, "ispCode": isp_code, "ctxCode": ctx_code}
)
```

如果查不到调用方公钥，则返回加密错误 envelope，并记录 warning。这样避免文件入口在不知道对方公钥的情况下生成对方无法解密或语义不清的响应。

文件解密参数变化：

旧版传入 FileService：

```text
enc_key
enc_nonce
enc_auth_tag_file
enc_auth_tag
```

新版额外传入：

```text
enc_key_g
caller_public_key
```

其中 `enc_key_g` 让 FileService 能用 `SM2_GROUP_PRIVATE_KEY` 作为 fallback 解密文件 SM4 key；`caller_public_key` 让下游在需要构造响应或审计时知道请求方身份。

响应 header 变化：

`_with_request_id()` 保留并回传 `X-Request-ID`，用于链路追踪。

`_with_file_auth_tag()` 确保文件入口响应有：

```text
X-Enc-Auth-Tag-File
```

如果加密响应已有 `X-Enc-Auth-Tag`，但没有文件 tag，则复制一份到 `X-Enc-Auth-Tag-File`。这符合文件接口比普通 JSON 接口多一个文件认证标签 header 的要求。

错误响应变化：

旧版异常时用 `_exception_response()`。新版异常时用：

```python
_build_error_response(order_id, system_exception, label, response_public_key)
```

并同样补 `X-Request-ID` 和 `X-Enc-Auth-Tag-File`。这样错误响应也保持加密 envelope 和 header 一致。

本次复核补充：

- 当前工作区里 `inbound.py` 本身没有未提交改动；这里看的变化来自当前 feature 相对 `origin/master` 的差异。
- `/receive` 路由仍是薄入口，继续直接调用 `dispatch(request)`。
- `/file` 从“调用 FileService 后返回旧 `_exception_response`”改成“先确定调用方公钥，再让 FileService 完成文件处理，最后统一返回加密响应或加密错误响应”。
- 这个改动的核心目的不是重写文件业务处理，而是把文件上传通道也纳入同一套部级加密 envelope、caller key、group key fallback 和文件认证标签规则。

Review 判断：

- `/receive` 路由本身没有大改，主要变化在 `/file`。
- 文件入口现在与统一协议壳一致：响应加密、错误加密、caller key、group key、file auth tag 都明确。
- 这不是业务文件处理逻辑大改，而是协议入口合同修正。

仍可向维护人员确认的问题：

1. `/api/ministry/file` 响应是否必须携带 `X-Enc-Auth-Tag-File`，还是只在文件分片内容响应时需要？
2. 文件入口查不到调用方公钥时，旧系统是拒绝、使用集团公钥 fallback，还是允许明文/默认响应？
3. `statusText` 中承载文件接收 JSON 细节是否是旧系统约定，还是当前实现约定？
4. 文件入口错误响应是否也必须加密，还是某些错误允许明文返回？

### R11 audit service 统一入口审计、幂等和重放底座

代码位置：

- `D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\integrations\ministry_conn\services\audit.py`
- 关联模型：`MinistryMessageAudit`
- 关联入口：`/api/ministry/receive`、`Dispatcher`、`RegisterHandler`、`TaskHandler`、`TicketHandler`、`VulSyncHandler`

人工 review 疑问：

1. 这个新增文件是不是业务逻辑？
2. 为什么需要单独增加审计 service？
3. 它和 `PendingCommitResponse`、幂等 replay 是什么关系？
4. 是否有后续风险点？

当前结论：

这个文件不是单个业务接口的实现，而是统一部级入口的“审计、幂等、重放”基础设施。它围绕 `orderID` 记录一条 `MinistryMessageAudit`，把一次部级请求从进入系统到返回响应的状态串起来。

核心状态有四类：

```text
received   已收到请求，但还未完成响应审计
responded  已完成业务处理并记录响应
replayed   重复请求命中已有结果，返回重放 ACK
failed     处理失败并记录错误
```

它解决的主要问题是：部级入口不是普通内部 API，调用方可能因为网络、超时、响应丢失而重复发送同一个 `orderID`。如果系统只按“收到就执行”处理，重复请求可能导致重复建任务、重复写统计、重复启动后台同步。`audit.py` 通过审计表和业务表查重，把这些重复请求尽量变成“返回已有 ACK”，而不是再次执行业务。

几个关键函数的职责：

```text
record_ministry_message_received()
```

在请求刚进入时写入 `received`。保存 outer body、headers，但会对敏感字段脱敏。

```text
record_ministry_message_response()
record_ministry_message_response_in_session()
```

在响应生成后写入 `responded` 和响应体。后者用于 `PendingCommitResponse` 场景：handler 先不 commit，由 dispatcher 在同一个 DB session 里写业务数据、写响应审计，然后一起 commit。

```text
record_ministry_message_failure()
```

处理异常时写入 `failed`，保留错误码、错误信息和必要上下文。

```text
find_completed_message_audit()
mark_ministry_message_replayed()
```

用于重复 `orderID` 检测。如果已经有终态审计记录，就不重新执行业务，而是把已有响应作为 replay 依据，并增加 `replay_count`。

```text
claim_stale_received_audit_in_session()
is_received_audit_stale()
```

处理一种中间态故障：系统已经写了 `received`，但在写响应审计或 commit 前崩了。当前 feature 用 `MINISTRY_AUDIT_RECEIVED_LEASE_SECONDS` 作为租约时间，超过租约后允许后续同 orderID 请求重新接管，避免这个 orderID 永远卡在 `received`。

```text
data_route_has_existing_business_record()
```

不仅看审计表，也看真实业务表里是否已有同 `order_id` 记录。例如 201、202、203、301-307 会分别查统计、注册、协商、事件、设备状态、账本、文件传输、测试数据交互等表。这样可以覆盖“业务已写入但审计没写完”的场景。

安全和脱敏逻辑：

- `headers_to_audit_dict()` 会脱敏 `authorization`、`cookie`、`X-Enc-*` 等敏感 header。
- `sanitize_outer_body()` 会把 `reqMsgCnt` 替换成 `<redacted>`，避免落库保存密文请求正文。
- `sanitize_inner_message()` 只保存少量路由字段，并把 `sign` 脱敏，同时记录 `_keys` 方便后续排查 payload 结构。

并发控制：

`ministry_order_lock(order_id)` 提供进程内按 `orderID` 的异步锁，降低同一进程内两个重复请求同时穿透查重逻辑的概率。它不是跨进程分布式锁，所以真正兜底仍依赖数据库唯一约束/审计表状态/业务表查重。

Review 判断：

- 新增这个文件是合理的。它把原来散在 handler、dispatcher、service 里的“收到、响应、重复、失败”状态管理集中起来，否则每个接口都会各自处理幂等，长期更容易不一致。
- 它和 `PendingCommitResponse` 是配套关系：handler 返回“待提交响应”，dispatcher 负责生成加密响应并在同一事务中写入 response audit，commit 成功后再执行 after_commit 副作用。
- 它也解释了为什么本 feature 新增了 `ministry_message_audit` 表：没有这张表，就无法可靠回答“这个 orderID 是否已经处理过、返回过、重放过、失败过”。

仍可向维护人员确认或后续整理的问题：

1. 生产/其他环境必须手动应用 `ministry_message_audit` DDL，因为项目当前没有 Alembic migration 目录。这个点已记录到 ops 文档，部署时不能遗漏。
2. `is_data_route_idempotent(order_type, order_sub_type)` 中的 `order_type` 命名容易混淆；在数据传输入口里它实际承载的是 `dataType` 语义。当前不影响运行，但后续可以改名为 `route_type` 或 `data_type`。
3. `_ORDER_ID_MODELS_BY_SUBTYPE` 当前映射到 201-203、301-307，未包含 308、309。原因是 308/309 落到 `DetectionTool.device_hash`，不是简单 `order_id` 业务表查重；已单独整理为后续 feature 备忘：[308/309 安全设备幂等补充设计备忘](../308-309-security-device-idempotency-followup.md)。
4. `ministry_order_lock()` 只是单进程锁。如果未来多 worker/多实例部署，高并发重复 orderID 仍需要依靠数据库唯一约束和事务隔离兜底。

### R12 Dispatcher 统一 receive 入口编排器

代码位置：

- `D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\integrations\ministry_conn\services\dispatcher.py`
- 关联文件：`handlers/base.py`、`handlers/registry.py`、`services/audit.py`

人工 review 疑问：

1. 为什么这个文件改动这么大？
2. 旧 dispatcher 的问题是什么？
3. 当前 feature 把哪些职责收敛到了 dispatcher？
4. 是否有行为变化需要重点确认？

当前结论：

这个文件现在是 `/api/ministry/receive` 的统一入口编排器。旧代码更像“解密、解析、找 handler、执行、最后加密返回”的薄分发器；当前 feature 把协议入口必须一致处理的逻辑集中到了这里，包括解密 fallback、路由字段归一、签名校验、调用方公钥解析、统一加密响应、审计写入、错误响应、pending commit 和 replay 分支。

旧代码大致流程是：

```text
request.json()
  -> 直接检查 X-Enc-Key / Nonce / Auth-Tag / reqMsgCnt
  -> decrypt_request_body()
  -> MinistryEnvelope(**body)
  -> json.loads(plaintext)，失败时构造空 payload fallback
  -> HandlerRegistry.get()
  -> 找不到时 get_fallback(orderType)
  -> handler.handle(payload, body)
  -> dispatcher 末尾再次 encrypt_with_sm2_and_sm4()
```

主要问题：

- handler 和 dispatcher 的响应加密职责不清，容易重复加密或 key 语义不一致。
- 旧响应加密使用 `settings.SM2_PUBLIC_KEY`，没有明确按调用方公钥加密。
- payload JSON 解析失败时仍构造 fallback payload 继续路由，错误请求可能被当作正常请求处理。
- 找不到精确 handler 时使用 `get_fallback(orderType)`，不同 subtype 可能误进同类 handler。
- 没有统一 response audit，业务处理成功但响应审计失败时无法形成一致状态。
- handler 内部 commit、dispatcher 构造响应、后台副作用之间缺少统一事务边界。
- 错误响应和成功响应的 envelope/加密/审计行为不一致。

本次主要改动一：入口解析和错误响应统一。

现在 dispatcher 从 `request.json()` 开始就分阶段处理错误。外层信封解析、解密、envelope parse、payload parse、routing parse、签名校验、handler 执行、响应构造，每一步失败都会走：

```python
_build_audited_error_response(...)
```

它会构造加密错误响应，并调用：

```python
record_ministry_message_failure(...)
```

因此错误也会留下审计记录，而不是只在日志里出现。

本次主要改动二：解密路径更完整。

旧代码只调用：

```python
decrypt_request_body(enc_key, SM2_PRIVATE_KEY, nonce, auth_tag, reqMsgCnt)
```

新代码抽出 `_decode_plaintext()`：

```text
优先尝试 decrypt_request_body()
失败后尝试 crypto.decrypt_inbound(..., enc_key_g_b64=enc_key_g_b64)
```

这样可以兼容 `X-Enc-Key-G` 的集团密钥 fallback。调试环境下，如果完全没有加密 header，且 `DEBUG=True`，也允许 plain mock envelope，这就是之前 mock/test 能用明文跑通的原因。

本次主要改动三：路由字段归一。

新逻辑通过 `_normalize_routing_fields()` 同时兼容：

```text
orderType / orderSubType
dataType / dataSubType
orderID 解析值 fallback
```

并把归一后的值写回 payload：

```python
payload.setdefault("orderType", order_type)
payload.setdefault("orderSubType", order_sub_type)
```

这解决了数据传输类消息里更自然使用 `dataType/dataSubType`，但 handler registry 仍按 `orderType/orderSubType` 路由的问题。

本次主要改动四：签名校验集中到 dispatcher。

新增逻辑会用外层 envelope 字段和 payload 里的 `sign` 组成签名校验对象：

```python
{
    "sign": payload.get("sign"),
    "orderID": envelope_data.get("orderID"),
    "orgCode": envelope_data.get("orgCode"),
    "ispCode": envelope_data.get("ispCode"),
    "ctxCode": envelope_data.get("ctxCode"),
}
```

并通过调用方公钥执行 `check_sign()`。如果是 `DEBUG` 且 payload 没有 `sign`，允许跳过，方便本地 mock/test。

本次主要改动五：调用方公钥解析和统一响应加密。

dispatcher 新增 `_lookup_caller_public_key()`，按 `orgCode`、`ispCode` 到 `Platform.public_key` 查调用方公钥。成功响应和错误响应都走：

```python
_build_encrypted_response(order_id, ack, caller_public_key)
```

这样 response 的 `rspMsgCnt` 明确加密给调用方，而不是固定使用配置里的某个静态 `SM2_PUBLIC_KEY`。

如果查不到调用方公钥，响应加密会 fallback 到集团公钥；但签名校验场景下，如果请求需要验签而查不到精确调用方公钥，会直接返回错误。这两个分支的语义不同：

```text
响应加密：允许 group public key fallback
签名验签：必须有 caller public key
```

本次主要改动六：审计和 pending commit 事务边界。

请求进入后先生成：

```python
audit_request_id = uuid4().hex
record_ministry_message_received(...)
```

如果是幂等数据传输路由，且 `received` 审计预占失败，会拒绝继续处理：

```python
is_data_route_idempotent(order_type, order_sub_type) and not audit_received
```

handler 返回值现在分三类：

```text
普通 dict
PendingCommitResponse
ReplayAckResponse
```

普通 dict：

```text
构造加密响应
record_ministry_message_response()
返回
```

PendingCommitResponse：

```text
构造加密响应
record_ministry_message_response_in_session(pending_response.session)
pending_response.commit()
返回
```

如果响应构造或 response audit 失败，会：

```python
await pending_response.rollback()
```

这就是 task/ticket/vul sync/pwd dict/register handler 改成 `PendingCommitResponse` 的原因：业务写入和响应审计尽量放进同一个事务窗口。

ReplayAckResponse：

```text
直接返回已构造的 replay ACK，不重复写 responded audit
```

因为 replay 的 audit 由 handler/audit helper 侧标记，dispatcher 不再重复覆盖。

本次主要改动七：严格路由。

旧代码找不到精确 handler 时会：

```python
HandlerRegistry.get_fallback(order_type)
```

新代码删除了 fallback，只接受精确 `(order_type, order_sub_type)`：

```python
handler_cls = HandlerRegistry.get(order_type, order_sub_type)
```

找不到就返回 `id_not_found`。这是一个有意的行为收紧：对协议入口来说，未知 subtype 被同类 fallback handler 吃掉，风险比明确拒绝更高。

Review 判断：

- dispatcher 改动大是合理的，因为它现在承担“协议入口一致性”的职责：所有 `/receive` 成功、失败、重放、待提交响应都从这里统一加密和审计。
- 这不是业务处理逻辑迁移，而是入口协议、事务边界和可追溯性的收敛。
- 行为上最重要的变化是：payload 解析失败不再 fallback 成空 payload 继续处理；handler 路由不再 fallback 到同 orderType 的其他 handler；响应加密改用调用方公钥。

仍可向维护人员确认的问题：

1. 找不到精确 subtype 时，旧系统是否真的允许 fallback 到同 orderType handler？当前 feature 改为明确 `id_not_found`，我认为更安全，但属于行为收紧。
2. 签名校验对象是否只包含 `sign/orderID/orgCode/ispCode/ctxCode`，还是应覆盖完整 payload。当前实现按已有 `check_sign` 调用方式集中校验。
3. 查不到 caller public key 时，响应加密 fallback 到集团公钥是否符合生产协议；签名校验则必须精确 caller key。
4. DEBUG 明文 mock envelope 只应在本地测试开启，生产必须确保 `DEBUG=False`。

### R13 FileService 文件分片入口安全加固和 group key 兼容

代码位置：

- `D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\integrations\ministry_conn\services\file_services.py`
- 关联入口：`D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\integrations\ministry_conn\routers\inbound.py`

人工 review 疑问：

1. 这个文件为什么新增很多辅助函数？
2. 是业务逻辑变化，还是文件入口安全/协议补齐？
3. 和 inbound router 的 `/file` 改动是什么关系？
4. 是否还有需要后续清理或确认的问题？

当前结论：

`file_services.py` 的改动主要是文件分片入口的安全加固和协议兼容，不是改变“分片上传、收齐后合并解密解压”的业务流程。旧流程仍然是：

```text
接收 fileChunk
  -> 从文件名解析 fileID / fileTotalChunk / fileChunkID
  -> 保存分片
  -> 判断是否收齐
  -> 合并分片
  -> SM4 解密
  -> tar.gz 解压
  -> 保存提取文件
  -> 返回 FileResponse 状态
```

新代码把原来内联和缺失的保护拆成了多个 helper。

本次主要改动一：文件名和路径安全。

新增：

```python
SAFE_FILE_ID_RE
_validate_storage_segment()
_validate_file_id()
_safe_child_path()
_parse_chunk_filename()
_safe_extracted_basename()
```

这些函数解决的是文件接口最常见的路径风险：

- `fileID`、`orderID` 不能是空、`.`、`..`。
- `fileID` 只能包含字母、数字、点、下划线、横线，长度有限制。
- 上传文件名不能包含 `/`、`\`、`:`。
- 所有落盘路径都通过 `_safe_child_path(root, ...)` 检查，确保最终路径没有逃出 `CHUNK_ROOT` 或 `FILE_STORAGE_ROOT`。
- 解压后的文件名也只允许 basename，不允许 tar 包里带路径穿越文件名。

旧代码直接使用：

```python
os.path.join(CHUNK_ROOT, file_id)
os.path.join(save_dir, ef["basename"])
```

如果上游文件名或 tar 内部文件名异常，理论上存在路径穿越风险。当前 feature 明确挡掉这类输入。

本次主要改动二：分片数量和大小限制。

新增：

```python
_max_file_total_chunk()
_max_file_chunk_bytes()
_max_file_total_bytes()
_read_upload_file_with_limit()
```

限制来自 `settings`：

```text
MINISTRY_FILE_MAX_CHUNKS
MINISTRY_FILE_MAX_CHUNK_BYTES
MINISTRY_FILE_MAX_TOTAL_BYTES
MINISTRY_FILE_MAX_EXTRACT_BYTES
MINISTRY_FILE_MAX_EXTRACT_FILES
```

当前文件中直接使用前三个，解压相关限制由底层 `extract_tar_gz_files()`/配置配合承担。

旧代码是：

```python
encrypted_data = await file_chunk.read()
```

这会一次性读完整个上传分片，没有上限。新代码最多读取 `max_chunk_bytes + 1`，超出就报错，避免本地环境或生产被超大分片打爆内存/磁盘。

本次主要改动三：同一文件分片并发锁和原子写入。

新增：

```python
_FILE_LOCKS
_FILE_LOCKS_GUARD
_file_lock(order_id, file_id)
```

接收分片时按 `(event_loop, order_id, file_id)` 拿 `asyncio.Lock`。这样同一个文件的多个分片不会同时扫描、写入、合并、清理同一个目录，降低并发请求互相踩文件的概率。

写分片也从直接写目标文件：

```python
with open(chunk_path, "wb") as f:
    f.write(encrypted_data)
```

改为：

```python
tmp_chunk_path = f"{chunk_path}.{os.getpid()}.{uuid4().hex}.tmp"
write tmp
os.replace(tmp_chunk_path, chunk_path)
```

这样即使写入过程中异常，也更不容易留下半截 `.part` 文件。

本次主要改动四：文件内容解密支持 `X-Enc-Key-G`。

旧代码在 `_merge_and_process()` 中调用：

```python
sm4_decrypt_file(
    encrypted_data=encrypted_bytes,
    sm2_private_key=settings.SM2_PUBLIC_KEY,
    b64_key=enc_key,
    ...
)
```

这里的问题有两个：

- 用 public key 作为解密私钥语义不对。
- 只尝试 `X-Enc-Key`，没有 group key fallback。

新代码抽出：

```python
_decrypt_file_content(...)
```

按顺序尝试：

```text
X-Enc-Key   -> settings.SM2_PRIVATE_KEY
X-Enc-Key-G -> settings.SM2_GROUP_PRIVATE_KEY
```

这和 inbound router 传入 `enc_key_g` 的改动配套，解决文件分片密钥可能通过集团公钥通道传来的场景。

本次主要改动五：请求体解密和验签改用 caller key。

`receive()` 的业务参数 `req_msg_cnt` 现在用：

```python
crypto.decrypt_inbound(..., enc_key_g_b64=enc_key_g or "")
```

而不是旧的 `decrypt_request_body(..., settings.SM2_PUBLIC_KEY, ...)`。

验签也从：

```python
check_sign(..., settings.SM2_PUBLIC_KEY)
```

改为：

```python
check_sign(..., caller_public_key)
```

这和 dispatcher/inbound 的方向一致：验签应使用调用方公钥，不应使用本方静态公钥。

本次主要改动六：ACK 内容更稳定。

非法文件名、等待更多分片、解压失败、处理异常都会返回 `FileResponse.to_json()` 放到 `statusText`，包含：

```text
fileTotalChunk
fileChunkID
receivedChunks
unpackStatus
unpackMessage
```

inbound router 再把这个 `statusText` JSON 解析进加密响应 payload。这样调用方能知道当前分片状态，而不是只有泛化错误文本。

Review 判断：

- 这些辅助函数是必要的文件入口加固。文件上传接口比普通 JSON 接口更需要路径、大小、并发和解压保护。
- 它和 `inbound.py` 是一组改动：inbound 负责查 caller public key、传 `X-Enc-Key-G`、构造加密响应；FileService 负责分片接收、解密、验签、合并解压和状态 ACK。
- 当前不属于业务语义大改，主要是把文件传输协议从“能跑”补到“更接近生产入口要求”。

仍可向维护人员确认或后续整理的问题：

1. 文件名格式是否固定为 `{fileID}_{fileName}_{fileTotalChunk}_{fileChunkID}.tar.gz.bin`；当前解析允许中间 `fileName` 带下划线，但 `fileID`、分片总数和分片序号必须可解析。
2. `MINISTRY_FILE_MAX_*` 的默认阈值是否符合生产文件大小。当前是安全上限，可能需要按真实部级文件体积调参。
3. `_file_lock()` 是单进程锁。多 worker/多实例部署时，仍可能出现跨进程并发合并，需要靠部署策略、共享存储锁或后续 DB/Redis 锁增强；已单独整理为后续 feature 方案：[部级文件上传跨进程锁后续方案](../file-upload-cross-process-lock-followup.md)。
4. `bytearray(encrypted_data)` 只是创建副本，不能真正清零原 bytes。该注释可后续调整，避免让人误以为敏感数据已可靠擦除。

后续 TODO：

1. 清理 `FileService.receive()` 中的文件名二次解析。当前已经先调用 `_parse_chunk_filename()` 得到 `file_id/file_total_chunk/file_chunk_id`，后面又保留旧的 `base_name/splits` 再解析一遍；结果应一致，但维护噪音较大，后续可改为只使用 `_parse_chunk_filename()` 的返回值。

### R14 TaskService 任务创建和调度注册解耦

代码位置：

- `D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\integrations\ministry_conn\services\task_service.py`
- 关联 handler：`D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\integrations\ministry_conn\handlers\task_handler.py`
- 关联基类：`D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\integrations\ministry_conn\handlers\base.py`

人工 review 疑问：

1. 这个文件改了什么？
2. 为什么要把 commit 去掉？
3. `register_scheduler` 和 `schedule_task_task()` 是做什么的？
4. 是否改变任务业务字段？

当前结论：

`task_service.py` 的改动不大，但它是 TaskHandler 事务改造的支撑点。核心不是改任务业务字段，而是把“创建本地任务/自动分配工具”和“提交事务/注册 scheduler”解耦。

旧逻辑在 `create_task_task()` 内部做了这些事：

```text
db.add(DetectionTask)
db.commit()
db.refresh(task)
如果 task_type 是 VUL_SCAN/WEAK_PWD_SCAN:
  _auto_assign_tools()
  scheduler.register_task(task)
```

而 `_auto_assign_tools()` 内部也会：

```text
db.commit()
```

这会导致一个问题：handler 还没返回给 dispatcher，dispatcher 还没构造加密响应，也没写 response audit，本地业务数据就已经 commit 了，并且 scheduler 可能已经注册任务。

如果后续 dispatcher 构造响应、加密响应或写审计失败，就会出现：

```text
本地 DetectionTask 已提交
scheduler 可能已经启动任务
但部级响应/审计没有成功闭环
```

本次主要改动一：`create_task_task()` 不再内部 commit。

新逻辑改成：

```python
db.add(task)
await db.flush()
```

`flush` 的作用是把对象送到数据库会话里，让 `task.id` 等字段可用，但不真正提交事务。是否 commit 交给外层 dispatcher/PendingCommitResponse 决定。

`_auto_assign_tools()` 也从：

```python
await db.commit()
```

改成：

```python
await db.flush()
```

这样工具关联 `DetectionTaskTool` 和任务本身仍在同一个事务里。

本次主要改动二：scheduler 注册拆成独立函数。

新增：

```python
SCHEDULABLE_TASK_TYPES = ("VUL_SCAN", "WEAK_PWD_SCAN")

async def schedule_task_task(task: DetectionTask) -> None:
    scheduler = get_scheduler()
    await scheduler.register_task(task)
```

`create_task_task()` 新增参数：

```python
register_scheduler: bool = True
```

默认仍保持旧行为：如果直接调用 `create_task_task()`，且任务类型可调度，会自动注册 scheduler。

但 TaskHandler 现在会传：

```python
create_task_task(..., register_scheduler=False)
```

然后把调度放进：

```python
PendingCommitResponse(..., after_commit=[lambda: schedule_task_task(task)])
```

`PendingCommitResponse.commit()` 的顺序是：

```text
session.commit()
after_commit callbacks
session.close()
```

所以 scheduler 注册被延后到业务事务和 response audit 都成功提交之后。

本次主要改动三：SQLAlchemy 查询写法规范化。

`_auto_assign_tools()` 中：

```python
DetectionTool.is_deleted == False
DetectionTool.enable == True
```

改为：

```python
DetectionTool.is_deleted.is_(False)
DetectionTool.enable.is_(True)
```

这是 SQLAlchemy 布尔字段更规范的写法，避免 linter 警告，也更清楚表达 SQL `IS false/true`。

本次主要改动四：日志和无用 import 清理。

移除了未使用的：

```python
LedgerLogService
```

并把一行 f-string 日志改成参数化日志，行为不变。

Review 判断：

- 这是事务边界修正，不是任务业务语义大改。
- `Task` 上级指令记录、`DetectionTask` 本地任务、`DetectionTaskTool` 自动设备关联仍然会创建。
- 变化在于 commit 权限从 service 内部上移到 dispatcher 的 pending commit 流程，scheduler 注册延后到 commit 后。
- 这个改动和 R7 `TaskHandler` 是一组：TaskHandler 负责组织 pending response，TaskService 负责提供“不提前 commit/不提前注册 scheduler”的能力。

仍可向维护人员确认或后续整理的问题：

1. `SCHEDULABLE_TASK_TYPES` 当前只包含 `VUL_SCAN` 和 `WEAK_PWD_SCAN`，是否覆盖所有需要自动注册 scheduler 的任务类型。
2. after_commit 中 scheduler 注册失败时，当前只记录日志，不回滚已提交事务。这符合“提交成功后副作用失败只能补偿”的一般模型，但后续可考虑增加告警或补偿任务。

### R15 FileEncrypt tar.gz 解压安全加固

代码位置：

- `D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\integrations\sm\file_encrypt.py`
- 调用方：`D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\integrations\ministry_conn\services\file_services.py`
- 测试：`D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\tests\test_ministry_file_endpoint.py`

人工 review 疑问：

1. 这个文件是不是做了安全加固？
2. 加固点具体是什么？
3. 和 `FileService` 的文件入口改动是什么关系？
4. 是否有后续需要清理的点？

当前结论：

这个文件的主要改动是给 tar.gz 解压增加安全边界。它不改变 SM2/SM4 文件加解密主流程，重点是 `extract_tar_gz_files()` 从“把压缩包里的普通文件全部读出来”改成“带限制、带文件名校验地读出来”。

旧逻辑大致是：

```python
with tarfile.open(fileobj=buf, mode="r:gz") as tar:
    for entry in tar:
        if not entry.isfile():
            continue
        f = tar.extractfile(entry)
        content = f.read()
        basename = full_name.split("/")[-1]
        files.append(...)
```

它没有限制：

- 压缩包内文件数量。
- 单个条目解压后的大小。
- 全部条目解压后的总大小。
- 条目名是否异常。

本次主要改动一：新增安全 basename 提取。

新增：

```python
def _safe_archive_basename(name: str) -> str:
    basename = name.replace("\\", "/").split("/")[-1]
    if not basename or basename in {".", ".."} or "/" in basename or "\\" in basename or ":" in basename:
        raise ValueError("invalid archive entry name")
    return basename
```

它会把 tar entry name 归一成 basename，并拒绝空名、`.`、`..`、仍包含路径分隔符或 Windows 盘符冒号的名字。这样可以避免 tar 包里出现类似：

```text
../../evil.txt
C:\temp\evil.txt
dir/../evil.txt
```

这类路径穿越或平台差异路径。

实际落盘时，`FileService` 还会再次调用 `_safe_extracted_basename()` 和 `_safe_child_path()`，所以这是两层保护：

```text
file_encrypt.py 负责解压阶段先筛
file_services.py 负责最终落盘前再筛
```

本次主要改动二：增加文件数量限制。

`extract_tar_gz_files()` 新增参数：

```python
max_files: int | None = None
```

默认读取：

```python
settings.MINISTRY_FILE_MAX_EXTRACTED_FILES
```

当前配置为：

```text
100
```

超过就抛：

```text
ValueError("too many files in archive")
```

防止一个压缩包里塞大量小文件，导致内存、磁盘或后续处理被拖垮。

本次主要改动三：增加单文件大小限制。

新增参数：

```python
max_entry_bytes: int | None = None
```

默认读取：

```python
settings.MINISTRY_FILE_MAX_EXTRACTED_ENTRY_BYTES
```

当前配置为：

```text
100 * 1024 * 1024
```

它使用 tar entry 的 `entry.size` 判断单个文件大小，超过就抛：

```text
ValueError("archive entry too large")
```

本次主要改动四：增加总解压大小限制。

新增参数：

```python
max_total_bytes: int | None = None
```

默认读取：

```python
settings.MINISTRY_FILE_MAX_EXTRACTED_TOTAL_BYTES
```

当前配置为：

```text
1024 * 1024 * 1024
```

函数会累加每个文件的 `entry.size`，超过总上限就抛：

```text
ValueError("archive total size too large")
```

这主要防压缩包膨胀攻击，也就是压缩后看起来不大，解压后体积异常大。

本次主要改动五：可测试性增强。

`extract_tar_gz_files()` 的限制参数都可以显式传入：

```python
extract_tar_gz_files(payload, max_files=1)
extract_tar_gz_files(payload, max_entry_bytes=2)
extract_tar_gz_files(payload, max_total_bytes=2)
```

对应测试已经在：

```text
tests/test_ministry_file_endpoint.py
```

覆盖了：

- 文件数量上限。
- 单文件大小上限。
- 总大小上限。
- 正常 archive 允许通过。

Review 判断：

- 这是安全加固，必要且合理。
- 加固位置放在 `file_encrypt.py` 合适，因为它是 tar.gz 字节提取的底层函数；上层 `FileService` 不需要理解 tar 内部结构。
- 它和 R13 `FileService` 是配套关系：R13 保护上传文件名、分片、落盘路径；R15 保护 tar.gz 内部条目和解压体积。

仍可向维护人员确认的问题：

1. 当前默认上限是 100 个文件、单文件 100MB、总解压 1GB，是否符合部级真实文件规模。
2. 文件开头当前有 `# ruff: noqa: E501`，diff 中能看到 BOM 字符迹象。功能不受影响，但后续编码整理时可以清掉 BOM，保持文件为普通 UTF-8。

后续 TODO：

1. 确认并固化生产文件阈值。当前默认上限是 100 个文件、单文件 100MB、总解压 1GB；需要结合部级真实文件规模决定是否调整，并把调整结果同步到环境配置/ops 文档。
2. 评估流式解压落盘。`extract_tar_gz_files()` 当前仍会把每个文件 content 读入内存并返回 list，虽然有大小限制兜底，但如果未来文件体积更大，应改为边解压边校验边写入目标目录，避免内存峰值过高。

### R16 MinistryFileSize 文件入口请求体大小前置限制

代码位置：

- `D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\middleware\ministry_file_size.py`
- 接入位置：`D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\main.py`
- 测试：`D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\tests\test_ministry_file_endpoint.py`

人工 review 疑问：

1. 这个中间件做什么？
2. 为什么已经有 FileService 分片大小限制，还要加中间件？
3. 返回 413 时为什么也构造加密 envelope？
4. 是否有后续需要确认的点？

当前结论：

`ministry_file_size.py` 是 `/api/ministry/file` 的前置请求体大小限制。它只作用于：

```text
/api/ministry/file
```

其他 API 不受影响。

它和 R13/R15 的关系是三层不同位置的限制：

```text
R16 middleware:
  限制整个 HTTP request body，发生在 multipart 解析和 route 业务前

R13 FileService:
  限制单个 fileChunk、分片数、总分片体积，发生在业务处理阶段

R15 file_encrypt:
  限制 tar.gz 解压后的文件数、单文件大小、总解压体积，发生在解压阶段
```

这三层不是重复，而是防守位置不同。

本次主要逻辑一：只拦截文件入口。

```python
if request.url.path != MINISTRY_FILE_PATH:
    return await call_next(request)
```

`MINISTRY_FILE_PATH` 固定为：

```text
/api/ministry/file
```

这样不会影响普通 JSON API 或其他上传接口。

本次主要逻辑二：优先用 `Content-Length` 快速拒绝。

```python
content_length = request.headers.get("content-length")
if int(content_length) > limit:
    return _too_large_response(limit)
```

如果客户端提供了 `Content-Length`，并且已经超过：

```python
settings.MINISTRY_FILE_MAX_REQUEST_BYTES
```

就不用继续读 body，也不会进入 route/multipart 解析。当前默认值是：

```text
12 * 1024 * 1024
```

这比单分片 10MB 稍大，用于容纳 multipart envelope/header 额外开销。

如果 `Content-Length` 不是整数，也按异常请求处理，直接返回超限响应。

本次主要逻辑三：没有 `Content-Length` 时做流式累计。

有些客户端可能不发 `Content-Length`，或使用 chunked body。中间件会包一层 ASGI receive：

```python
original_receive = request._receive
consumed = 0

async def limited_receive():
    message = await original_receive()
    if message.get("type") == "http.request":
        consumed += len(message.get("body", b""))
        if consumed > limit:
            raise MinistryFileRequestTooLarge
    return message
```

这样即使没有提前声明 body 大小，只要读取过程中累计超过限制，也会抛出 `MinistryFileRequestTooLarge`，最终返回 413。

本次主要逻辑四：返回加密错误 envelope。

`_too_large_response()` 不是简单返回明文：

```json
{"detail": "too large"}
```

而是调用 dispatcher 的：

```python
_build_error_response(...)
```

构造部级协议一致的错误 envelope：

```text
orderID=""
statusCode=system_exception
statusText=system_exception.label
rspMsgCnt=加密错误内容
```

同时设置：

```python
response.status_code = 413
```

并补齐文件入口需要的 header：

```text
X-Enc-Auth-Tag-File
X-Ministry-File-Limit
```

`X-Ministry-File-Limit` 用于排查实际触发的 body 上限。

Review 判断：

- 这个中间件是必要的前置保护。没有它时，超大 multipart body 可能已经进入 Starlette/FastAPI 的 multipart 解析或业务读取阶段，才被 FileService 拦住。
- 413 响应仍按部级加密 envelope 返回，和 `/file` 协议入口的响应风格一致。
- 它和 `main.py` 的接入位置配套：在 FastAPI app 上注册 HTTP middleware，文件入口请求会先经过这个限制。

已有测试：

- `test_ministry_file_request_body_limit_rejects_before_route`：`Content-Length` 超限时不会进入 route。
- `test_ministry_file_streaming_body_limit_returns_413`：无 `Content-Length` 时，流式累计超过限制返回 413。

仍可向维护人员确认或后续整理的问题：

1. `MINISTRY_FILE_MAX_REQUEST_BYTES` 当前默认 12MB，是否和生产单分片最大值、multipart overhead 匹配。
2. 413 时 `orderID` 为空，因为中间件阶段还没有安全解析 multipart/form body；这符合前置拒绝逻辑，但需要确认对方平台是否接受空 `orderID` 的错误 envelope。
3. `_too_large_response()` 使用集团公钥构造错误响应，因为此时还没有进入文件 route 查 caller public key。若对方要求必须用调用方公钥，需要考虑在 header/query/form 元信息可用前如何解析调用方身份。

### R17 MinistryMessageAudit 统一入口审计表

代码位置：

- `D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\models\ministry_audit.py`
- 导出位置：`D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\models\__init__.py`
- DDL：`D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\sql\vul.sql`
- 运维说明：`D:\work\multi-feature_cheng\_hub\plans\gate-ministry-entry-contract\ops.md`

人工 review 疑问：

1. 这是不是新增了一张表？
2. 这张表为什么需要？
3. 各字段大概做什么？
4. 部署上有什么注意点？

当前结论：

是的，这是新增 SQLModel 表：

```text
ministry_message_audit
```

对应 Python model：

```python
class MinistryMessageAudit(SQLModel, table=True):
    __tablename__ = "ministry_message_audit"
```

它是 R11 `audit.py` 的持久化表，用来记录统一部级入口的请求、响应、错误和重复 `orderID` replay 状态。没有这张表，系统只能靠日志或业务表猜测某个 `orderID` 是否处理过，无法可靠支持幂等和异常恢复。

核心字段说明：

```text
id
```

主键。

```text
order_id
```

工信部 `orderID`，设置了 `unique=True`。这是幂等 replay 的核心键：同一个 `orderID` 重复进入时，可以查到之前是否 received/responded/replayed/failed。

```text
endpoint
```

入口路径，例如：

```text
/api/ministry/receive
```

后续如果文件入口或其他入口也纳入审计，可以区分来源。

```text
request_id
```

一次本地接收请求的跟踪 ID。dispatcher 会生成 `uuid4().hex` 写入，stale received 接管时也会用它判断当前请求是否仍是 owner。

```text
route_type / route_sub_type
```

兼容记录：

```text
dataType / orderType
dataSubType / orderSubType
```

用于后续按接口类型排查和统计。

```text
outer_body
headers
inner_message
response_body
```

JSON 字段，记录请求外层信封、请求头快照、解密后的内层报文摘要、响应信封快照。

这些字段不是原样全量敏感落库，写入前会在 `audit.py` 里做脱敏：

- `reqMsgCnt` 会替换成 `<redacted>`。
- `X-Enc-*`、authorization、cookie 会脱敏。
- `sign` 会脱敏。
- inner message 只保留路由相关字段和 `_keys`。

```text
status
```

处理状态：

```text
received
responded
replayed
failed
```

这是审计和幂等状态机的核心。

```text
error_code / error_text
```

失败时记录错误码和错误说明。

```text
replay_count
```

重复 `orderID` 命中的次数。

```text
created_at / updated_at
```

创建和更新时间。`updated_at` 还用于 stale received 租约判断：如果记录长期停在 `received`，超过 `MINISTRY_AUDIT_RECEIVED_LEASE_SECONDS` 后可以被后续请求接管或恢复。

本次 `models/__init__.py` 的变化：

新增导出：

```python
from app.models.ministry_audit import MinistryMessageAudit
...
"MinistryMessageAudit",
```

其余大部分 diff 是 import 顺序整理，不是模型语义变化。

DDL 状态：

`backend/sql/vul.sql` 中已经加入：

```text
CREATE TABLE IF NOT EXISTS ministry_message_audit (...)
CREATE INDEX IF NOT EXISTS idx_mma_order_id ON ministry_message_audit(order_id)
CREATE INDEX IF NOT EXISTS idx_mma_route ON ministry_message_audit(route_type, route_sub_type)
CREATE INDEX IF NOT EXISTS idx_mma_status ON ministry_message_audit(status)
```

Review 判断：

- 新增表是必要的。它支撑这次 feature 的统一入口审计、幂等 replay、失败记录和 stale received 恢复。
- `order_id` unique 是关键约束，否则重复请求无法可靠收敛到同一条审计记录。
- JSON 字段用于排查协议问题，但通过 `audit.py` 做了脱敏，避免直接保存密文正文、签名和加密 key header。

部署注意：

项目当前没有 Alembic migration 目录，所以仅新增 SQLModel 文件不会自动让生产/测试库出现这张表。必须手动应用 `backend/sql/vul.sql` 中的新增 DDL。

这个点已经记录在：

```text
_hub/plans/gate-ministry-entry-contract/ops.md
```

仍可向维护人员确认或后续整理的问题：

1. 审计表保留周期。`outer_body/inner_message/response_body` 是 JSON，长期积累可能变大，需要决定是否定期清理或归档。
2. `order_id` 当前允许 `None` 且 unique。PostgreSQL 允许多个 NULL unique 值；如果未来大量无 `orderID` 错误请求也写审计，可能需要单独策略。
3. 生产 DDL 应确认包含索引和 comment，不能只建裸表。

### R18 DataTransferService 数据传输业务落库和响应职责收敛

代码位置：

- `D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\services\data_transfer_service.py`
- 关联入口：`backend/app/api/data_transfer.py`
- 关联 handler：`backend/app/integrations/ministry_conn/handlers/register_handler.py`

人工 review 疑问：

1. 这个文件改了什么？
2. 是否只是把加密移出 service？
3. 308/309 安全设备相关为什么改动较多？
4. 303/306 等 subtype 的小修是什么？

当前结论：

`data_transfer_service.py` 的改动分两类：

1. 架构职责收敛：service 不再构造加密外层响应，只返回明文 inner ACK payload，由 API/dispatcher 统一加密。
2. 数据传输业务健壮性修正：补 308 设备注册 upsert、309 指令接收、303 事件字段兼容、306 文件记录 ID 生成、事务从 commit 改为 flush。

本次主要改动一：移除 service 内部响应加密。

旧代码里有：

```python
_encrypt_response(...)
```

它会在 service 层调用：

```python
encrypt_with_sm2_and_sm4(...)
```

并返回：

```text
OuterResponse + encrypt_headers
```

这导致响应加密职责分散：有些入口在 service 加密，有些入口在 dispatcher/API 边界加密。并且旧代码使用 `settings.SM2_PUBLIC_KEY/settings.SM2_GROUP_PRIVATE_KEY` 的 key 语义也不清晰。

新代码改成：

```python
def _build_response_payload(...):
    return data
```

所有 handler 返回的都是明文 inner payload。真正的外层 `rspMsgCnt` 加密和 `X-Enc-*` header 构造由：

```text
api/data_transfer.py
dispatcher.py
inbound.py
```

统一处理。

本次主要改动二：ACK 字段从 `orderType/orderSubType` 调整为 `dataType/dataSubType`。

旧 `_make_inner_rsp()`：

```python
{
    "orderType": 2,
    "orderSubType": sub_type,
    ...
}
```

新 `_make_inner_rsp()`：

```python
data_type = 1 if sub_type in (201, 202, 203) else 2
{
    "dataType": data_type,
    "dataSubType": sub_type,
    ...
}
```

这和数据传输类接口语义更一致：

```text
201-203 -> dataType=1
301-309 -> dataType=2
```

签名文本也从 `"success"` 改成 `"success."`，与统一 ACK 常量保持一致。

本次主要改动三：caller public key fallback。

初始化时：

```python
self.caller_public_key = caller_public_key or settings.SM2_GROUP_PUBLIC_KEY
```

这保证 service 构造 inner ACK sign 时有 key 可用。真正的响应加密仍由边界层决定。

本次主要改动四：308 安全设备注册改成按 `device_hash` upsert。

旧逻辑每条 `engRegInfo` 都直接创建：

```python
DetectionTool(...)
self.db.add(dt)
await self.db.flush()
```

如果同一设备重复注册，容易出现重复插入或唯一约束冲突。

新逻辑拆成：

```python
_upsert_security_device_for_registration()
_flush_security_device_registration()
_recover_security_device_registration_race()
_get_detection_tool_by_hash()
_apply_security_device_registration()
```

按 `engDev.engHash` / `DetectionTool.device_hash` 查询：

```text
已有 DetectionTool -> 更新字段
没有 DetectionTool -> 创建新记录
```

并用 nested transaction / `IntegrityError` recovery 处理并发注册竞态：两个请求同时插同一个 `device_hash` 时，失败的一方重新查询已有记录并更新。

这也是前面讨论 308/309 为什么不能简单加入 `order_id` 业务查重表的原因：308 的业务键是 `device_hash`，不是 `order_id`。

本次主要改动五：309 安全设备指令接收保持轻量更新。

`handle_security_device_cmd()` 从 payload 的：

```text
registerReqParams.devHash
```

查 `DetectionTool.device_hash`，找到后把：

```python
dt.req_act = 1
```

表示已接收指令。它仍然不写 `order_id` 到设备表。

本次主要改动六：303 平台事件字段兼容增强。

旧代码只取：

```python
inner_msg.get("eventInfoReqParams", {})
eventSource
eventDescription
eventArgs
devHash
```

新代码允许 payload 直接就是事件对象：

```python
params = inner_msg.get("eventInfoReqParams") or inner_msg
```

并增加 fallback：

```text
eventSource      <- eventSource / platformCode / outer.orgCode
eventDescription <- eventDescription / eventType / "platform event"
eventArgs        <- eventArgs / eventType
devHash          <- devHash / deviceId / platformCode / outer.orgCode
```

这让 303 对不同 mock/旧系统字段形态更宽容。

本次主要改动七：305 日志上报不再 service 内 commit。

旧 `handle_platform_log()` 在记录日志后：

```python
await self.db.commit()
```

新代码去掉这个 commit，保持和其他数据传输 handler 一样只在当前 session 中写入，由外层统一提交。这样不会打破 RegisterHandler/dispatcher 的 pending commit 和 response audit 事务边界。

本次主要改动八：306 文件上传记录 ID 更稳。

旧代码把：

```python
file_id = outer.orderID
```

这意味着一个 order 里如果有多个文件，多个 `FileTransferRecord` 的 `file_id` 会相同。

新代码新增：

```python
_platform_file_record_id(order_id, info, index)
```

优先使用文件自身标识：

```text
fileID / fileId / fileMD5 / fileMd5 / md5
```

如果没有，则用：

```text
orderID + index + fileName
```

计算 hash，并生成不超过 64 字符的稳定 `file_id`。这避免同一个 order 多文件时 `file_id` 冲突。

Review 判断：

- 这个文件的主方向是正确的：业务 service 只负责业务落库和 inner ACK，HTTP 协议 envelope 加密交给边界层。
- 308 upsert 是实际业务 bug 修正，避免重复设备注册造成重复插入/唯一键冲突。
- 305 去掉 commit 是事务边界修正，避免 service 内部提前提交。
- 303/306 是兼容性和数据完整性小修。

仍可向维护人员确认或后续整理的问题：

1. 308 的 `device_hash` 是否稳定且全局唯一。如果不是，upsert key 需要调整。
2. 309 接收指令只设置 `req_act=1` 是否足够，是否还应记录最近一次指令 `orderID` 或历史。
3. 303 事件字段 fallback 是否符合旧系统真实 payload，尤其 `eventType` 被用作 description/args 是否足够。
4. 306 生成 hash `file_id` 是否符合下游展示/查询预期；如果旧系统期望保留原始 `fileID`，需要确认前端和后续接口使用哪个字段。

### R19 WorkOrderService 工单响应职责收敛和 vulID 关联 TODO

代码位置：

- `D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\services\work_order_service.py`
- 关联入口：`backend/app/api/work_order.py`

人工 review 疑问：

1. 这个文件是不是也做了收紧？
2. 改动和 `TaskService`、`DataTransferService` 是否同类？
3. `product_vul_id=0` 的 TODO 为什么没有修？
4. 这个 TODO 后续应该怎么处理？

当前结论：

这个文件也是同一类“协议边界收敛”。它没有大改工单业务处理逻辑，主要是把 service 内部的响应加密移除，让 `WorkOrderService` 只返回明文 inner ACK dict，由 `api/work_order.py` 在 HTTP 边界统一加密响应。

旧逻辑有：

```python
_encrypt_response(...)
```

会在 service 内部调用：

```python
encrypt_with_sm2_and_sm4(...)
```

并返回：

```text
OuterResponse + encrypt_headers
```

新逻辑改为：

```python
def _build_response_payload(...):
    return data
```

所有工单 handler 返回：

```text
inner ACK dict
```

由 API 层统一构造外层 envelope、`rspMsgCnt` 和 `X-Enc-*` header。

本次主要改动：

1. 移除 service 内部响应加密相关 import：

```text
json
encrypt_with_sm2_and_sm4
OuterResponse
Tuple / Dict / Any
```

2. `caller_public_key` 默认 fallback：

```python
self.caller_public_key = caller_public_key or settings.SM2_GROUP_PUBLIC_KEY
```

用于 inner ACK sign。

3. 所有 handler 返回类型从 `OuterResponse` 改为 `dict`。

4. ACK sign 文本统一：

```python
crypto.compute_sign_for_response(..., "success.", ...)
```

旧代码是 `"success"`。这和当前 feature 其他统一 ACK 的口径一致。

5. SQLAlchemy 查询 import 从 `sqlalchemy.select` 调整为 `sqlmodel.select`，和项目 SQLModel 模型使用更一致。

6. 注释和格式做了少量整理。

业务逻辑层面：

- 接口 3 系统漏洞工单请求仍然创建 `WorkOrder`。
- 接口 4 系统漏洞工单回传仍然更新 `WorkOrder` 并写 `SysVulnerability`。
- 接口 5 产品漏洞工单请求仍然创建 `WorkOrder`。
- 接口 6 产品漏洞工单回传仍然更新 `WorkOrder`。

关于 TODO：

当前位置：

```python
product_vul_id=0,  # TODO: resolve by vulID
```

旧代码原本也是：

```python
product_vul_id=0,  # 需要通过 vulID 查找
```

所以这次没有引入新的行为问题，只是把原来的中文说明明确标成 TODO。功能上仍是占位：系统漏洞实例没有真正关联到对应的产品漏洞主键。

为什么本次没有修：

这个问题不只是把 `0` 改掉那么简单。需要定义：

```text
com_vul.vulID 应该匹配 ProductVulnerability.vul_id 还是 org_vul_id？
找不到产品漏洞时，是新建 ProductVulnerability，还是允许 SysVulnerability.product_vul_id=None？
一个 com_vul 下多个 instVulLst 是否共用同一个 product_vul_id？
旧系统的 vulID 是否稳定且已经同步到本地产品漏洞表？
```

这些属于漏洞主数据匹配规则，不是本轮“统一入口、响应加密、审计幂等”的协议边界问题。贸然补可能改变接口 4 的业务语义。

Review 判断：

- 本次对 `work_order_service.py` 的修改是必要的协议边界收敛，和 `task_service.py`、`data_transfer_service.py` 同方向。
- TODO 没修是合理的 scope 控制，但需要明确登记，避免以为已经完成系统漏洞到产品漏洞的关联；已单独整理为后续调研方案：[工单回传 vulID 关联产品漏洞后续调研方案](../work-order-vulid-product-vul-link-followup.md)。

后续 TODO：

1. 设计并实现接口 4 系统漏洞工单回传中 `com_vul.vulID -> ProductVulnerability.id` 的关联规则。
2. 确认 `vulID` 应匹配本地 `ProductVulnerability.vul_id`、`org_vul_id`，还是其他旧系统字段。
3. 确认找不到产品漏洞时的策略：返回错误、创建占位产品漏洞、还是允许 `SysVulnerability.product_vul_id=None`。
4. 补充接口 4 回传测试：已有产品漏洞时正确关联；找不到产品漏洞时按确认策略处理。

### R20 VulSyncHandler 协议数字收敛

代码位置：

- `D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend\app\integrations\ministry_conn\handlers\vul_sync_handler.py`

人工 review 疑问：

1. 这个文件相对 base 到底改了什么？
2. `payload.get("orderType", 2)`、`payload.get("orderSubType", 102)` 里的协议数字是否应该收敛？
3. 后台同步里 `Task.status` 的 `"1"/"2"/"3"` 是否也应该避免散落？

相对 base 的改动：

1. 文档说明从简单 `orderSubType=102` 扩展为“先记录 task 并 ACK，后台同步放到 after_commit”。
2. handler import 新增 `PendingCommitResponse`、`build_plain_ack_response`、`replay_ack_response`。
3. 新增 `_ack()`，返回统一 plain inner ACK，由 dispatcher 统一加密和审计。
4. 重复 `orderID` 不再直接返回普通 dict，而是构造 ACK 后走 `replay_ack_response()`。
5. 新请求不再在 handler 内部直接 commit，而是 `create_ministry_task()` 后 `flush()`，返回 `PendingCommitResponse`。
6. 后台 `sync_ministry_vul()` 从立即 `asyncio.create_task()` 改为 dispatcher commit 成功后的 `after_commit` 回调，避免响应审计失败但后台同步已经启动。

本轮整改：

1. 在 `app.core.constants` 中新增本地 Task 状态语义常量：

   ```python
   LOCAL_TASK_STATUS_RUNNING = "1"
   LOCAL_TASK_STATUS_COMPLETED = "2"
   LOCAL_TASK_STATUS_FAILED = "3"
   ```

2. `vul_sync_handler.py` 新增模块常量：

   ```python
   _TASK_ORDER_TYPE = OrderType.TASK
   _PROD_SYNC_TASK_SUBTYPE = OrderSubType.PROD_SYNC_TASK
   ```

3. `_ack()` 和 duplicate replay route 默认值改为引用上述协议枚举，不再手写 `2/102`。
4. 后台同步状态更新改为引用 `LOCAL_TASK_STATUS_*`，不再手写 `"1"/"2"/"3"`。
5. 新增保护测试：

   ```text
   test_vul_sync_handler_route_defaults_use_protocol_constants
   test_vul_sync_handler_has_no_protocol_magic_number_fallbacks
   ```

TDD/验证记录：

```text
新增测试红灯：
test_vul_sync_handler_route_defaults_use_protocol_constants -> failed，_TASK_ORDER_TYPE 不存在
test_vul_sync_handler_has_no_protocol_magic_number_fallbacks -> failed，列出 2/102 和 status 字符串裸值

修复后：
两个测试均 passed
相关行为回归：VulSync PendingCommit + duplicate ACK handler 参数化测试 -> 7 passed
ruff check constants.py/vul_sync_handler.py/test_ministry_response_payloads.py -> All checks passed
python -m py_compile constants.py/vul_sync_handler.py -> passed
git diff --check -> 通过，仅 LF/CRLF 提示
```

review 结论：

这条反馈成立，已修复。`VulSyncHandler` 当前仍表达产品漏洞同步 `orderType=2/orderSubType=102` 的协议语义，但生产逻辑不再散落协议裸数字；本地 Task 状态字符串也集中到常量，避免和部委 `statusCode` 混淆。
