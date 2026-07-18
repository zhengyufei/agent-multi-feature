# 历史 order 日志系统重放

这是与当前模板矩阵、mock 和 Apifox 线并列的独立测试线。它读取老系统真实日志中的完整加密请求，使用采集环境协议密钥启动当前 feature 后端，并在专用本地 PostgreSQL 上检查响应、审计和适用的业务落库。

## 结果

| 检查项 | 结果 |
| --- | --- |
| 原始日志解析 | `7 passed` |
| 真实 HTTP + PostgreSQL 重放 | `14 passed in 5.72s` |
| 接口 7、15、共享 307 | 当前预期通过 |
| 接口 24 | 缺少 `reqAct`，当前严格预期为 `statusCode=6` |
| 接口 5 subtype 11/12 | 当前严格预期为 `statusCode=7`，测试准确识别 |
| 6/8/29/30/31/32 | 缺少完整历史入站请求，不伪造重放 |

`14 passed` 表示每个样本的实际行为与固化预期一致，不表示去年所有字段均被兼容。历史接口5和接口24的严格拒绝都属于通过场景；生产代码没有为 `_hub/docs/order.txt` 增加兼容分支。

## 导航

- [人工验收报告](ACCEPTANCE_REPORT.md)
- [命令与结果解释](run-results.md)
- [来源与路由库存](source-index.json)
- [解析汇总](evidence/parse-final-20260717-r7/summary.md)
- [验收汇总](evidence/final-20260717-r7/acceptance-report/summary.md)
- [逐用例证据](evidence/final-20260717-r7/evidence)
- [运行身份](evidence/final-20260717-r7/run-identity.json)

## 复跑

```powershell
..\.venv\Scripts\python.exe tools\run_historical_order_log_replay.py --mode parse
```

```powershell
..\.venv\Scripts\python.exe tools\run_historical_order_log_replay.py --mode system `
  --env-file ..\vul\backend\.env.system.local `
  --report-root reports\historical-order-log-replay
```

报文含真实加密头和密文，只适合受控交付，不应发布到公开渠道。
