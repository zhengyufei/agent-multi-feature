# 本地接口模拟测试报告

- Feature: `zheng-device-management`
- Latest live-service frontend acceptance evidence: [docs/local-service-frontend-acceptance-20260709.md](docs/local-service-frontend-acceptance-20260709.md). Result: live-only `3 passed`; full acceptance with live and PG paths `70 passed, 1 skipped`.
- DB DDL handoff: `features/zheng-device-management/vul/backend/sql/zheng_device_management_handoff.sql` contains the required `ministry_message_audit`, `file_transfer_record`, and `key_value_store` incremental DDL; ops instructions are in `_hub/plans/zheng-device-management/ops.md`.
- 验证日期: `2026-07-09`
- 验证性质: 本地 mock / contract / fixture / pytest 自证，不等同生产部委联调。
- 主交付范围: 设备管理协议族 `303-309`、307 测试数据交互六类 case、本地设备管理 direct API 评审。
- 报告包内容: [运行结果](run-results.md)、[运维接口说明](OPS_INTERFACE_GUIDE.md)、[本地 Python 环境](docs/local-python-env.md)、[前端 API 评审](docs/frontend-api-review.md)、[acceptance summary](docs/acceptance-summary-20260709_192532.md)。

## 总结

当前 feature 的 307 六类测试数据交互已经从历史回归矩阵提升为当前交付矩阵，并按真实证据标记为 `L3 business evidence`。这表示本地协议处理、参数校验、`TestDataInteraction` 记录、`FileTransferRecord` metadata 关联和 mock/acceptance 合约覆盖成立；不表示已完成真实业务数据导入、真实文件解析、真实漏洞/日志查询导出或部侧生产联调。

设备管理 direct API 方面，现有 `/miit-report/device-management/*` 路由已覆盖前端当前需要的设备信息、策略、监控数据、平台事件、文件列表、文件上传和本地上报记录能力。当前 feature 不需要新增前端对接接口；只有当产品需要 UI 查看或重放 307 交互证据时，才建议另起 follow-up API。

## 接口矩阵

| 接口 | case | 范围 | 等级 | 预期 | 最新证据 | 请求 | 响应 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 17 | `test_data_307_tst_type_1` | delivery | L3 business evidence | `statusCode=0` | passed | [request](requests/test_data_307_tst_type_1.json) | [response](responses/test_data_307_tst_type_1.json) |
| 18 | `test_data_307_tst_type_2` | delivery | L3 business evidence | `statusCode=0` | passed | [request](requests/test_data_307_tst_type_2.json) | [response](responses/test_data_307_tst_type_2.json) |
| 19 | `test_data_307_tst_type_3` | delivery | L3 business evidence | `statusCode=0` | passed | [request](requests/test_data_307_tst_type_3.json) | [response](responses/test_data_307_tst_type_3.json) |
| 20 | `test_data_307_tst_type_4` | delivery | L3 business evidence | `statusCode=0` | passed | [request](requests/test_data_307_tst_type_4.json) | [response](responses/test_data_307_tst_type_4.json) |
| 21 | `test_data_307_tst_type_5` | delivery | L3 business evidence | `statusCode=0` | passed | [request](requests/test_data_307_tst_type_5.json) | [response](responses/test_data_307_tst_type_5.json) |
| 22 | `test_data_307_tst_type_6` | delivery | L3 business evidence | `statusCode=0` | passed | [request](requests/test_data_307_tst_type_6.json) | [response](responses/test_data_307_tst_type_6.json) |
| 23 | `device_register_308` | refactor-regression | L2 ACK | `statusCode=0` | passed | [request](requests/device_register_308.json) | [response](responses/device_register_308.json) |
| 24 | `device_cmd_309` | delivery | L3 business evidence | `statusCode=0` | passed | [request](requests/device_cmd_309.json) | [response](responses/device_cmd_309.json) |
| 29 | `platform_event_303` | delivery | L3 business evidence | `statusCode=0` | passed | [request](requests/platform_event_303.json) | [response](responses/platform_event_303.json) |
| 30 | `platform_status_304` | delivery | L3 business evidence | `statusCode=0` | passed | [request](requests/platform_status_304.json) | [response](responses/platform_status_304.json) |
| 31 | `platform_log_305` | delivery | L3 business evidence | `statusCode=0` | passed | [request](requests/platform_log_305.json) | [response](responses/platform_log_305.json) |
| 32 | `platform_file_306` | delivery | L3 business evidence | `statusCode=0` | passed | [request](requests/platform_file_306.json) | [response](responses/platform_file_306.json) |

