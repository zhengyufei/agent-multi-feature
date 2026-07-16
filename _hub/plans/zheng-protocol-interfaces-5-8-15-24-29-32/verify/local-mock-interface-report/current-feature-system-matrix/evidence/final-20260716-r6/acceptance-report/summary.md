# 验收运行报告

- **started**: 20260716_123553
- **suite**: current-feature-system-matrix
- **select**: 
- **run_id**: 20260716_123451_26068_846798500
- **isolation**: managed loopback backend and dedicated local codex_* PostgreSQL database
- **env**: local
- **backend_base_url**: http://127.0.0.1:59712
- **mock_base_url**: http://127.0.0.1:9
- **exitstatus**: 0

**结果：passed 22**

| 结果 | 用例 | 耗时(s) | 说明 |
| --- | --- | ---: | --- |
| PASS passed | `tests/blackbox/ministry/test_current_feature_system_builder.py::test_current_feature_system_builder_covers_all_feature_interfaces` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_current_feature_system_builder.py::test_current_feature_system_builder_preserves_callback_and_business_correlations` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_current_feature_system_builder.py::test_product_work_order_system_pairs_cover_11_to_21_and_12_to_22` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_current_feature_system_builder.py::test_current_feature_interface_6_uses_protocol_string_vulnerability_ids` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_current_feature_system_builder.py::test_shared_file_semantics_use_protocol_literals_in_acceptance_cases` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_current_feature_system_builder.py::test_shared_business_fixtures_include_current_required_protocol_fields` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_current_feature_system_builder.py::test_interface_24_business_evidence_uses_omitted_req_act_protocol_default` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_current_feature_system_builder.py::test_current_feature_sequence_is_registered_for_database_cleanup` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_current_feature_system_builder.py::test_current_feature_system_builder_changes_all_unique_business_ids_between_runs` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_current_feature_system_builder.py::test_current_feature_system_builder_uses_dedicated_platform_and_valid_signature` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_current_feature_system_builder.py::test_current_feature_system_http_helper_uses_real_protocol_encryption` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_current_feature_runner_contract.py::test_current_feature_runner_defaults_to_dedicated_system_environment` | 0.1 |  |
| PASS passed | `tests/blackbox/ministry/test_current_feature_runner_contract.py::test_current_feature_runner_injects_dedicated_platform_signature_context` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_current_feature_runner_contract.py::test_current_feature_runner_maps_pytest_timeout_to_exit_124` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_current_feature_runner_contract.py::test_current_feature_runner_restores_all_policy_sync_values_after_interface_15` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_current_feature_runner_contract.py::test_current_feature_runner_registers_owned_detection_task_tool_rows` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_current_feature_runner_contract.py::test_current_feature_runner_removes_reserved_platform_before_snapshot_guard` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_current_feature_runner_contract.py::test_current_feature_runner_preserves_state_when_process_tree_does_not_stop` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_current_feature_runner_contract.py::test_current_feature_runner_identity_merges_public_provenance_without_secrets` | 0.0 |  |
| PASS passed | `tests/scenario/ministry/test_current_feature_system_matrix.py::test_current_feature_all_interfaces_via_real_http_and_local_database` | 20.6 |  |
| PASS passed | `tests/scenario/ministry/test_current_feature_system_matrix.py::test_product_work_order_variants_via_real_http_and_local_database[11]` | 3.2 |  |
| PASS passed | `tests/scenario/ministry/test_current_feature_system_matrix.py::test_product_work_order_variants_via_real_http_and_local_database[12]` | 3.2 |  |

证据目录：`cases/<用例>/`；机器可读结果：`manifest.json`。