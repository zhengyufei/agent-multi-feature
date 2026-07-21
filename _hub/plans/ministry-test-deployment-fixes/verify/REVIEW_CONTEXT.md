# Review Context - ministry-test-deployment-fixes

## Scope

- Feature branch: `zheng/20260722/feature/ministry-test-deployment-fixes`
- Service worktree: `D:\work\multi-feature_cheng\features\ministry-test-deployment-fixes\vul`
- Base commit: `1fbd81dd5fb66814fa849efaa63912632785e433`
- Only backend code, backend tests, ops SQL, and `_hub` plan/API documentation are in scope. Frontend code must remain unchanged.

## Approved requirements

1. `POST /api/miit-report/device-management/platform-logs/report` accepts only `startTime` and `endTime`; `logIds` and `logReqNote` are removed from the HTTP contract.
2. Select `ledger_log.time_stamp` in an inclusive closed range; only undeleted, not-successfully-reported, currently reportable rows enter the batch. There is no record-count cap.
3. Preserve durable outbound-attempt concurrency, retry, reconciliation, projection, and per-item response behavior. Protocol `procTime` uses the selected range.
4. Business statistics and test-data interaction demo rows are SQL-only, idempotent, precisely removable, and must not trigger outbound or file-transfer behavior.
5. Enum documentation must use actual test-database `enum_category` / `enum_option` values. Local data and upgrade SQL are not acceptable substitutes.
6. Run exactly three review rounds unless a P0 requires additional rounds.

## Implementation facts

- Timezone-aware ranges are converted to Asia/Shanghai wall-clock values before querying timestamp-without-time-zone columns.
- Large batches retain resource-level attempt items; only an oversized `business_key` is replaced with a stable digest form.
- A second request after successful projection finds no unreported rows and returns business code 400 without a second upload.
- Fixture marker: `MOCK-DEPLOYMENT-20260722`; seed counts are command statistics 3, ledger statistics 3, test interactions 6.
- Test interaction fixtures create no `file_transfer_record` rows and advertise no fake downloadable/reportable file.

## Verification environment

- Python: `D:\work\multi-feature_cheng\features\ministry-test-deployment-fixes\.venv\Scripts\python.exe`
- PostgreSQL: loopback `127.0.0.1:5432`, dedicated database `codex_ministry_test_deployment_fixes`, user/password `postgres/postgres`.
- `.env.dev` is not used by automated tests.
- Focused baseline before changes: platform-log API `35 passed`.
- Current focused aggregate: `47 passed`, two existing SQLModel/Pydantic deprecation warnings.
- Scoped Ruff: passed.
- Outbound-attempt PostgreSQL regression: `26 passed` with `CHENG_TEST_LOCAL_PG_DSN` explicitly set.
- Fixture SQL real execution: first and repeated execution both leave exact counts `3/3/6`; cleanup leaves `0/0/0`.
- Fixture ownership collision drill: seed raised `P0001`, preserved the foreign row, and rolled back all preceding inserts.

## Round 1 accepted fixes

- HTTP request model now accepts only exact `startTime/endTime`; valid snake_case input is rejected.
- All six test-data fixtures use worker-inert completed state, valid audit action codes, and realistic query criteria for types 3/5/6.
- Seed rejects fixed-ID collisions with foreign rows; cleanup requires both exact ID and structured fixture marker.
- Platform-log response fields were removed from work-order sections and placed under API 19.
- Ops instructions now have a test-only warning, connection identity check, exact post-counts, and password cleanup.

## Round 2 accepted fixes

- Removed the remaining active-document references to selecting IDs for platform-log reporting; record ID is now documented only for row-level operations.
- Unified design, schema, tests, and all four active documents on `startTime < endTime` while retaining inclusive database boundaries.
- Every native `psql.exe` operation in `ops.md` now checks `$LASTEXITCODE` and stops before the next step on failure.

## Known environment / baseline constraints

- Test database `192.168.1.201:5432` timed out twice (10 seconds and 8 seconds). Enum audit remains externally blocked; no local values were copied into documentation.
- Full `tests/test_frontend_ministry_business_api.py` has two baseline frontend-source assertions that fail against current master frontend: one obsolete request-string assertion and one missing historical `ministryResources.js` path. They are unrelated to this feature; the three platform-log unit tests in that file pass.

## Files to review

Service diff:

- `backend/app/api/miit_report_device_management_api.py`
- `backend/app/schemas/device_management/platform_log.py`
- `backend/app/services/platform_log_report_service.py`
- `backend/app/tests/api/miit_report_device_management/test_platform_log_business_api.py`
- `backend/tests/test_frontend_ministry_business_api.py`
- `backend/tests/test_test_deployment_fixture_sql.py`
- `backend/sql/ops/test_deployment_fixture_data.sql`
- `backend/sql/ops/test_deployment_fixture_cleanup.sql`

Control-plane/API docs:

- `_hub/plans/ministry-test-deployment-fixes/`
- `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/frontend-business-api/{PRIORITY_TABS_TARGET_API_GUIDE,CURRENT_CODE_API_GUIDE,FRONTEND_PRODUCT_API_GUIDE,URL_REQUEST_RESPONSE,PRIORITY_TABS_API_GAPS}.md`

## Durable adjudications

- The enum audit timeout is an environment dependency, not permission to use local enum values.
- The feature intentionally overlaps the older broad `GET/POST /api/miit-report/device-management/*` manifest entry because this is a post-deployment follow-up based on current master.
