# 当前 Feature 十接口系统矩阵运行结果

## 环境

- 日期：2026-07-17
- 后端：runner 自行启动的当前 `vul` feature，动态 loopback 端口
- 配置：`vul/backend/.env.system.local`，`TEST_MODE=false`，`SCHEDULER_ENABLED=false`
- PostgreSQL：`127.0.0.1:54321/codex_zheng_system_test`
- 协议：临时验收密钥，真实 SM2/SM4 请求和响应
- 隔离：专用 `codex_*` 数据库、排他锁、运行序列、数据库快照和 finally 清理

## 执行命令

```powershell
& '..\.venv\Scripts\python.exe' tools\run_current_feature_system_matrix.py `
  --env-file '..\vul\backend\.env.system.local' `
  --report-root 'reports\round41b-final-current-20260717'
```

## 精确结果

```text
collected 22 items
tests/blackbox/ministry/test_current_feature_system_builder.py ...........
tests/blackbox/ministry/test_current_feature_runner_contract.py ........
tests/scenario/ministry/test_current_feature_system_matrix.py ...
22 passed
exit code: 0
run ID: 20260717_071536_25624_771656900
```

## 覆盖结论

- 接口 5、6、7、8、15、24、29、30、31、32 全部通过真实 HTTP 加密入口和解密响应校验。
- 每个接口均断言唯一审计记录、`responded` 状态、无错误码和对应业务表证据。
- 接口 5/6 额外覆盖 subtype `11 -> 21` 与 `12 -> 22` 两组关联闭环。
- runner 清理顺序为：恢复策略值、删除本次预留平台、按所有权清理业务行、执行数据库快照残留检查。
- 本轮未发现数据库残留，也未修改生产代码来迁就测试数据。

## 证据

- [验收汇总](evidence/final-20260717-r16/acceptance-report/summary.md)
- [pytest 原始输出](evidence/final-20260717-r16/pytest.log)
- [运行身份](evidence/final-20260717-r16/run-identity.json)
- [数据库所有权](evidence/final-20260717-r16/database-ownership.txt)
- [逐用例 evidence](evidence/final-20260717-r16/evidence)
