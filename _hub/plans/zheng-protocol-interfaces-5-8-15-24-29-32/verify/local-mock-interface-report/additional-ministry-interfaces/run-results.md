# 追加部侧接口运行结果

## 环境

- 日期：2026-07-16
- Python：`features/zheng-protocol-interfaces-5-8-15-24-29-32/.venv/Scripts/python.exe`
- PostgreSQL：`127.0.0.1:54321`
- 系统测试库：`codex_zheng_system_test`
- 配置：`vul/backend/.env.system.local`，`SCHEDULER_ENABLED=false`
- 隔离：runner 自管 loopback backend/mock、专用 `codex_*` 数据库、排他锁、运行序列和 finally 清理
- 性质：本地系统自证，不是生产上线验证或工信部联合调试

## 三仓回归

### 后端

```powershell
& '.\_hub\scripts\run-feature-backend-pytest.ps1' `
  -FeatureId 'zheng-protocol-interfaces-5-8-15-24-29-32'
```

结果：`1276 passed, 14 skipped, 5 warnings in 134.15s`。14 条 skip 是显式外部集成入口；当前 feature 的真实进程场景由下述三条 runner 覆盖。

### Mock

```powershell
& '..\.venv\Scripts\python.exe' -m pytest -q
```

在 `cheng-mock-suite` 执行，结果：`350 passed in 32.35s`。

### Acceptance

```powershell
& '..\.venv\Scripts\python.exe' -m pytest -q
```

在 `cheng-acceptance-tests` 执行，结果：`304 passed, 49 skipped in 5.41s`。49 条 skip 均受显式 integration/PG 开关控制；对应真实场景由下述 runner 覆盖。

## 新增接口真实系统矩阵

```powershell
& '..\.venv\Scripts\python.exe' tools\run_additional_ministry_system_matrix.py `
  --env-file '..\vul\backend\.env.system.local' `
  --report-root 'reports\final-additional-20260716-r11'
```

```text
collected 90 items
90 passed in 166.29s
exit code: 0
run ID: 20260716_175124_13648_001302800
```

- 覆盖接口 3、4、11、12、17、18、19、21、22、26、27。
- 覆盖真实 HTTP、SM2/SM4、mock 回执、PostgreSQL 落库、前端资源 API、文件先后顺序、失败重试和清理审计。
- 接口 3/4 额外验证：业务报文先到时拒绝、文件补到后重试成功、前端编辑、接口 4 先发文件再发业务、重复上报不重复发送。
- [验收汇总](evidence/final-20260716-r7/acceptance-report/summary.md)
- [逐用例证据](evidence/final-20260716-r7/evidence)
- [pytest 原始输出](evidence/final-20260716-r7/pytest.log)
- [运行身份](evidence/final-20260716-r7/run-identity.json)
- [数据库所有权](evidence/final-20260716-r7/database-ownership.txt)

## 原 Feature 十接口回归

```powershell
& '..\.venv\Scripts\python.exe' tools\run_current_feature_system_matrix.py `
  --env-file '..\vul\backend\.env.system.local' `
  --report-root 'reports\final-current-20260716-r7'
```

结果：`22 passed in 7.24s`，exit code `0`，run ID `20260716_183801_28264_534526900`。接口 5、6、7、8、15、24、29、30、31、32 均经过真实加密入口、响应解密、审计和业务表断言。证据见 [current-feature-system-matrix](../current-feature-system-matrix/evidence/final-20260716-r7)。

## 历史日志独立重放

```powershell
& '..\.venv\Scripts\python.exe' tools\run_historical_order_log_replay.py --mode parse `
  --report-root 'reports\final-historical-parse-20260716-r5'
```

结果：`7 passed in 1.40s`。

```powershell
& '..\.venv\Scripts\python.exe' tools\run_historical_order_log_replay.py --mode system `
  --env-file '..\vul\backend\.env.system.local' `
  --report-root 'reports\final-historical-system-20260716-r5'
```

结果：`14 passed in 6.91s`，exit code `0`，run ID `20260716_183922_31780_006782700`。通过表示历史样本的成功或预期严格拒绝与当前定义一致，不表示所有去年字段都被兼容。运行身份记录 captured 密钥档案名称、原始日志 SHA-256 和公钥指纹，不记录私钥。证据见 [historical-order-log-replay](../historical-order-log-replay/evidence/final-20260716-r4)。

## 静态检查

```text
backend 变更文件 Ruff: All checks passed
mock 变更文件 Ruff: All checks passed
acceptance 变更文件 Ruff: All checks passed
```

交付目录不生成 ZIP，由项目人员按需手工压缩。
