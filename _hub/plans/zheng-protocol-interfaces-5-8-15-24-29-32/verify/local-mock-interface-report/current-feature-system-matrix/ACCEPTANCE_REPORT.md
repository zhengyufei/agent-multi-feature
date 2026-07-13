# 当前 Feature 十接口扩展测试评估报告

| 项目 | 内容 |
| --- | --- |
| Feature | `zheng-protocol-interfaces-5-8-15-24-29-32` |
| 评估日期 | 2026-07-12 |
| 目标接口 | 5、6、7、8、15、24、29、30、31、32 |
| 测试入口 | `POST /api/ministry/receive` |
| 测试环境 | 当前 feature 后端 + 本地 PostgreSQL + 本地 Redis |
| 本轮序列 | `1783809208250264500` |
| pytest | `4 passed in 5.02s` |
| 接口结论 | **10/10 全部通过** |
| 性质 | 基于第三条测试线方法扩展的当前协议本地系统验证，不是历史密文原样重放，也不是生产部侧联调 |

## 简说

| 接口 | orderID | HTTP / 协议 | 审计 | 业务结果 | 判定 | 详细 |
| ---: | --- | --- | --- | --- | --- | --- |
| 5 | `1-11-1783809208250264500` | 200 / 0 | `responded` | 新增 `work_order` | PASS | [查看](#case-interface-5) |
| 6 | `1-21-1783809208250264500` | 200 / 0 | `responded` | 回写接口 5 工单结果 | PASS | [查看](#case-interface-6) |
| 7 | `2-101-1783809208250264500` | 200 / 0 | `responded` | 新增 `task` | PASS | [查看](#case-interface-7) |
| 8 | `2-101-1783809208250264500` | 200 / 0 | `responded` | 回写同一 `task` | PASS | [查看](#case-interface-8) |
| 15 | `2-302-1783809208250264500` | 200 / 0 | `responded` | 新增 `policy_negotiation` | PASS | [查看](#case-interface-15) |
| 24 | `2-309-1783809208250264500` | 200 / 0 | `responded` | 测试设备 `req_act=1` | PASS | [查看](#case-interface-24) |
| 29 | `2-303-1783809208250264500` | 200 / 0 | `responded` | 新增 `platform_event` | PASS | [查看](#case-interface-29) |
| 30 | `2-304-1783809208250264500` | 200 / 0 | `responded` | 新增 `device_status` | PASS | [查看](#case-interface-30) |
| 31 | `2-305-1783809208250264500` | 200 / 0 | `responded` | 新增 `ledger_log` | PASS | [查看](#case-interface-31) |
| 32 | `2-306-1783809208250264500` | 200 / 0 | `responded` | 新增 `file_transfer_record` | PASS | [查看](#case-interface-32) |

### 总体结论

1. 10 个目标接口均经过真实本地 HTTP 入口、统一路由、响应封装、审计和 PostgreSQL 业务断言。
2. 接口 5→6 和 7→8 验证了请求与回调之间的业务关联，不是十个互不相关的 ACK 用例。
3. 早期矩阵发现接口 31 的 UTC aware datetime 无法写入无时区 PostgreSQL 字段；修复协议时间边界后，本轮接口 31 及全矩阵通过。
4. 本轮没有根据 `order.txt` 放宽接口 5/24 字段校验，也没有修改历史兼容行为。
5. 第三条历史原样重放线仍保持独立结论：`10 passed, 3 failed`，见[历史报告](../historical-order-log-replay/ACCEPTANCE_REPORT.md)。

## 数据构造方法

### 1. 三类数据来源

| 来源 | 本轮用途 | 是否直接修改 |
| --- | --- | --- |
| 老系统 `order.txt` | 提供真实入口形态、加密头、路由库存和第三条线的 HTTP/审计/数据库验证方法 | 原始文件只读；历史密文不改 ID |
| 2025 V2.2 协议模板及 `RECEIVE_CASES` | 提供当前接口 5/6/7/8/15/24/29/30/31/32 的合法业务字段 | 每轮深拷贝后替换关联 ID |
| 运行时生成数据 | 避免数据库唯一键冲突，并建立跨接口关联 | 生成新的 19 位序列及业务 ID |

`order.txt` 不能直接覆盖十个接口：其中接口 6、8、29、30、31、32 缺少完整历史入站请求体；而历史密文中的 `orderID` 参与签名和加密，不能只改外层 ID 后继续冒充原始报文。因此，本矩阵复用第三条线的系统验证方法，但数据主体使用当前协议模板。

### 2. 统一序列与 orderID

每轮通过 `str(time.time_ns())[-19:]` 生成新的 19 位序列。本轮为：

```text
1783809208250264500
```

构造规则：

```text
接口5  = 1-11-{sequence}
接口6  = 1-21-{sequence}  与接口5共用序列
接口7  = 2-101-{sequence}
接口8  = 2-101-{sequence} 与接口7共用完整orderID
接口15 = 2-302-{sequence}
接口24 = 2-309-{sequence}
接口29 = 2-303-{sequence}
接口30 = 2-304-{sequence}
接口31 = 2-305-{sequence}
接口32 = 2-306-{sequence}
```

### 3. 业务关联 ID

只修改 orderID 不足以形成可信闭环，本轮还同步构造：

| 字段 | 构造值 | 关联目的 |
| --- | --- | --- |
| 接口 24 `engHash` | `device-1783809208250264500` | 匹配本地最小测试设备 |
| 接口 29/30/31 `devHash` | `platform-1783809208250264500` | 三类平台证据关联同一设备 |
| 接口 29 `eventID` | `event-1783809208250264500` | 避免事件唯一键冲突 |
| 接口 31 `logID` | `LOG1783809208250264500` | 关联日志和文件对象 |
| 接口 31 `dataFileID` | 接口 32 的 orderID | 指向同轮 306 文件元数据 |
| 接口 32 `fileID` | `file1783809208250264500` | 文件记录唯一标识 |
| 接口 32 `fileName` | `platform-log-1783809208250264500.tar.gz` | 标识本轮日志文件 |
| 接口 32 `objectID` | 接口 31 的 `logID` | 文件元数据反向关联日志 |

### 4. 请求发送方式

- 请求统一发送到真实本地后端 `POST /api/ministry/receive`。
- 本地 `DEBUG=true` 时允许 `reqMsgCnt` 携带当前协议明文 JSON，便于构造新的合法 ID。
- 后端仍执行真实路由、handler、事务、响应加密和审计；测试验证外层 `orderID/statusCode` 以及加密响应头。
- 该方式不是绕过业务服务直接写数据库；数据库只用于前置准备和结果核验。

### 5. 数据库前置

1. 先检查 `work_order`、`task`、`ledger_log` 的 feature 必需字段，缺列立即失败。
2. 接口 24 在本地插入一条唯一 `device_hash` 的最小设备，初始 `req_act=0`。
3. 接口 24 请求后必须查询到同一设备且 `req_act=1`。
4. schema 证据：[local-schema-precondition.json](evidence/local-schema-precondition.json)。
5. 设备前置证据：[interface-24-device-precondition.json](evidence/interface-24-device-precondition.json)。

### 6. 四层判定

每个接口都执行同样的四层检查：

1. **HTTP 层**：状态码为 2xx，响应 `orderID` 与请求一致。
2. **协议层**：外层 `statusCode=0`，响应加密头和响应体存在。
3. **审计层**：`ministry_message_audit` 仅有 1 条记录，状态为 `responded`，`error_code` 为空。
4. **业务层**：目标业务表至少有 1 条符合当前 orderID 或关联条件的记录。

场景会收集全部接口失败后统一判定，避免接口 31 失败时漏测接口 32。

## 问题与修复评估

### P1（已修复）：接口 31 协议时间边界

首轮矩阵中，接口 31 已完成明文解析、路由和业务对象构造，但写入 `ledger_log.time_stamp` 时返回：

```text
can't subtract offset-naive and offset-aware datetimes
```

原因：协议 Unix 秒按 UTC 解析后是带时区 datetime，而本地生产脱库的 `ledger_log.time_stamp` 是 `TIMESTAMP WITHOUT TIME ZONE`，且当前库按北京时间墙上时间保存。

修复策略：

1. 协议 Unix 秒先按 UTC aware datetime 解析。
2. 写入数据库前显式转换为 `Asia/Shanghai`，再移除 `tzinfo`。
3. 出站时将数据库 naive datetime 明确解释为北京时间，再还原为 Unix 秒。
4. 不依赖服务器本地时区，不修改数据库字段类型。

本轮证据：协议时间 `1783274400` 最终保存为 `2026-07-06T02:00:00`，`protocol_hash/chain_hash` 原值同时落库，接口 31 返回 `statusCode=0`。

## 逐接口证据

<a id="case-interface-5"></a>
### 接口 5：产品漏洞工单请求

- 构造：当前协议模板，`orderSubType=11`。
- 业务断言：创建 1 条 `work_order`。
- 证据：[请求](evidence/interface-5/03_interface_5_request.json)、[响应](evidence/interface-5/04_interface_5_response.json)、[审计](evidence/interface-5/05_interface_5_audit.json)、[业务](evidence/interface-5/06_interface_5_business.json)。

<a id="case-interface-6"></a>
### 接口 6：产品漏洞工单回传

- 构造：与接口 5 共用 19 位序列，subtype 从 11 映射为 21。
- 业务断言：接口 5 工单更新为完成，`handle_result=0` 且 `response_payload` 非空。
- 证据：[请求](evidence/interface-6/07_interface_6_request.json)、[响应](evidence/interface-6/08_interface_6_response.json)、[审计](evidence/interface-6/09_interface_6_audit.json)、[业务](evidence/interface-6/10_interface_6_business.json)。

<a id="case-interface-7"></a>
### 接口 7：预警任务请求

- 构造：当前 `2-101` 模板。
- 业务断言：创建 1 条 `task`。
- 证据：[请求](evidence/interface-7/11_interface_7_request.json)、[响应](evidence/interface-7/12_interface_7_response.json)、[审计](evidence/interface-7/13_interface_7_audit.json)、[业务](evidence/interface-7/14_interface_7_business.json)。

<a id="case-interface-8"></a>
### 接口 8：预警任务回调

- 构造：与接口 7 共用完整 `2-101-*` orderID。
- 业务断言：同一 `task.response_payload` 被回写。
- 证据：[请求](evidence/interface-8/15_interface_8_request.json)、[响应](evidence/interface-8/16_interface_8_response.json)、[审计](evidence/interface-8/17_interface_8_audit.json)、[业务](evidence/interface-8/18_interface_8_business.json)。

<a id="case-interface-15"></a>
### 接口 15：策略协商

- 构造：当前 `dataSubType=302` 模板。
- 业务断言：创建 1 条 `policy_negotiation`。
- 证据：[请求](evidence/interface-15/19_interface_15_request.json)、[响应](evidence/interface-15/20_interface_15_response.json)、[审计](evidence/interface-15/21_interface_15_audit.json)、[业务](evidence/interface-15/22_interface_15_business.json)。

<a id="case-interface-24"></a>
### 接口 24：安全设备指令

- 构造：当前 `dataSubType=309` 模板，使用本轮唯一测试设备。
- 业务断言：同一 `detection_tool.req_act` 从 0 更新为 1。
- 证据：[请求](evidence/interface-24/23_interface_24_request.json)、[响应](evidence/interface-24/24_interface_24_response.json)、[审计](evidence/interface-24/25_interface_24_audit.json)、[业务](evidence/interface-24/26_interface_24_business.json)。

<a id="case-interface-29"></a>
### 接口 29：平台事件

- 构造：唯一 `eventID`，与 30/31 共用平台 hash。
- 业务断言：创建 1 条 `platform_event`。
- 证据：[请求](evidence/interface-29/27_interface_29_request.json)、[响应](evidence/interface-29/28_interface_29_response.json)、[审计](evidence/interface-29/29_interface_29_audit.json)、[业务](evidence/interface-29/30_interface_29_business.json)。

<a id="case-interface-30"></a>
### 接口 30：平台状态

- 构造：使用同轮平台 hash。
- 业务断言：创建 1 条 `device_status`。
- 证据：[请求](evidence/interface-30/31_interface_30_request.json)、[响应](evidence/interface-30/32_interface_30_response.json)、[审计](evidence/interface-30/33_interface_30_audit.json)、[业务](evidence/interface-30/34_interface_30_business.json)。

<a id="case-interface-31"></a>
### 接口 31：平台日志

- 构造：唯一 `logID`，`dataFileID` 指向接口 32 orderID。
- 业务断言：创建 1 条 `ledger_log`，时间及协议 hash 原值落库。
- 证据：[请求](evidence/interface-31/35_interface_31_request.json)、[响应](evidence/interface-31/36_interface_31_response.json)、[审计](evidence/interface-31/37_interface_31_audit.json)、[业务](evidence/interface-31/38_interface_31_business.json)。

<a id="case-interface-32"></a>
### 接口 32：文件元数据

- 构造：唯一 fileID/fileName，`objectID` 关联接口 31 logID。
- 业务断言：创建 1 条 `file_transfer_record`。
- 证据：[请求](evidence/interface-32/39_interface_32_request.json)、[响应](evidence/interface-32/40_interface_32_response.json)、[审计](evidence/interface-32/41_interface_32_audit.json)、[业务](evidence/interface-32/42_interface_32_business.json)。

## 验收边界

- 本报告证明当前协议模板下，10 个目标接口可以通过当前本地后端形成 HTTP、审计和数据库闭环。
- 接口 29–32 在该矩阵中验证的是当前统一入口的入站处理，不等同于省侧主动外呼部侧成功。
- 接口 32 覆盖 306 文件元数据，不代替 `/api/ministry/file` 的真实文件分片测试。
- 接口 24 使用显式 DB 前置，不以接口 23 的注册行为作为本 feature 验收前提。
- 历史 `order.txt` 原样兼容性由第三条线单独评估，不能用本报告的 10/10 覆盖其 3 个失败。

## 执行证据

- [fresh 运行结果](run-results.md)
- [pytest 摘要](evidence/summary.md)
- [pytest 机器结果](evidence/manifest.json)
- [后端运行日志](evidence/backend.stdout.log)
- [实施计划](../../../current-feature-system-matrix-plan.md)
