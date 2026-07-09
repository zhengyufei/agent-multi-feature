# Frontend API Review

- Feature: `zheng-device-management`
- Review date: `2026-07-09`
- Reviewed implementation: `D:\work\multi-feature_cheng\features\zheng-device-management\vul\backend\app\api\miit_report_device_management_api.py`

## Conclusion

The existing `/miit-report/device-management/*` direct APIs are sufficient for the current frontend integration scope. This feature does not need to add new frontend-facing endpoints for device management.

The current direct API surface already covers:

| Method | Path | Frontend use |
| --- | --- | --- |
| `GET` | `/miit-report/device-management/device-hash` | Generate current device hash from configured ISP/org code and local MAC. |
| `POST` | `/miit-report/device-management/device-info` | Save or update local device registration information. |
| `GET` | `/miit-report/device-management/device-info` | Read current local device registration information. |
| `POST` | `/miit-report/device-management/policy` | Save or update policy negotiation configuration. |
| `GET` | `/miit-report/device-management/policy` | Read saved policy negotiation configuration. |
| `GET` | `/miit-report/device-management/policy/history` | Query policy negotiation history. |
| `POST` | `/miit-report/device-management/monitor-data` | Save local monitor data, optionally generating a local report timestamp. |
| `GET` | `/miit-report/device-management/monitor-data` | Read local monitor data with device info. |
| `POST` | `/miit-report/device-management/platform-event` | Create a local platform event record. |
| `GET` | `/miit-report/device-management/platform-events` | Query platform event records. |
| `GET` | `/miit-report/device-management/report-files` | Query local report file records. |
| `DELETE` | `/miit-report/device-management/report-files/{report_file_id}` | Delete a local report file record. |
| `POST` | `/miit-report/device-management/report-files/{report_file_id}/report` | Generate a local report order ID for a file record. |
| `POST` | `/miit-report/device-management/report-files/upload` | Upload a file through the local file-management path. |

## Why No New Frontend Endpoint Is Needed Now

- Device management UI workflows map to existing CRUD/query/report-file endpoints.
- This feature's 307 work is ministry protocol handling, mock evidence, and backend local traceability. It is not currently a frontend workflow.
- The backend already generates local `order_id` values for policy, event, monitor, and file report actions where the frontend needs traceability.
- Adding a frontend-facing 307 management API now would expose an evidence/debug surface that the current product scope has not requested.

## When A New Endpoint Would Become Justified

A new direct API would be justified only if the frontend needs a dedicated 307 evidence screen, for example:

- query `TestDataInteraction` records by `order_id`, `tst_type`, status, or time range;
- inspect generated 307 response file metadata;
- correlate 307 requests with `/api/ministry/file` transfer records;
- manually replay or reprocess a 307 case from the UI.

Those are useful observability/product features, but they are not required for this current handoff.

## Verification Note

The direct API test suite is present under `app/tests/api/miit_report_device_management` and contains 97 tests. The suite reads `app/tests/.env.local`, which points to `localhost:54321/dev_test_vul`. On this machine PostgreSQL is available on `localhost:5432`; after starting a temporary `127.0.0.1:54321 -> 127.0.0.1:5432` proxy, the suite passed with `97 passed, 2 warnings`.
