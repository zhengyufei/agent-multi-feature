# 工单回传 vulID 关联产品漏洞后续调研方案

本文用于后续启动 new feature 时作为背景材料。当前 `gate-ministry-entry-contract` feature 中，`WorkOrderService.handle_sys_vul_order_response()` 仍保留 `product_vul_id=0` 占位，未实现系统漏洞实例到产品漏洞主数据的真实关联。

## 背景

部级工单接口中，接口 4 是系统漏洞工单回传：

```text
省 -> 部
系统漏洞工单处理结果回传
```

当前处理代码位置：

```text
features/gate-ministry-entry-contract/vul/backend/app/services/work_order_service.py
```

相关逻辑会读取：

```text
req.vulInfoLst.comVulLst[].instVulLst[]
```

并为每个实例创建本地：

```text
SysVulnerability
```

其中每条系统漏洞实例理论上应该关联到某条产品漏洞主数据：

```text
SysVulnerability.product_vul_id -> ProductVulnerability.id
```

但当前代码仍是：

```python
product_vul_id=0,  # TODO: resolve by vulID
```

这个 TODO 是从旧代码延续下来的。旧注释原本是：

```text
需要通过 vulID 查找
```

当前 feature 只是把它显式标注为 TODO，没有改业务规则。

## 现状

本地模型里有：

```text
ProductVulnerability.id
ProductVulnerability.vul_id
ProductVulnerability.org_vul_id
```

其中：

```text
ProductVulnerability.id
```

是本地数据库主键。

```text
ProductVulnerability.vul_id
```

描述为漏洞编号，且模型中设置了唯一约束。

```text
ProductVulnerability.org_vul_id
```

描述为漏洞基准线外部编号，例如 CVE-ID。

系统漏洞表中有：

```text
SysVulnerability.product_vul_id
SysVulnerability.vul_id
```

其中：

```text
SysVulnerability.product_vul_id
```

用于关联产品漏洞主数据。

```text
SysVulnerability.vul_id
```

描述为设备扫描出来的 `vul_id`。

工单回传 schema 中，`ComVulItem` 有：

```text
vulID
```

但当前代码没有使用 `com_vul.vulID` 去查 `ProductVulnerability`，而是直接把 `product_vul_id` 写成 `0`。

## 当前风险

如果保留 `product_vul_id=0`，可能带来几个问题：

1. 系统漏洞实例无法关联到产品漏洞主数据。
2. 后续按产品漏洞查看影响实例、统计、报表时可能查不到这些回传实例。
3. 如果数据库外键严格检查，`0` 可能不是合法产品漏洞 ID。
4. 即使数据库允许 `0`，也会形成语义错误数据。
5. 后续修复时需要迁移历史 `product_vul_id=0` 的记录。

当前 feature 没修这个点，是因为它不是协议 envelope 或审计幂等问题，而是漏洞主数据匹配规则问题，需要结合旧系统和真实数据确认。

## 为什么不能直接修

表面上看可以写：

```python
select(ProductVulnerability).where(ProductVulnerability.vul_id == com_vul.vulID)
```

但实际需要确认：

1. 部级回传里的 `vulID` 到底对应本地哪个字段？
2. 是 `ProductVulnerability.vul_id`，还是 `ProductVulnerability.org_vul_id`，还是其他旧系统字段？
3. 如果找不到匹配产品漏洞，应如何处理？
4. 是否允许自动创建占位产品漏洞？
5. 一个 `com_vul` 下多个 `instVulLst` 是否都共用同一个产品漏洞？
6. 旧系统是否已经有这套关联逻辑，还是一直缺失？

这些问题没有确认前，直接修改可能让工单回传语义偏离旧系统。

## 预期目标

后续 feature 的目标是明确并实现接口 4 系统漏洞工单回传中：

```text
com_vul.vulID -> ProductVulnerability.id -> SysVulnerability.product_vul_id
```

的关联规则。

期望结果：

1. 已存在产品漏洞时，系统漏洞实例正确写入 `product_vul_id`。
2. 找不到产品漏洞时，按确认策略处理，不再无说明地写 `0`。
3. 回传数据中的 `vulID`、实例漏洞字段、本地产品漏洞字段之间关系被文档化。
4. 有测试覆盖成功匹配和找不到匹配两类路径。
5. 如需迁移历史 `product_vul_id=0`，给出 SQL 或脚本方案。

## 调研步骤

### T1 确认协议字段含义

查看接口 4 的协议文档和旧系统实现，确认：

```text
vulInfoLst.comVulLst[].vulID
```

的含义。

重点判断它对应：

```text
ProductVulnerability.vul_id
ProductVulnerability.org_vul_id
CVE 编号
旧系统内部漏洞编号
部级漏洞编号
```

