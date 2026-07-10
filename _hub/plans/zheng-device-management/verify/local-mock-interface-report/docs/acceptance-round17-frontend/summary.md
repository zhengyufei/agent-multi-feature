# 验收运行报告

- **started**: 20260710_181421
- **suite**: (direct pytest)
- **select**:
- **env**: local
- **backend_base_url**: http://127.0.0.1:8000
- **mock_base_url**: http://127.0.0.1:18080
- **exitstatus**: 0

**结果：passed 5**

| 结果 | 用例 | 耗时(s) | 说明 |
| --- | --- | ---: | --- |
| PASS passed | `tests/common/device_management/test_live_api.py::test_make_jwt_token_requires_explicit_secret` | 0.0 |  |
| PASS passed | `tests/common/device_management/test_live_api.py::test_make_jwt_token_uses_explicit_secret` | 0.0 |  |
| PASS passed | `tests/blackbox/device_management/test_live_frontend_api.py::test_device_management_rejects_missing_token` | 0.0 |  |
| PASS passed | `tests/blackbox/device_management/test_live_frontend_api.py::test_device_management_frontend_registration_policy_monitor_flow` | 0.1 |  |
| PASS passed | `tests/blackbox/device_management/test_live_frontend_api.py::test_device_management_frontend_event_and_file_boundaries` | 0.6 |  |

证据目录：`cases/<用例>/`；机器可读结果：`manifest.json`。
