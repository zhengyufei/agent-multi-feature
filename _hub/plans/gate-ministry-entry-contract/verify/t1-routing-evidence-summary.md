# T1 Routing Evidence Summary

Date: 2026-07-05 00:16 +08:00

## Scope

T1 finished and re-verified the unified inbound routing gate for `vul/backend` against local real PostgreSQL and Redis.

Changed files:

- `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/services/dispatcher.py`
- `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/formatters/to_detection_task.py`
- `features/gate-ministry-entry-contract/vul/backend/app/models/detection_task.py`
- `features/gate-ministry-entry-contract/vul/backend/tests/test_ministry_dispatcher_routing.py`
- `features/gate-ministry-entry-contract/vul/backend/tests/test_task_commands.py`
- `_hub/plans/gate-ministry-entry-contract/feature.yaml`
- `_hub/plans/gate-ministry-entry-contract/tasks.md`

The previous baseline report remains unchanged:

- `_hub/plans/gate-ministry-entry-contract/verify/baseline-evidence-summary.md`

## Implementation

- Added a local/mock plaintext `reqMsgCnt` path for `/api/ministry/receive`, guarded by `settings.DEBUG`.
- Kept encrypted request handling as the normal path.
- Added encrypted payload fallback through `app.integrations.ministry_conn.crypto.decrypt_inbound` so local ministry command tests use the same crypto path as the current test helpers.
- Normalized routing fields so both `orderType/orderSubType` and `dataType/dataSubType` map to the handler registry.
- Removed dispatcher fallback routing. Unknown subtypes now return `L2ResponseCode.id_not_found` instead of being routed to an arbitrary handler under the same `orderType`.
- Passed normalized envelope data to handlers so mock/plain envelopes and encrypted envelopes use the same downstream shape.
- Fixed `DetectionTask.ministry_ctx_code` ORM mapping to match the restored PostgreSQL schema (`smallint`) and converted inbound `ctxCode` to `int` before persistence.
- Updated the task command integration tests to use the mounted `/api/ministry/receive` path.
- Cleaned pytest-return warnings in `tests/test_task_commands.py`.

## Local Environment

- Python: `D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe`
- Ruff: `ruff 0.15.20`
- Backend: `uvicorn app.main:app --host 0.0.0.0 --port 8001`
- PostgreSQL: local restored `vul` database, user `postgres`, password `postgres`
- Redis: local WSL Redis exposed on `127.0.0.1:6379`

PostgreSQL schema check:

```text
column_name              data_type
----------------------   ---------
ministry_ctx_code        smallint
ministry_order_sub_type  smallint
ministry_order_type      smallint
ministry_reply_status    smallint
```

## Verification

Lint:

```powershell
D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe -m ruff check `
  app\integrations\ministry_conn\services\dispatcher.py `
  app\integrations\ministry_conn\formatters\to_detection_task.py `
  app\models\detection_task.py `
  tests\test_ministry_dispatcher_routing.py `
  tests\test_task_commands.py
```

Result:

```text
All checks passed!
```

Backend tests:

```powershell
$env:PYTHONPATH='.'
D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe -m pytest tests -q
```

Result:

```text
13 passed in 8.99s
```

Mock observe against real local PG/Redis backend:

```powershell
D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe tools\run_protocol_refactor_check.py `
  --backend-base-url http://127.0.0.1:8001 `
  --record-dir reports/t1-observe-current/mock-server `
  --mode observe `
  --send-case policy_302 `
  --send-case test_data_307_tst_type_1 `
  --send-case device_cmd_309 `
  --send-case platform_event_303 `
  --send-case unknown_subtype_399 `
  --output reports/t1-observe-current/result.json
```

Result: command exit code 0, mock report `ok=true`.

Stored result:

- `features/gate-ministry-entry-contract/cheng-mock-suite/reports/t1-observe-current/result.json`

Observed backend responses:

- `policy_302`: HTTP 200, backend `statusCode=133`
- `test_data_307_tst_type_1`: HTTP 200, backend `statusCode=133`
- `device_cmd_309`: HTTP 200, backend `statusCode=133`
- `platform_event_303`: HTTP 200, backend `statusCode=133`
- `unknown_subtype_399`: HTTP 200, backend `statusCode=1`

Interpretation:

- The previous `statusCode=7` decode gate is cleared for local/mock plaintext envelopes and encrypted task-command envelopes.
- `unknown_subtype_399` now takes the explicit unknown-subtype path.
- The encrypted task-command integration suite now passes against real local PostgreSQL and Redis.
- Known 302/307/309/303 mock cases now reach their handlers and fail later inside business persistence/field mapping. That remains outside T1 routing and should feed the next implementation stage.

## Review

Findings:

- No blocking issue found in the T1 dispatcher diff after review.
- Plaintext mock support is guarded by `DEBUG=true`; encrypted requests remain required outside debug mode.
- Fallback routing has been removed at the dispatcher level, matching the T1 completion criteria.
- The previous real-DB failure on `detection_task.ministry_ctx_code` was a code/schema mismatch. The restored production-like schema uses `smallint`, so the ORM model and formatter now match it.

Residual risks and follow-up:

- 302/307/309/303 mock cases still return `statusCode=133`. Next stage should adapt the related handler/service payload mapping and required-field defaults.
- `_hub/board.md` was not regenerated in this pass; do not hand-edit it.
