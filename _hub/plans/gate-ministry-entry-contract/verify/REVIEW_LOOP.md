# Review Loop

## Round 1 - 2026-07-05 00:20

### Inputs

- Feature: `gate-ministry-entry-contract`
- Services reviewed: `vul`
- Diff range: local worktree diff for T1 routing follow-up
- Plan docs read:
  - `_hub/plans/gate-ministry-entry-contract/feature.yaml`
  - `_hub/plans/gate-ministry-entry-contract/proposal.md`
  - `_hub/plans/gate-ministry-entry-contract/design.md`
  - `_hub/plans/gate-ministry-entry-contract/tasks.md`
  - `_hub/plans/gate-ministry-entry-contract/contract.md`
  - `_hub/plans/gate-ministry-entry-contract/ops.md`

### Reviewer Findings

- Reviewer A: local main-agent review only. No current-feature blocker found for T1 routing.
- Reviewer B: local main-agent review only. Previously failing real-DB `ministry_ctx_code` persistence issue is fixed.
- Reviewer C: local main-agent review only. No new security/ops blocker found in T1; plaintext mock path remains guarded by `DEBUG`.

Note: the full skill workflow calls for three subagents. This run did not spawn subagents because the active tool rules require explicit user permission for subagent/parallel-agent work. A formal three-reviewer loop can be run later if requested.

### Main-Agent Adjudication

| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| Success-response `rspMsgCnt` source still belongs to response-envelope work | Local | P2 | DEFER_OUT_OF_SCOPE | T2 explicitly owns unified response encryption/envelope. T1 scope is routing gate and unknown-subtype behavior. |
| 302/307/309/303 mock cases return `statusCode=133` | Local | P2 | DEFER_OUT_OF_SCOPE | Requests reach handlers; remaining failures are handler/service payload mapping, not dispatcher routing. |

### Code Changes

- Changed files:
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/services/dispatcher.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/formatters/to_detection_task.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/models/detection_task.py`
  - `features/gate-ministry-entry-contract/vul/backend/tests/test_ministry_dispatcher_routing.py`
  - `features/gate-ministry-entry-contract/vul/backend/tests/test_task_commands.py`
- Summary:
  - Added DEBUG-only plaintext mock routing support.
  - Added encrypted decode fallback for current ministry crypto test helpers.
  - Removed fallback routing for unknown subtype.
  - Aligned `ministry_ctx_code` with restored PostgreSQL `smallint` schema.
  - Updated task command tests to `/api/ministry/receive` and removed pytest return warnings.

### Verification

- Commands run:
  - `D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe -m ruff check app\integrations\ministry_conn\services\dispatcher.py app\integrations\ministry_conn\formatters\to_detection_task.py app\models\detection_task.py tests\test_ministry_dispatcher_routing.py tests\test_task_commands.py`
  - `$env:PYTHONPATH='.'; D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe -m pytest tests -q`
  - `D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe tools\run_protocol_refactor_check.py --backend-base-url http://127.0.0.1:8001 --record-dir reports/t1-observe-current/mock-server --mode observe --send-case policy_302 --send-case test_data_307_tst_type_1 --send-case device_cmd_309 --send-case platform_event_303 --send-case unknown_subtype_399 --output reports/t1-observe-current/result.json`
- Result:
  - Ruff: `All checks passed!`
  - Pytest: `13 passed in 8.99s`
  - Mock observe: exit code 0, report `ok=true`

### Deferred / Rejected

- Deferred:
  - T2 response-envelope success-path `rspMsgCnt` normalization.
  - Handler/service mapping for 302/307/309/303 mock cases returning `statusCode=133`.
- Rejected:
  - None.
- Escalated:
  - None.

### Next Step

Stop: no code changes required for current T1 routing review round. Continue with T2/T4 handler and response-envelope work.

## Round 2 - 2026-07-05 07:37

### Inputs

