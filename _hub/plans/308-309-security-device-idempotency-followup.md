# 308/309 安全设备幂等补充设计备忘

本文用于后续启动 new feature 时作为背景材料。当前 `gate-ministry-entry-contract` feature 中，统一入口审计和重放已经覆盖了 `dataSubType=308/309`，但业务表级别的 duplicate 检查没有把 308/309 加入 `_ORDER_ID_MODELS_BY_SUBTYPE`。

## 背景

当前 feature 新增了统一审计服务：

```text
backend/app/integrations/ministry_conn/services/audit.py
```

其中 `data_route_has_existing_business_record()` 用于处理一种异常恢复场景：

```text
业务数据已经写入成功
但 response audit 没有写入成功
调用方使用同一个 orderID 重试
```

对 201-203、301-307，这个函数可以通过业务表里的 `order_id` 判断请求是否已经落过库：

```python
select(Model.id).where(Model.order_id == order_id)
```

因此这些 subtype 被加入了 `_ORDER_ID_MODELS_BY_SUBTYPE`：

```text
201 CommandStatistics
202 TasStatistics
203 SysVulStatistics
301 PlatformRegistration
302 PolicyNegotiation
303 PlatformEvent
304 DeviceStatus
305 LedgerLog
306 FileTransferRecord
307 TestDataInteraction
```

## 为什么当前没有把 308/309 加进去

308/309 的业务模型不是按 `order_id` 落库。

### 308 安全设备注册

当前处理入口：

```text
DataTransferService.handle_security_device_register()
```

核心逻辑是从 payload 中取设备 hash：

```text
engRegParams.engRegInfo[].engDev.engHash
```

然后按 `DetectionTool.device_hash` 做 upsert：

```text
有同 device_hash 的 DetectionTool -> 更新
没有同 device_hash 的 DetectionTool -> 创建
```

也就是说，308 的业务幂等键是设备维度的 `device_hash`，不是部级请求维度的 `order_id`。

### 309 安全设备指令注册

当前处理入口：

```text
DataTransferService.handle_security_device_cmd()
```

核心逻辑是从 payload 中取：

```text
registerReqParams.devHash
```

然后按 `DetectionTool.device_hash` 找设备并更新 `req_act`。

它同样不写 `order_id` 到业务表。

### 不能简单加入 `_ORDER_ID_MODELS_BY_SUBTYPE`

`_ORDER_ID_MODELS_BY_SUBTYPE` 的前提是：

```text
subtype -> model
model 有 order_id 字段
可以用 model.order_id == orderID 查重
```

但 `DetectionTool` 没有 `order_id` 字段。如果把 308/309 简单映射到 `DetectionTool`，查询条件就无法成立；如果强行改成查 `device_hash`，又会破坏这个通用函数的语义。

所以当前没有把 308/309 放进这个 map，不是遗漏一个 model，而是它们需要独立的 duplicate 规则。

## 当前 feature 已经覆盖了什么

当前 feature 对 308/309 已经有两层保护：

1. 审计表层幂等：`ministry_message_audit.order_id` 是唯一的，同一个 `orderID` 重试可以走 replay。
2. 业务 upsert：308 以 `device_hash` 更新或创建 `DetectionTool`，避免同一设备重复插入。

这能覆盖大多数重复请求场景。

## 当前缺口

缺口集中在异常窗口：

```text
308/309 业务表已更新成功
但 response audit 没写入成功或事务边界异常
调用方稍后用同一个 orderID 重试
```

对 201-307，可以通过业务表 `order_id` 兜底判断“业务其实已经处理过”。

对 308/309，因为业务表没有 `order_id`，当前无法用统一的 `data_route_has_existing_business_record()` 做同样判断。

此外，308 一次请求里可能包含多个设备：

```text
engRegInfo: [deviceA, deviceB, deviceC]
```

因此“业务是否已处理”的判断也不是单行记录，而可能需要判断 payload 中所有设备 hash 是否都已存在或已更新到预期状态。

## 后续 new feature 修改思路

建议单独启动一个 feature，例如：

```text
security-device-308-309-idempotency
```

目标是为 308/309 增加业务维度的幂等判断，而不是把它们硬塞进 `_ORDER_ID_MODELS_BY_SUBTYPE`。

