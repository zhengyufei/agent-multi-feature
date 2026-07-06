# 全量 Ruff 现状基线

日期：2026-07-06

## 目的

本文件单独记录当前工作区的全量 Ruff 现状，作为后续独立 new feature 的输入。

当前 `zheng-device-management` feature 只保证本次触达文件的 scoped Ruff 通过；全量 Ruff 的历史问题不在该 feature 范围内处理，避免把协议/设备管理改动扩张成全仓格式化与 lint 清理。

## 采集范围

| Service | Worktree | 命令 | 结果 |
| --- | --- | --- | --- |
| `vul/backend` | `features/zheng-device-management/vul/backend` | `conda run --no-capture-output -n vul-backend-py311 python -m ruff check app tests --statistics --output-format=concise` | FAIL，727 errors |
| `cheng-mock-suite` | `features/zheng-device-management/cheng-mock-suite` | `conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests mock_ministry tools --statistics --output-format=concise` | FAIL，5 errors |
| `cheng-acceptance-tests` | `features/zheng-device-management/cheng-acceptance-tests` | `conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests --statistics --output-format=concise` | PASS，0 errors |

## `vul/backend` 规则分布

| Count | Code | 含义 |
| ---: | --- | --- |
| 159 | `W293` | 空白行含空格 |
| 156 | `E501` | 行过长，超过当前 120 字符限制 |
| 139 | `I001` | import 顺序或格式不符合规则 |
| 84 | `F401` | 未使用的 import |
| 53 | `E402` | module import 不在文件顶部 |
| 46 | `W292` | 文件末尾缺少换行 |
| 44 | `E712` | 与 `True` / `False` 直接比较 |
| 12 | `F541` | f-string 没有占位符 |
| 10 | `E731` | 用 lambda 赋值 |
| 9 | `W291` | 行尾空格 |
| 7 | `F841` | 局部变量未使用 |
| 2 | `F821` | 未定义名称 |
| 2 | `F405` | import-star 导致名称来源不明 |
| 1 | `F523` | `.format()` 有未使用的位置参数 |
| 1 | `E702` | 一行内多个语句，用了分号 |
| 1 | `E741` | 变量名有歧义 |
| 1 | `F403` | 使用 `from module import *` |

其中 Ruff 报告 `429` 项可用 `--fix` 自动修复，另有 `81` 项需要 `--unsafe-fixes` 才会自动处理。后续 feature 不应直接全量 unsafe fix，应分批评估。

## `vul/backend` 高频文件

| Count | 文件 |
| ---: | --- |
| 41 | `app/models/ledger_log.py` |
| 31 | `app/tests/api/oss/test_upload_files.py` |
| 26 | `app/tests/api/miit_report_device_management/test_query_platform_events.py` |
| 25 | `app/api/vulnerability_api.py` |
| 24 | `app/tests/api/vulnerability/test_list_product_vulnerabilities.py` |
| 24 | `app/tests/api/vulnerability/test_validate_product_vul_import.py` |
| 18 | `app/tests/api/miit_report_device_management/conftest.py` |
| 18 | `app/tests/api/vulnerability/test_get_product_vulnerability_full.py` |
| 17 | `app/tests/api/vpt_model/test_get_vpt_model.py` |
| 15 | `app/tests/api/vpt_model/conftest.py` |
| 14 | `app/services/detection_task.py` |
| 14 | `app/services/oss_service.py` |
| 14 | `app/tests/api/vpt_model/test_update_vpt_model_status.py` |
| 13 | `app/api/task.py` |
| 13 | `app/tests/api/oss/conftest.py` |
| 13 | `app/tests/api/vulnerability/test_import_product_vulnerability.py` |
| 12 | `app/tasks/scheduler.py` |
| 12 | `app/tests/api/vulnerability/conftest.py` |
| 11 | `app/api/detection_tool.py` |
| 10 | `app/models/task.py` |

## `cheng-mock-suite` 规则分布

| Count | Code | 文件 |
| ---: | --- | --- |
| 2 | `E402` | `tools/run_mock_server.py` |
| 2 | `E402` | `tools/verify_protocol_ministry_platform.py` |
| 1 | `E402` | `tools/send_case.py` |

这些 `E402` 来自工具脚本在 import 前执行 `sys.path.insert`，需要后续判断是改为 package/module 运行方式，还是用局部 noqa 明确接受该入口脚本模式。

## 后续 New Feature 建议

建议后续单独开一个小 feature，例如 `ruff-full-cleanup`，按风险分批处理：

1. 先处理低风险自动修复：`W293`、`W291`、`W292`、部分 `I001`、明显 `F401`。
2. 单独评估语义风险项：`F821`、`F523`、`F405/F403`、`E402`、`E712`。
3. 对 `app/tests/api/*` 与 `app/api/*` 分开提交，避免测试重排和业务 API 改动混在一起。
4. 每批改动后至少跑对应 service 的 `ruff check`、相关 focused tests，再跑全量测试。

## 当前结论

- 当前 feature scoped Ruff 已通过。
- 全量 Ruff 失败主要是 `vul/backend` 的历史 lint debt。
- `cheng-mock-suite` 只有 5 个工具脚本 `E402`。
- `cheng-acceptance-tests` 当前全量 Ruff 已通过。
- 本基线仅记录现状，不在当前 feature 内修复。
