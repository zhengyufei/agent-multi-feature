# 验收运行报告

- **started**: 20260712_063328
- **suite**: (direct pytest)
- **select**: 
- **env**: local
- **backend_base_url**: http://127.0.0.1:8002
- **mock_base_url**: http://127.0.0.1:18080
- **exitstatus**: 0

**结果：passed 4**

| 结果 | 用例 | 耗时(s) | 说明 |
| --- | --- | ---: | --- |
| PASS passed | `tests/blackbox/ministry/test_current_feature_system_builder.py::test_current_feature_system_builder_covers_all_feature_interfaces` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_current_feature_system_builder.py::test_current_feature_system_builder_preserves_callback_and_business_correlations` | 0.0 |  |
| PASS passed | `tests/blackbox/ministry/test_current_feature_system_builder.py::test_current_feature_system_builder_changes_all_unique_business_ids_between_runs` | 0.0 |  |
| PASS passed | `tests/scenario/ministry/test_current_feature_system_matrix.py::test_current_feature_all_interfaces_via_real_http_and_local_database` | 4.8 |  |

证据目录：`cases/<用例>/`；机器可读结果：`manifest.json`。