### 方案 A：增加 subtype 专用 duplicate checker

在 `audit.py` 中保留现有 `order_id -> model.order_id` 通用 map，另增 subtype 专用 checker：

```python
async def data_route_has_existing_business_record(
    db,
    *,
    order_sub_type: int,
    order_id: str,
    inner_message: dict | None = None,
) -> bool:
    checker = _BUSINESS_DUPLICATE_CHECKERS.get(order_sub_type)
    if checker:
        return await checker(db, inner_message)

    model_cls = _ORDER_ID_MODELS_BY_SUBTYPE.get(order_sub_type)
    ...
```

308 checker 可从 inner message 中提取：

```text
engRegParams.engRegInfo[].engDev.engHash
```

再检查这些 hash 是否都存在于 `DetectionTool.device_hash`。

309 checker 可从 inner message 中提取：

```text
registerReqParams.devHash
```

再检查对应 `DetectionTool.device_hash` 是否存在。

优点：

- 不改变现有 201-307 的简单路径。
- 308/309 规则清晰，符合业务模型。
- 不要求立刻改表结构。

缺点：

- 需要把 `inner_message` 传入 duplicate checker。
- 308 的“已处理”判断要定义清楚：只要设备存在算已处理，还是字段也要匹配本次 payload。

### 方案 B：为 308/309 增加独立业务审计表

新增表记录安全设备注册/指令请求和 `order_id` 的关系，例如：

```text
security_device_message_record
```

字段可包含：

```text
id
order_id
data_sub_type
device_hash
request_payload_snapshot
process_result
created_at
updated_at
```

优点：

- 可以按 `order_id` 查业务处理记录。
- 多设备场景也能逐设备追踪。
- 后续排查安全设备注册历史更清晰。

缺点：

- 需要新增 DDL。
- 当前项目没有 Alembic migration 目录，部署成本更高。
- 对现有 308/309 逻辑侵入比方案 A 大。

### 方案 C：给 `DetectionTool` 增加最近一次部级 order 字段

在 `DetectionTool` 上补字段：

```text
last_ministry_order_id
last_ministry_order_sub_type
last_ministry_sync_time
```

优点：

- 查询简单。
- 便于看到设备最近一次来自部级的更新来源。

缺点：

- 一个设备可能被多个 order 更新，只保留 last order，不能完整表达历史。
- 308 一次多设备请求仍然不好判断整个请求是否完整处理。
- 需要新增 DDL。

## 推荐方向

优先建议方案 A。

原因：

1. 当前缺口主要是幂等兜底，不是完整历史审计。
2. 方案 A 不需要新增表结构，风险最低。
3. 可以先把 308/309 的 duplicate 规则独立出来，后续如果维护人员确认需要完整设备注册历史，再扩展为方案 B。

## 建议测试用例

后续 feature 至少补这些测试：

1. `308` 首次注册单设备：创建或更新 `DetectionTool`，返回成功 ACK。
2. `308` 同 `orderID` 重试且 audit 已 responded：直接 replay，不重复执行业务。
3. `308` 业务已写入但 audit 未 responded：通过 `engHash` 判断已有业务记录，返回 replay/已处理 ACK。
4. `308` 多设备 payload：所有 `engHash` 已存在时才认为业务已处理；部分存在时应按维护人员确认的规则处理。
5. `309` 首次指令注册：按 `devHash` 更新 `DetectionTool.req_act`。
6. `309` 业务已更新但 audit 未 responded：通过 `devHash` 判断已有业务记录。
7. 缺少 `engHash/devHash`：不应误判为已有业务记录。

## 需要向旧系统维护人员确认

1. 308 多设备注册重试时，判断“已处理”的标准是什么？
2. 308 如果同一个 `orderID` 里的部分设备已存在、部分不存在，旧系统是继续补齐、整体失败，还是返回部分成功？
3. 309 是否只需要更新 `req_act`，还是还需要记录指令和设备的关系？
4. 安全设备注册历史是否需要保留。如果需要，应该走方案 B，而不是只做 duplicate checker。
5. `device_hash` 是否全局唯一且稳定。如果不是，不能作为唯一幂等键。
