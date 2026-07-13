# 历史 order 日志系统重放

这是与 mock/acceptance、Apifox 历史脚本并列的第三条独立测试线。它读取老系统真实日志中的完整加密报文，启动当前 feature 后端，连接本地 PostgreSQL，通过 `POST /api/ministry/receive` 原样重放并检查 HTTP 响应、统一入口审计和业务表落库。

## 快速结论

| 检查项 | 结果 | 证据 |
| --- | --- | --- |
| 原始日志指纹、流式解析和去重 | PASS | [source-index.json](source-index.json) |
| 本地数据库当前 schema 前置检查 | PASS（升级后） | [schema](evidence/schema/) |
| 接口 5，子类型 11 | **FAIL**：历史 `tktSLA` 为 `1.0` 或缺失，当前实现强制必填 int | [证据](evidence/interface-5-subtype-11/) |
| 接口 5，子类型 12 | **FAIL**：历史报文缺少 `tktSLA`，当前实现返回 `statusCode=7` | [证据](evidence/interface-5-subtype-12/) |
| 接口 7 | PASS：HTTP、审计、`task` 落库均通过 | [证据](evidence/interface-7/) |
| 接口 15 | PASS：HTTP、审计、`policy_negotiation` 落库均通过 | [证据](evidence/interface-15/) |
| 接口 24 | **FAIL**：历史报文为 `devHash/devIp`，当前实现要求 `engHash/reqAct` | [证据](evidence/interface-24/) |
| 共享入口 307 回归 | PASS：真实密文路由并写入 `test_data_interaction` | [证据](evidence/shared-route-307/) |

最终 pytest 结果为 `10 passed, 3 failed`。失败是当前生产行为与去年真实报文不兼容，不是测试脚本异常；本次报告生成未为通过测试而修改生产代码。

## 导航

- [第三条线测试验收报告](ACCEPTANCE_REPORT.md)
- [详细运行结果](run-results.md)
- [原始日志来源与覆盖清单](source-index.json)
- [pytest 人读摘要](evidence/summary.md)
- [pytest 机器结果](evidence/manifest.json)
- [本地后端完整运行日志](evidence/backend.stdout.log)
- [实现计划](../../../historical-order-log-replay-plan.md)

## 复跑

先以 `ENV_FILE=.env.dev.local`、`SCHEDULER_ENABLED=false` 启动 feature 后端，再在 `cheng-acceptance-tests` 执行：

```powershell
..\.venv\Scripts\python.exe tools\run_historical_order_log_replay.py `
  --mode system `
  --backend-url http://127.0.0.1:8002 `
  --env-file ..\vul\backend\.env.dev.local
```

普通 pytest 不会误连真实服务；系统线只有同时开启 integration 和 PG 开关时才执行。

## 边界

- 接口 6、8、29、30、31、32 在 `order.txt` 中没有完整入站请求体，只有出站头或响应，不能声明已做历史原样重放。
- 这些接口仍由现有 mock/acceptance 和 Apifox 测试线覆盖；本报告只陈述历史日志能够证明的范围。
- 报文包含完整加密头和密文，适合受控交付给运维复核，不应发布到公开渠道。