- Feature: `gate-ministry-entry-contract`
- Services reviewed: `vul`
- Diff range: local worktree diff for T2 response envelope/encryption normalization
- Plan docs read:
  - `_hub/plans/gate-ministry-entry-contract/feature.yaml`
  - `_hub/plans/gate-ministry-entry-contract/proposal.md`
  - `_hub/plans/gate-ministry-entry-contract/design.md`
  - `_hub/plans/gate-ministry-entry-contract/tasks.md`
  - `_hub/plans/gate-ministry-entry-contract/contract.md`
  - `_hub/plans/gate-ministry-entry-contract/ops.md`

### Reviewer Findings

- Reviewer A:
  - Response encryption used the local platform public key instead of caller/group key.
  - Successful inner signatures used `success` while outer envelopes returned `success.`.
  - Data-transfer inner responses used legacy `orderType/orderSubType` fields.
  - Statistics subtypes `201/202/203` were registered under the wrong route key.
  - Outer envelope parse errors could bypass encrypted error responses.
  - Final convergence review: no findings requiring code changes.
- Reviewer B:
  - Response encryption used the local platform public key instead of caller/group key.
  - Unified task/work-order handlers returned outer ACK dictionaries as encrypted inner payloads.
  - Password dictionary ACK could return before persistence commit.
  - Malformed inner payloads could still dispatch after JSON parse failure.
  - Data-transfer persistence could commit before response encryption succeeded.
  - Final convergence review after fixes: no findings requiring code changes.
- Reviewer C:
  - Response encryption used the local platform public key instead of caller/group key.
  - Successful inner signatures used `success` while outer envelopes returned `success.`.
  - Caller-key lookup failure could bypass encrypted error envelopes.
  - RegisterHandler non-happy paths returned outer ACK dictionaries.
  - Decrypted ministry payloads were logged verbatim.
  - Final convergence review: no findings requiring code changes.

### Main-Agent Adjudication

| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| Response encryption used local `SM2_PUBLIC_KEY` | A/B/C | P1 | ACCEPT_CURRENT_FEATURE | T2 requires caller/group/platform key semantics to be correct. |
| Success signature text mismatched outer `statusText` | A/C | P2 | ACCEPT_CURRENT_FEATURE | Inner `sign` must match returned envelope fields. |
| Task/work-order handlers returned outer ACK dictionaries | B | P1 | ACCEPT_CURRENT_FEATURE | Dispatcher now encrypts handler output as inner payload. |
| Data-transfer inner responses used `orderType/orderSubType` | A | P1 | ACCEPT_CURRENT_FEATURE | Contract requires `dataType/dataSubType` for data-transfer paths. |
| Password dictionary ACK before commit | B | P2 | ACCEPT_CURRENT_FEATURE | Success ACK must not precede durable command persistence. |
| Caller-key lookup failure bypassed encrypted errors | C | P2 | ACCEPT_CURRENT_FEATURE | Error envelope must survive DB lookup failures where group key is available. |
| RegisterHandler non-happy paths returned outer ACK dictionaries | C | P2 | ACCEPT_CURRENT_FEATURE | Duplicate/unsupported paths must still return inner payloads. |
| `201/202/203` registered under wrong route key | A/B/C | P1 | ACCEPT_CURRENT_FEATURE | Normative `dataType=1` stats messages must route to RegisterHandler. |
| Malformed inner payloads still dispatched | B | P2 | ACCEPT_CURRENT_FEATURE | Bad decrypted payloads must return decode error without persistence. |
| Decrypted payloads logged verbatim | C | P2 | ACCEPT_CURRENT_FEATURE | Logs should keep route metadata, not encrypted payload contents. |
| Outer envelope parse errors bypassed encrypted errors | A | P2 | ACCEPT_CURRENT_FEATURE | Invalid outer JSON must return encrypted `param_decode_error`. |
| Data-transfer commit before response encryption | B | P2 | ACCEPT_CURRENT_FEATURE | Moving encryption to dispatcher created a persistence/ACK ordering risk. |

### Code Changes

- Changed files:
  - `features/gate-ministry-entry-contract/vul/backend/app/api/data_transfer.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/api/work_order.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/handlers/base.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/handlers/pwd_dict_sync_handler.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/handlers/register_handler.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/handlers/registry.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/handlers/task_handler.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/handlers/ticket_handler.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/handlers/vul_sync_handler.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/services/dispatcher.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/models/platform_extra.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/services/data_transfer_service.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/services/task_service.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/services/work_order_service.py`
  - `features/gate-ministry-entry-contract/vul/backend/tests/test_ministry_dispatcher_routing.py`
  - `features/gate-ministry-entry-contract/vul/backend/tests/test_ministry_response_payloads.py`