## 307 六类覆盖说明

| `tstType` | 接口 | 本地已覆盖 | 边界 |
| --- | --- | --- | --- |
| 1 | 17 预警资产数据下发 | 校验 `fileInfoLst`、记录 `TestDataInteraction`、生成 RECEIVE 文件 metadata 占位 | 未解析真实资产文件入库 |
| 2 | 18 VPT 系统漏洞定级数据下发 | 校验 `fileInfoLst`、记录 `TestDataInteraction`、生成 RECEIVE 文件 metadata 占位 | 未解析真实 VPT 文件入库 |
| 3 | 19 漏管台账日志查询请求 | 记录 `TestDataInteraction`、生成 SEND 响应文件 metadata 和 degradation 说明 | 未从真实平台日志事实表导出文件 |
| 4 | 20 VPT 文件下发 | 校验 `fileInfoLst`、记录 `TestDataInteraction`、生成 RECEIVE 文件 metadata 占位 | 未解析真实 VPT 文件内容 |
| 5 | 21 系统漏洞查询 | 记录 `TestDataInteraction`、生成 SEND 响应文件 metadata 和 degradation 说明 | 未从真实系统漏洞事实表导出文件 |
| 6 | 22 系统漏洞组合查询 | 记录 `TestDataInteraction`、生成 SEND 响应文件 metadata 和 degradation 说明 | 未执行真实组合查询和文件生成 |

## 验证结论

- backend focused: `128 passed, 2 warnings`。
- backend full: `410 passed, 2 warnings`。
- mock-suite full: `58 passed`。
- acceptance-tests full: `64 passed, 4 skipped`。
- scoped ruff: backend、mock-suite、acceptance-tests 均 `All checks passed!`。
- direct API pytest: 启动临时 `127.0.0.1:54321 -> 127.0.0.1:5432` 代理后，review-fix 复跑结果为 `97 passed, 3 skipped, 2 warnings`；3 个 skip 是迁移后唯一约束阻止 legacy duplicate 种子插入的预期结果，旧库状态下这 3 个 legacy duplicate 用例已单独跑过并通过。

## 前端接口结论

不需要新增前端接口。当前 direct API 已覆盖：

- 设备 hash、设备信息保存/读取；
- 策略保存/读取/历史查询；
- 监控数据保存/读取；
- 平台事件创建/查询；
- 文件上传、文件列表、文件删除、本地上报记录生成。

307 当前属于 ministry protocol 与本地证据链，不是前端操作面。若后续要让前端查看 307 交互明细、文件 metadata 或 replay 操作，应另起 feature 设计专门的 `TestDataInteraction` 查询 API。

## 已做的分类修正

- `cheng-mock-suite` 的 protocol manifest 已把 `test_data_307_tst_type_1..6` 从 `regression_send_cases` 移入 `delivery_send_cases`。
- `cheng-acceptance-tests` 的 case metadata 已把接口 17-22 标记为 `delivery` 和 `L3 business evidence`。
- 对应测试先红后绿，结果记录在 [run-results.md](run-results.md)。

## 限制说明

- 本报告不声明生产部委联调通过。
- 本报告不声明 307 已完成真实文件解析、真实漏洞导入、真实日志查询、真实系统漏洞导出。
- direct API 的 97 个 pytest 需要本地 PostgreSQL/proxy 环境；当前机器 PostgreSQL 在 `localhost:5432`，通过临时 `54321 -> 5432` 代理已复跑通过。
- full-repo ruff 既有债务不在本 feature 内解决，基线记录见 `D:\work\multi-feature_cheng\_hub\plans\ruff-full-baseline.md`。
