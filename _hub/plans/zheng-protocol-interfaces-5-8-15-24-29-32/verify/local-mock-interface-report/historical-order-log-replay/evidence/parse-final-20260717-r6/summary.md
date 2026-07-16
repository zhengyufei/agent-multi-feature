# 验收运行报告

- **started**: 20260717_025747
- **suite**: historical-order-log-parse
- **select**: 
- **run_id**: parse_20260717_025746_26256
- **isolation**: 
- **exitstatus**: 0

**结果：passed 7**

| 结果 | 用例 | 耗时(s) | 说明 |
| --- | --- | ---: | --- |
| PASS passed | `tests/blackbox/ministry/test_historical_order_log_parser.py::test_parser_pairs_headers_with_standalone_request_and_deduplicates` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_historical_order_log_parser.py::test_parser_ignores_responses_and_incomplete_encryption_headers` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_historical_order_log_parser.py::test_historical_replay_scope_keeps_replay_and_evidence_only_routes_distinct` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_historical_order_log_parser.py::test_sql_literal_escapes_postgres_text_values` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_historical_order_log_parser.py::test_backend_url_can_be_overridden_for_an_isolated_local_service` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_historical_order_log_parser.py::test_historical_request_sequence_is_registered_for_database_cleanup` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_historical_order_log_parser.py::test_real_order_log_has_the_reviewed_replay_inventory` | 0.9 |  |

证据目录：`cases/<用例>/`；机器可读结果：`manifest.json`。