# 当前 Feature 十接口系统矩阵

本测试线用当前合法协议模板、每轮新生成的 19 位序列和临时验收密钥，通过真实 `POST /api/ministry/receive` 验证接口 5、6、7、8、15、24、29、30、31、32。

## 结果

- 2026-07-17 fresh 运行：`22 passed in 18.15s`，exit code `0`，run ID `20260717_071536_25624_771656900`。
- 10 个接口均为真实 SM2/SM4 请求、加密响应解包、审计和 PostgreSQL 业务断言。
- 接口 5/6 与 7/8 验证关联闭环，不是独立 ACK 冒烟。
- 数据库清理审计无残留。

## 导航

- [人工验收报告](ACCEPTANCE_REPORT.md)
- [命令与原始结果](run-results.md)
- [验收汇总](evidence/final-20260717-r16/acceptance-report/summary.md)
- [逐用例证据](evidence/final-20260717-r16/evidence)
- [运行身份](evidence/final-20260717-r16/run-identity.json)

## 复跑

```powershell
..\.venv\Scripts\python.exe tools\run_current_feature_system_matrix.py `
  --env-file ..\vul\backend\.env.system.local `
  --report-root reports\current-feature-system-matrix
```

## 边界

- 当前模板报文不是去年部侧历史密文，历史行为由相邻的[历史重放线](../historical-order-log-replay/README.md)独立说明。
- 接口 32 在本矩阵中验证 306 文件元数据；真实分片入口 `/api/ministry/file` 由共享文件系统用例覆盖。
- 本地通过不等同于生产上线验证或工信部联合调试。
