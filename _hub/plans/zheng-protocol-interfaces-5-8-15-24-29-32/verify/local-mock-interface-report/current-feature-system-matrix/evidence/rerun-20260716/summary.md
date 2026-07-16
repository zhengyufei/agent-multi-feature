# 验收运行报告

- **started**: 20260716_060354
- **suite**: (direct pytest)
- **select**: 
- **run_id**: 
- **isolation**: 
- **env**: local
- **backend_base_url**: http://127.0.0.1:8002
- **mock_base_url**: http://127.0.0.1:18080
- **exitstatus**: 1

**结果：failed 3 / passed 11**

| 结果 | 用例 | 耗时(s) | 说明 |
| --- | --- | ---: | --- |
| PASS passed | `tests/blackbox/ministry/test_current_feature_system_builder.py::test_current_feature_system_builder_covers_all_feature_interfaces` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_current_feature_system_builder.py::test_current_feature_system_builder_preserves_callback_and_business_correlations` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_current_feature_system_builder.py::test_product_work_order_system_pairs_cover_11_to_21_and_12_to_22` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_current_feature_system_builder.py::test_shared_file_semantics_use_protocol_literals_in_acceptance_cases` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_current_feature_system_builder.py::test_shared_business_fixtures_include_current_required_protocol_fields` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_current_feature_system_builder.py::test_interface_24_business_evidence_uses_omitted_req_act_protocol_default` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_current_feature_system_builder.py::test_current_feature_sequence_is_registered_for_database_cleanup` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_current_feature_system_builder.py::test_current_feature_system_builder_changes_all_unique_business_ids_between_runs` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_current_feature_system_builder.py::test_current_feature_system_builder_uses_dedicated_platform_and_valid_signature` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_current_feature_runner_contract.py::test_current_feature_runner_injects_dedicated_platform_signature_context` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_current_feature_runner_contract.py::test_current_feature_runner_restores_all_policy_sync_values_after_interface_15` | 0.0 |  |
| FAIL failed | `tests/scenario/ministry/test_current_feature_system_matrix.py::test_current_feature_all_interfaces_via_real_http_and_local_database` | 0.4 | lf.config.password, "***") >           raise AssertionError(f"psql failed with code {result.returncode}\nstdout:\n{stdout}\nstderr:\n{stderr}") E           AssertionError: psql failed with code 1 E    |
| FAIL failed | `tests/scenario/ministry/test_current_feature_system_matrix.py::test_product_work_order_variants_via_real_http_and_local_database[11]` | 0.9 |          assert type(body.get("statusCode")) is int >       assert body.get("statusCode") == expected_status_code, (                ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^             f"busines |
| FAIL failed | `tests/scenario/ministry/test_current_feature_system_matrix.py::test_product_work_order_variants_via_real_http_and_local_database[12]` | 0.5 |          assert type(body.get("statusCode")) is int >       assert body.get("statusCode") == expected_status_code, (                ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^             f"busines |

证据目录：`cases/<用例>/`；机器可读结果：`manifest.json`。