- Summary:
  - Dispatcher owns final response encryption for success and error envelopes.
  - Response headers use `X-Enc-Key`, `X-Enc-Key-G`, `X-Enc-Nonce`, and `X-Enc-Auth-Tag`.
  - Recipient key resolution uses `Platform.public_key` by `orgCode/ispCode`, falling back only to `SM2_GROUP_PUBLIC_KEY`.
  - Service/handler outputs are plain inner payloads; data-transfer uses `dataType/dataSubType`, task/work-order uses `orderType/orderSubType`.
  - `201/202/203` route as `dataType=1`; `301-309` route as `dataType=2`.
  - Bad outer/inner payloads return encrypted `param_decode_error` without routing.
  - Ministry logs no longer include decrypted payload bodies.
  - Data-transfer persistence commits after response encryption succeeds, rolling back pending sessions on response construction failure.

### Verification

- Commands run:
  - `D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe -m ruff check <touched T2 files>`
  - `D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe -m py_compile <touched T2 Python modules>`
  - `$env:PYTHONPATH='.'; D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe -m pytest tests\test_ministry_dispatcher_routing.py tests\test_ministry_response_payloads.py -q`
  - `D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe tools\send_case.py --case policy_302 --base-url http://127.0.0.1:8001 --plain`
  - `D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe tools\send_case.py --case unknown_subtype_399 --base-url http://127.0.0.1:8001 --plain`
- Result:
  - Ruff: `All checks passed!`
  - Py compile: passed
  - Pytest: `39 passed, 2 warnings`
  - Backend restarted on port `8001`, latest observed PID `11904`
  - `GET /api/ministry/receive`: `405`
  - `policy_302`: HTTP `200`, `statusCode=0`, `statusText=success.`
  - `unknown_subtype_399`: HTTP `200`, `statusCode=1`, `statusText=ID不存在`
  - Header spot-check: `rspMsgCnt` plus all four `X-Enc-*` headers present

### Deferred / Rejected

- Deferred:
  - Duplicate `orderID` idempotency/replay policy for real persisted business rows remains in T4 audit/idempotency scope.
  - Formal outbound mock evidence remains limited because inbound receive cases do not trigger backend outbound calls.
- Rejected:
  - None.
- Escalated:
  - None.

### Next Step

Stop: no code changes required after final convergence review. Continue with the next task after committing T2.

## Round 3 - 2026-07-05 08:20

### Inputs

- Feature: `gate-ministry-entry-contract`
- Services reviewed: `vul`
- Diff range: updated local worktree diff for T2 response envelope plus command ACK pending-commit follow-up
- Plan docs read:
  - `_hub/plans/gate-ministry-entry-contract/feature.yaml`
  - `_hub/plans/gate-ministry-entry-contract/proposal.md`
  - `_hub/plans/gate-ministry-entry-contract/design.md`
  - `_hub/plans/gate-ministry-entry-contract/tasks.md`
  - `_hub/plans/gate-ministry-entry-contract/contract.md`
  - `_hub/plans/gate-ministry-entry-contract/ops.md`

### Reviewer Findings

- Reviewer A (Volta):
  - Found that delayed scheduler callbacks for ticket/task ACK paths bypassed the old service-layer guard and would schedule non-scan task types.
  - Final focused review after the guard fix: no findings requiring code changes.
- Reviewer B (Laplace):
  - Final focused review after command ACK pending-commit changes: no findings requiring code changes.
- Reviewer C (Newton):
  - Found that command ACK paths could commit before encrypted ACK construction.
  - After pending-commit changes: no findings requiring code changes.
  - Confirmed `Task.order_id` versus `DetectionTask.ministry_order_id` duplicate-check mismatch does not block T2 response-envelope safety and fits T4 idempotency scope.

### Main-Agent Adjudication

| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| Command ACK paths could commit before encrypted ACK construction | Newton | P2 | ACCEPT_CURRENT_FEATURE | T2 moved response encryption to dispatcher, so persistence must not commit until encrypted response construction succeeds. |
| Delayed scheduler callbacks bypassed task-type eligibility guard | Volta | P2 | ACCEPT_CURRENT_FEATURE | The pending-commit fix must preserve the previous domain behavior that only `VUL_SCAN` and `WEAK_PWD_SCAN` tasks are scheduler-registered. |
| `Task.order_id` versus `DetectionTask.ministry_order_id` duplicate-check mismatch | Newton | P2 | DEFER_OUT_OF_SCOPE | This is a replay/idempotency policy issue, not a T2 response-envelope blocker; T4 owns audit/idempotency. |

### Code Changes

- Changed files:
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/handlers/base.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/handlers/pwd_dict_sync_handler.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/handlers/task_handler.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/handlers/ticket_handler.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/handlers/vul_sync_handler.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/services/dispatcher.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/services/task_service.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/services/ticket_service.py`
  - `features/gate-ministry-entry-contract/vul/backend/tests/test_ministry_dispatcher_routing.py`
  - `features/gate-ministry-entry-contract/vul/backend/tests/test_ministry_response_payloads.py`
- Summary:
  - Added `PendingCommitResponse` support for deferred session commit/rollback and optional after-commit callbacks.
  - Dispatcher now encrypts pending ACK payloads before committing handler sessions, and rolls back if response construction fails.
  - Ticket/task/pwd/vul handlers return pending responses instead of committing before the encrypted ACK exists.
  - Ticket/task scheduler registration and vulnerability background sync run only after commit succeeds.
  - Ticket/task delayed scheduler registration preserves the existing `VUL_SCAN`/`WEAK_PWD_SCAN` eligibility guard.

### Verification

- Commands run:
  - `D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe -m ruff check <all touched T2 backend files and tests>`
  - `D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe -m py_compile <all touched T2 backend modules>`
  - `D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe -m pytest backend\tests\test_ministry_dispatcher_routing.py backend\tests\test_ministry_response_payloads.py -q`
  - `D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe tools\send_case.py --case policy_302 --base-url http://127.0.0.1:8001`
  - `D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe tools\send_case.py --case unknown_subtype_399 --base-url http://127.0.0.1:8001`
- Result:
  - Ruff: `All checks passed!`
  - Py compile: passed
  - Pytest: `44 passed, 2 warnings`
  - Backend restarted on port `8001`, latest observed PID `41968`
  - `policy_302`: HTTP `200`, `statusCode=0`, `statusText=success.`, all four `X-Enc-*` headers present
  - `unknown_subtype_399`: HTTP `200`, `statusCode=1`, `statusText=ID不存在`

### Deferred / Rejected

- Deferred:
  - Duplicate `orderID` idempotency/replay policy for real persisted business rows remains in T4 audit/idempotency scope.
  - Formal outbound mock evidence remains limited because inbound receive cases do not trigger backend outbound calls.
- Rejected:
  - None.
- Escalated:
  - None.

### Next Step

Stop: no findings requiring code changes after final focused convergence review. Commit T2, then continue with T3 `/api/ministry/file`.

## Round 4 - 2026-07-05 08:55

### Inputs

- Feature: `gate-ministry-entry-contract`
- Services reviewed: `vul`
- Diff range: local worktree diff for T3 `/api/ministry/file`
- Plan docs read:
  - `_hub/plans/gate-ministry-entry-contract/feature.yaml`
  - `_hub/plans/gate-ministry-entry-contract/proposal.md`
  - `_hub/plans/gate-ministry-entry-contract/design.md`
  - `_hub/plans/gate-ministry-entry-contract/tasks.md`
  - `_hub/plans/gate-ministry-entry-contract/contract.md`
  - `_hub/plans/gate-ministry-entry-contract/ops.md`

### Reviewer Findings

- Reviewer A (Volta):
  - Found file metadata signature verification still used local `SM2_PUBLIC_KEY`; accepted and fixed.
  - Final focused review: no findings requiring code changes.
- Reviewer B (Laplace):
  - No findings requiring code changes.
  - Final focused review after caller-key fix: no findings requiring code changes.
