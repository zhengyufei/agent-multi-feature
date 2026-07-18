# 本地接口模拟测试运行结果

## 2026-07-17 最终验证索引

下方命令1-4保留最初建立本地模拟线时的历史结果；当前代码的最终结论以以下 fresh 结果为准：

| 层次 | 结果 | 证据 |
| --- | --- | --- |
| Backend 全量 | `1811 passed, 14 skipped, 29 warnings` | [总证据](../EVIDENCE.md) |
| Mock 全量 | `373 passed` | [追加接口运行结果](additional-ministry-interfaces/run-results.md) |
| Acceptance 默认全量 | `345 passed, 49 skipped` | [追加接口运行结果](additional-ministry-interfaces/run-results.md) |
| 原十接口 managed | `22 passed` | [当前 feature 系统矩阵](current-feature-system-matrix/run-results.md) |
| 追加接口 managed | `90 passed` | [追加接口系统矩阵](additional-ministry-interfaces/run-results.md) |
| 历史日志 | `7 passed` 解析，`14 passed` 系统重放 | [历史日志运行结果](historical-order-log-replay/run-results.md) |

以下历史结果用于说明三条测试线如何建立，不作为最终代码基线计数。

## 命令 1：mock-suite 全量

```powershell
cd D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\cheng-mock-suite
D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\.venv\Scripts\python.exe -m pytest tests -q
```

结果：

```text
57 passed in 19.60s
```

## 命令 2：acceptance-tests 全量

```powershell
cd D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\cheng-acceptance-tests
D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\.venv\Scripts\python.exe -m pytest tests -q
```

结果：

```text
62 passed, 4 skipped in 0.27s
acceptance report: D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\cheng-acceptance-tests\reports\20260709_003256\summary.md
SKIPPED [1] tests\blackbox\ministry\test_file_contract.py:45: integration: set CHENG_ACCEPT_RUN_INTEGRATION=1 to run
SKIPPED [1] tests\blackbox\ministry\test_receive_contract.py:109: integration: set CHENG_ACCEPT_RUN_INTEGRATION=1 to run
SKIPPED [2] tests\whitebox\ministry\test_pg_placeholders.py: requires_pg: set CHENG_ACCEPT_RUN_PG=1 to run
```

本地可查看副本：[acceptance-summary-20260709_003256.md](docs/acceptance-summary-20260709_003256.md)

## 命令 3：vul/backend focused

```powershell
cd D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\vul\backend
D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\.venv\Scripts\python.exe -m pytest tests\test_ministry_contract_templates.py tests\test_ministry_dispatcher_routing.py tests\test_ministry_response_payloads.py tests\test_zheng_protocol_business_minimum.py -q
```

结果：

```text
260 passed, 2 warnings in 3.60s
warnings: sqlmodel / pydantic class-based config deprecation warnings from dependency stack.
```

## 命令 4：historical-apifox-replay 独立线

```powershell
cd D:\work\multi-feature_cheng
D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\.venv\Scripts\python.exe -m pytest _hub\plans\zheng-protocol-interfaces-5-8-15-24-29-32\verify\local-mock-interface-report\historical-apifox-replay\tests -q
```

结果：

```text
5 passed in 0.06s
```

标准库 runner 同步结果：

```text
PASS check_raw_copy
PASS check_path_separation
PASS check_legacy_routes
PASS check_current_receive_envelopes
PASS check_current_source_route_status
historical-apifox-replay checks passed
```

## Review 记录

- 本地报告范围分为 delivery / refactor-regression / negative，避免把回归 ACK 覆盖描述成完整业务闭环。
- 新增 backend contract template 仅改测试模板，不改生产行为。
- 新增 mock / acceptance / backend 三层矩阵均覆盖接口 5-33 的本 feature 与共享入口重构影响面。
- 静态扫描新增/修改范围：未发现 Unicode escape runtime string、旧式字符串格式化、待处理标记。
- 报告结构检查：`REPORT.md` 包含 `简说`、`详细解释` 两大部分；生成 24 个 request JSON、24 个 response JSON、24 个 case anchor。
- 另有独立历史 Apifox 回放线：见 [historical-apifox-replay/run-results.md](historical-apifox-replay/run-results.md)，使用共享 `.venv` 正式 pytest 通过，不并入当前 feature 接口矩阵。
