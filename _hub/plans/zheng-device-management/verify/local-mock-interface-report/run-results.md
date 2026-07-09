# Local Mock Interface Report Run Results

- Feature: `zheng-device-management`
- Date: `2026-07-09`
- Python: `conda run --no-capture-output -n vul-backend-py311 python`

## TDD Red And Green For Delivery Matrix Promotion

Red commands:

```powershell
cd D:\work\multi-feature_cheng\features\zheng-device-management\cheng-mock-suite
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests/test_protocol_ministry_platform_manifest.py -q

cd D:\work\multi-feature_cheng\features\zheng-device-management\cheng-acceptance-tests
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests/blackbox/ministry/test_receive_contract.py::test_receive_case_set_covers_ministry_routing_examples tests/blackbox/ministry/test_local_mock_report_scope.py::test_local_mock_report_scope_splits_delivery_and_refactor_regression_cases -q
```

Observed red results:

```text
mock-suite: 1 failed, expected because 307 cases were not yet listed as delivery_send_cases.
acceptance-tests: 2 failed, expected because interfaces 17-22 were still classified as refactor-regression.
```

Green commands:

```powershell
cd D:\work\multi-feature_cheng\features\zheng-device-management\cheng-mock-suite
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests/test_protocol_ministry_platform_manifest.py -q

cd D:\work\multi-feature_cheng\features\zheng-device-management\cheng-acceptance-tests
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests/blackbox/ministry/test_receive_contract.py::test_receive_case_set_covers_ministry_routing_examples tests/blackbox/ministry/test_local_mock_report_scope.py::test_local_mock_report_scope_splits_delivery_and_refactor_regression_cases -q
```

Observed green results:

```text
mock-suite: 1 passed in 0.02s
acceptance-tests: 2 passed in 0.06s
acceptance report: D:\work\multi-feature_cheng\features\zheng-device-management\cheng-acceptance-tests\reports\20260709_192145\summary.md
```

## Backend Focused

Command:

```powershell
cd D:\work\multi-feature_cheng\features\zheng-device-management\vul\backend
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests\test_ministry_contract_templates.py tests\test_ministry_test_data_307_service.py tests\test_ministry_response_payloads.py tests\test_ministry_dispatcher_routing.py tests\test_device_management_local_reporting.py -q
```

Observed result:

```text
128 passed, 2 warnings in 61.85s
warnings: sqlmodel / pydantic class-based config deprecation warnings from dependency stack.
```

## Backend Full

Command:

```powershell
cd D:\work\multi-feature_cheng\features\zheng-device-management\vul\backend
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q
```

Observed result:

```text
410 passed, 2 warnings in 71.21s
warnings: sqlmodel / pydantic class-based config deprecation warnings from dependency stack.
```

## Backend Direct API

Root cause from the first run:

```text
app/tests/.env.local uses DB_HOST=localhost, DB_PORT=54321, DB_NAME=dev_test_vul.
The local PostgreSQL server was listening on localhost:5432, and localhost:54321 was not listening.
```

Connectivity check:

```text
localhost:5432  -> TcpTestSucceeded=True
localhost:54321 -> TcpTestSucceeded=False before proxy
postgres@localhost:5432/postgres OK
postgres@localhost:5432/dev_test_vul OK
```

Proxy used for the successful run:

```text
temporary local TCP proxy: 127.0.0.1:54321 -> 127.0.0.1:5432
```

Command after starting the temporary proxy:

```powershell
cd D:\work\multi-feature_cheng\features\zheng-device-management\vul\backend
conda run --no-capture-output -n vul-backend-py311 python -m pytest app\tests\api\miit_report_device_management -q
```

Observed result:

```text
97 passed, 2 warnings in 216.37s
warnings: sqlmodel / pydantic class-based config deprecation warnings from dependency stack.
```

Interpretation:

- The direct API suite passes when the test-configured `localhost:54321` endpoint is available.
- On this machine, PostgreSQL itself is available on `localhost:5432`; the test requires the 54321 proxy/mapping.

## Mock Suite Full

Command:

```powershell
cd D:\work\multi-feature_cheng\features\zheng-device-management\cheng-mock-suite
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q
```

Observed result:

```text
58 passed in 23.83s
```

## Acceptance Full

Command:

```powershell
cd D:\work\multi-feature_cheng\features\zheng-device-management\cheng-acceptance-tests
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q
```