- Reviewer C (Newton):
  - Found group-key fallback could be used for inbound file metadata signature verification; accepted and fixed.
  - Final focused review: no findings requiring code changes.

### Main-Agent Adjudication

| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| File metadata signature used local platform public key | Volta | P1 | ACCEPT_CURRENT_FEATURE | Contract says inbound `sign` is verified with caller public key; local public key is not a caller key. |
| Group-key fallback used for inbound metadata authentication | Newton | P1 | ACCEPT_CURRENT_FEATURE | Group key fallback is acceptable for encrypted error responses, not for authenticating inbound file metadata. |

### Code Changes

- Changed files:
  - `features/gate-ministry-entry-contract/vul/backend/app/config.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/routers/inbound.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/services/dispatcher.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/services/file_services.py`
  - `features/gate-ministry-entry-contract/vul/backend/tests/test_ministry_file_endpoint.py`
- Summary:
  - Added `/api/ministry/file` to JWT exempt URLs.
  - File endpoint passes `X-Enc-Key-G` into the file service and returns encrypted envelopes with `X-Enc-*` response headers.
  - File metadata decrypt uses ministry inbound crypto and file decrypt uses private-key paths, with group private-key fallback only for `X-Enc-Key-G`.
  - Added exact caller-key lookup for inbound authentication; response fallback remains separate.
  - File metadata signature verification uses exact caller public key and rejects processing when it is unavailable.

### Verification

- Commands run:
  - `D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe -m ruff check backend\app\config.py backend\app\integrations\ministry_conn\routers\inbound.py backend\app\integrations\ministry_conn\services\file_services.py backend\app\integrations\ministry_conn\services\dispatcher.py backend\tests\test_ministry_file_endpoint.py backend\tests\test_ministry_dispatcher_routing.py backend\tests\test_ministry_response_payloads.py`
  - `D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe -m pytest backend\tests\test_ministry_file_endpoint.py backend\tests\test_ministry_dispatcher_routing.py backend\tests\test_ministry_response_payloads.py -q`
  - `D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe -m py_compile backend\app\config.py backend\app\integrations\ministry_conn\routers\inbound.py backend\app\integrations\ministry_conn\services\file_services.py backend\app\integrations\ministry_conn\services\dispatcher.py backend\tests\test_ministry_file_endpoint.py`
  - Multipart `POST http://127.0.0.1:8001/api/ministry/file` with invalid encrypted args
  - `D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe tools\send_case.py --case policy_302 --base-url http://127.0.0.1:8001`
- Result:
  - Ruff: `All checks passed!`
  - Pytest: `49 passed, 2 warnings`
  - Py compile: passed
  - Backend restarted on port `8001`, latest observed PID `26140`
  - `/api/ministry/file`: HTTP `200`, `statusCode=133`, `statusText=系统异常`, all four `X-Enc-*` response headers present
  - `/api/ministry/receive` `policy_302`: HTTP `200`, `statusCode=0`, `statusText=success.`

### Deferred / Rejected

- Deferred:
  - Full happy-path encrypted multipart fixture for reusable contract tests remains in T5 contract-test expansion.
- Rejected:
  - None.
- Escalated:
  - None.

### Next Step

Stop: no findings requiring code changes after final focused convergence review. Commit T3, then continue with T4 audit/idempotency.

## Round 5 - 2026-07-05 10:05

### Inputs

- Feature: `gate-ministry-entry-contract`
- Services reviewed: `vul`
- Diff range: local worktree diff for T4 audit/idempotency/replay
- Plan docs read:
  - `_hub/plans/gate-ministry-entry-contract/feature.yaml`
  - `_hub/plans/gate-ministry-entry-contract/proposal.md`
  - `_hub/plans/gate-ministry-entry-contract/design.md`
  - `_hub/plans/gate-ministry-entry-contract/tasks.md`
  - `_hub/plans/gate-ministry-entry-contract/contract.md`
  - `_hub/plans/gate-ministry-entry-contract/ops.md`

### Reviewer Findings

- Reviewer A (Volta):
  - Found business duplicate fallback used exact-one-row semantics, which could miss multi-row `305/306` duplicates.
  - Final review: no findings requiring code changes.
