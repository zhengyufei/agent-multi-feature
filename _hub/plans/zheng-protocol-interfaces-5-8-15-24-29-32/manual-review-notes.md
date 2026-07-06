# Manual Review Notes - zheng-protocol-interfaces-5-8-15-24-29-32

### R1 TaskHandler 接口7/8任务闭环改动 review

代码位置：
- `D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\vul\backend\app\integrations\ministry_conn\handlers\task_handler.py`
- 关联文件：
  - `D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\vul\backend\app\integrations\ministry_conn\services\task_service.py`
  - `D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\vul\backend\app\integrations\ministry_conn\formatters\to_detection_task.py`
  - `D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\vul\backend\tests\test_zheng_protocol_business_minimum.py`
  - `D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\vul\backend\tests\test_ministry_audit_replay.py`

人工 review 疑问：
1. `task_handler.py` 为什么从原来的轻量 handler 变成大文件？
2. 它到底是在做接口7/8，还是把完整任务调度系统也扩进来了？
3. 回调、重复请求、审计 replay、并发唯一键冲突分别怎么处理？
4. 有没有把 malformed callback 误落库，或把 ACK 通过但业务没落地？

当前结论：

这个文件的大改动主要服务于接口7/8的“产品漏洞预警任务请求 + 回调”最小闭环，不是完整任务系统重构。旧逻辑基本只有：

```text
收到 orderType=2/orderSubType=101 -> 查 order_id 是否已存在 -> create_ministry_task -> create_task_task -> after_commit 调度 -> ACK
```

新逻辑把它扩成：

```text
先校验接口7/8 payload
-> 如果是重复/历史审计，尽量 replay 已有 ACK
-> 如果是新请求，保存 Task + 创建 DetectionTask + commit 后调度
-> 如果是回调，更新/保存 Task.response_payload 和结果字段，不创建 DetectionTask
-> 如果并发插入撞唯一键，回查已有 task 后 replay 或补写回调
```

本次主要改动：

1. 新增接口8回调字段校验。

`_WARNING_CALLBACK_RESULT_FIELDS` 固定要求：

```text
tskProcIndication / prcVulNum / prcPwNum / toPrcAstNum / prcAstNum / exRsnLst / exRsnNumLst / logNum
```

其中数量类字段必须是 `int`，原因列表字段必须是 `list[int]`。缺字段或类型不对会返回明确错误 ACK，不再落到默认 accepted ACK。

2. 新增接口7请求字段校验。

当 `orderSubType=101` 且不是回调时，必须有：

```text
tskReqParams
vulInfoRange
procTime
```

缺失时返回 `missing_required_param`，并且测试里断言这种非法请求不会打开业务 DB session。

3. 新增错误 ACK。

`_error_ack()` 使用 `build_plain_ack_response()` 返回 inner ACK，并写入：

```text
ackMsg
statusCode
statusText
```

这样 malformed 请求可以进入统一响应/审计链路，而不是抛异常或假成功。

4. 新增历史 ACK replay。

`_prior_inner_ack()` 和 `_prior_terminal_error_ack()` 会从 `MinistryMessageAudit.response_body` 取历史 ACK。用途是：同一个 `orderID` 曾经因为 malformed payload 得到错误 ACK 时，后续重试如果命中这条终态审计，优先 replay 原错误，不重复做业务 work。

5. 新增 stale received audit 抢占。

`_claim_stale_received_audit_before_work()` 处理“上一条 audit 还停在 received”的情况：

```text
非 stale -> 认为仍在处理中，抛 still processing
stale -> claim 到当前 request_id，再继续业务处理
terminal error -> replay 旧错误 ACK
```

这是为了解决 dispatcher/audit 层可能留下 received 状态时，重复请求既不能无限创建任务，也不能永远 ACK 成功。

6. 新增回调路径。

如果 payload 是合法 `tskRspParams` 回调：

```text
create_ministry_task(db, payload, envelope_data)
await db.flush()
return PendingCommitResponse(accepted ACK, db)
```

回调只更新/保存 `Task` 结果字段和 `response_payload`，不创建 `DetectionTask`，也不注册 scheduler。这符合本 feature 的边界：接口8只做最小回调 evidence，不强制真实扫描器闭环。

7. 保留新请求调度路径。

合法接口7请求仍然走：

```text
create_ministry_task()
ministry_payload_to_task()
create_task_task(register_scheduler=False)
after_commit -> schedule_task_task(task)
```

也就是说 scheduler 仍然放在 `PendingCommitResponse.after_commit`，只有 DB commit 和 response audit 成功后再启动。

8. 新增并发唯一键冲突恢复。

`except IntegrityError` 后会 rollback，然后 `_replay_duplicate_after_integrity()` 回查 `Task.order_id`：

```text
已有请求任务 -> replay already processed
已有任务但回调还没记录 -> 补写回调字段并 accepted
没有找到已有任务 -> 重新抛出
```

这是为了处理两个相同 `orderID` 并发进入时，一个先插入成功，另一个撞唯一键的情况。

Review 判断：
- 这个文件变大是因为接口7/8从“ACK + 创建任务”扩展到了“请求、回调、审计 replay、并发幂等”的闭环处理，方向和 feature 目标一致。
- 没有看到它把完整任务系统或真实扫描器硬塞进来；真实调度仍然只在原来的 schedulable task 类型上 after_commit 触发。
- malformed 接口7/8 payload 会在 handler 前段返回错误 ACK，不会继续创建 Task/DetectionTask；这解决了“协议 ACK 过了但业务没落地/错误数据落库”的一类风险。
- 回调不会创建 DetectionTask，只写 Task 的回调结果字段和 `response_payload`，这属于本 feature 的最小 evidence 边界。
- 幂等/并发处理比旧逻辑明显增强：普通重复、回调重复、stale audit、IntegrityError race 都有独立路径。

已处理的 P3 点：

1. [P3 RESOLVED] `_claim_stale_received_audit_before_validation_ack()` 未调用 helper 已删除，避免误导维护者。
2. [P3 RESOLVED] `_validation_error()` 已安全解析 `orderSubType`，直调传入非数字或 bool 时返回 `param_decode_error`，不再抛 `ValueError`。
3. [P3 RESOLVED] 接口8回调先于接口7请求到达时不再创建 callback-only `Task` evidence；如果二次回查仍无请求任务，返回 `id_not_found`，只有 late-visible request 才补写回调字段。

本轮结论：

`task_handler.py` 的大改不是随意扩张，而是围绕接口7/8补齐最小闭环：合法请求落库并调度、合法回调记录 evidence、非法 payload 明确错误 ACK、重复/并发/审计残留可 replay 或恢复。当前未发现 P0/P1/P2/P3 遗留问题。