Observed result:

```text
64 passed, 4 skipped in 0.25s
acceptance report: D:\work\multi-feature_cheng\features\zheng-device-management\cheng-acceptance-tests\reports\20260709_192532\summary.md
SKIPPED [1] tests\blackbox\ministry\test_file_contract.py:47: integration: set CHENG_ACCEPT_RUN_INTEGRATION=1 to run
SKIPPED [1] tests\blackbox\ministry\test_receive_contract.py:152: integration: set CHENG_ACCEPT_RUN_INTEGRATION=1 to run
SKIPPED [2] tests\whitebox\ministry\test_pg_placeholders.py: requires_pg: set CHENG_ACCEPT_RUN_PG=1 to run
```

Local copy: [acceptance-summary-20260709_192532.md](docs/acceptance-summary-20260709_192532.md)

## Acceptance PG Placeholder Probe

Default full acceptance leaves two `requires_pg` tests skipped unless `CHENG_ACCEPT_RUN_PG=1` is explicitly set.

First explicit run:

```powershell
cd D:\work\multi-feature_cheng\features\zheng-device-management\cheng-acceptance-tests
$env:CHENG_ACCEPT_RUN_PG='1'
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests\whitebox\ministry\test_pg_placeholders.py -q
```

Observed result:

```text
2 errors
root cause: PsqlProbe discovered 192.168.1.201:5432 from vul/backend/.env.dev and timed out.
```

Second explicit run with local DB override:

```powershell
cd D:\work\multi-feature_cheng\features\zheng-device-management\cheng-acceptance-tests
$env:CHENG_ACCEPT_RUN_PG='1'
$env:CHENG_ACCEPT_PGHOST='127.0.0.1'
$env:CHENG_ACCEPT_PGPORT='5432'
$env:CHENG_ACCEPT_PGUSER='postgres'
$env:CHENG_ACCEPT_PGPASSWORD='postgres'
$env:CHENG_ACCEPT_PGDATABASE='dev_test_vul'
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests\whitebox\ministry\test_pg_placeholders.py -q
```

Observed result:

```text
2 failed in 0.46s
test_receive_raw_message_idempotency_is_enforced: expected uk_mma_order(order_id), got []
test_file_receipt_audit_metadata_is_order_scoped_and_rollback_safe: expected uk_file_chunk(order_id, file_id, file_chunk_id), got []
```

Interpretation:

- This PG placeholder suite is not the same as the direct API suite.
- It verifies pre-existing gate/file DDL constraints in a target database.
- Local `dev_test_vul` is reachable, but it does not currently contain those required unique constraints.
- The default `64 passed, 4 skipped` acceptance result is therefore expected unless the PG DDL precondition is prepared.

## Scoped Ruff

Backend command:

```powershell
cd D:\work\multi-feature_cheng\features\zheng-device-management\vul\backend
conda run --no-capture-output -n vul-backend-py311 python -m ruff check app\api\miit_report_device_management_api.py app\schemas\device_management\monitor_data.py app\services\data_transfer_service.py app\tests\api\miit_report_device_management\test_report_file.py app\tests\api\miit_report_device_management\test_save_monitor_data.py tests\ministry_contract_templates.py tests\test_device_management_local_reporting.py tests\test_ministry_contract_templates.py tests\test_ministry_test_data_307_service.py
```

Mock command:

```powershell
cd D:\work\multi-feature_cheng\features\zheng-device-management\cheng-mock-suite
conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests\test_cases.py tests\test_fixtures.py tests\test_protocol_ministry_platform_manifest.py
```

Acceptance command:

```powershell
cd D:\work\multi-feature_cheng\features\zheng-device-management\cheng-acceptance-tests
conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests\blackbox\ministry\test_receive_contract.py tests\blackbox\ministry\test_local_mock_report_scope.py tests\common\ministry\cases.py
```

Observed results:

```text
backend scoped ruff: All checks passed!
mock-suite scoped ruff: All checks passed!
acceptance scoped ruff: All checks passed!
```

Full-repo ruff debt is tracked separately at `D:\work\multi-feature_cheng\_hub\plans\ruff-full-baseline.md`.

## Local Service Frontend Acceptance

Evidence summary: [docs/local-service-frontend-acceptance-20260709.md](docs/local-service-frontend-acceptance-20260709.md)