- Reviewer B (Laplace):
  - Found in-flight `received` reservation stealing by duplicate requests.
  - Found malformed retry could demote terminal audit rows to `failed`.
  - Found in-flight duplicate could terminalize before the owner request succeeded.
  - Found stale `received` audit plus existing business row should replay success instead of returning in-flight error.
  - Final review: no findings requiring code changes.
- Reviewer C (Newton):
  - Found terminal audit `request_id` overwrite could bypass `308/309` replay.
  - Found audit reservation fail-open could allow idempotent data routes to mutate business tables without audit state.
  - Found in-flight duplicate should not receive success before the owner commits.
  - Final review: no findings requiring code changes.

### Main-Agent Adjudication

| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| Terminal audit `request_id` overwrite can bypass replay | Newton | P1 | ACCEPT_CURRENT_FEATURE | `308/309` rely on audit as the replay gate. |
| Audit reservation fail-open for idempotent data routes | Newton | P1 | ACCEPT_CURRENT_FEATURE | T4 audit state is part of the idempotency gate. |
| In-flight `received` reservation stealing | Laplace | P1 | ACCEPT_CURRENT_FEATURE | Duplicate requests must not become the owner reservation. |
| Malformed retry demotes terminal audit rows | Laplace | P1 | ACCEPT_CURRENT_FEATURE | Terminal replay state must survive bad retries. |
| In-flight duplicate terminalizes before owner succeeds | Laplace | P1 | ACCEPT_CURRENT_FEATURE | Non-owner duplicates must not mark owner work as successful. |
| In-flight duplicate receives success before owner commits | Newton | P1 | ACCEPT_CURRENT_FEATURE | Duplicate callers must not receive success while durable owner work is unresolved. |
| Stale `received` with existing business row returns in-flight error | Laplace | P1 | ACCEPT_CURRENT_FEATURE | If durable business state exists, fallback-capable routes should replay success. |
| Business duplicate fallback uses exact-one-row semantics | Volta | P2 | ACCEPT_CURRENT_FEATURE | Multi-row routes such as `305/306` need existence checks, not exact-one checks. |

### Code Changes

