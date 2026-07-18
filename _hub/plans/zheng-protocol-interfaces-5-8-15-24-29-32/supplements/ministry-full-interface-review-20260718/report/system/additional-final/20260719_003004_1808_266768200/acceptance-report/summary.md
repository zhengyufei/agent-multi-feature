# 验收运行报告

- **started**: 20260719_003029
- **suite**: additional-ministry-system-matrix
- **select**:
- **run_id**: 20260719_003004_1808_266768200
- **isolation**: dedicated local codex_* database with run-specific order sequences and ACCEPT-* business identifiers
- **env**: local
- **backend_base_url**: http://127.0.0.1:60227
- **mock_base_url**: http://127.0.0.1:60228
- **exitstatus**: 0

**结果：passed 94**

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
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_interface_3_4_file_oracle_accepts_only_protocol_service_types` | 0.0 |  |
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
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_interface_25_26_27_crud_ctx_matrix_and_prerequisite_order` | 0.0 |  |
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
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_system_matrix_material_is_complete_and_recorder_redacts_secrets` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_platform_code_reservation_skips_concurrent_collision_without_update` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_platform_cleanup_preserves_external_public_key_update_and_reports` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_platform_context_preserves_external_update_during_exception` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_additional_ministry_contract.py::test_platform_cleanup_treats_externally_removed_row_as_clean` | 0.0 |  |
| PASS passed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_additional_ministry_local_schema_is_ready` | 1.4 |  |
| PASS passed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_inbound_request_response_database_and_idempotency[3]` | 1.1 |  |
| PASS passed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_inbound_request_response_database_and_idempotency[19]` | 2.2 |  |
| PASS passed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_inbound_request_response_database_and_idempotency[21]` | 2.4 |  |
| PASS passed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_inbound_request_response_database_and_idempotency[22]` | 2.4 |  |
| PASS passed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_interface_14_real_task_report_preserves_scanner_group_list` | 0.5 |  |
| PASS passed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_interface_23_real_formatter_emits_exact_registration_fields` | 1.2 |  |
| PASS passed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_file_backed_test_data_real_multipart_both_arrival_orders_and_retry[17-False]` | 0.9 |  |
| PASS passed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_file_backed_test_data_real_multipart_both_arrival_orders_and_retry[17-True]` | 1.4 |  |
| PASS passed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_file_backed_test_data_real_multipart_both_arrival_orders_and_retry[18-False]` | 1.1 |  |
| PASS passed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_file_backed_test_data_real_multipart_both_arrival_orders_and_retry[18-True]` | 1.7 |  |
| PASS passed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_completed_invalid_business_file_is_replaced_then_automatically_reimported[17]` | 1.4 |  |
| PASS passed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_completed_invalid_business_file_is_replaced_then_automatically_reimported[18]` | 1.2 |  |
| PASS passed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_test_data_retry_updates_same_database_row[19]` | 27.0 |  |
| PASS passed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_test_data_retry_updates_same_database_row[21]` | 30.4 |  |
| PASS passed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_test_data_retry_updates_same_database_row[22]` | 29.6 |  |
| PASS passed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_product_work_order_frontend_report_sends_strict_interface_6_payload[11]` | 1.1 |  |
| PASS passed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_product_work_order_frontend_report_sends_strict_interface_6_payload[12]` | 0.9 |  |
| PASS passed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_work_order_crud_failed_attempt_report_and_idempotency[31]` | 2.6 |  |
| PASS passed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_work_order_crud_failed_attempt_report_and_idempotency[32]` | 1.7 |  |
| PASS passed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_work_order_crud_failed_attempt_report_and_idempotency[33]` | 1.8 |  |
| PASS passed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_work_order_crud_failed_attempt_report_and_idempotency[34]` | 1.9 |  |
| PASS passed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_upload_task_crud_source_file_business_and_database_closure[11-104-product-vul-product-vul]` | 1.8 |  |
| PASS passed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_upload_task_crud_source_file_business_and_database_closure[12-105-pwd-dict-pwd-dict]` | 1.3 |  |
| PASS passed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_statistics_crud_report_ctx_file_order_and_database_closure[25-0-False]` | 0.8 |  |
| PASS passed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_statistics_crud_report_ctx_file_order_and_database_closure[26-0-False]` | 0.8 |  |
| PASS passed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_statistics_crud_report_ctx_file_order_and_database_closure[27-0-False]` | 1.3 |  |
| PASS passed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_statistics_crud_report_ctx_file_order_and_database_closure[27-1-False]` | 1.3 |  |
| PASS passed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_statistics_crud_report_ctx_file_order_and_database_closure[27-2-True]` | 2.4 |  |
| PASS passed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_statistics_crud_report_ctx_file_order_and_database_closure[27-5-True]` | 2.4 |  |
| PASS passed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_statistics_crud_report_ctx_file_order_and_database_closure[27-6-True]` | 2.5 |  |
| PASS passed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_interface_27_prerequisite_and_file_failures_recover_without_duplicate_success_upload[interface11_failure-expected_failed_events0]` | 2.0 |  |
| PASS passed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_interface_27_prerequisite_and_file_failures_recover_without_duplicate_success_upload[file_failed-expected_failed_events1]` | 2.5 |  |
| PASS passed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_outbound_frontend_resources_are_live[/api/work-orders]` | 0.0 |  |
| PASS passed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_outbound_frontend_resources_are_live[/api/tasks?order_sub_type=104]` | 0.1 |  |
| PASS passed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_outbound_frontend_resources_are_live[/api/tasks?order_sub_type=105]` | 0.0 |  |
| PASS passed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_outbound_frontend_resources_are_live[/api/miit-report/statistics?interface_no=25]` | 0.0 |  |
| PASS passed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_outbound_frontend_resources_are_live[/api/miit-report/statistics?interface_no=26]` | 0.0 |  |
| PASS passed | `tests/scenario/ministry/test_additional_ministry_system_matrix.py::test_outbound_frontend_resources_are_live[/api/miit-report/statistics?interface_no=27]` | 0.0 |  |

证据目录：`cases/<用例>/`；机器可读结果：`manifest.json`。
