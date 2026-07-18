# Full Interface Review Evidence

## 当前状态

- 阶段：计划已建立，fresh测试尚未开始。
- 最终结论：尚未形成。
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

后续在此继续记录精确命令、工作目录、退出码、通过/失败/跳过、耗时、run ID和证据目录。
