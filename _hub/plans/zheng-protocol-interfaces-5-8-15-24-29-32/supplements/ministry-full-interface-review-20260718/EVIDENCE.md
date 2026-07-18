# Full Interface Review Evidence

## 当前状态

- 阶段：fresh 全量测试、两条 managed 系统矩阵与最终三人 review 均已完成。
- 最终结论：三名固定 reviewer 均确认无新增或未解决 P0/P1/P2，review loop stop condition 满足。
- 旧批次证据仅作历史对照，不计作本批次fresh结果。

## 固定基线

| 工程 | 基线提交 |
| --- | --- |
| `vul` | `7e705fa` |
| `cheng-mock-suite` | `3e6494b` |
| `cheng-acceptance-tests` | `b7a577d` |

## Fresh运行

### PG预检

- 时间：2026-07-18。
- Python：`features/zheng-protocol-interfaces-5-8-15-24-29-32/.venv/Scripts/python.exe`。
- PostgreSQL：`127.0.0.1:5432/codex_zheng_full_review`，PostgreSQL 18.4。
- 命令：`_hub/scripts/run-feature-backend-pytest.ps1 -FeatureId zheng-protocol-interfaces-5-8-15-24-29-32 -Database codex_zheng_full_review -Port 5432 -- tests/test_additional_ministry_test_data_pg.py::test_local_pg_for_update_skip_locked_claims_distinct_rows -q`。
- 结果：退出码0，`1 passed, 2 warnings in 3.53s`。

### Acceptance 全量

- 时间：2026-07-18。
- 工作目录：`features/zheng-protocol-interfaces-5-8-15-24-29-32/cheng-acceptance-tests`。
- 命令：`.venv/Scripts/python.exe -m pytest tests -q`。
- 结果：退出码 0，`345 passed, 49 skipped in 9.51s`。
- 报告：`cheng-acceptance-tests/reports/20260718_151046/summary.md`。
- 异常记录：首次运行时本地安全软件删除 `tests/blackbox/ministry/test_additional_system_runner_contract.py`，导致 pytest collection 出现 `Bad file descriptor`。该文件已从 HEAD blob `2bd8b1169d676feee3464b33dbe8ec9f72f72f10` 逐字节恢复，仓库重新干净后复跑通过。此项记为环境干扰，不记为业务失败。

### Mock 全量

- 时间：2026-07-18。
- 工作目录：`features/zheng-protocol-interfaces-5-8-15-24-29-32/cheng-mock-suite`。
- 命令：`.venv/Scripts/python.exe -m pytest tests -q -ra`。
- 结果：退出码 0，`373 passed in 36.23s`。
- 备注：一次前置运行在 100% 附近被外部中止，无 pytest 失败摘要；顺序复跑稳定通过。

### Backend 全量

- 时间：2026-07-18。
- 工作目录：`features/zheng-protocol-interfaces-5-8-15-24-29-32/vul/backend`。
- 命令：`_hub/scripts/run-feature-backend-pytest.ps1 -FeatureId zheng-protocol-interfaces-5-8-15-24-29-32 -Database codex_zheng_full_review -Port 5432 -- tests -q`。
- 结果：退出码 0，`1418 passed, 14 skipped, 5 warnings in 106.32s`。
- 已执行 PG 集成测试；跳过项为需独立外部条件的任务测试，尚待系统矩阵阶段对账。
- 5 条 warning 中 2 条为 SQLModel/Pydantic 弃用提示，3 条为统计列表字段与模型 `dict` 声明不一致；后者已进入 Round 1 裁决清单。

## 最终 Fresh 证据

- Backend：`1485 passed, 14 skipped, 2 warnings in 121.48s`。
- Mock：`423 passed in 43.19s`。
- Acceptance：`382 passed, 53 skipped in 6.57s`；报告 `cheng-acceptance-tests/reports/20260719_002754/summary.md`。
- Acceptance runner 契约：`103 passed in 3.92s`，覆盖旧 PID 复用和无法证明进程树已清理时的 fail-closed 行为。
- Current managed HTTP+PG：`22 passed in 20.35s`；run ID `20260719_003508_35744_388967900`，命令退出码 0。
- Additional managed HTTP+PG：`94 passed in 216.65s`；run ID `20260719_003004_1808_266768200`，命令退出码 0。
- Additional 证据目录：[system/additional-final/20260719_003004_1808_266768200](report/system/additional-final/20260719_003004_1808_266768200/)；含请求观察、响应、数据库 ownership、Backend 日志和 Acceptance 摘要。
- Current 证据目录：[system/current-final/20260719_003508_35744_388967900](report/system/current-final/20260719_003508_35744_388967900/)；该矩阵使用真实 Backend、Redis 和 PostgreSQL，不启动出站 Mock。
- 日志扫描确认 `httpcore/httpx` 原始认证头未进入证据，协议加密头和 Authorization 均为脱敏占位。
- 生产改动范围 Ruff：`All checks passed!`；三个仓库 `git diff --check` 通过。
- 专用环境文件 `.env.system.full-review.local` 未纳入版本控制；未生成 ZIP。
