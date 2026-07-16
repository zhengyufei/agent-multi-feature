# 验收运行报告

- **started**: 20260717_041626
- **suite**: historical-order-log-system-replay
- **select**: 
- **run_id**: 20260717_041614_13492_216724600
- **isolation**: managed loopback backend and dedicated local codex_* PostgreSQL database
- **env**: local
- **backend_base_url**: http://127.0.0.1:50950
- **mock_base_url**: http://127.0.0.1:9
- **exitstatus**: 0

**结果：passed 14**

| 结果 | 用例 | 耗时(s) | 说明 |
| --- | --- | ---: | --- |
| PASS passed | `tests/blackbox/ministry/test_historical_order_log_parser.py::test_parser_pairs_headers_with_standalone_request_and_deduplicates` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_historical_order_log_parser.py::test_parser_ignores_responses_and_incomplete_encryption_headers` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_historical_order_log_parser.py::test_historical_replay_scope_keeps_replay_and_evidence_only_routes_distinct` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_historical_order_log_parser.py::test_sql_literal_escapes_postgres_text_values` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_historical_order_log_parser.py::test_backend_url_can_be_overridden_for_an_isolated_local_service` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_historical_order_log_parser.py::test_historical_request_sequence_is_registered_for_database_cleanup` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_historical_order_log_parser.py::test_real_order_log_has_the_reviewed_replay_inventory` | 0.9 |  |
| PASS passed | `tests/scenario/ministry/test_historical_order_log_replay.py::test_local_database_schema_matches_current_business_models` | 0.3 |  |
| PASS passed | `tests/scenario/ministry/test_historical_order_log_replay.py::test_historical_encrypted_request_reaches_business_database[interface_5_subtype_11]` | 0.6 |  |
| PASS passed | `tests/scenario/ministry/test_historical_order_log_replay.py::test_historical_encrypted_request_reaches_business_database[interface_5_subtype_12]` | 0.4 |  |
| PASS passed | `tests/scenario/ministry/test_historical_order_log_replay.py::test_historical_encrypted_request_reaches_business_database[interface_7_warning_task]` | 0.4 |  |
| PASS passed | `tests/scenario/ministry/test_historical_order_log_replay.py::test_historical_encrypted_request_reaches_business_database[interface_15_policy]` | 0.7 |  |
| PASS passed | `tests/scenario/ministry/test_historical_order_log_replay.py::test_historical_encrypted_request_reaches_business_database[interface_24_device_command]` | 0.3 |  |
| PASS passed | `tests/scenario/ministry/test_historical_order_log_replay.py::test_historical_encrypted_request_reaches_business_database[shared_route_307_regression]` | 0.5 |  |

证据目录：`cases/<用例>/`；机器可读结果：`manifest.json`。