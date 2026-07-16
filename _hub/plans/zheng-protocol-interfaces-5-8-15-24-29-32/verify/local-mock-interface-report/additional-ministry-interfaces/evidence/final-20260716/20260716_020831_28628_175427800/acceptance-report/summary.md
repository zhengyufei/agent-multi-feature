# 验收运行报告

- **started**: 20260716_020902
- **suite**: additional-ministry-system-matrix
- **select**: 
- **run_id**: 20260716_020831_28628_175427800
- **isolation**: shared database with run-specific order sequences and ACCEPT-* business identifiers; no broad cleanup is performed
- **env**: local
- **backend_base_url**: http://127.0.0.1:49692
- **mock_base_url**: http://127.0.0.1:49693
- **exitstatus**: 1

**结果：failed 25 / passed 62**

| 结果 | 用例 | 耗时(s) | 说明 |
| --- | --- | ---: | --- |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_case_generator_covers_all_additional_interfaces` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_every_case_retains_request_response_database_and_retry_evidence` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_test_data_database_assertions_use_real_interaction_evidence_columns` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_case_generator_uses_runner_specific_org_code` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_202_203_are_not_kept_in_legacy_inbound_receive_cases` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_type_6_query_request_does_not_embed_its_later_export_files` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_interface_3_4_pairs_cover_work_order_frontend_loop[31-41]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_interface_3_4_pairs_cover_work_order_frontend_loop[32-42]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_interface_3_4_pairs_cover_work_order_frontend_loop[33-43]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_interface_3_4_pairs_cover_work_order_frontend_loop[34-44]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_interface_4_completion_uses_protocol_all_success_result` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_interface_3_uses_complete_three_group_vulnerability_range[31]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_interface_3_uses_complete_three_group_vulnerability_range[32]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_interface_3_uses_complete_three_group_vulnerability_range[33]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_interface_3_uses_complete_three_group_vulnerability_range[34]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_interface_3_4_seed_uses_supported_sys_vulnerability_resource_type` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_interface_3_4_seed_uses_http_crud_without_creating_ledger` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_interface_3_uses_protocol_disposal_method_code[31-1020]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_interface_3_uses_protocol_disposal_method_code[32-1026]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_interface_3_uses_protocol_disposal_method_code[33-1050]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_interface_3_uses_protocol_disposal_method_code[34-1060]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_interface_3_uses_subtype_specific_target_statuses[31-expected_targets0]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_interface_3_uses_subtype_specific_target_statuses[32-expected_targets1]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_interface_3_uses_subtype_specific_target_statuses[33-expected_targets2]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_interface_3_uses_subtype_specific_target_statuses[34-expected_targets3]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_upload_task_cases_cover_crud_report_and_file_order[11-104-6]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_upload_task_cases_cover_crud_report_and_file_order[12-105-8]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_delayed_import_cases_cover_both_arrival_orders_failure_and_retry[17-1-svc_types0]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_delayed_import_cases_cover_both_arrival_orders_failure_and_retry[18-2-svc_types1]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_query_cases_ack_before_background_export[19-3-svc_types0]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_query_cases_ack_before_background_export[21-5-svc_types1]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_query_cases_ack_before_background_export[22-6-svc_types2]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_query_cases_declare_complete_deterministic_ack_file_data[19-3-expected_members0]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_query_cases_declare_complete_deterministic_ack_file_data[21-5-expected_members1]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_query_cases_declare_complete_deterministic_ack_file_data[22-6-expected_members2]` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_protocol_literal_for_query_exports_does_not_depend_on_shared_constant` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_interface_22_detailed_mapping_always_contains_log_support_file` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_additional_case_generator_reuses_shared_strict_validator` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_interface_26_27_crud_ctx_matrix_and_prerequisite_order` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_outbound_failure_matrix_marks_only_protocol_applicable_failures` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_environment_gates_are_runtime_switches_not_fixed_skips` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_response_assertion_rejects_real_business_failure` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_response_subset_allows_protocol_generated_fields_but_rejects_business_mismatch` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_database_assertion_rejects_duplicate_business_rows` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_database_assertion_requires_only_explicit_evidence_fields` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_retry_assertion_requires_same_row_and_new_attempt_cycle` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_file_order_assertion_rejects_business_before_file` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_bounded_poll_observes_async_terminal_state_without_assuming_sync_completion` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_bounded_poll_times_out_with_last_observation` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_system_matrix_material_is_complete_and_recorder_redacts_secrets` | 0.1 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_platform_code_reservation_skips_concurrent_collision_without_update` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_platform_cleanup_preserves_external_public_key_update_and_reports` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_platform_context_preserves_external_update_during_exception` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_platform_cleanup_treats_externally_removed_row_as_clean` | 0.0 |  |
| PASS passed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_additional_ministry_local_schema_is_ready` | 2.3 |  |
| PASS passed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_inbound_request_response_database_and_idempotency[3]` | 2.5 |  |
| FAIL failed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_inbound_request_response_database_and_idempotency[19]` | 0.3 | l, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, 2, nu |
| FAIL failed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_inbound_request_response_database_and_idempotency[21]` | 0.2 | l, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, 2, nu |
| FAIL failed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_inbound_request_response_database_and_idempotency[22]` | 0.2 | l, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, 2, nu |
| PASS passed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_file_backed_test_data_real_multipart_both_arrival_orders_and_retry[17-False]` | 2.6 |  |
| PASS passed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_file_backed_test_data_real_multipart_both_arrival_orders_and_retry[17-True]` | 3.2 |  |
| PASS passed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_file_backed_test_data_real_multipart_both_arrival_orders_and_retry[18-False]` | 2.0 |  |
| PASS passed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_file_backed_test_data_real_multipart_both_arrival_orders_and_retry[18-True]` | 3.4 |  |
| PASS passed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_completed_invalid_business_file_is_replaced_then_automatically_reimported[17]` | 2.1 |  |
| PASS passed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_completed_invalid_business_file_is_replaced_then_automatically_reimported[18]` | 2.5 |  |
| FAIL failed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_test_data_retry_updates_same_database_row[19]` | 0.2 | l, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, 2, nu |
| FAIL failed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_test_data_retry_updates_same_database_row[21]` | 0.2 | l, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, 2, nu |
| FAIL failed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_test_data_retry_updates_same_database_row[22]` | 0.2 | l, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, 2, nu |
| FAIL failed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_work_order_crud_failed_attempt_report_and_idempotency[31]` | 2.2 | sponse(response, *, expected_code: int = 200): >       assert response.status_code == 200, response.text E       AssertionError: {"code":503,"msg":"先生成设备信息！","data":{"order_id":"1-41-86601782393402645 |
| FAIL failed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_work_order_crud_failed_attempt_report_and_idempotency[32]` | 2.4 | sponse(response, *, expected_code: int = 200): >       assert response.status_code == 200, response.text E       AssertionError: {"code":503,"msg":"先生成设备信息！","data":{"order_id":"1-42-72254092010151743 |
| FAIL failed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_work_order_crud_failed_attempt_report_and_idempotency[33]` | 2.2 | sponse(response, *, expected_code: int = 200): >       assert response.status_code == 200, response.text E       AssertionError: {"code":503,"msg":"先生成设备信息！","data":{"order_id":"1-43-18520362478440338 |
| FAIL failed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_work_order_crud_failed_attempt_report_and_idempotency[34]` | 2.2 | sponse(response, *, expected_code: int = 200): >       assert response.status_code == 200, response.text E       AssertionError: {"code":503,"msg":"先生成设备信息！","data":{"order_id":"1-44-24624418926090828 |
| FAIL failed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_upload_task_crud_source_file_business_and_database_closure[11-104-product-vul-product-vul]` | 2.4 | 104-0732660162715848704","url":"http://127.0.0.1:49693/ministry/receive"},"requestSent":false},"file_names":[],"oss_result":null,"sent":false,"retryable":true,"failure_stage":"token","evidence":null}, |
| FAIL failed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_upload_task_crud_source_file_business_and_database_closure[12-105-pwd-dict-pwd-dict]` | 1.4 | 105-0732660173138694144","url":"http://127.0.0.1:49693/ministry/receive"},"requestSent":false},"file_names":[],"oss_result":null,"sent":false,"retryable":true,"failure_stage":"token","evidence":null}, |
| FAIL failed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_statistics_crud_report_ctx_file_order_and_database_closure[26-0-False]` | 0.3 | Oz4="},"response":{},"transportEvidence":{"phase":"local_processing"}}},"attemptCount":1,"currentStage":null,"stageStartedAt":"2026-07-16T02:09:59.166209","leaseUntil":null,"reportTime":null,"updateTi |
| FAIL failed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_statistics_crud_report_ctx_file_order_and_database_closure[27-0-False]` | 0.8 | pA=="},"response":{},"transportEvidence":{"phase":"local_processing"}}},"attemptCount":1,"currentStage":null,"stageStartedAt":"2026-07-16T02:10:00.106748","leaseUntil":null,"reportTime":null,"updateTi |
| FAIL failed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_statistics_crud_report_ctx_file_order_and_database_closure[27-1-False]` | 1.0 | HA=="},"response":{},"transportEvidence":{"phase":"local_processing"}}},"attemptCount":1,"currentStage":null,"stageStartedAt":"2026-07-16T02:10:01.208002","leaseUntil":null,"reportTime":null,"updateTi |
| FAIL failed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_statistics_crud_report_ctx_file_order_and_database_closure[27-2-True]` | 2.2 | l6E="},"response":{},"transportEvidence":{"phase":"local_processing"}}},"attemptCount":1,"currentStage":null,"stageStartedAt":"2026-07-16T02:10:03.550969","leaseUntil":null,"reportTime":null,"updateTi |
| FAIL failed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_statistics_crud_report_ctx_file_order_and_database_closure[27-5-True]` | 1.7 | qQ=="},"response":{},"transportEvidence":{"phase":"local_processing"}}},"attemptCount":1,"currentStage":null,"stageStartedAt":"2026-07-16T02:10:05.281997","leaseUntil":null,"reportTime":null,"updateTi |
| FAIL failed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_statistics_crud_report_ctx_file_order_and_database_closure[27-6-True]` | 0.5 | th code {result.returncode}\nstdout:\n{stdout}\nstderr:\n{stderr}") E           AssertionError: psql failed with code 1 E           stdout: E            E           stderr: E           ERROR:  relatio |
| FAIL failed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_interface_27_prerequisite_and_file_failures_recover_without_duplicate_success_upload[interface11_failure-expected_failed_events0]` | 0.2 | ommon: >           raise AssertionError(                 "product_vulnerability schema lacks ORM/DDL common columns: "                 f"{', '.join(missing_common)}"             ) E           Assertio |
| FAIL failed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_interface_27_prerequisite_and_file_failures_recover_without_duplicate_success_upload[file_failed-expected_failed_events1]` | 0.2 | ommon: >           raise AssertionError(                 "product_vulnerability schema lacks ORM/DDL common columns: "                 f"{', '.join(missing_common)}"             ) E           Assertio |
| FAIL failed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_outbound_frontend_resources_are_live[/api/work-orders]` | 0.0 |  \nWHERE work_order.order_sub_type IN ($1::INTEGER, $2::INTEGER, $3::INTEGER, $4::INTEGER, $5::INTEGER, $6::INTEGER)]\n[parameters: (11, 12, 32, 33, 34, 31)]\n(Background on this error at: https://sql |
| FAIL failed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_outbound_frontend_resources_are_live[/api/tasks?order_sub_type=104]` | 0.1 | not exist\n[SQL: SELECT count(task.id) AS count_1 \nFROM task \nWHERE task.is_deleted IS false AND task.order_sub_type = $1::VARCHAR]\n[parameters: ('104',)]\n(Background on this error at: https://sql |
| FAIL failed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_outbound_frontend_resources_are_live[/api/tasks?order_sub_type=105]` | 0.0 | not exist\n[SQL: SELECT count(task.id) AS count_1 \nFROM task \nWHERE task.is_deleted IS false AND task.order_sub_type = $1::VARCHAR]\n[parameters: ('105',)]\n(Background on this error at: https://sql |
| FAIL failed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_outbound_frontend_resources_are_live[/api/miit-report/statistics?interface_no=26]` | 0.1 |  tas_statistics.id DESC \n LIMIT $1::INTEGER OFFSET $2::INTEGER]\n[parameters: (51, 0, 'failed', 'draft', 'completed', 'reporting', 'rejected', 'uncertain')]\n(Background on this error at: https://sql |
| FAIL failed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_outbound_frontend_resources_are_live[/api/miit-report/statistics?interface_no=27]` | 0.0 | _vul_statistics.id DESC \n LIMIT $1::INTEGER OFFSET $2::INTEGER]\n[parameters: (51, 0, 'failed', 'draft', 'completed', 'reporting', 'rejected', 'uncertain')]\n(Background on this error at: https://sql |

证据目录：`cases/<用例>/`；机器可读结果：`manifest.json`。