### T2 检查旧系统处理逻辑

向旧系统维护人员确认：

1. 旧系统接口 4 回传是否关联产品漏洞表？
2. 如果关联，是按哪个字段查？
3. 找不到产品漏洞时旧系统怎么处理？
4. 历史数据里是否存在 `product_vul_id=0` 或空关联？

### T3 检查当前数据库数据

在本地/测试库检查：

```sql
select id, vul_id, org_vul_id from product_vulnerability limit 20;
```

以及工单回传相关数据中可能出现的 `vulID` 样例。

目标是判断真实数据是否能通过某个字段稳定匹配。

## 修改思路

### 方案 A：按 ProductVulnerability.vul_id 匹配

如果确认 `com_vul.vulID` 对应本地 `ProductVulnerability.vul_id`，则实现：

```python
result = await db.execute(
    select(ProductVulnerability).where(ProductVulnerability.vul_id == com_vul.vulID)
)
product_vul = result.scalar_one_or_none()
```

创建 `SysVulnerability` 时：

```python
product_vul_id = product_vul.id if product_vul else None
```

优点：

- 符合字段名直觉。
- `ProductVulnerability.vul_id` 已有 unique 语义。

待确认：

- 找不到时是否允许 `None`。

### 方案 B：按 ProductVulnerability.org_vul_id 匹配

如果 `vulID` 实际是 CVE 或外部基准编号，则可能应匹配：

```text
ProductVulnerability.org_vul_id
```

优点：

- 更贴近“外部漏洞编号”语义。

缺点：

- `org_vul_id` 是否唯一需要确认。
- 如果同一个 CVE 对多个产品漏洞，可能一对多，不能直接 scalar。

### 方案 C：双字段 fallback 匹配

先查：

```text
ProductVulnerability.vul_id == vulID
```

找不到再查：

```text
ProductVulnerability.org_vul_id == vulID
```

优点：

- 对历史数据更宽容。

缺点：

- 如果两个字段都可能命中不同记录，需要冲突规则。
- 可能掩盖数据质量问题。

### 方案 D：找不到时创建占位 ProductVulnerability

如果旧系统要求所有 `SysVulnerability.product_vul_id` 必填，可以在找不到时创建占位产品漏洞：

```text
vul_id = com_vul.vulID
vul_name = com_vul.vulID 或 placeholder
vul_stat = unknown
```

优点：

- 保持关联完整。

缺点：

- 容易污染产品漏洞主数据。
- 需要定义占位记录如何后续补全。

除非维护人员明确要求，不推荐优先使用。

## 推荐方向

初步建议优先调研后采用方案 A 或 C。

推荐实现应避免继续写 `0`：

```text
匹配成功 -> 写 product_vul_id
匹配失败 -> 按确认策略写 None / 报错 / 占位
```

如果数据库允许 `SysVulnerability.product_vul_id` 为空，优先考虑：

```text
找不到 -> product_vul_id=None + 记录日志/审计
```

这比写 `0` 语义更清楚。

## 建议测试用例

1. 接口 4 回传中 `com_vul.vulID` 命中 `ProductVulnerability.vul_id`，创建的 `SysVulnerability.product_vul_id` 等于产品漏洞主键。
2. `vulID` 命中 `ProductVulnerability.org_vul_id`，如果采用 fallback 方案，应能正确关联。
3. `vulID` 找不到匹配时，按确认策略处理。
4. 一个 `com_vul` 下多个 `instVulLst`，所有实例都关联同一个产品漏洞。
5. 多个 `com_vul` 分别关联不同产品漏洞。
6. 回归测试：响应 ACK 仍按当前 feature 的统一加密 envelope 返回。

## 需要向维护人员确认

1. 接口 4 的 `vulID` 在旧系统中对应哪个字段？
2. 旧系统是否允许找不到产品漏洞主数据？
3. 如果找不到，是报错、跳过、创建占位，还是写空关联？
4. 历史数据中是否已经存在 `product_vul_id=0`，是否需要迁移？
5. `org_vul_id` 是否唯一，是否可以作为匹配键？

## 与当前 feature 的关系

当前 `gate-ministry-entry-contract` feature 只把 TODO 显式登记，没有修改业务匹配规则，原因是：

- 当前 feature 聚焦统一入口、响应加密、审计幂等和 mock/test 语义一致性。
- `vulID -> product_vul_id` 是漏洞主数据规则，需要旧系统确认。
- 贸然修改可能改变接口 4 业务语义。

后续可单独启动 feature，例如：

```text
work-order-vulid-product-vul-link
```

该 feature 可基于当前 feature 分支继续开发。
