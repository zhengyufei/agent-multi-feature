# 验收运行报告

- **started**: 20260710_181417
- **suite**: (direct pytest)
- **select**:
- **env**: local
- **backend_base_url**: http://127.0.0.1:8000
- **mock_base_url**: http://127.0.0.1:18080
- **exitstatus**: 0

**结果：passed 47**

| 结果 | 用例 | 耗时(s) | 说明 |
| --- | --- | ---: | --- |
| PASS passed | `tests/blackbox/ministry/test_receive_contract.py::test_receive_case_metadata_matches_outer_contract[command_stat_201-case0]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_receive_contract.py::test_receive_case_metadata_matches_outer_contract[device_cmd_309-case1]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_receive_contract.py::test_receive_case_metadata_matches_outer_contract[device_register_308-case2]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_receive_contract.py::test_receive_case_metadata_matches_outer_contract[platform_event_303-case3]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_receive_contract.py::test_receive_case_metadata_matches_outer_contract[platform_file_306-case4]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_receive_contract.py::test_receive_case_metadata_matches_outer_contract[platform_log_305-case5]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_receive_contract.py::test_receive_case_metadata_matches_outer_contract[platform_register_301-case6]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_receive_contract.py::test_receive_case_metadata_matches_outer_contract[platform_status_304-case7]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_receive_contract.py::test_receive_case_metadata_matches_outer_contract[policy_302-case8]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_receive_contract.py::test_receive_case_metadata_matches_outer_contract[policy_302_interface_16-case9]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_receive_contract.py::test_receive_case_metadata_matches_outer_contract[prod_vul_workorder_5_request-case10]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_receive_contract.py::test_receive_case_metadata_matches_outer_contract[prod_vul_workorder_6_callback-case11]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_receive_contract.py::test_receive_case_metadata_matches_outer_contract[sys_vul_stat_203-case12]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_receive_contract.py::test_receive_case_metadata_matches_outer_contract[tas_stat_202-case13]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_receive_contract.py::test_receive_case_metadata_matches_outer_contract[test_data_307_tst_type_1-case14]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_receive_contract.py::test_receive_case_metadata_matches_outer_contract[test_data_307_tst_type_2-case15]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_receive_contract.py::test_receive_case_metadata_matches_outer_contract[test_data_307_tst_type_3-case16]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_receive_contract.py::test_receive_case_metadata_matches_outer_contract[test_data_307_tst_type_4-case17]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_receive_contract.py::test_receive_case_metadata_matches_outer_contract[test_data_307_tst_type_5-case18]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_receive_contract.py::test_receive_case_metadata_matches_outer_contract[test_data_307_tst_type_6-case19]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_receive_contract.py::test_receive_case_metadata_matches_outer_contract[unknown_subtype_399-case20]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_receive_contract.py::test_receive_case_metadata_matches_outer_contract[warning_task_7_request-case21]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_receive_contract.py::test_receive_case_metadata_matches_outer_contract[warning_task_8_callback-case22]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_receive_contract.py::test_receive_case_set_covers_ministry_routing_examples` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_receive_contract.py::test_test_data_307_cases_cover_all_tst_types` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_receive_contract.py::test_receive_request_run_id_preserves_protocol_order_id_shape` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_receive_contract.py::test_receive_request_run_id_keeps_cases_unique` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_receive_contract.py::test_receive_response_header_contract_is_named` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_receive_contract.py::test_receive_integration_request_builder_uses_plain_debug_envelope` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_receive_contract.py::test_receive_live_integration_cases_include_307_smoke` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_receive_contract.py::test_receive_integration_response_contract_rejects_business_error_ack` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_receive_contract.py::test_receive_307_persistence_contract_rejects_inner_business_failure` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_receive_contract.py::test_receive_307_persistence_contract_accepts_truthful_query_unavailable_failure` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_receive_contract.py::test_receive_307_persistence_contract_requires_completed_file_transfer_link` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_receive_contract.py::test_receive_entrypoint_real_backend_integration[policy_302]` | 0.4 |  |
| PASS passed | `tests/blackbox/ministry/test_receive_contract.py::test_receive_entrypoint_real_backend_integration[test_data_307_tst_type_1]` | 0.1 |  |
| PASS passed | `tests/blackbox/ministry/test_receive_contract.py::test_receive_entrypoint_real_backend_integration[test_data_307_tst_type_2]` | 0.1 |  |
| PASS passed | `tests/blackbox/ministry/test_receive_contract.py::test_receive_entrypoint_real_backend_integration[test_data_307_tst_type_3]` | 0.1 |  |
| PASS passed | `tests/blackbox/ministry/test_receive_contract.py::test_receive_entrypoint_real_backend_integration[test_data_307_tst_type_4]` | 0.1 |  |
| PASS passed | `tests/blackbox/ministry/test_receive_contract.py::test_receive_entrypoint_real_backend_integration[test_data_307_tst_type_5]` | 0.1 |  |
| PASS passed | `tests/blackbox/ministry/test_receive_contract.py::test_receive_entrypoint_real_backend_integration[test_data_307_tst_type_6]` | 0.1 |  |
| PASS passed | `tests/blackbox/ministry/test_receive_contract.py::test_receive_entrypoint_real_backend_307_business_integration[test_data_307_tst_type_1]` | 0.4 |  |
| PASS passed | `tests/blackbox/ministry/test_receive_contract.py::test_receive_entrypoint_real_backend_307_business_integration[test_data_307_tst_type_2]` | 0.5 |  |
| PASS passed | `tests/blackbox/ministry/test_receive_contract.py::test_receive_entrypoint_real_backend_307_business_integration[test_data_307_tst_type_3]` | 0.3 |  |
| PASS passed | `tests/blackbox/ministry/test_receive_contract.py::test_receive_entrypoint_real_backend_307_business_integration[test_data_307_tst_type_4]` | 0.4 |  |
| PASS passed | `tests/blackbox/ministry/test_receive_contract.py::test_receive_entrypoint_real_backend_307_business_integration[test_data_307_tst_type_5]` | 0.3 |  |
| PASS passed | `tests/blackbox/ministry/test_receive_contract.py::test_receive_entrypoint_real_backend_307_business_integration[test_data_307_tst_type_6]` | 0.3 |  |

证据目录：`cases/<用例>/`；机器可读结果：`manifest.json`。