- Changed files:
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/handlers/register_handler.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/services/audit.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/integrations/ministry_conn/services/dispatcher.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/models/ministry_audit.py`
  - `features/gate-ministry-entry-contract/vul/backend/app/models/__init__.py`
  - `features/gate-ministry-entry-contract/vul/backend/sql/vul.sql`
  - `features/gate-ministry-entry-contract/vul/backend/tests/test_ministry_audit_replay.py`
  - `features/gate-ministry-entry-contract/vul/backend/tests/test_ministry_dispatcher_routing.py`
- Summary:
  - Added `ministry_message_audit` model/table for raw outer body, headers, inner message, response body, status, error, route, and replay count.
  - Dispatcher records received/failed/responded states and fails closed for idempotent data routes when audit reservation cannot be persisted.
  - RegisterHandler checks audit and business-table fallback before invoking `DataTransferService`.
  - `201-203` and `301-307` use business `order_id` fallback; `308/309` use audit reservation/replay state.
  - Existing `received/responded/replayed` audit ownership cannot be stolen by later `received` writes.
  - Terminal audit rows are not demoted by malformed retries.
  - In-flight duplicates do not call service and receive non-success until the owner request reaches durable success; stale `received` with existing business row replays success.
  - Business duplicate fallback now uses an existence query with `limit(1)`.
  - Local PostgreSQL `vul` database was updated with the new audit table DDL.

### Verification

- Commands run:
  - `D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe -m ruff check <T4 touched modules and T1-T3 regression tests>`
  - `D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe -m pytest backend\tests\test_ministry_audit_replay.py backend\tests\test_ministry_dispatcher_routing.py backend\tests\test_ministry_response_payloads.py backend\tests\test_ministry_file_endpoint.py -q`
  - `D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe -m py_compile <T4 touched modules/tests>`
  - Local PostgreSQL DDL apply/column verification for `ministry_message_audit` in database `vul`.
  - Local PostgreSQL dispatcher spot for `dataSubType=307` audit write.
  - Local PostgreSQL duplicate `dataSubType=308` spot with fake service.
- Result:
  - Ruff: `All checks passed!`
  - Pytest: `74 passed, 2 warnings`
  - Py compile: passed
  - `ministry_message_audit` exists in local `vul` database with expected columns.
  - `307` audit spot: HTTP `200`, status `responded`, route `[2, 307]`, inner subtype `307`, response status `0`.
  - `308` replay spot: first HTTP `200`, second HTTP `200`, fake service calls `1`, audit status `responded`, replay count `1`, route `[2, 308]`.

### Deferred / Rejected

- Deferred:
  - Full reusable contract-test template remains T5 scope.
  - Production migration packaging remains project deployment scope because this repo has no Alembic versions directory.
- Rejected:
  - None.
- Escalated:
  - None.

### Next Step

Stop: no findings requiring code changes after final reviewer convergence. Commit T4, then continue with T5 contract tests.

## Round 6 - 2026-07-05 10:45

### Inputs

- Feature: `gate-ministry-entry-contract`
- Services reviewed: `vul`
- Diff range: local worktree diff for T5 reusable contract-test templates
- Plan docs read:
  - `_hub/plans/gate-ministry-entry-contract/feature.yaml`
  - `_hub/plans/gate-ministry-entry-contract/proposal.md`
  - `_hub/plans/gate-ministry-entry-contract/design.md`
  - `_hub/plans/gate-ministry-entry-contract/tasks.md`
  - `_hub/plans/gate-ministry-entry-contract/contract.md`
  - `_hub/plans/gate-ministry-entry-contract/ops.md`
  - `_hub/plans/gate-ministry-entry-contract/t5-contract-tests-plan.md`

### Reviewer Findings

- Local review only. The active tool rules require explicit user permission for subagent/parallel-agent work, so no subagents were spawned.
- Found the first helper version carried endpoint metadata in a fake `_contract_endpoint` envelope field.
- Found the path-contract test initially double-prefixed `APIRouter` route paths.
- No remaining blocker after fixes.

### Main-Agent Adjudication

| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| Fake `_contract_endpoint` field made the outer envelope less faithful to real ministry requests | Local | P2 | ACCEPT_CURRENT_FEATURE | Contract tests should keep the request body limited to real outer-envelope fields. |
| Route-path assertion double-prefixed `/api/ministry` | Local | P3 | ACCEPT_CURRENT_FEATURE | `APIRouter.routes` already exposes full route paths in this app; the test needed to assert those directly. |

### Code Changes

- Changed files:
  - `features/gate-ministry-entry-contract/vul/backend/tests/ministry_contract_templates.py`
  - `features/gate-ministry-entry-contract/vul/backend/tests/test_ministry_contract_templates.py`
- Summary:
  - Added reusable `ReceiveContractCase` and `FileContractCase` templates.
  - Added minimum success coverage for interfaces 15, 17, 24, 29, and 33.
  - Added negative templates for unknown subtype and audit-reservation failure.
  - Added explicit route-path assertions for `/api/ministry/receive` and `/api/ministry/file`.
  - Kept the T5 scope to existing-entry contract verification; no Zheng Yufei new-interface feature implementation was added.

### Verification

- Commands run:
  - `conda run -n vul-backend-py311 python -m pytest tests\test_ministry_contract_templates.py -q`
  - `conda run -n vul-backend-py311 python -m pytest tests\test_ministry_contract_templates.py tests\test_ministry_dispatcher_routing.py tests\test_ministry_file_endpoint.py tests\test_ministry_audit_replay.py tests\test_ministry_response_payloads.py -q`
  - `conda run -n vul-backend-py311 python -m pytest tests -q`
  - `conda run -n vul-backend-py311 ruff check tests\test_ministry_contract_templates.py tests\ministry_contract_templates.py`
  - `conda run -n vul-backend-py311 python -m py_compile tests\test_ministry_contract_templates.py tests\ministry_contract_templates.py`
- Result:
  - Focused T5 pytest: `9 passed, 1 warning`
  - Related ministry regression pytest: `83 passed, 2 warnings`
  - Broader backend tests: `91 passed, 2 warnings`
  - Ruff: `All checks passed!`
  - Py compile: passed

### Deferred / Rejected

- Deferred:
  - Future rows for 5/6, 7/8, 17-22, and 29-32 remain simple case-table expansion.
  - Full real-crypto multipart integration fixture remains outside this T5 unit contract-template scope.
- Rejected:
  - Adding production code for Zheng Yufei's new interfaces in T5.
- Escalated:
  - None.

### Next Step

Stop: T5 contract-test template has no remaining review blocker. Commit T5, then move to the next uncompleted phase after the project owner confirms the next scope.

## Round 7 - 2026-07-05 12:39

### Inputs

- Feature: `gate-ministry-entry-contract`
- Stable mock repo: `D:\work\multi-feature_cheng\ministry-mock-suite`
- Stable mock commit: `114c488 test: add semantic compare case manifest`
- Stable test repo: `D:\work\multi-feature_cheng\cheng-acceptance-tests`
- Stable test commit: `737accd test: add ministry semantic compare harness`
- Baseline backend worktree: `D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul-master-baseline`
- Baseline branch: `codex/verify-master-baseline`, created from `master`
- Feature backend worktree: `D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul`
- Feature branch: `zheng/20260702/feature/gate-ministry-entry-contract`
- Evidence directory: `D:\work\multi-feature_cheng\_hub\plans\gate-ministry-entry-contract\verify\semantic-compare`

### Reviewer Findings

- Two subagents ran the same fixed probe harness against different backend worktrees.
- Baseline probe generated `semantic-compare/baseline.json` and `semantic-compare/baseline.md`.
- Feature probe generated `semantic-compare/feature.json` and `semantic-compare/feature.md`.
- Main thread compared both JSON reports and generated `semantic-compare/compare.json` and `semantic-compare/compare.md`.
- No regression was detected by the semantic comparison gate.

### Semantic Comparison

| case | classification | baseline statusCode | feature statusCode |
| --- | --- | ---: | ---: |
| `policy_302` | `expected_fix` | 7 | 0 |
| `test_data_307_tst_type_1` | `expected_fix` | 7 | 0 |
| `device_cmd_309` | `expected_fix` | 7 | 0 |
| `platform_event_303` | `expected_fix` | 7 | 0 |
| `unknown_subtype_399` | `expected_fix` | 7 | 1 |

### Verification

- Commands run:
  - `conda run -n vul-backend-py311 python -m pytest tests\test_semantic_compare_manifest.py -q` in the stable mock repo
  - `conda run -n vul-backend-py311 python -m pytest -q` in the stable mock repo
  - `conda run -n vul-backend-py311 python -m pytest tests\blackbox\ministry\test_semantic_compare.py -q` in the stable test repo
  - `conda run -n vul-backend-py311 python -m pytest -q` in the stable test repo
  - `conda run -n vul-backend-py311 python tools\run_ministry_semantic_probe.py ...` for baseline
  - `conda run -n vul-backend-py311 python tools\run_ministry_semantic_probe.py ...` for feature
  - `conda run -n vul-backend-py311 python tools\compare_ministry_semantic_reports.py --baseline-json ... --feature-json ... --output-json ... --output-md ...`
- Result:
  - Mock manifest focused pytest: `2 passed`
  - Stable mock repo pytest: `8 passed`
  - Semantic harness focused pytest: `4 passed`
  - Stable test repo pytest: `15 passed, 4 skipped`
  - Semantic compare CLI: exit code `0`
  - Compare verdict: `PASS`

### Deferred / Rejected

- Deferred:
  - Baseline `.env.dev` still contains old host values because the comparison run used process-level local PostgreSQL/Redis overrides instead of editing the baseline worktree.
  - The `conda run` server wrapper emitted a Windows GBK `UnicodeEncodeError` while flushing backend output after probe completion; the JSON/MD evidence was written correctly.
- Rejected:
  - Directly testing on `master`; the baseline used `codex/verify-master-baseline`.
  - Switching or modifying the stable mock/test repos during branch comparison.
- Escalated:
  - None.

### Next Step

Stop: baseline-vs-feature semantic comparison passed. The next development phase can use the fixed mock/test repos and the generated semantic-compare evidence as the branch-equivalence gate.