DB preparation command:

```powershell
cd D:\work\multi-feature_cheng\features\zheng-device-management\cheng-acceptance-tests
$env:CHENG_ACCEPT_PGHOST='127.0.0.1'
$env:CHENG_ACCEPT_PGPORT='5432'
$env:CHENG_ACCEPT_PGUSER='postgres'
$env:CHENG_ACCEPT_PGPASSWORD='postgres'
$env:CHENG_ACCEPT_PGDATABASE='dev_test_vul'
& 'D:\Programs\Miniconda3\condabin\conda.bat' run --no-capture-output -n vul-backend-py311 python tools\prepare_device_management_local_pg.py
```

PG placeholder probe after preparation:

```text
2 passed in 1.01s
```

Backend service startup:

```powershell
cd D:\work\multi-feature_cheng\features\zheng-device-management\vul\backend
$env:ENV_FILE='D:\work\multi-feature_cheng\features\zheng-device-management\vul\backend\app\tests\.env.local'
$env:DB_HOST='127.0.0.1'
$env:DB_PORT='5432'
$env:DB_USER='postgres'
$env:DB_PASSWORD='postgres'
$env:DB_NAME='dev_test_vul'
$env:SCHEDULER_ENABLED='false'
& 'D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe' -m uvicorn app.main:app --host 127.0.0.1 --port 8000
```

Observed startup:

```text
PID 30196
Listening: 127.0.0.1:8000
Health: 200 {"status":"ok","platform":"SD-PROV-01","version":"1.0.0"}
stdout: docs\live-service-stdout.log
stderr: docs\live-service-stderr.log
```

Live-only frontend acceptance:

```powershell
cd D:\work\multi-feature_cheng\features\zheng-device-management\cheng-acceptance-tests
$env:CHENG_ACCEPT_RUN_INTEGRATION='1'
$env:CHENG_ACCEPT_RUN_PG='1'
$env:CHENG_ACCEPT_BACKEND_URL='http://127.0.0.1:8000'
$env:CHENG_ACCEPT_REPORT_DIR='D:\work\multi-feature_cheng\_hub\plans\zheng-device-management\verify\local-mock-interface-report\docs\acceptance-live'
& 'D:\Programs\Miniconda3\condabin\conda.bat' run --no-capture-output -n vul-backend-py311 python -m pytest tests\blackbox\device_management\test_live_frontend_api.py -q
```

Observed result:

```text
3 passed in 1.41s
```

Full acceptance with live and PG paths enabled:

```powershell
cd D:\work\multi-feature_cheng\features\zheng-device-management\cheng-acceptance-tests
$env:CHENG_ACCEPT_RUN_INTEGRATION='1'
$env:CHENG_ACCEPT_RUN_PG='1'
$env:CHENG_ACCEPT_BACKEND_URL='http://127.0.0.1:8000'
$env:CHENG_ACCEPT_REPORT_DIR='D:\work\multi-feature_cheng\_hub\plans\zheng-device-management\verify\local-mock-interface-report\docs\acceptance-full-live'
& 'D:\Programs\Miniconda3\condabin\conda.bat' run --no-capture-output -n vul-backend-py311 python -m pytest tests -q
```

Observed result:

```text
70 passed, 1 skipped in 2.45s
```

## Final Verification Rerun - 2026-07-09

Backend full pytest first reproduced an environment failure when no local `54321 -> 5432` proxy was running:

```text
connection to server at "localhost", port 54321 failed: Connection refused
```

Root cause: `app/tests/conftest.py` sets `ENV_FILE=app/tests/.env.local`, and that file points to `DB_PORT=54321`. The final rerun used explicit local PG environment variables, matching the live service DB:

```powershell
cd D:\work\multi-feature_cheng\features\zheng-device-management\vul\backend
$env:DB_HOST='127.0.0.1'
$env:DB_PORT='5432'
$env:DB_USER='postgres'
$env:DB_PASSWORD='postgres'
$env:DB_NAME='dev_test_vul'
& 'D:\Programs\Miniconda3\condabin\conda.bat' run --no-capture-output -n vul-backend-py311 python -m pytest -q
```

Observed result:

```text
292 passed, 26 warnings in 73.19s
```

Mock-suite final rerun:

```powershell
cd D:\work\multi-feature_cheng\features\zheng-device-management\cheng-mock-suite
& 'D:\Programs\Miniconda3\condabin\conda.bat' run --no-capture-output -n vul-backend-py311 python -m pytest -q
```

