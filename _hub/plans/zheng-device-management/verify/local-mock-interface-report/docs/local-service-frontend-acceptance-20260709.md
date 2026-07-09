# Local Service Frontend Acceptance - 2026-07-09

## Verification Target

This evidence covers a real local backend service started from the current feature worktree, backed by local PostgreSQL `dev_test_vul`, and exercised through HTTP routes that the frontend would call:

- Base URL: `http://127.0.0.1:8000`
- API prefix: `/api/miit-report/device-management`
- Backend worktree: `D:\work\multi-feature_cheng\features\zheng-device-management\vul\backend`
- Acceptance worktree: `D:\work\multi-feature_cheng\features\zheng-device-management\cheng-acceptance-tests`
- Report evidence: `docs\acceptance-live` and `docs\acceptance-full-live`

## Database Preparation

Local PG was prepared with the feature acceptance helper:

```powershell
cd D:\work\multi-feature_cheng\features\zheng-device-management\cheng-acceptance-tests
$env:CHENG_ACCEPT_PGHOST='127.0.0.1'
$env:CHENG_ACCEPT_PGPORT='5432'
$env:CHENG_ACCEPT_PGUSER='postgres'
$env:CHENG_ACCEPT_PGPASSWORD='postgres'
$env:CHENG_ACCEPT_PGDATABASE='dev_test_vul'
& 'D:\Programs\Miniconda3\condabin\conda.bat' run --no-capture-output -n vul-backend-py311 python tools\prepare_device_management_local_pg.py
```

The helper is idempotent. It runs SQLModel metadata creation, ensures the gate/file audit constraints required by the PG placeholder tests, normalizes `file_transfer_record.received_chunks` to JSONB, and seeds one replay-audit row for the replay-count probe.

The production handoff DDL for the same schema requirements is recorded in `D:\work\multi-feature_cheng\features\zheng-device-management\vul\backend\sql\zheng_device_management_handoff.sql`; ops notes are in `D:\work\multi-feature_cheng\_hub\plans\zheng-device-management\ops.md`.

PG placeholder probe after preparation:

```text
2 passed in 1.01s
```

## Service Startup

The backend service was started with local DB settings and scheduler disabled:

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

Observed runtime:

```text
PID 30196
Listening: 127.0.0.1:8000
Health: 200 {"status":"ok","platform":"SD-PROV-01","version":"1.0.0"}
stdout: docs\live-service-stdout.log
stderr: docs\live-service-stderr.log
```

## Frontend API Scenarios

The live blackbox tests exercise these frontend-facing behaviors over HTTP:

| Area | Scenario |
| --- | --- |
| Auth boundary | Missing bearer token returns HTTP 401. |
| Health | `/health` returns status, platform, and version. |
| Device identity | `GET /device-hash`, `POST /device-info`, `GET /device-info`. |
| Policy | `POST /policy`, `GET /policy`, `GET /policy/history`. |
| Monitor data | `POST /monitor-data`, `GET /monitor-data`. |
| Platform events | `POST /platform-event`, `GET /platform-events`. |
| Report files | `GET /report-files`, local DB seeded file, `POST /report-files/{id}/report`, `DELETE /report-files/{id}`. |
| Negative boundaries | Missing upload file returns 422; missing report-file IDs return business 404. |

The positive upload path still depends on the real OSS implementation and is not a local closed-loop pass condition for this feature.

## Test Results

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

The remaining skipped case is the pre-existing ministry file integration path that requires real encrypted file fixtures through `CHENG_ACCEPT_FILE_REQ_MSG_CNT` and `CHENG_ACCEPT_X_ENC_*`. It is unrelated to the device-management direct API flow.

## Conclusion

The current master/feature direct API surface is enough for frontend integration under the tested local scenarios. This feature does not need to add extra frontend-facing endpoints. A follow-up API would only be justified if product asks for a dedicated 307 evidence/replay screen, OSS-independent local upload simulation, or an auth bootstrap endpoint for local acceptance automation.
