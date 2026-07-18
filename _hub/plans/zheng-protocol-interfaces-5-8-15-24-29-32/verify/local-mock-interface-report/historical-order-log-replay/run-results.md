# 历史 order 日志重放运行结果

## 环境与边界

- 日期：2026-07-17
- 原始日志：`_hub/docs/order.txt`，只读，SHA-256 `95f66648b5d13dde4d85185f2e290fa13b8bbb5705cfa167e33637d7bf3f2e35`
- 后端：runner 自行启动的当前 `vul` feature，动态 loopback 端口
- PostgreSQL：`127.0.0.1:54321/codex_zheng_system_test`
- 协议 profile：使用采集环境对应的 SM2 密钥和历史 caller `000000`，不与临时 fixture 密钥混用
- 性质：验证当前代码对已有历史样本的实际行为；不为通过测试修改生产代码，也不承诺所有旧字段兼容

## 纯解析线

```powershell
& '..\.venv\Scripts\python.exe' tools\run_historical_order_log_replay.py --mode parse `
  --report-root 'reports\round41b-final-historical-parse-20260717'
```

```text
7 passed in 0.94s
exit code: 0
run ID: parse_20260717_041612_35688
```

该模式不启动后端，也不连接数据库；只验证原始文件指纹、流式解析、请求/响应区分、加密头配对、去重和路由库存。

## 真实系统重放线

```powershell
& '..\.venv\Scripts\python.exe' tools\run_historical_order_log_replay.py --mode system `
  --env-file '..\vul\backend\.env.system.local' `
  --report-root 'reports\round41b-final-historical-system-20260717'
```

```text
collected 14 items
tests/blackbox/ministry/test_historical_order_log_parser.py .......
tests/scenario/ministry/test_historical_order_log_replay.py .......
14 passed
exit code: 0
run ID: 20260717_041614_13492_216724600
```

## 结果解释

- 接口 7、15 和共享路由 307 按当前预期完成真实 HTTP、审计及适用的业务落库断言。
- 历史接口24缺少当前协议必填 `reqAct`，按预期返回 `statusCode=6 / missing registerReqParams.reqAct`，不执行设备动作。
- 历史接口 5 subtype 11/12 仍因 `tktSLA` 类型或缺失返回当前严格协议预期的 `statusCode=7`；测试通过表示“拒绝结果被准确识别并留下审计”，不是把拒绝改成成功。
- 接口 6、8、29、30、31、32 在原日志中缺少可信完整入站请求，只保留为证据库存，不伪造历史重放。
- 生产代码没有为 `_hub/docs/order.txt` 增加兼容分支。

## 证据

- [解析汇总](evidence/parse-final-20260717-r7/summary.md)
- [验收汇总](evidence/final-20260717-r7/acceptance-report/summary.md)
- [pytest 原始输出](evidence/final-20260717-r7/pytest.log)
- [运行身份](evidence/final-20260717-r7/run-identity.json)
- [数据库所有权](evidence/final-20260717-r7/database-ownership.txt)
- [逐用例 evidence](evidence/final-20260717-r7/evidence)
