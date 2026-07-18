# 本地接口模拟测试报告

- Feature: `zheng-protocol-interfaces-5-8-15-24-29-32`
- 验证日期: 2026-07-17（基础模拟矩阵保留；最终系统证据已刷新）
- 验证性质: 本地 mock / contract / fixture 自证，不等同生产部委联调。
- 当前 feature 完整交付接口: 3-8、11-12、15、17-19、21-22、24、26-27、29-32。
- 仅重构影响回归接口: 16、20、23、25、28、33；unknown subtype 399 为负向路由用例。
- 打包说明: 最终 gate、精确计数和 run ID 见 [EVIDENCE.md](../EVIDENCE.md)。前端统一从 [前后端业务 API 交付件](../frontend-business-api/URL_REQUEST_RESPONSE.md) 对接；运维和部侧协议联调使用 [运维接口说明](OPS_INTERFACE_GUIDE.md)。本目录同时保留 [本地 Python 测试环境](docs/local-python-env.md)、[Apifox 历史回放线](historical-apifox-replay/README.md)、[第三条线测试验收报告](historical-order-log-replay/ACCEPTANCE_REPORT.md)、[当前协议全接口系统矩阵](current-feature-system-matrix/README.md)、[协议解析文档](docs/基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md) 和 [历史 acceptance 基线（2026-07-09）](docs/acceptance-summary-20260709_003256.md)。

## 简说

