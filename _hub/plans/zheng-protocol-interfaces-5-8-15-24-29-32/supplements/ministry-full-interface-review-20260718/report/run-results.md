# Fresh 测试结果

## 结果总表

| 层次 | 结果 | 说明 |
| --- | --- | --- |
| Backend 全量 | `1485 passed, 14 skipped, 2 warnings` | PostgreSQL 集成测试已运行 |
| Mock 全量 | `423 passed` | 含生产正式四类出口路径、协议 Oracle 与故障注入 |
| Acceptance 全量 | `382 passed, 53 skipped` | skip 的真实 PG/集成场景由下面 managed runner 单独启用 |
| Runner 契约 | `103 passed` | 覆盖 Windows PID 身份与 fail-closed 清理 |
| Current managed | `22 passed` | 真实 Backend + Redis + PostgreSQL；该矩阵不启动出站 Mock；run ID `20260719_003508_35744_388967900` |
| Additional managed | `94 passed` | 真实 Backend + Mock + Redis + PostgreSQL；run ID `20260719_003004_1808_266768200` |
| 生产改动 Ruff | `All checks passed` | 排除历史测试夹具遗留 lint |
| 差异卫生 | 通过 | 三个仓库 `git diff --check` |

## 精确命令

```powershell
& "_hub/scripts/run-feature-backend-pytest.ps1" `
  -FeatureId "zheng-protocol-interfaces-5-8-15-24-29-32" `
  -Database "codex_zheng_full_review" `
  -Port 5432 `
  -PytestArgs @("tests", "-q")
```

```powershell
cd features/zheng-protocol-interfaces-5-8-15-24-29-32/cheng-mock-suite
& "../.venv/Scripts/python.exe" -m pytest tests -q -ra
```

```powershell
cd features/zheng-protocol-interfaces-5-8-15-24-29-32/cheng-acceptance-tests
& "../.venv/Scripts/python.exe" -m pytest tests -q -ra
```

```powershell
& "../.venv/Scripts/python.exe" tools/run_additional_ministry_system_matrix.py `
  --env-file "../vul/backend/.env.system.full-review.local" `
  --report-root "D:/work/multi-feature_cheng/_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/supplements/ministry-full-interface-review-20260718/report/system/additional-final" `
  --startup-timeout 90 `
  --total-timeout 900
```

```powershell
& "../.venv/Scripts/python.exe" tools/run_current_feature_system_matrix.py `
  --env-file "../vul/backend/.env.system.full-review.local" `
  --report-root "D:/work/multi-feature_cheng/_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/supplements/ministry-full-interface-review-20260718/report/system/current-final" `
  --startup-timeout 90 `
  --total-timeout 900
```

## Fresh 证据

- Additional run：[20260719_003004_1808_266768200](system/additional-final/20260719_003004_1808_266768200/)
- Additional acceptance 摘要：[summary.md](system/additional-final/20260719_003004_1808_266768200/acceptance-report/summary.md)
- Current run：[20260719_003508_35744_388967900](system/current-final/20260719_003508_35744_388967900/)
- Current acceptance 摘要：[summary.md](system/current-final/20260719_003508_35744_388967900/acceptance-report/summary.md)
- Acceptance 静态全量摘要位于 `cheng-acceptance-tests/reports/20260719_002754/summary.md`，该路径属于测试仓运行产物，不复制成旧证据。

## Skip 说明

Acceptance 默认全量中的 53 个 skip 由 `CHENG_ACCEPT_RUN_INTEGRATION` 或 `CHENG_ACCEPT_RUN_PG` 控制。这些不是失败；相关真实 HTTP/PG 场景已由 managed runner 启动依赖后执行，分别得到 `22 passed` 和 `94 passed`。本报告不把未连接真实工信部平台的场景表述为线上联调通过。

## 日志敏感信息扫描

- 最新两条 managed 证据中未出现 `httpcore/httpx` 原始请求头调试日志。
- `X-Enc-Key`、Nonce、Auth-Tag、Authorization 的证据匹配项均为脱敏占位；唯一非占位 Nonce 匹配是数据库观察中的空值字段。
- 完整业务报文继续保留用于受控重放，但认证头、Cookie、accessToken 和 SM2/SM4 密钥不进入日志或交付证据。
