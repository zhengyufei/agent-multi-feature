# 本地接口模拟测试报告实施计划

> 执行方式：按 superpowers 执行计划 / 测试驱动 / 验证前置流程推进。本文是本次本地自证交付件的计划和完成记录。

## 目标

在运维暂未上线 feature 的情况下，产出一份可复现的本地 mock 接口测试报告，证明：

- 当前 feature 交付接口 5/6、7/8、15、24、29、30、31、32 在本地 contract / fixture / acceptance 层可验证。
- 本 feature 中共享部侧入口、路由、ACK、文件通道等重构可能影响的接口也被纳入回归自证。
- 报告不夸大结论：delivery 接口说明交付覆盖，refactor-regression 接口只说明本地路由/ACK/contract 覆盖。

## 范围

| 范围 | 接口 | 说明 |
| --- | --- | --- |
| 当前 feature delivery | 5、6、7、8、15、24、29、30、31、32 | 本 feature 需要交付的接口能力。 |
| 共享入口重构回归 | 16、17-22、23、25、26、27、28、33 | 与统一入口、路由族、ACK、文件通道相关，需本地回归自证。 |
| 负向保护 | unknown subtype 399 | 验证未知 subtype 不被 fallback 误接收。 |

## 覆盖等级

| 等级 | 含义 |
| --- | --- |
| L1 route | mock 到达正确入口/路由族，或明确失败。 |
| L2 ACK | 响应信封、`statusCode/statusText/rspMsgCnt`、加密响应头满足本地 contract。 |
| L3 business evidence | 有持久化、状态更新、审计、文件元数据或文件关联证据。 |
| L4 closed loop | 请求 + 回调 + 最终状态变化都有覆盖。 |

## 文件计划

- 已修改：`features/zheng-protocol-interfaces-5-8-15-24-29-32/cheng-mock-suite/fixtures/receive/*.json`
- 已修改：`features/zheng-protocol-interfaces-5-8-15-24-29-32/cheng-mock-suite/fixtures/protocol_ministry_platform/manifest.json`
- 已修改：`features/zheng-protocol-interfaces-5-8-15-24-29-32/cheng-mock-suite/tests/test_fixtures.py`
- 已修改：`features/zheng-protocol-interfaces-5-8-15-24-29-32/cheng-mock-suite/tests/test_protocol_ministry_platform_manifest.py`
- 未修改：`features/zheng-protocol-interfaces-5-8-15-24-29-32/cheng-mock-suite/tests/test_protocol_refactor_runner.py`，现有 fixture / manifest tests 已覆盖本次矩阵，无需新增 runner 入口。
- 已修改：`features/zheng-protocol-interfaces-5-8-15-24-29-32/cheng-acceptance-tests/tests/common/ministry/cases.py`
- 已修改：`features/zheng-protocol-interfaces-5-8-15-24-29-32/cheng-acceptance-tests/tests/blackbox/ministry/test_receive_contract.py`
- 已新增：`features/zheng-protocol-interfaces-5-8-15-24-29-32/cheng-acceptance-tests/tests/blackbox/ministry/test_local_mock_report_scope.py`
- 已修改：`features/zheng-protocol-interfaces-5-8-15-24-29-32/vul/backend/tests/ministry_contract_templates.py`
- 已修改：`features/zheng-protocol-interfaces-5-8-15-24-29-32/vul/backend/tests/test_ministry_contract_templates.py`
- 已新增：`_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/local-mock-interface-report/REPORT.md`
- 已新增：`_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/local-mock-interface-report/requests/*.json`
- 已新增：`_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/local-mock-interface-report/responses/*.json`
- 已新增：`_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/local-mock-interface-report/run-results.md`

## Task 1：Mock Fixture Matrix

- [x] 新增 refactor-regression mock fixtures：
  - `policy_302_interface_16.json`
  - `test_data_307_tst_type_2.json`
  - `test_data_307_tst_type_3.json`
  - `test_data_307_tst_type_4.json`
  - `test_data_307_tst_type_5.json`
  - `test_data_307_tst_type_6.json`
  - `device_register_308.json`
  - `command_stat_201.json`
  - `tas_stat_202.json`
  - `sys_vul_stat_203.json`
  - `platform_register_301.json`
- [x] 更新 `manifest.json`，让 `send_to_backend.fixture_cases` 覆盖所有被测接口 5-33，并用 `regression_send_cases` 区分重构回归用例。
- [x] 增加 fixture/manifest tests，校验 delivery、refactor-regression、`dataSubType=301-309`、`dataType=1/dataSubType=201-203`、文件通道 33、unknown subtype 399。
- [x] 运行 mock-suite 相关测试，并在最终全量中通过。

## Task 2：Acceptance Scope Tests

- [x] 扩展 `RECEIVE_CASES`，每个用例带 `interface_no`、`coverage_scope`、`coverage_level`、`protocol_source`、`expected_status_code`。
- [x] 新增 `test_local_mock_report_scope.py`，校验 delivery 和 refactor-regression 范围拆分、协议来源、mock 输入、文件通道 33。
- [x] 更新 `test_receive_contract.py`，避免旧的精确集合断言误伤新增回归矩阵。
- [x] 运行 acceptance tests，并在最终全量中通过。

## Task 3：Backend Contract Matrix

- [x] 扩展 `ministry_contract_templates.py`，补充接口 16、17-22、23、25、26、27、28 的 contract cases。
- [x] 新增 coverage scope / level 字段，区分 delivery 和 refactor-regression。
- [x] 新增 backend contract tests，校验路由族、307 的 `tstType=1..6`、文件通道 33、unknown subtype 399。
- [x] 运行 backend focused tests，并通过。

## Task 4：Delivery Report and Evidence

- [x] 创建 `REPORT.md`，包含 `简说` 和 `详细解释` 两大部分。
- [x] `简说` 包含影响矩阵：接口、范围、等级、mock case、预期状态、实测状态、证据链接。
- [x] `详细解释` 每个 mock case 一个小节，包含协议依据、影响原因、mock 输入、执行命令、预期结果、实测结果、输出证据和结论。
- [x] 生成 24 个 request JSON 和 24 个 response JSON。
- [x] 创建 `run-results.md`，记录 exact commands、结果和 review 结论。

## Task 5：Review and Verification

- [x] 静态 review：新增/修改范围未发现 Unicode escape runtime string、旧式字符串格式化、待处理标记。
- [x] mock-suite 全量：`57 passed in 22.44s`。
- [x] acceptance-tests 全量：`62 passed, 4 skipped in 0.29s`，跳过项为显式 live integration / PG 环境用例。
- [x] backend focused：`260 passed, 2 warnings in 2.45s`，warning 为依赖栈中的 SQLModel/Pydantic deprecation。
- [x] review / verification notes 已写入 `verify/local-mock-interface-report/run-results.md`。
