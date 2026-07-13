# 当前 Feature 全接口系统矩阵

本测试线使用**当前协议模板**和每轮新生成的 19 位序列，启动当前 feature 后端、连接本地 PostgreSQL，通过真实 `POST /api/ministry/receive` 覆盖接口 5、6、7、8、15、24、29、30、31、32。

正式交付结论、数据构造方法和逐接口证据见[十接口扩展测试评估报告](ACCEPTANCE_REPORT.md)。

## 简说

| 接口 | 当前协议系统测试 | HTTP/ACK | 业务证据 | 详细证据 |
| ---: | --- | --- | --- | --- |
| 5 | PASS | `statusCode=0` | 新增 `work_order` | [查看](evidence/interface-5/) |
| 6 | PASS | `statusCode=0` | 关联接口 5 工单并写入完成状态、结果和 `response_payload` | [查看](evidence/interface-6/) |
| 7 | PASS | `statusCode=0` | 新增 `task` | [查看](evidence/interface-7/) |
| 8 | PASS | `statusCode=0` | 回写同一 `task.response_payload` | [查看](evidence/interface-8/) |
| 15 | PASS | `statusCode=0` | 新增 `policy_negotiation` | [查看](evidence/interface-15/) |
| 24 | PASS | `statusCode=0` | 测试设备 `req_act` 更新为 1 | [查看](evidence/interface-24/) |
| 29 | PASS | `statusCode=0` | 新增 `platform_event` | [查看](evidence/interface-29/) |
| 30 | PASS | `statusCode=0` | 新增 `device_status` | [查看](evidence/interface-30/) |
| 31 | PASS | `statusCode=0` | 新增 `ledger_log`，协议时间戳落库为北京时间 naive datetime | [查看](evidence/interface-31/) |
| 32 | PASS | `statusCode=0` | 新增 `file_transfer_record` 元数据 | [查看](evidence/interface-32/) |

结论：2026-07-12 fresh 运行使用序列 `1783809208250264500`，当前协议模板系统矩阵为 **10 个接口全部通过**。接口 31 原失败原因是 UTC aware datetime 直接写入 PostgreSQL `TIMESTAMP WITHOUT TIME ZONE`；现已在协议与数据库边界显式转换为 `Asia/Shanghai` naive datetime，并在出站时反向还原 Unix 秒。数据库结构未修改。

## “改个 ID 就可以”是否正确

不够准确，分两种材料：

1. **当前协议明文 DEBUG 模板：基本可行，但必须联动修改。**
   - 接口 5/6 必须使用相同 19 位序列，subtype 分别为 11/21。
   - 接口 7/8 必须使用同一个 `2-101-*` orderID。
   - 事件 ID、设备 hash、日志 ID、`dataFileID`、文件 ID 和 `objectID` 也需要每轮唯一或保持关联。
2. **`order.txt` 历史加密报文：不能直接改 ID。**
   - `orderID` 参与签名；只改外层 ID 会验签失败。
   - 历史接口 5、24 的字段结构还与当前代码存在兼容差异，详见 [历史日志系统重放](../historical-order-log-replay/README.md)。

## 导航

- [详细运行与问题说明](run-results.md)
- [pytest 摘要](evidence/summary.md)
- [pytest 机器结果](evidence/manifest.json)
- [本地 schema 前置证据](evidence/local-schema-precondition.json)
- [本地后端完整日志](evidence/backend.stdout.log)
- [实施计划](../../../current-feature-system-matrix-plan.md)

## 验收边界

- 接口 29–32 在该矩阵中验证的是当前统一入口 handler 和本地落库，不等同于省侧主动外呼部侧联调成功。
- 接口 32 覆盖 306 文件元数据；真实文件内容分片仍应单独验证 `/api/ministry/file`。
- 接口 24 使用本地 DB 插入的最小测试设备作为前置，不把接口 23 的注册问题算作接口 24 失败。
- 报文为当前模板生成，不冒充去年部侧原始密文。

## 复跑命令

```powershell
..\.venv\Scripts\python.exe tools\run_current_feature_system_matrix.py `
  --backend-url http://127.0.0.1:8002 `
  --env-file ..\vul\backend\.env.dev.local
```
