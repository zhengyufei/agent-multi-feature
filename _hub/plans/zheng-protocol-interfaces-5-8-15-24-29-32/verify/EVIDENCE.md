# Verification Evidence

Feature: `zheng-protocol-interfaces-5-8-15-24-29-32`

Branch: `codex/20260713/zheng-ministry-interfaces-3-4-11-12-17-19-21-22-26-27`

Evidence date: 2026-07-17

Gate status: `PASS`

## Verified Scope

### Original feature

- Interfaces `5/6`: product-vulnerability work-order request/callback persistence, correlation, edit/report closure and idempotency.
- Interfaces `7/8`: task request/callback persistence, correlation, edit/report closure and idempotency.
- Interface `15`: policy negotiation request persistence and bounded response.
- Interface `24`: security-device command validation, update and business response.
- Interfaces `29/30/31/32`: platform event, status, ledger log and file-metadata persistence; interface 32 also regresses the shared file channel.

### Added scope

- Interfaces `3/4`: system-vulnerability work-order request, file prerequisite, frontend CRUD, file-first report and duplicate-report idempotency.
- Interfaces `11/12`: product-vulnerability and password-dictionary upload tasks with frontend CRUD and source-file/report closure.
- Interfaces `17/18`: file-backed test-data import in both arrival orders, invalid-file replacement and retry.
- Interfaces `19/21/22`: asynchronous test-data query/export, retry on the same row and deterministic file mapping.
- Interfaces `26/27`: statistics CRUD/report, prerequisite ordering, snapshot archive and retry recovery.

## Environment And Isolation

- Python: `features/zheng-protocol-interfaces-5-8-15-24-29-32/.venv/Scripts/python.exe`
- PostgreSQL: `127.0.0.1:54321`
- Backend tests: dedicated `codex_zheng_backend_test`
- System tests: dedicated `codex_zheng_system_test`
- Environment file: `vul/backend/.env.system.local`
- Runners allocate loopback ports, acquire a PostgreSQL advisory lock, reserve run-specific protocol identifiers, record owned rows and clean only run-owned data.
- Dedicated `codex_*` databases are intentionally retained for repeatable local verification; each runner cleans its own rows.
- `.env.dev` is not used or modified by these runs.

## Fresh Results

| Layer | Exact result | Evidence |
| --- | --- | --- |
| Backend full suite | `1811 passed, 14 skipped, 29 warnings in 479.14s` | Command below |
| Mock full suite | `373 passed in 34.97s` | Command below |
| Acceptance default suite | `345 passed, 49 skipped in 14.27s` | Command below |
| Added-interface system matrix | `90 passed` | [summary](local-mock-interface-report/additional-ministry-interfaces/evidence/final-20260717-r14/acceptance-report/summary.md) |
| Original-interface system matrix | `22 passed` | [summary](local-mock-interface-report/current-feature-system-matrix/evidence/final-20260717-r16/acceptance-report/summary.md) |
| Historical log parser | `7 passed in 0.94s` | [summary](local-mock-interface-report/historical-order-log-replay/evidence/parse-final-20260717-r7/summary.md) |
| Historical system replay | `14 passed` | [summary](local-mock-interface-report/historical-order-log-replay/evidence/final-20260717-r7/acceptance-report/summary.md) |

The acceptance skips are explicit integration/PostgreSQL opt-in tests. They are not counted as system coverage; the three managed system runners above start real local services and PostgreSQL to cover those paths.

## Commands

```powershell
& '.\_hub\scripts\run-feature-backend-pytest.ps1' `
  -FeatureId 'zheng-protocol-interfaces-5-8-15-24-29-32' `
  -PytestArgs 'app/tests', 'tests', '-q'
```

```powershell
Set-Location '.\features\zheng-protocol-interfaces-5-8-15-24-29-32\cheng-mock-suite'
& '..\.venv\Scripts\python.exe' -m pytest -q
```

```powershell
Set-Location '.\features\zheng-protocol-interfaces-5-8-15-24-29-32\cheng-acceptance-tests'
& '..\.venv\Scripts\python.exe' -m pytest -q
```

```powershell
& '..\.venv\Scripts\python.exe' tools\run_additional_ministry_system_matrix.py `
  --env-file '..\vul\backend\.env.system.local' `
  --report-root 'reports\round41b-final-additional-20260717'

& '..\.venv\Scripts\python.exe' tools\run_current_feature_system_matrix.py `
  --env-file '..\vul\backend\.env.system.local' `
  --report-root 'reports\round41b-final-current-20260717'

& '..\.venv\Scripts\python.exe' tools\run_historical_order_log_replay.py --mode parse `
  --report-root 'reports\round41b-final-historical-parse-20260717'

& '..\.venv\Scripts\python.exe' tools\run_historical_order_log_replay.py --mode system `
  --env-file '..\vul\backend\.env.system.local' `
  --report-root 'reports\round41b-final-historical-system-20260717'
```

## Run Identity And Provenance

| Suite | Run ID | Database | Key profile |
| --- | --- | --- | --- |
| Added interfaces | `20260717_063734_13648_574700300` | `codex_zheng_system_test` | Ephemeral acceptance keys |
| Original interfaces | `20260717_071536_25624_771656900` | `codex_zheng_system_test` | Ephemeral acceptance keys |
| Historical parser | `parse_20260717_041612_35688` | none | captured source only |
| Historical replay | `20260717_041614_13492_216724600` | `codex_zheng_system_test` | `captured` |

The historical [run identity](local-mock-interface-report/historical-order-log-replay/evidence/final-20260717-r7/run-identity.json) records:

- source SHA-256: `95f66648b5d13dde4d85185f2e290fa13b8bbb5705cfa167e33637d7bf3f2e35`;
- caller platform: `000000`;
- protocol public-key SHA-256: `89e1de7bb73c223e5851da17147a6d9a4da87955a85d4b9527300facdaaa8d30`;
- no private key, database password or authentication secret.

Historical `14 passed` means each captured sample matched its frozen success or strict-rejection expectation. It does not claim compatibility with every historical field, and production code was not relaxed for `_hub/docs/order.txt`.

## Review Gate

- Review loop history: [REVIEW_LOOP.md](REVIEW_LOOP.md)
- Shared reviewer memory: [REVIEW_CONTEXT.md](REVIEW_CONTEXT.md)
- Round 49 completed with no new or unresolved P0/P1/P2 from Reviewer A/B/C. Two non-blocking P3 observations are recorded in `REVIEW_LOOP.md`; the review-loop stop condition is satisfied.

## Delivery Package

- [Main local verification package](local-mock-interface-report/REPORT.md)
- [Added-interface report](local-mock-interface-report/additional-ministry-interfaces/REPORT.md)
- [Unified frontend business API guide](frontend-business-api/URL_REQUEST_RESPONSE.md)
- [Operations and ministry protocol guide](local-mock-interface-report/OPS_INTERFACE_GUIDE.md)
- [Added-interface deployment appendix](local-mock-interface-report/additional-ministry-interfaces/OPS_INTERFACE_GUIDE.md)
- [Fresh run results](local-mock-interface-report/additional-ministry-interfaces/run-results.md)

No ZIP is generated. Local green results are self-certification evidence, not production deployment evidence or ministry joint-test evidence.