Observed result:

```text
58 passed in 24.43s
```

Acceptance default final rerun:

```powershell
cd D:\work\multi-feature_cheng\features\zheng-device-management\cheng-acceptance-tests
& 'D:\Programs\Miniconda3\condabin\conda.bat' run --no-capture-output -n vul-backend-py311 python -m pytest -q
```

Observed result:

```text
64 passed, 7 skipped in 0.17s
```

Default skips are marker-gated integration/PG tests. The same run set was then explicitly enabled for PG/live paths:

```text
PG placeholder probe: 2 passed in 1.01s
Authenticated service health: 200 {"status":"ok","platform":"SD-PROV-01","version":"1.0.0"}
Live-only frontend acceptance: 3 passed in 1.41s
Full acceptance with live and PG enabled: 70 passed, 1 skipped in 2.45s
```

Final ruff and static scans:

```text
acceptance new device-management files ruff: All checks passed!
backend ministry crypto test ruff: All checks passed!
report authored-file scan: clean
device-management authored-code scan: clean
Markdown local links: clean
report cache scan: no __pycache__ or *.pyc
git diff --check: no whitespace errors; only existing Windows LF-to-CRLF warnings
```

## DB DDL Handoff - 2026-07-09

The DB requirements discovered by the PG placeholder probes are now written to:

```text
D:\work\multi-feature_cheng\features\zheng-device-management\vul\backend\sql\zheng_device_management_handoff.sql
```

DDL coverage:

```text
ministry_message_audit:
- old-table ALTER columns for audit/idempotency fields
- defaults for endpoint/status/replay_count/created_at/updated_at
- uk_mma_order(order_id), guarded by duplicate order_id detection

file_transfer_record:
- old-table ALTER columns for 307/file transfer tracing
- received_chunks JSONB normalization
- uk_file_chunk(order_id, file_id, file_chunk_id), guarded by duplicate chunk-key detection
```

Local verification:

```text
migration snippet run 1: ok
migration snippet run 2: ok
PG placeholder probe after SQL handoff update: 2 passed in 1.22s
```

## Review Loop Fix Rerun - 2026-07-10

Backend DDL handoff path:

```text
D:\work\multi-feature_cheng\features\zheng-device-management\vul\backend\sql\zheng_device_management_handoff.sql
```

Safety and idempotency:

```text
DROP scan: no matches in sql/zheng_device_management_handoff.sql
migration run 1: ok
migration run 2: ok
```

Backend verification:

```text
python -m pytest --collect-only -q
testpaths: app/tests, tests
711 tests collected

python -m pytest app/tests/api/miit_report_device_management -q
97 passed, 3 skipped, 2 warnings

python -m pytest app/tests/api/vulnerability/test_delete_product_vulnerability.py app/tests/api/vulnerability/test_get_product_vulnerability_full.py -q
6 passed, 2 warnings

python -m pytest tests/test_ministry_audit_replay.py tests/test_ministry_file_endpoint.py tests/test_ministry_test_data_307_service.py -q
131 passed, 2 warnings
```

Acceptance verification with explicit JWT secret:

```text
Backend service: http://127.0.0.1:8000
Backend PID: 47812
JWT_SECRET_KEY: cheng-acceptance-local-secret-20260710
CHENG_ACCEPT_JWT_SECRET: cheng-acceptance-local-secret-20260710

python -m pytest tests/common/device_management/test_live_api.py tests/blackbox/device_management/test_live_frontend_api.py -q
5 passed in 0.94s
acceptance report: D:\work\multi-feature_cheng\features\zheng-device-management\cheng-acceptance-tests\reports\20260710_063007\summary.md
```

Skip interpretation: the remaining skipped case is the pre-existing ministry encrypted file integration path requiring real `CHENG_ACCEPT_FILE_REQ_MSG_CNT` and `CHENG_ACCEPT_X_ENC_*` fixtures. Device-management live HTTP, PG placeholder, and default acceptance paths were explicitly executed.

Frontend contract conclusion: current `/api/miit-report/device-management/*` endpoints cover the tested frontend flow. No additional frontend-facing endpoint is required for this feature unless a later product scope asks for 307 evidence/replay UI, OSS-independent local upload simulation, or auth bootstrap support.
