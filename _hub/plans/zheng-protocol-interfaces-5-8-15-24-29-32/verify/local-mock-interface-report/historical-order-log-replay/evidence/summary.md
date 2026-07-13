# 验收运行报告

- **started**: 20260712_001652
- **suite**: (direct pytest)
- **select**: 
- **env**: local
- **backend_base_url**: http://127.0.0.1:8002
- **mock_base_url**: http://127.0.0.1:18080
- **exitstatus**: 1

**结果：failed 3 / passed 10**

| 结果 | 用例 | 耗时(s) | 说明 |
| --- | --- | ---: | --- |
| PASS passed | `tests/blackbox/ministry/test_historical_order_log_parser.py::test_parser_pairs_headers_with_standalone_request_and_deduplicates` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_historical_order_log_parser.py::test_parser_ignores_responses_and_incomplete_encryption_headers` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_historical_order_log_parser.py::test_historical_replay_scope_keeps_replay_and_evidence_only_routes_distinct` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_historical_order_log_parser.py::test_sql_literal_escapes_postgres_text_values` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_historical_order_log_parser.py::test_backend_url_can_be_overridden_for_an_isolated_local_service` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_historical_order_log_parser.py::test_real_order_log_has_the_reviewed_replay_inventory` | 1.1 |  |
| PASS passed | `tests/scenario/ministry/test_historical_order_log_replay.py::test_local_database_schema_matches_current_business_models` | 0.3 |  |
| FAIL failed | `tests/scenario/ministry/test_historical_order_log_replay.py::test_historical_encrypted_request_reaches_business_database[interface_5_subtype_11]` | 0.8 |          assert type(body.get("statusCode")) is int >       assert body.get("statusCode") == expected_status_code, (                ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^             f"busines |
| FAIL failed | `tests/scenario/ministry/test_historical_order_log_replay.py::test_historical_encrypted_request_reaches_business_database[interface_5_subtype_12]` | 0.5 |          assert type(body.get("statusCode")) is int >       assert body.get("statusCode") == expected_status_code, (                ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^             f"busines |
| PASS passed | `tests/scenario/ministry/test_historical_order_log_replay.py::test_historical_encrypted_request_reaches_business_database[interface_7_warning_task]` | 0.5 |  |
| PASS passed | `tests/scenario/ministry/test_historical_order_log_replay.py::test_historical_encrypted_request_reaches_business_database[interface_15_policy]` | 0.5 |  |
| FAIL failed | `tests/scenario/ministry/test_historical_order_log_replay.py::test_historical_encrypted_request_reaches_business_database[interface_24_device_command]` | 0.4 |          assert type(body.get("statusCode")) is int >       assert body.get("statusCode") == expected_status_code, (                ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^             f"busines |
| PASS passed | `tests/scenario/ministry/test_historical_order_log_replay.py::test_historical_encrypted_request_reaches_business_database[shared_route_307_regression]` | 0.5 |  |

证据目录：`cases/<用例>/`；机器可读结果：`manifest.json`。