| 接口 | 范围 | 等级 | mock case | 预期 statusCode | 实测 | 证据 |
| --- | --- | --- | --- | --- | --- | --- |
| 3 | delivery | L4 closed loop | [追加接口系统矩阵](additional-ministry-interfaces/REPORT.md) | 0 | passed | [90项系统证据](additional-ministry-interfaces/run-results.md) |
| 4 | delivery | L4 closed loop | [追加接口系统矩阵](additional-ministry-interfaces/REPORT.md) | 0 | passed | [90项系统证据](additional-ministry-interfaces/run-results.md) |
| 5 | delivery | L4 closed loop | [prod_vul_workorder_5_request](#case-prod_vul_workorder_5_request) | 0 | passed | [output](responses/prod_vul_workorder_5_request.json) |
| 6 | delivery | L4 closed loop | [prod_vul_workorder_6_callback](#case-prod_vul_workorder_6_callback) | 0 | passed | [output](responses/prod_vul_workorder_6_callback.json) |
| 7 | delivery | L4 closed loop | [warning_task_7_request](#case-warning_task_7_request) | 0 | passed | [output](responses/warning_task_7_request.json) |
| 8 | delivery | L4 closed loop | [warning_task_8_callback](#case-warning_task_8_callback) | 0 | passed | [output](responses/warning_task_8_callback.json) |
| 11 | delivery | L4 closed loop | [追加接口系统矩阵](additional-ministry-interfaces/REPORT.md) | 0 | passed | [90项系统证据](additional-ministry-interfaces/run-results.md) |
| 12 | delivery | L4 closed loop | [追加接口系统矩阵](additional-ministry-interfaces/REPORT.md) | 0 | passed | [90项系统证据](additional-ministry-interfaces/run-results.md) |
| 15 | delivery | L3 business evidence | [policy_302](#case-policy_302) | 0 | passed | [output](responses/policy_302.json) |
| 16 | refactor-regression | L2 ACK | [policy_302_interface_16](#case-policy_302_interface_16) | 0 | passed | [output](responses/policy_302_interface_16.json) |
| 17 | delivery | L4 closed loop | [test_data_307_tst_type_1](#case-test_data_307_tst_type_1) | 0 | passed | [90项系统证据](additional-ministry-interfaces/run-results.md) |
| 18 | delivery | L4 closed loop | [test_data_307_tst_type_2](#case-test_data_307_tst_type_2) | 0 | passed | [90项系统证据](additional-ministry-interfaces/run-results.md) |
| 19 | delivery | L4 closed loop | [test_data_307_tst_type_3](#case-test_data_307_tst_type_3) | 0 | passed | [90项系统证据](additional-ministry-interfaces/run-results.md) |
| 20 | refactor-regression | L2 ACK | [test_data_307_tst_type_4](#case-test_data_307_tst_type_4) | 0 | passed | [output](responses/test_data_307_tst_type_4.json) |
| 21 | delivery | L4 closed loop | [test_data_307_tst_type_5](#case-test_data_307_tst_type_5) | 0 | passed | [90项系统证据](additional-ministry-interfaces/run-results.md) |
| 22 | delivery | L4 closed loop | [test_data_307_tst_type_6](#case-test_data_307_tst_type_6) | 0 | passed | [90项系统证据](additional-ministry-interfaces/run-results.md) |
| 23 | refactor-regression | L2 ACK | [device_register_308](#case-device_register_308) | 0 | passed | [output](responses/device_register_308.json) |
| 24 | delivery | L3 business evidence | [device_cmd_309](#case-device_cmd_309) | 0 | passed | [output](responses/device_cmd_309.json) |
| 25 | refactor-regression | L2 ACK | [command_stat_201](#case-command_stat_201) | 0 | passed | [output](responses/command_stat_201.json) |
| 26 | delivery | L4 closed loop | [tas_stat_202](#case-tas_stat_202) | 0 | passed | [90项系统证据](additional-ministry-interfaces/run-results.md) |
| 27 | delivery | L4 closed loop | [sys_vul_stat_203](#case-sys_vul_stat_203) | 0 | passed | [90项系统证据](additional-ministry-interfaces/run-results.md) |
| 28 | refactor-regression | L2 ACK | [platform_register_301](#case-platform_register_301) | 0 | passed | [output](responses/platform_register_301.json) |
| 29 | delivery | L3 business evidence | [platform_event_303](#case-platform_event_303) | 0 | passed | [output](responses/platform_event_303.json) |
| 30 | delivery | L3 business evidence | [platform_status_304](#case-platform_status_304) | 0 | passed | [output](responses/platform_status_304.json) |
| 31 | delivery | L3 business evidence | [platform_log_305](#case-platform_log_305) | 0 | passed | [output](responses/platform_log_305.json) |
| 32 | delivery | L3 business evidence | [platform_file_306](#case-platform_file_306) | 0 | passed | [output](responses/platform_file_306.json) |
| 33 | refactor-regression | L2 ACK | [file_103](#case-file_103) | 0 | passed | [output](responses/file_103.json) |
| 399 | negative | L1 route | [unknown_subtype_399](#case-unknown_subtype_399) | 1 | passed | [output](responses/unknown_subtype_399.json) |

### 测试结论

- mock-suite 最终全量: `373 passed in 34.97s`。
- acceptance-tests 最终全量: `345 passed, 49 skipped in 14.27s`；显式 live integration / PG 项由 managed runner 覆盖。
- vul/backend 最终全量: `1811 passed, 14 skipped, 29 warnings in 479.14s`。
- historical-apifox-replay: 独立 pytest 测试线 `5 passed in 0.06s`，标准库 runner 同步通过；不并入当前 feature 接口矩阵。
- current-feature-system-matrix: 2026-07-17 fresh 运行 `22 passed in 18.15s`，覆盖原10个目标接口，结果10/10；详见[评估报告](current-feature-system-matrix/ACCEPTANCE_REPORT.md)。
- 追加接口系统矩阵: 2026-07-17 fresh 运行 `90 passed in 283.16s`；详见[追加接口报告](additional-ministry-interfaces/REPORT.md)。
- 历史日志系统重放: `7 passed` 解析 + `14 passed` 真实系统；详见[历史运行结果](historical-order-log-replay/run-results.md)。
- 本报告中的 success 用例均由本地 fixture / contract tests 验证到 `statusCode=0`；unknown subtype 399 验证到 `statusCode=1`。

## 详细解释

<a id="case-prod_vul_workorder_5_request"></a>
### 接口5 - `prod_vul_workorder_5_request`

- 协议依据: [基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md](docs/基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md) line 169，摘录: `### 接口5：产品漏洞排查验证/修复验证工单请求`
- 本地影响原因: 当前 feature 交付接口，需要证明产品漏洞工单请求可以进入本地工单闭环。
- mock 输入: [requests/prod_vul_workorder_5_request.json](requests/prod_vul_workorder_5_request.json)
- 输出证据: [responses/prod_vul_workorder_5_request.json](responses/prod_vul_workorder_5_request.json)
- 执行命令: 见 [run-results.md](run-results.md) 三组 pytest 命令。
- 预期 / 实测: `statusCode=0` / passed；结论: 本地模拟测试覆盖通过。

<a id="case-prod_vul_workorder_6_callback"></a>
### 接口6 - `prod_vul_workorder_6_callback`

- 协议依据: [基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md](docs/基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md) line 180，摘录: `### 接口6：产品漏洞排查验证/修复验证工单回传`
- 本地影响原因: 当前 feature 交付接口，需要证明产品漏洞回传可以更新/关闭关联工单。
- mock 输入: [requests/prod_vul_workorder_6_callback.json](requests/prod_vul_workorder_6_callback.json)
- 输出证据: [responses/prod_vul_workorder_6_callback.json](responses/prod_vul_workorder_6_callback.json)
- 执行命令: 见 [run-results.md](run-results.md) 三组 pytest 命令。
- 预期 / 实测: `statusCode=0` / passed；结论: 本地模拟测试覆盖通过。

<a id="case-warning_task_7_request"></a>
### 接口7 - `warning_task_7_request`

- 协议依据: [基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md](docs/基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md) line 191，摘录: `### 接口7：产品漏洞预警任务`
- 本地影响原因: 当前 feature 交付接口，需要证明预警任务请求能入站并形成任务证据。
- mock 输入: [requests/warning_task_7_request.json](requests/warning_task_7_request.json)
- 输出证据: [responses/warning_task_7_request.json](responses/warning_task_7_request.json)
- 执行命令: 见 [run-results.md](run-results.md) 三组 pytest 命令。
- 预期 / 实测: `statusCode=0` / passed；结论: 本地模拟测试覆盖通过。

<a id="case-warning_task_8_callback"></a>
### 接口8 - `warning_task_8_callback`

- 协议依据: [基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md](docs/基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md) line 202，摘录: `### 接口8：预警任务回调`
- 本地影响原因: 当前 feature 交付接口，需要证明预警任务回调能回写任务结果字段。
- mock 输入: [requests/warning_task_8_callback.json](requests/warning_task_8_callback.json)
- 输出证据: [responses/warning_task_8_callback.json](responses/warning_task_8_callback.json)
- 执行命令: 见 [run-results.md](run-results.md) 三组 pytest 命令。
- 预期 / 实测: `statusCode=0` / passed；结论: 本地模拟测试覆盖通过。

<a id="case-policy_302"></a>
### 接口15 - `policy_302`

- 协议依据: [基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md](docs/基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md) line 279，摘录: `### 接口15：部侧发起策略协商`
- 本地影响原因: 当前 feature 交付接口，需要证明 `dataSubType=302` 的策略协商入站、ACK、落库证据仍成立。
- mock 输入: [requests/policy_302.json](requests/policy_302.json)
- 输出证据: [responses/policy_302.json](responses/policy_302.json)
- 执行命令: 见 [run-results.md](run-results.md) 三组 pytest 命令。
- 预期 / 实测: `statusCode=0` / passed；结论: 本地模拟测试覆盖通过。

<a id="case-policy_302_interface_16"></a>
### 接口16 - `policy_302_interface_16`

- 协议依据: [基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md](docs/基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md) line 290，摘录: `### 接口16：下级平台策略协商`
- 本地影响原因: 与接口15共享 `dataSubType=302` 路由，属于共享入口重构影响面，验证到 L2 ACK。
- mock 输入: [requests/policy_302_interface_16.json](requests/policy_302_interface_16.json)
- 输出证据: [responses/policy_302_interface_16.json](responses/policy_302_interface_16.json)
- 执行命令: 见 [run-results.md](run-results.md) 三组 pytest 命令。
- 预期 / 实测: `statusCode=0` / passed；结论: 本地模拟测试覆盖通过。

<a id="case-test_data_307_tst_type_1"></a>
### 接口17 - `test_data_307_tst_type_1`

- 协议依据: [基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md](docs/基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md) line 301，摘录: `### 接口17：测试数据：1-预警资产数据下发`
- 本地影响原因: 当前 feature 交付接口；完整导入闭环由追加接口90项系统矩阵验证，本处 mock case 保留统一路由合同证据。
- mock 输入: [requests/test_data_307_tst_type_1.json](requests/test_data_307_tst_type_1.json)
- 输出证据: [responses/test_data_307_tst_type_1.json](responses/test_data_307_tst_type_1.json)
- 执行命令: 见 [run-results.md](run-results.md) 三组 pytest 命令。
- 预期 / 实测: `statusCode=0` / passed；结论: 本地模拟测试覆盖通过。

<a id="case-test_data_307_tst_type_2"></a>
### 接口18 - `test_data_307_tst_type_2`

- 协议依据: [基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md](docs/基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md) line 312，摘录: `### 接口18：测试数据：2-VPT系统漏洞定级数据下发`
- 本地影响原因: 当前 feature 交付接口；完整导入闭环由追加接口90项系统矩阵验证，本处 mock case 保留统一路由合同证据。
- mock 输入: [requests/test_data_307_tst_type_2.json](requests/test_data_307_tst_type_2.json)
- 输出证据: [responses/test_data_307_tst_type_2.json](responses/test_data_307_tst_type_2.json)
- 执行命令: 见 [run-results.md](run-results.md) 三组 pytest 命令。
- 预期 / 实测: `statusCode=0` / passed；结论: 本地模拟测试覆盖通过。

<a id="case-test_data_307_tst_type_3"></a>
### 接口19 - `test_data_307_tst_type_3`

- 协议依据: [基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md](docs/基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md) line 323，摘录: `### 接口19：测试数据：3-漏管台账日志查询请求`
- 本地影响原因: 当前 feature 交付接口；完整查询导出闭环由追加接口90项系统矩阵验证，本处 mock case 保留统一路由合同证据。
- mock 输入: [requests/test_data_307_tst_type_3.json](requests/test_data_307_tst_type_3.json)
- 输出证据: [responses/test_data_307_tst_type_3.json](responses/test_data_307_tst_type_3.json)
- 执行命令: 见 [run-results.md](run-results.md) 三组 pytest 命令。
- 预期 / 实测: `statusCode=0` / passed；结论: 本地模拟测试覆盖通过。

<a id="case-test_data_307_tst_type_4"></a>
### 接口20 - `test_data_307_tst_type_4`

- 协议依据: [基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md](docs/基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md) line 334，摘录: `### 接口20：测试数据：4-VPT文件下发`
- 本地影响原因: 接口20不在当前交付范围；它与接口17-22共享 `dataSubType=307` 路由，仅作为 L2 ACK 重构回归。
- mock 输入: [requests/test_data_307_tst_type_4.json](requests/test_data_307_tst_type_4.json)
- 输出证据: [responses/test_data_307_tst_type_4.json](responses/test_data_307_tst_type_4.json)
- 执行命令: 见 [run-results.md](run-results.md) 三组 pytest 命令。
- 预期 / 实测: `statusCode=0` / passed；结论: 本地模拟测试覆盖通过。

<a id="case-test_data_307_tst_type_5"></a>
### 接口21 - `test_data_307_tst_type_5`

- 协议依据: [基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md](docs/基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md) line 345，摘录: `### 接口21：测试数据：5-系统漏洞查询`
- 本地影响原因: 当前 feature 交付接口；完整查询导出闭环由追加接口90项系统矩阵验证，本处 mock case 保留统一路由合同证据。
- mock 输入: [requests/test_data_307_tst_type_5.json](requests/test_data_307_tst_type_5.json)
- 输出证据: [responses/test_data_307_tst_type_5.json](responses/test_data_307_tst_type_5.json)
- 执行命令: 见 [run-results.md](run-results.md) 三组 pytest 命令。
- 预期 / 实测: `statusCode=0` / passed；结论: 本地模拟测试覆盖通过。

<a id="case-test_data_307_tst_type_6"></a>
### 接口22 - `test_data_307_tst_type_6`

- 协议依据: [基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md](docs/基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md) line 356，摘录: `### 接口22：测试数据：6-系统漏洞组合查询`
- 本地影响原因: 当前 feature 交付接口；完整查询导出闭环由追加接口90项系统矩阵验证，本处 mock case 保留统一路由合同证据。
- mock 输入: [requests/test_data_307_tst_type_6.json](requests/test_data_307_tst_type_6.json)
- 输出证据: [responses/test_data_307_tst_type_6.json](responses/test_data_307_tst_type_6.json)
- 执行命令: 见 [run-results.md](run-results.md) 三组 pytest 命令。
- 预期 / 实测: `statusCode=0` / passed；结论: 本地模拟测试覆盖通过。

<a id="case-device_register_308"></a>
### 接口23 - `device_register_308`

- 协议依据: [基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md](docs/基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md) line 367，摘录: `### 接口23：平台安全设备注册`
- 本地影响原因: 与设备指令类共享 `dataType=2` 数据传输路由族，纳入重构回归矩阵。
- mock 输入: [requests/device_register_308.json](requests/device_register_308.json)
- 输出证据: [responses/device_register_308.json](responses/device_register_308.json)
- 执行命令: 见 [run-results.md](run-results.md) 三组 pytest 命令。
- 预期 / 实测: `statusCode=0` / passed；结论: 本地模拟测试覆盖通过。

<a id="case-device_cmd_309"></a>
### 接口24 - `device_cmd_309`

- 协议依据: [基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md](docs/基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md) line 378，摘录: `### 接口24：平台安全设备指令注册`
- 本地影响原因: 当前 feature 交付接口，需要证明安全设备指令注册 ACK 和业务证据成立。
- mock 输入: [requests/device_cmd_309.json](requests/device_cmd_309.json)
- 输出证据: [responses/device_cmd_309.json](responses/device_cmd_309.json)
- 执行命令: 见 [run-results.md](run-results.md) 三组 pytest 命令。
- 预期 / 实测: `statusCode=0` / passed；结论: 本地模拟测试覆盖通过。

<a id="case-command_stat_201"></a>
### 接口25 - `command_stat_201`

- 协议依据: [基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md](docs/基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md) line 389，摘录: `### 接口25：指令统计表上报`
- 本地影响原因: 接口25不在当前交付范围；它与接口26/27共享 `dataType=1` 统计路由族，仅作为 L2 ACK 重构回归。
- mock 输入: [requests/command_stat_201.json](requests/command_stat_201.json)
- 输出证据: [responses/command_stat_201.json](responses/command_stat_201.json)
- 执行命令: 见 [run-results.md](run-results.md) 三组 pytest 命令。
- 预期 / 实测: `statusCode=0` / passed；结论: 本地模拟测试覆盖通过。

<a id="case-tas_stat_202"></a>
### 接口26 - `tas_stat_202`

- 协议依据: [基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md](docs/基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md) line 400，摘录: `### 接口26：台账统计表上报`
- 本地影响原因: 当前 feature 交付接口；统计 CRUD、快照、上报和恢复闭环由追加接口90项系统矩阵验证。
- mock 输入: [requests/tas_stat_202.json](requests/tas_stat_202.json)
- 输出证据: [responses/tas_stat_202.json](responses/tas_stat_202.json)
- 执行命令: 见 [run-results.md](run-results.md) 三组 pytest 命令。
- 预期 / 实测: `statusCode=0` / passed；结论: 本地模拟测试覆盖通过。

<a id="case-sys_vul_stat_203"></a>
### 接口27 - `sys_vul_stat_203`

- 协议依据: [基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md](docs/基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md) line 411，摘录: `### 接口27：系统漏洞表上报(常态化上报)`
- 本地影响原因: 当前 feature 交付接口；统计 CRUD、快照、文件顺序、上报和恢复闭环由追加接口90项系统矩阵验证。
- mock 输入: [requests/sys_vul_stat_203.json](requests/sys_vul_stat_203.json)
- 输出证据: [responses/sys_vul_stat_203.json](responses/sys_vul_stat_203.json)
- 执行命令: 见 [run-results.md](run-results.md) 三组 pytest 命令。
- 预期 / 实测: `statusCode=0` / passed；结论: 本地模拟测试覆盖通过。

<a id="case-platform_register_301"></a>
### 接口28 - `platform_register_301`

- 协议依据: [基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md](docs/基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md) line 422，摘录: `### 接口28：下级平台注册`
- 本地影响原因: `dataType=2` 数据传输路由族受统一入口重构影响，纳入 L2 ACK 回归。
- mock 输入: [requests/platform_register_301.json](requests/platform_register_301.json)
- 输出证据: [responses/platform_register_301.json](responses/platform_register_301.json)
- 执行命令: 见 [run-results.md](run-results.md) 三组 pytest 命令。
- 预期 / 实测: `statusCode=0` / passed；结论: 本地模拟测试覆盖通过。

<a id="case-platform_event_303"></a>
### 接口29 - `platform_event_303`

- 协议依据: [基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md](docs/基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md) line 433，摘录: `### 接口29：下级平台事件上报`
- 本地影响原因: 当前 feature 交付接口，需要证明事件上报 ACK 和业务证据成立。
- mock 输入: [requests/platform_event_303.json](requests/platform_event_303.json)
- 输出证据: [responses/platform_event_303.json](responses/platform_event_303.json)
- 执行命令: 见 [run-results.md](run-results.md) 三组 pytest 命令。
- 预期 / 实测: `statusCode=0` / passed；结论: 本地模拟测试覆盖通过。

<a id="case-platform_status_304"></a>
### 接口30 - `platform_status_304`

- 协议依据: [基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md](docs/基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md) line 444，摘录: `### 接口30：下级平台状态消息上报`
- 本地影响原因: 当前 feature 交付接口，需要证明状态消息上报 ACK 和业务证据成立。
- mock 输入: [requests/platform_status_304.json](requests/platform_status_304.json)
- 输出证据: [responses/platform_status_304.json](responses/platform_status_304.json)
- 执行命令: 见 [run-results.md](run-results.md) 三组 pytest 命令。
- 预期 / 实测: `statusCode=0` / passed；结论: 本地模拟测试覆盖通过。

<a id="case-platform_log_305"></a>
### 接口31 - `platform_log_305`

- 协议依据: [基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md](docs/基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md) line 455，摘录: `### 接口31：下级平台日志上报`
- 本地影响原因: 当前 feature 交付接口，需要证明日志上报 ACK 和业务证据成立。
- mock 输入: [requests/platform_log_305.json](requests/platform_log_305.json)
- 输出证据: [responses/platform_log_305.json](responses/platform_log_305.json)
- 执行命令: 见 [run-results.md](run-results.md) 三组 pytest 命令。
- 预期 / 实测: `statusCode=0` / passed；结论: 本地模拟测试覆盖通过。

<a id="case-platform_file_306"></a>
### 接口32 - `platform_file_306`

- 协议依据: [基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md](docs/基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md) line 514，摘录: `### 接口32：下级平台文件上传`
- 本地影响原因: 当前 feature 交付接口，需要证明文件元数据上报 ACK 和文件关联证据成立。
- mock 输入: [requests/platform_file_306.json](requests/platform_file_306.json)
- 输出证据: [responses/platform_file_306.json](responses/platform_file_306.json)
- 执行命令: 见 [run-results.md](run-results.md) 三组 pytest 命令。
- 预期 / 实测: `statusCode=0` / passed；结论: 本地模拟测试覆盖通过。

<a id="case-file_103"></a>
### 接口33 - `file_103`

- 协议依据: [基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md](docs/基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md) line 525，摘录: `### 接口33：文件传输通道`
- 本地影响原因: `/api/ministry/file` 文件通道与统一网关、加密 ACK、文件 service 相关，纳入 L2 ACK 回归。
- mock 输入: [requests/file_103.json](requests/file_103.json)
- 输出证据: [responses/file_103.json](responses/file_103.json)
- 执行命令: 见 [run-results.md](run-results.md) 三组 pytest 命令。
- 预期 / 实测: `statusCode=0` / passed；结论: 本地模拟测试覆盖通过。

<a id="case-unknown_subtype_399"></a>
### unknown subtype 399 - `unknown_subtype_399`

- 协议依据: [基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md](docs/基础电信企业安全漏洞管理平台接口示例2025-V2.2.parsed.md) line 623，摘录: `### orderID（解释性、规范性问题）`
- 本地影响原因: 未知 subtype 必须显式失败，防止重构后被 fallback handler 误接收。
- mock 输入: [requests/unknown_subtype_399.json](requests/unknown_subtype_399.json)
- 输出证据: [responses/unknown_subtype_399.json](responses/unknown_subtype_399.json)
- 执行命令: 见 [run-results.md](run-results.md) 三组 pytest 命令。
- 预期 / 实测: `statusCode=1` / passed；结论: 本地负向路由保护覆盖通过。
