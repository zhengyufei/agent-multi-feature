# 当前 Feature 十接口系统验收报告

| 项目 | 内容 |
| --- | --- |
| Feature | `zheng-protocol-interfaces-5-8-15-24-29-32` |
| 验证日期 | 2026-07-17 |
| 目标接口 | 5、6、7、8、15、24、29、30、31、32 |
| 测试入口 | `POST /api/ministry/receive` |
| 测试环境 | runner 自管后端 + 临时协议密钥 + 本地专用 PostgreSQL |
| pytest | `22 passed in 18.15s` |
| 接口结论 | **10/10 全部通过** |
| 性质 | 当前合法协议模板的本地真实系统验证，不是历史报文兼容承诺或生产部侧联调 |

- 命令与原始结果：[run-results.md](run-results.md)
- 最终总体验证证据：[EVIDENCE.md](../../EVIDENCE.md)
- 验收汇总：[summary.md](evidence/final-20260717-r16/acceptance-report/summary.md)
- 运行身份：[run-identity.json](evidence/final-20260717-r16/run-identity.json)
- 逐用例证据：[evidence](evidence/final-20260717-r16/evidence)

## 简说

| 接口 | 业务 | HTTP / 协议 | 审计与业务证据 | 结果 | 详细 |
| ---: | --- | --- | --- | --- | --- |
| 5 | 产品漏洞工单下发 | 真实加密请求、解密 ACK、`statusCode=0` | `work_order` 唯一落库 | PASS | [查看](#interface-5) |
| 6 | 产品漏洞工单结果回传 | 与接口 5 同序列关联 | 原工单关闭并保存响应 | PASS | [查看](#interface-6) |
| 7 | 任务下发 | 真实加密请求、解密 ACK | `task` 唯一落库 | PASS | [查看](#interface-7) |
| 8 | 任务结果回传 | 与接口 7 同 orderID 关联 | 原任务更新并保存响应 | PASS | [查看](#interface-8) |
| 15 | 策略协商 | `dataSubType=302` | `policy_negotiation` 落库 | PASS | [查看](#interface-15) |
| 24 | 安全设备指令 | `dataSubType=309` | 测试设备动作更新 | PASS | [查看](#interface-24) |
| 29 | 平台事件 | `dataSubType=303` | `platform_event` 落库 | PASS | [查看](#interface-29) |
| 30 | 平台状态 | `dataSubType=304` | `device_status` 落库 | PASS | [查看](#interface-30) |
| 31 | 平台日志 | `dataSubType=305` | `ledger_log` 落库及协议时间断言 | PASS | [查看](#interface-31) |
| 32 | 文件元数据 | `dataSubType=306` | `file_transfer_record` 落库 | PASS | [查看](#interface-32) |

### 测试结论

1. 10 个接口均经过真实 HTTP、SM2/SM4 加密请求、加密响应解包、审计和业务表断言。
2. 接口 5/6 覆盖 `11 -> 21` 和 `12 -> 22` 两组工单关联；接口 7/8 覆盖同 orderID 任务关联。
3. runner 使用专用 `codex_*` 数据库、排他锁、运行序列、预留平台和数据库快照；退出时未发现残留。
4. 本轮没有根据 `_hub/docs/order.txt` 放宽生产字段校验，历史报文结论保持为独立测试线。

## 详细解释

<a id="interface-5"></a>
### 接口 5：产品漏洞工单下发

- 输入：`orderType=1`，`orderSubType=11/12`，含产品漏洞范围和工单参数。
- 验证：响应 `statusCode=0`，审计唯一且为 `responded`，`work_order` 存在对应 orderID。
- 额外覆盖：两类 subtype 分别与接口 6 的 `21/22` 回传关联。

<a id="interface-6"></a>
### 接口 6：产品漏洞工单结果回传

- 输入：`orderSubType=21/22`，复用接口 5 的 19 位序列和漏洞 ID。
- 验证：原工单状态、处置结果和响应快照更新，不产生第二张无关工单。

<a id="interface-7"></a>
### 接口 7：任务下发

- 输入：`orderType=2`，`orderSubType=101`，包含任务参数和时间范围。
- 验证：ACK 成功，审计与 `task` 记录唯一。

<a id="interface-8"></a>
### 接口 8：任务结果回传

- 输入：与接口 7 相同 orderID，携带漏洞结果、任务处理指标和文件清单。
- 验证：更新原任务响应字段，不把回传误建为新任务。

<a id="interface-15"></a>
### 接口 15：策略协商

- 输入：`dataType=2`，`dataSubType=302`，包含策略周期、设备 Hash 和目标地址。
- 验证：`policy_negotiation` 持久化，审计成功，运行后策略键值恢复为测试前状态。

<a id="interface-24"></a>
### 接口 24：安全设备指令

- 前置：runner 创建独立测试设备记录，避免改动既有设备。
- 验证：指令成功更新目标设备动作，清理阶段删除本次测试设备与预留平台。

<a id="interface-29"></a>
### 接口 29：平台事件

- 输入：`dataSubType=303`，事件 ID 和事件参数均使用运行序列隔离。
- 验证：`platform_event` 唯一落库并保留原始请求证据。

<a id="interface-30"></a>
### 接口 30：平台状态

- 输入：`dataSubType=304`，设备状态参数使用本轮独立标识。
- 验证：`device_status` 唯一落库，审计无业务错误码。

<a id="interface-31"></a>
### 接口 31：平台日志

- 输入：`dataSubType=305`，日志 ID、Hash、chainHash 和文件引用保持关联。
- 验证：`ledger_log` 保存协议字段；无时区数据库时间按项目约定的北京时间写入。

<a id="interface-32"></a>
### 接口 32：文件元数据

- 输入：`dataSubType=306`，文件对象 ID 与接口 31 的日志文件引用一致。
- 验证：`file_transfer_record` 唯一落库；本场景验证元数据入口，真实文件分片由共享 `/api/ministry/file` 系统用例覆盖。

每项 request、response、解密响应、审计和业务查询均位于 [本轮逐用例证据目录](evidence/final-20260717-r16/evidence)。
