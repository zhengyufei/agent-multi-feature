# 验收运行报告

- **started**: 20260709_205920
- **suite**: (direct pytest)
- **select**: 
- **env**: local
- **backend_base_url**: http://127.0.0.1:8000
- **mock_base_url**: http://127.0.0.1:18080
- **exitstatus**: 0

**结果：passed 70 / skipped 1**

| 结果 | 用例 | 耗时(s) | 说明 |
| --- | --- | ---: | --- |
| PASS passed | `tests/blackbox/device_management/test_live_frontend_api.py::test_device_management_rejects_missing_token` | 0.0 |  |
| PASS passed | `tests/blackbox/device_management/test_live_frontend_api.py::test_device_management_frontend_registration_policy_monitor_flow` | 0.2 |  |
| PASS passed | `tests/blackbox/device_management/test_live_frontend_api.py::test_device_management_frontend_event_and_file_boundaries` | 0.7 |  |
| PASS passed | `tests/blackbox/ministry/test_file_contract.py::test_file_case_metadata_matches_file_entry_contract` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_file_contract.py::test_file_response_header_contract_is_named` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_file_contract.py::test_file_integration_request_builder_uses_multipart_file_chunk` | 0.0 |  |
| SKIP skipped | `tests/blackbox/ministry/test_file_contract.py::test_file_entrypoint_real_backend_integration` | 0.0 | Skipped: integration: set CHENG_ACCEPT_FILE_REQ_MSG_CNT and CHENG_ACCEPT_X_ENC_* real encrypted file fixtures |
| PASS passed | `tests/blackbox/ministry/test_local_mock_report_scope.py::test_local_mock_report_scope_splits_delivery_and_refactor_regression_cases` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_local_mock_report_scope.py::test_local_mock_report_cases_have_report_metadata[command_stat_201-case0]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_local_mock_report_scope.py::test_local_mock_report_cases_have_report_metadata[device_cmd_309-case1]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_local_mock_report_scope.py::test_local_mock_report_cases_have_report_metadata[device_register_308-case2]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_local_mock_report_scope.py::test_local_mock_report_cases_have_report_metadata[platform_event_303-case3]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_local_mock_report_scope.py::test_local_mock_report_cases_have_report_metadata[platform_file_306-case4]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_local_mock_report_scope.py::test_local_mock_report_cases_have_report_metadata[platform_log_305-case5]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_local_mock_report_scope.py::test_local_mock_report_cases_have_report_metadata[platform_register_301-case6]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_local_mock_report_scope.py::test_local_mock_report_cases_have_report_metadata[platform_status_304-case7]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_local_mock_report_scope.py::test_local_mock_report_cases_have_report_metadata[policy_302-case8]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_local_mock_report_scope.py::test_local_mock_report_cases_have_report_metadata[policy_302_interface_16-case9]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_local_mock_report_scope.py::test_local_mock_report_cases_have_report_metadata[prod_vul_workorder_5_request-case10]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_local_mock_report_scope.py::test_local_mock_report_cases_have_report_metadata[prod_vul_workorder_6_callback-case11]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_local_mock_report_scope.py::test_local_mock_report_cases_have_report_metadata[sys_vul_stat_203-case12]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_local_mock_report_scope.py::test_local_mock_report_cases_have_report_metadata[tas_stat_202-case13]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_local_mock_report_scope.py::test_local_mock_report_cases_have_report_metadata[test_data_307_tst_type_1-case14]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_local_mock_report_scope.py::test_local_mock_report_cases_have_report_metadata[test_data_307_tst_type_2-case15]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_local_mock_report_scope.py::test_local_mock_report_cases_have_report_metadata[test_data_307_tst_type_3-case16]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_local_mock_report_scope.py::test_local_mock_report_cases_have_report_metadata[test_data_307_tst_type_4-case17]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_local_mock_report_scope.py::test_local_mock_report_cases_have_report_metadata[test_data_307_tst_type_5-case18]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_local_mock_report_scope.py::test_local_mock_report_cases_have_report_metadata[test_data_307_tst_type_6-case19]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_local_mock_report_scope.py::test_local_mock_report_cases_have_report_metadata[unknown_subtype_399-case20]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_local_mock_report_scope.py::test_local_mock_report_cases_have_report_metadata[warning_task_7_request-case21]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_local_mock_report_scope.py::test_local_mock_report_cases_have_report_metadata[warning_task_8_callback-case22]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_local_mock_report_scope.py::test_local_mock_report_test_data_cases_cover_tst_type_1_to_6` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_local_mock_report_scope.py::test_local_mock_report_file_case_has_protocol_source_metadata` | 0.0 |  |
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
| PASS passed | `tests/blackbox/ministry/test_receive_contract.py::test_receive_response_header_contract_is_named` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_receive_contract.py::test_receive_integration_request_builder_uses_plain_debug_envelope` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_receive_contract.py::test_receive_integration_response_contract_rejects_business_error_ack` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_receive_contract.py::test_receive_entrypoint_real_backend_integration` | 0.1 |  |
| PASS passed | `tests/blackbox/ministry/test_semantic_compare.py::test_mock_manifest_builds_plain_receive_body` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_semantic_compare.py::test_normalize_backend_call_keeps_only_stable_response_fields` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_semantic_compare.py::test_compare_reports_marks_expected_fix_and_regression` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_semantic_compare.py::test_render_probe_markdown_includes_case_rows` | 0.0 |  |
| PASS passed | `tests/smoke/ministry/test_entrypoints.py::test_local_env_exposes_ministry_clients` | 0.0 |  |
| PASS passed | `tests/smoke/ministry/test_entrypoints.py::test_ministry_entrypoint_paths_are_documented` | 0.0 |  |
| PASS passed | `tests/smoke/ministry/test_evidence_recorder.py::test_evidence_recorder_bounds_case_dir_and_avoids_double_json_suffix` | 0.0 |  |
| PASS passed | `tests/whitebox/ministry/test_pg_placeholders.py::test_receive_raw_message_idempotency_is_enforced` | 0.7 |  |
| PASS passed | `tests/whitebox/ministry/test_pg_placeholders.py::test_file_receipt_audit_metadata_is_order_scoped_and_rollback_safe` | 0.3 |  |

证据目录：`cases/<用例>/`；机器可读结果：`manifest.json`。