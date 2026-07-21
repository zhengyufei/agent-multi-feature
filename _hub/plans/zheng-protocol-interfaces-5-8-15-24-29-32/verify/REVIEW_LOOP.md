# Review Loop

Feature: `zheng-protocol-interfaces-5-8-15-24-29-32`

## Round 1 - 2026-07-06 00:31

### Inputs
- Feature: `zheng-protocol-interfaces-5-8-15-24-29-32`
- Services reviewed: `vul`, `cheng-mock-suite`, `cheng-acceptance-tests`
- Diff range: uncommitted feature worktree diff against `zheng/20260702/feature/gate-ministry-entry-contract`
- Plan docs read: `feature.yaml`, `proposal.md`, `design.md`, `contract.md`, `ops.md`, `tasks.md`, `verify/EVIDENCE.md`

### Reviewer Findings
- Reviewer A: 5 findings: product workorder fields/callback closure, warning callback correlation, interface32 file correlation, interface31 hash policy, mock-suite negative cases.
- Reviewer B: 1 finding: interface6 callback did not update the interface5 workorder.
- Reviewer C: 4 findings: callbacks ACKed without updating local work items, interface32 metadata/file-channel correlation, required evidence payload validation, interface31 hash policy evidence.

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| Product workorder request fields and callback closure were not persisted as a workorder loop | A | P1 | ACCEPT_CURRENT_FEATURE | Interfaces 5/6 require local business state, not only ACK/detection-task evidence. |
| Interface6 callback did not update the interface5 workorder | B | P1 | DUPLICATE | Same root issue as Reviewer A's product workorder closure finding. |
| Warning task callback used a non-correlated orderID and replayed instead of updating existing task evidence | A | P2 | ACCEPT_CURRENT_FEATURE | Interfaces 7/8 must form one task loop using the same deterministic order suffix. |
| Callbacks ACKed without updating original local work item | C | P2 | DUPLICATE | Covered by accepted workorder and warning-task callback findings. |
| Interface32 metadata could not be correlated to file-channel chunks | A | P1 | ACCEPT_CURRENT_FEATURE | Interface32/33 acceptance requires preserving a protocol file identifier for later file-channel correlation. |
| Interface32 metadata/file-channel correlation was incomplete | C | P2 | DUPLICATE | Same root issue as Reviewer A's interface32 correlation finding. |
| Interface31 hash/chainHash policy was neither verified nor documented | A | P2 | ACCEPT_CURRENT_FEATURE | The feature plan requires either verification or explicit local recompute policy evidence. |
| Interface31 hash policy not evidenced | C | P3 | DUPLICATE | Same root issue as Reviewer A's interface31 hash-policy finding. |
| Mock suite lacked negative cases for required params and invalid subtype | A | P2 | ACCEPT_CURRENT_FEATURE | Mock suite acceptance criteria require success and negative protocol coverage. |
| Required evidence payloads could succeed with missing business fields | C | P2 | ACCEPT_CURRENT_FEATURE | Interfaces 30/31/32 need required-field rejection, not fallback ACK. |

### Code Changes
- Changed files:
  - `vul/backend/app/integrations/ministry_conn/handlers/ticket_handler.py`
  - `vul/backend/app/integrations/ministry_conn/handlers/task_handler.py`
  - `vul/backend/app/integrations/ministry_conn/services/task_service.py`
  - `vul/backend/app/services/work_order_service.py`
  - `vul/backend/app/services/data_transfer_service.py`
  - `vul/backend/tests/ministry_contract_templates.py`
  - `vul/backend/tests/test_ministry_dispatcher_routing.py`
  - `vul/backend/tests/test_zheng_protocol_business_minimum.py`
  - `cheng-mock-suite/tests/test_cases.py`
  - `cheng-mock-suite/tests/test_fixtures.py`
  - `cheng-mock-suite/fixtures/receive/*.json`
  - `cheng-acceptance-tests/tests/common/ministry/cases.py`
  - `cheng-acceptance-tests/tests/blackbox/ministry/test_receive_contract.py`
- Summary:
  - Routed product workorder subtypes `11/12/21/22` to workorder-specific handling and persisted request/callback protocol fields.
  - Updated warning task callbacks to update existing task evidence instead of replaying unchanged state.
  - Added required-field validation for platform status/log/file metadata.
  - Preserved explicit interface32 `fileID`/`fileId` for file-channel correlation.
  - Documented and tested interface31 local ledger hash recompute policy.
  - Added mock-suite negative mutations for missing required params and invalid subtype.

### Verification
- Commands run:
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests -q`
  - `conda run --no-capture-output -n vul-backend-py311 ruff check <changed backend files>`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 ruff check tests\test_cases.py tests\test_fixtures.py` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest --collect-only -q` in `cheng-acceptance-tests`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-acceptance-tests`
  - `conda run --no-capture-output -n vul-backend-py311 ruff check tests\blackbox\ministry\test_receive_contract.py tests\common\ministry\cases.py` in `cheng-acceptance-tests`
  - `rg -n "TODO|todo|placeholder|占位|待办" <changed feature files>`
- Result:
  - Backend: `170 passed, 2 warnings`
  - Backend ruff: `All checks passed!`
  - Mock suite: `44 passed`
  - Mock ruff: `All checks passed!`
  - Acceptance collect: `21 tests collected`
  - Acceptance default: `17 passed, 4 skipped`
  - Acceptance ruff: `All checks passed!`
  - Hygiene scan: no matches in changed files

### Deferred / Rejected
- Deferred: none.
- Rejected: none.
- Escalated: none.

### Next Step
- Continue to round 2 because Round 1 had accepted current-feature P1/P2 findings that were fixed after the review; a fresh full review is required to satisfy the stop condition.

## Round 2 - 2026-07-06 01:06

### Inputs
- Feature: `zheng-protocol-interfaces-5-8-15-24-29-32`
- Services reviewed: `vul`, `cheng-mock-suite`, `cheng-acceptance-tests`
- Diff range: uncommitted feature worktree diff after Round 1 fixes
- Plan docs read: `feature.yaml`, `proposal.md`, `design.md`, `contract.md`, `ops.md`, `tasks.md`, `verify/EVIDENCE.md`, `verify/REVIEW_LOOP.md`

### Reviewer Findings
- Reviewer A: 3 findings: product workorder retry idempotency, interface6 ACK without correlated workorder, required-field validation gaps for 7/8/15/29.
- Reviewer B: 2 findings: warning callback dispatcher/audit commit failure, product workorder request/callback retry idempotency gaps.
- Reviewer C: 3 findings: policy/event inputs ACKed as success, business error ACK signatures signed as success, mock negative cases did not assert expected rejection behavior.

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| Warning callback cannot commit after its request through dispatcher/audit | B | P1 | ACCEPT_CURRENT_FEATURE | Interface 8 intentionally reuses the interface 7 orderID, so the audit owner fence needed a callback-specific path. |
| Product workorders bypass retry idempotency | B | P1 | ACCEPT_CURRENT_FEATURE | Interfaces 5/6 must tolerate ministry retries without duplicate inserts or audit owner failures. |
| Product workorder retries are not idempotent | A | P2 | DUPLICATE | Covered by Reviewer B's product workorder idempotency finding. |
| Interface6 can ACK without closing a workorder | A | P2 | ACCEPT_CURRENT_FEATURE | ACK without correlated local business state is a direct feature acceptance risk. |
| Required-field validation incomplete for 7/8/15/29 | A | P2 | ACCEPT_CURRENT_FEATURE | The contract marks these payload sections as required; defaulting to empty objects was too permissive. |
| Required policy/event inputs still ACK as success | C | P2 | DUPLICATE | Covered by Reviewer A's required-field validation finding for 15/29. |
| Business error ACK signatures are signed as success | C | P2 | ACCEPT_CURRENT_FEATURE | Peers must verify signatures against the actual returned status code/text. |
| Mock negative cases do not exercise rejection behavior | C | P2 | ACCEPT_CURRENT_FEATURE | Mock-suite negative cases now carry explicit expected non-success/business-result assertions and fixture schema checks. |

### Code Changes
- Changed files:
  - `vul/backend/app/integrations/ministry_conn/handlers/base.py`
  - `vul/backend/app/integrations/ministry_conn/handlers/ticket_handler.py`
  - `vul/backend/app/integrations/ministry_conn/handlers/task_handler.py`
  - `vul/backend/app/integrations/ministry_conn/services/audit.py`
  - `vul/backend/app/integrations/ministry_conn/services/task_service.py`
  - `vul/backend/app/services/data_transfer_service.py`
  - `vul/backend/app/services/work_order_service.py`
  - `vul/backend/tests/test_ministry_audit_replay.py`
  - `vul/backend/tests/test_ministry_dispatcher_routing.py`
  - `vul/backend/tests/test_ministry_response_payloads.py`
  - `vul/backend/tests/test_zheng_protocol_business_minimum.py`
  - `cheng-mock-suite/fixtures/receive/platform_event_303.json`
  - `cheng-mock-suite/tests/test_cases.py`
  - `cheng-mock-suite/tests/test_fixtures.py`
- Summary:
  - Added status-aware inner ACK signing for ticket and data-transfer error responses.
  - Added product workorder duplicate replay checks, callback retry replay, and `id_not_found` for unmatched interface6 callbacks.
  - Added required-field guards for warning task request/callback, policy negotiation params, and platform event params.
  - Allowed the dispatcher audit response write for legitimate `2-101` callback payloads while preserving the original request audit owner.
  - Updated mock-suite event fixture to use `eventInfoReqParams` and made negative cases carry expected error/business-result metadata.

### Verification
- Commands run:
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_ministry_response_payloads.py::test_ticket_error_ack_signature_uses_error_status backend/tests/test_ministry_response_payloads.py::test_data_transfer_error_response_signature_uses_error_status backend/tests/test_zheng_protocol_business_minimum.py::test_product_workorder_callback_without_correlated_request_returns_id_not_found backend/tests/test_zheng_protocol_business_minimum.py::test_ticket_handler_replays_duplicate_product_workorder_request backend/tests/test_zheng_protocol_business_minimum.py::test_task_handler_rejects_warning_request_without_tsk_req_params backend/tests/test_zheng_protocol_business_minimum.py::test_task_handler_rejects_warning_callback_without_tsk_rsp_params backend/tests/test_zheng_protocol_business_minimum.py::test_policy_negotiation_requires_params_object backend/tests/test_zheng_protocol_business_minimum.py::test_platform_event_requires_event_info_params backend/tests/test_ministry_audit_replay.py::test_dispatch_warning_callback_allows_correlated_callback_response_audit -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests -q`
  - `conda run --no-capture-output -n vul-backend-py311 ruff check <changed backend files>`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 ruff check tests\test_cases.py tests\test_fixtures.py` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest --collect-only -q` in `cheng-acceptance-tests`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-acceptance-tests`
  - `conda run --no-capture-output -n vul-backend-py311 ruff check tests\blackbox\ministry\test_receive_contract.py tests\common\ministry\cases.py` in `cheng-acceptance-tests`
  - `rg -n "TODO|todo|placeholder|占位|待办" <changed feature files>`
- Result:
  - Focused RED/GREEN backend set: `9 passed, 2 warnings`
  - Backend full: `179 passed, 2 warnings`
  - Backend ruff: `All checks passed!`
  - Mock suite: `45 passed`
  - Mock ruff: `All checks passed!`
  - Acceptance collect: `21 tests collected`
  - Acceptance default: `17 passed, 4 skipped`
  - Acceptance ruff: `All checks passed!`
  - Hygiene scan: no matches in changed files

### Deferred / Rejected
- Deferred: none.
- Rejected: none.
- Escalated: none.

### Next Step
- Continue to round 3 because Round 2 had accepted current-feature P1/P2 findings that were fixed after the review; a fresh full review is required to satisfy the stop condition.

## Round 3 - 2026-07-06 01:26

### Inputs
- Feature: `zheng-protocol-interfaces-5-8-15-24-29-32`
- Services reviewed: `vul`, `cheng-mock-suite`, `cheng-acceptance-tests`
- Diff range: uncommitted feature worktree diff after Round 2 fixes
- Plan docs read: `feature.yaml`, `proposal.md`, `design.md`, `contract.md`, `ops.md`, `tasks.md`, `verify/EVIDENCE.md`, `verify/REVIEW_LOOP.md`

### Reviewer Findings
- Reviewer A: 1 finding: interface5 missing `vulRange/procTime` could degrade to generic `system_exception`.
- Reviewer B: 2 findings: concurrent workorder/task retries could still hit unique constraints; required fields for product workorders, warning tasks, and events still needed protocol-level validation.
- Reviewer C: 2 findings: product/task range and time fields bypassed controlled validation; runtime event/file evidence accepted incomplete objects.

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| Interface5 required-field errors can degrade to `system_exception` | A | P2 | ACCEPT_CURRENT_FEATURE | Interface 5 contract requires explicit missing-param ACKs for product workorder required fields. |
| Required receive fields still bypass protocol-level validation | B | P2 | ACCEPT_CURRENT_FEATURE | Product workorder and warning task request range/time fields are part of the current feature acceptance contract. |
| Workorder/task range and time fields still bypass controlled validation | C | P2 | DUPLICATE | Covered by Reviewer A/B required-field validation findings. |
| Concurrent retries can still fail instead of replaying for workorder/task routes | B | P2 | ACCEPT_CURRENT_FEATURE | Ministry retries must not become generic failures if a unique row appears between duplicate check and insert. |
| Runtime evidence accepts incomplete event/file objects as success | C | P2 | ACCEPT_CURRENT_FEATURE | Interface 29/32 evidence must contain enough identity/correlation data to be operationally useful. |

### Code Changes
- Changed files:
  - `vul/backend/app/integrations/ministry_conn/handlers/ticket_handler.py`
  - `vul/backend/app/integrations/ministry_conn/handlers/task_handler.py`
  - `vul/backend/app/services/data_transfer_service.py`
  - `vul/backend/tests/ministry_contract_templates.py`
  - `vul/backend/tests/test_ministry_dispatcher_routing.py`
  - `vul/backend/tests/test_ministry_response_payloads.py`
  - `vul/backend/tests/test_zheng_protocol_business_minimum.py`
  - `cheng-mock-suite/fixtures/receive/platform_event_303.json`
  - `cheng-mock-suite/tests/test_cases.py`
  - `cheng-mock-suite/tests/test_fixtures.py`
  - `cheng-acceptance-tests/tests/common/ministry/cases.py`
- Summary:
  - Added pre-DB missing-param guards for interface5 `vulRange/procTime` and interface7 `vulInfoRange/procTime`.
  - Added post-unique-race replay handling for product workorder and warning task request inserts.
  - Required interface29 event id/source/description/device hash before persistence.
  - Required interface32 file metadata objects to carry a file name and stable identifier.
  - Added corresponding backend and mock-suite negative coverage and updated event fixtures to include `devHash`.

### Verification
- Commands run:
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_zheng_protocol_business_minimum.py::test_ticket_handler_rejects_product_workorder_missing_required_fields backend/tests/test_zheng_protocol_business_minimum.py::test_ticket_handler_replays_product_workorder_after_unique_race backend/tests/test_zheng_protocol_business_minimum.py::test_task_handler_rejects_warning_request_missing_range_or_time backend/tests/test_zheng_protocol_business_minimum.py::test_task_handler_replays_warning_request_after_unique_race backend/tests/test_zheng_protocol_business_minimum.py::test_platform_event_requires_identity_source_description_and_device_hash backend/tests/test_zheng_protocol_business_minimum.py::test_platform_file_upload_rejects_incomplete_file_info_object backend/tests/test_zheng_protocol_business_minimum.py::test_platform_event_preserves_protocol_event_identifier -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests -q`
  - `conda run --no-capture-output -n vul-backend-py311 ruff check <changed backend files>`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 ruff check tests\test_cases.py tests\test_fixtures.py` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest --collect-only -q` in `cheng-acceptance-tests`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-acceptance-tests`
  - `conda run --no-capture-output -n vul-backend-py311 ruff check tests\blackbox\ministry\test_receive_contract.py tests\common\ministry\cases.py` in `cheng-acceptance-tests`
  - `rg -n "TODO|todo|placeholder|占位|待办" <changed feature files>`
- Result:
  - Focused RED/GREEN backend set: `12 passed, 2 warnings`
  - Backend full: `190 passed, 2 warnings`
  - Backend ruff: `All checks passed!`
  - Mock suite: `45 passed`
  - Mock ruff: `All checks passed!`
  - Acceptance collect: `21 tests collected`
  - Acceptance default: `17 passed, 4 skipped`
  - Acceptance ruff: `All checks passed!`
  - Hygiene scan: no matches in changed files

### Deferred / Rejected
- Deferred: none.
- Rejected: none.
- Escalated: none.

### Next Step
- Continue to round 4 because Round 3 had accepted current-feature P2 findings that were fixed after the review; a fresh full review is required to satisfy the stop condition.

## Round 4 - 2026-07-06 01:58

### Inputs
- Feature: `zheng-protocol-interfaces-5-8-15-24-29-32`
- Services reviewed: `vul`, `cheng-mock-suite`, `cheng-acceptance-tests`
- Diff range: uncommitted feature worktree diff after Round 3 fixes
- Plan docs read: `feature.yaml`, `proposal.md`, `design.md`, `contract.md`, `ops.md`, `tasks.md`, `verify/EVIDENCE.md`, `verify/REVIEW_LOOP.md`

### Reviewer Findings
- Reviewer A: 1 finding: interface29 accepted payloads without a valid `eventType` and persisted an invalid event enum value.
- Reviewer B: 2 findings: warning-task callback unique-key race replayed instead of applying callback fields; prior negative ACK retries could replay as success or hit audit owner rejection.
- Reviewer C: 3 findings: data-route retry could turn a previous validation failure into success; interface29 stored invalid event type; interface32 file identifiers could be duplicated, overlong, or non-object and lose correlation.

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| Data-route retry can turn prior validation failure into success ACK | C | P1 | ACCEPT_CURRENT_FEATURE | Idempotent data routes are in scope, and retries must not convert a rejected ministry message into a success response. |
| Negative ACK retries are not stable for replay/audit owner movement | B | P2 | DUPLICATE | Same retry stability root issue as Reviewer C's P1, with the audit owner fence fixed for replayed non-success responses. |
| Interface29 stores accepted events with invalid event type | A | P2 | ACCEPT_CURRENT_FEATURE | Interface29 uses the protocol event enum; missing or invalid `eventType` must not persist. |
| Interface29 stores accepted events with invalid event type | C | P2 | DUPLICATE | Covered by Reviewer A's interface29 event-type finding. |
| Interface32 file identifiers can fail or lose correlation | C | P2 | ACCEPT_CURRENT_FEATURE | Interface32/33 correlation depends on stable explicit file ids; duplicates, overlong ids, and non-object file metadata must be rejected. |
| Warning callback unique-key race drops callback state | B | P2 | ACCEPT_CURRENT_FEATURE | Interface8 callback retries must apply result fields if the original task row appears between duplicate check and insert. |

### Code Changes
- Changed files:
  - `vul/backend/app/integrations/ministry_conn/handlers/register_handler.py`
  - `vul/backend/app/integrations/ministry_conn/handlers/task_handler.py`
  - `vul/backend/app/integrations/ministry_conn/services/audit.py`
  - `vul/backend/app/services/data_transfer_service.py`
  - `vul/backend/tests/test_ministry_audit_replay.py`
  - `vul/backend/tests/test_zheng_protocol_business_minimum.py`
  - `vul/backend/tests/ministry_contract_templates.py`
  - `cheng-mock-suite/fixtures/receive/platform_event_303.json`
  - `cheng-mock-suite/tests/test_cases.py`
  - `cheng-mock-suite/tests/test_fixtures.py`
  - `cheng-acceptance-tests/tests/common/ministry/cases.py`
- Summary:
  - Required interface29 `eventType`, validated it against `EventType`, and persisted the valid enum code.
  - Rejected duplicate, overlong, and non-object interface32 file metadata before persistence.
  - Applied warning-task callback fields after a task unique-key race instead of replaying stale ACK state.
  - Replayed prior non-success data-route audits as signed non-success ACKs and preserved audit request ownership for replayed non-success response writes.
  - Updated mock and acceptance fixtures/mutations for the new 303/306 contract boundaries.

### Verification
- Commands run:
  - RED: `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_zheng_protocol_business_minimum.py::test_platform_event_rejects_invalid_event_type backend/tests/test_zheng_protocol_business_minimum.py::test_platform_file_upload_rejects_invalid_file_identifiers backend/tests/test_zheng_protocol_business_minimum.py::test_task_handler_applies_warning_callback_after_unique_race backend/tests/test_ministry_audit_replay.py::test_register_handler_replays_prior_non_success_audit_without_calling_service backend/tests/test_ministry_audit_replay.py::test_response_audit_allows_replayed_validation_error_without_stealing_owner -q`
  - RED: `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_ministry_audit_replay.py::test_register_handler_replays_prior_non_success_audit_without_calling_service backend/tests/test_ministry_audit_replay.py::test_response_audit_allows_replayed_validation_error_without_stealing_owner -q`
  - GREEN focused: `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_zheng_protocol_business_minimum.py::test_platform_event_rejects_invalid_event_type backend/tests/test_zheng_protocol_business_minimum.py::test_platform_file_upload_rejects_invalid_file_identifiers backend/tests/test_zheng_protocol_business_minimum.py::test_task_handler_applies_warning_callback_after_unique_race backend/tests/test_ministry_audit_replay.py::test_register_handler_replays_prior_non_success_audit_without_calling_service backend/tests/test_ministry_audit_replay.py::test_response_audit_allows_replayed_validation_error_without_stealing_owner -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_zheng_protocol_business_minimum.py backend/tests/test_ministry_audit_replay.py -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests -q`
  - `conda run --no-capture-output -n vul-backend-py311 ruff check <changed backend files>`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 ruff check tests\test_cases.py tests\test_fixtures.py` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest --collect-only -q` in `cheng-acceptance-tests`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-acceptance-tests`
  - `conda run --no-capture-output -n vul-backend-py311 ruff check tests\blackbox\ministry\test_receive_contract.py tests\common\ministry\cases.py` in `cheng-acceptance-tests`
  - `rg -n "TODO|todo|placeholder|占位|待办" <changed feature files>`
- Result:
  - RED backend event/file/task set: failed as expected on invalid event persistence, invalid file metadata persistence, and stale replay for callback race.
  - RED backend audit set: failed as expected on missing `statusCode` replay and audit ownership loss.
  - GREEN focused set: `7 passed, 2 warnings`
  - Backend focused files: `95 passed, 2 warnings`
  - Backend full: `197 passed, 2 warnings`
  - Backend ruff: `All checks passed!`
  - Mock suite: `45 passed`
  - Mock ruff: `All checks passed!`
  - Acceptance collect: `21 tests collected`
  - Acceptance default: `17 passed, 4 skipped`
  - Acceptance ruff: `All checks passed!`
  - Hygiene scan: no matches in changed files

### Deferred / Rejected
- Deferred: none.
- Rejected: none.
- Escalated: none.

### Next Step
- Continue to round 5 because Round 4 had accepted current-feature P1/P2 findings that were fixed after the review; a fresh full review is required to satisfy the stop condition.

## Round 5 - 2026-07-06 02:29

### Inputs
- Feature: `zheng-protocol-interfaces-5-8-15-24-29-32`
- Services reviewed: `vul`, `cheng-mock-suite`, `cheng-acceptance-tests`
- Diff range: uncommitted feature worktree diff after Round 4 fixes
- Plan docs read: `feature.yaml`, `proposal.md`, `design.md`, `contract.md`, `ops.md`, `tasks.md`, `verify/EVIDENCE.md`, `verify/REVIEW_LOOP.md`

### Reviewer Findings
- Reviewer A: 3 findings: interface29 can lose textual `eventID` when `eventArgs` exists; interface32 correlation conflicts with DB uniqueness; required new files were untracked.
- Reviewer B: 1 finding: interface32 accepted MD5-only metadata but persisted a synthetic id that the peer cannot use for file-channel correlation.
- Reviewer C: 3 findings: interface32 accepted file ids rejected by `/api/ministry/file`; interface15 accepted non-numeric policy thresholds; non-object parameter containers could fall through to generic system errors.

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| Interface29 can drop protocol `eventID` when `eventArgs` exists | A | P2 | ACCEPT_CURRENT_FEATURE | Evidence requires textual `eventID` traceability; storing only arbitrary args loses protocol correlation. |
| Interface32 file correlation conflicts with DB uniqueness | A | P2 | ACCEPT_CURRENT_FEATURE | Feature evidence and file-channel design use `(order_id, file_id)` correlation; SQL template had to match that scope. |
| Required new files are untracked | A | P2 | ACCEPT_CURRENT_FEATURE | The feature would be incomplete if the new backend test and mock fixtures were omitted from the diff. |
| Interface32 accepts MD5-only metadata but persists a synthetic id | B | P2 | ACCEPT_CURRENT_FEATURE | A generated id cannot be known by the peer sending `/api/ministry/file` chunks. |
| Interface32 accepts file ids rejected by file endpoint | C | P2 | ACCEPT_CURRENT_FEATURE | Interface32 metadata must not ACK ids that interface33/file upload later rejects. |
| Interface15 policy thresholds can be non-numeric | C | P2 | ACCEPT_CURRENT_FEATURE | Policy negotiation must fail with a protocol error before persistence, not sign success or risk generic DB failure. |
| Non-object parameter containers can fall through to system errors | C | P3 | ACCEPT_CURRENT_FEATURE | P3 does not block loop termination, but the fix is local to current-feature validation and reduces noisy `system_exception` paths. |

### Code Changes
- Changed files:
  - `vul/backend/app/services/data_transfer_service.py`
  - `vul/backend/sql/vul.sql`
  - `vul/backend/tests/test_ministry_audit_replay.py`
  - `vul/backend/tests/test_zheng_protocol_business_minimum.py`
  - `cheng-mock-suite/tests/test_cases.py`
  - `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/ops.md`
  - `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/EVIDENCE.md`
- Summary:
  - Preserved textual interface29 `eventID` even when `eventArgs` is present by storing structured event args.
  - Reused the ministry file-channel file-id validation for interface32 metadata and rejected unsafe, duplicate, or overlong ids.
  - Stored exact protocol `fileID`/`fileMD5` values for interface32 records instead of synthetic ids.
  - Scoped the SQL template file-transfer uniqueness constraint by `(order_id, file_id, file_chunk_id)`.
  - Validated interface15 numeric policy thresholds before DB access and added object-type guards for interface24/30/31 parameter containers.
  - Added intent-to-add entries for the new backend test file and seven new mock fixtures so they appear in feature diffs.

### Verification
- Commands run:
  - RED: `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_zheng_protocol_business_minimum.py::test_file_transfer_record_sql_constraint_is_order_scoped backend/tests/test_zheng_protocol_business_minimum.py::test_policy_negotiation_rejects_invalid_thresholds backend/tests/test_zheng_protocol_business_minimum.py::test_security_device_command_rejects_non_object_register_params backend/tests/test_zheng_protocol_business_minimum.py::test_platform_event_keeps_protocol_event_id_when_event_args_present backend/tests/test_zheng_protocol_business_minimum.py::test_platform_status_rejects_non_object_device_params backend/tests/test_zheng_protocol_business_minimum.py::test_platform_log_rejects_non_object_log_params backend/tests/test_zheng_protocol_business_minimum.py::test_platform_file_upload_uses_protocol_md5_as_file_channel_id backend/tests/test_zheng_protocol_business_minimum.py::test_platform_file_upload_rejects_invalid_file_identifiers backend/tests/test_ministry_audit_replay.py::test_platform_file_upload_uses_unique_file_keys_for_multiple_entries backend/tests/test_ministry_audit_replay.py::test_platform_file_upload_rejects_repeated_protocol_md5 backend/tests/test_ministry_audit_replay.py::test_platform_file_upload_file_ids_stay_within_db_limit_for_long_order_ids -q`
  - RED: `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_zheng_protocol_business_minimum.py::test_platform_status_rejects_non_object_device_params backend/tests/test_zheng_protocol_business_minimum.py::test_platform_log_rejects_non_object_log_params backend/tests/test_zheng_protocol_business_minimum.py::test_platform_file_upload_uses_protocol_md5_as_file_channel_id backend/tests/test_zheng_protocol_business_minimum.py::test_platform_file_upload_rejects_invalid_file_identifiers backend/tests/test_ministry_audit_replay.py::test_platform_file_upload_uses_unique_file_keys_for_multiple_entries backend/tests/test_ministry_audit_replay.py::test_platform_file_upload_rejects_repeated_protocol_md5 backend/tests/test_ministry_audit_replay.py::test_platform_file_upload_file_ids_stay_within_db_limit_for_long_order_ids -q`
  - GREEN focused: `conda run --no-capture-output -n vul-backend-py311 python -m pytest <Round 5 focused tests> -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_zheng_protocol_business_minimum.py backend/tests/test_ministry_audit_replay.py -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests -q`
  - `conda run --no-capture-output -n vul-backend-py311 ruff check <changed backend files>`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 ruff check tests\test_cases.py tests\test_fixtures.py` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest --collect-only -q` in `cheng-acceptance-tests`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-acceptance-tests`
  - `conda run --no-capture-output -n vul-backend-py311 ruff check tests\blackbox\ministry\test_receive_contract.py tests\common\ministry\cases.py` in `cheng-acceptance-tests`
  - `git add -N -- <new backend test and mock fixture files>`
  - `git ls-files --others --exclude-standard` in `vul` and `cheng-mock-suite`
  - `git diff --check` in all three service worktrees
  - `rg -n "TODO|todo|placeholder|占位|待办" <changed feature files>`
- Result:
  - RED backend set: failed as expected on SQL constraint, policy validation, non-object params, event trace, and file-id correlation.
  - GREEN focused set: `22 passed, 2 warnings`
  - Backend focused files: `111 passed, 2 warnings`
  - Backend full: `213 passed, 2 warnings`
  - Backend ruff: `All checks passed!`
  - Mock suite: `45 passed`
  - Mock ruff: `All checks passed!`
  - Acceptance collect: `21 tests collected`
  - Acceptance default: `17 passed, 4 skipped`
  - Acceptance ruff: `All checks passed!`
  - New-file check: no untracked files in `vul` or `cheng-mock-suite` after intent-to-add.
  - Diff check: no whitespace errors; Git only reported line-ending conversion warnings.
  - Hygiene scan: no matches in changed files.

### Deferred / Rejected
- Deferred: none.
- Rejected: none.
- Escalated: none.

### Next Step
- Continue to round 6 because Round 5 had accepted current-feature P2 findings that were fixed after the review; a fresh full review is required to satisfy the stop condition.

## Round 6 - 2026-07-06 03:08

### Inputs
- Feature: `zheng-protocol-interfaces-5-8-15-24-29-32`
- Services reviewed: `vul`, `cheng-mock-suite`, `cheng-acceptance-tests`
- Diff range: uncommitted feature worktree diff after Round 5 fixes
- Plan docs read: `feature.yaml`, `proposal.md`, `design.md`, `contract.md`, `ops.md`, `tasks.md`, `verify/EVIDENCE.md`, `verify/REVIEW_LOOP.md`

### Reviewer Findings
- Reviewer A: 2 findings: interface32 accepted file ids containing `_` that cannot round-trip through chunk filename parsing; malformed product workorder param objects could reach schema/DB paths and become generic system errors.
- Reviewer B: 2 findings: product callback retry/audit could raise `AuditOwnershipLost`; `/api/ministry/file` ACKed chunks without updating `FileTransferRecord` state.
- Reviewer C: no findings requiring code changes.

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| Interface32 accepts `_` in file ids that cannot round-trip via file channel | A | P2 | ACCEPT_CURRENT_FEATURE | Interface32 metadata ACK must not accept ids later rejected or misparsed by `/api/ministry/file`. |
| Product workorder malformed param objects can become generic system errors | A | P2 | ACCEPT_CURRENT_FEATURE | Interfaces 5/6 must return protocol decode errors before DB access for malformed nested containers. |
| Product callback audit retry can lose ownership | B | P2 | ACCEPT_CURRENT_FEATURE | Interface6 callback retry/idempotency is in scope and must preserve the original request owner like interface8 callbacks. |
| File upload ACK does not persist chunk state | B | P2 | ACCEPT_CURRENT_FEATURE | Interface32/33 minimum closure requires metadata and chunk ACK state to converge in `FileTransferRecord`. |

### Code Changes
- Changed files:
  - `vul/backend/app/integrations/ministry_conn/handlers/ticket_handler.py`
  - `vul/backend/app/integrations/ministry_conn/services/audit.py`
  - `vul/backend/app/integrations/ministry_conn/services/file_services.py`
  - `vul/backend/tests/test_ministry_audit_replay.py`
  - `vul/backend/tests/test_ministry_file_endpoint.py`
  - `vul/backend/tests/test_zheng_protocol_business_minimum.py`
  - `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/EVIDENCE.md`
- Summary:
  - Added product workorder callback audit correlation for `orderType=1`, `orderSubType=21/22`, and `vulTktRspParams`.
  - Rejected malformed product workorder nested param containers before DB session creation.
  - Tightened file ids shared by interface32 and `/api/ministry/file` so `_` is rejected and ambiguous chunk filenames fail.
  - Upserted `FileTransferRecord` state from `/api/ministry/file` for pending, failed, and completed chunk flows.

### Verification
- Commands run:
  - RED: `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_ministry_audit_replay.py::test_response_audit_allows_correlated_product_callback_without_stealing_owner backend/tests/test_zheng_protocol_business_minimum.py::test_ticket_handler_rejects_product_workorder_malformed_param_objects backend/tests/test_zheng_protocol_business_minimum.py::test_platform_file_upload_rejects_invalid_file_identifiers backend/tests/test_ministry_file_endpoint.py::test_file_service_records_pending_chunk_state backend/tests/test_ministry_file_endpoint.py::test_parse_chunk_filename_rejects_ambiguous_underscore_file_id -q`
  - GREEN focused: `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_ministry_audit_replay.py::test_response_audit_allows_correlated_product_callback_without_stealing_owner backend/tests/test_zheng_protocol_business_minimum.py::test_ticket_handler_rejects_product_workorder_malformed_param_objects backend/tests/test_zheng_protocol_business_minimum.py::test_platform_file_upload_rejects_invalid_file_identifiers backend/tests/test_ministry_file_endpoint.py::test_file_service_records_pending_chunk_state backend/tests/test_ministry_file_endpoint.py::test_parse_chunk_filename_rejects_ambiguous_underscore_file_id -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_zheng_protocol_business_minimum.py backend/tests/test_ministry_audit_replay.py backend/tests/test_ministry_file_endpoint.py -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check <changed backend python files>`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest -q` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests/test_cases.py tests/test_fixtures.py` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest --collect-only -q` in `cheng-acceptance-tests`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest -q` in `cheng-acceptance-tests`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests/blackbox/ministry/test_receive_contract.py tests/common/ministry/cases.py` in `cheng-acceptance-tests`
  - `git ls-files --others --exclude-standard` in all three service worktrees
  - `Select-String -Path <changed python files> -Pattern "TODO|FIXME|TBD|XXX|NotImplemented" -CaseSensitive:$false`
- Result:
  - RED set: failed as expected on product callback audit ownership, malformed product params reaching DB, unsafe `_` file id acceptance, missing file-channel record update, and ambiguous filename acceptance.
  - GREEN focused set: `18 passed, 2 warnings`
  - Backend focused files: `140 passed, 2 warnings`
  - Backend full: `220 passed, 2 warnings`
  - Backend scoped ruff: `All checks passed!`
  - Mock suite: `45 passed`
  - Mock ruff: `All checks passed!`
  - Acceptance collect: `21 tests collected`
  - Acceptance default: `17 passed, 4 skipped`
  - Acceptance ruff: `All checks passed!`
  - New-file check: no untracked files in `vul`, `cheng-mock-suite`, or `cheng-acceptance-tests`.
  - Hygiene scan: no TODO/FIXME/TBD/XXX matches; the only `NotImplemented` match is the existing abstract `BaseHandler.handle` contract.

### Deferred / Rejected
- Deferred: none.
- Rejected: none.
- Escalated: none.

### Next Step
- Continue to round 7 because Round 6 had accepted current-feature P2 findings that were fixed after the review; a fresh full review is required to satisfy the stop condition.

## Round 7 - 2026-07-06 03:40

### Inputs
- Feature: `zheng-protocol-interfaces-5-8-15-24-29-32`
- Services reviewed: `vul`, `cheng-mock-suite`, `cheng-acceptance-tests`
- Diff range: uncommitted feature worktree diff after Round 6 fixes
- Plan docs read: `feature.yaml`, `proposal.md`, `design.md`, `contract.md`, `ops.md`, `tasks.md`, `verify/EVIDENCE.md`, `verify/REVIEW_LOOP.md`

### Reviewer Findings
- Reviewer A: 2 findings: callback result fields for interfaces 6/8 can be defaulted silently; file-channel state write failures can still return success.
- Reviewer B: 2 findings: file chunk ACK can succeed without durable state; completed file transfer retry can regress to pending.
- Reviewer C: 3 findings: callback result bodies can close work items with defaulted data; file upload ACK can succeed when state persistence failed; interface24 business failure replay loses the failure result.

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| Callback result fields are silently defaulted for interfaces 6/8 | A | P2 | ACCEPT_CURRENT_FEATURE | Contract requires explicit callback result fields; schema defaults must not close work items on malformed callbacks. |
| Callback result bodies can close work items with defaulted data | C | P2 | DUPLICATE | Same root issue as Reviewer A's callback validation finding. |
| File-channel state write failures still return success | A | P2 | ACCEPT_CURRENT_FEATURE | Interface32/33 correlation requires durable chunk state before success ACK. |
| File chunk ACK can succeed without durable state | B | P2 | DUPLICATE | Same root issue as Reviewer A's state persistence finding. |
| File upload ACK can succeed when file-channel state persistence failed | C | P2 | DUPLICATE | Same root issue as Reviewer A's state persistence finding. |
| Completed file transfer retry can regress to pending | B | P2 | ACCEPT_CURRENT_FEATURE | File-channel retries are in scope; completed evidence must not be downgraded after cleanup. |
| Interface24 business failure replay loses the failure result | C | P2 | ACCEPT_CURRENT_FEATURE | Interface24 explicitly returns business `cmdRslt/cmdMsg`; duplicate retries must preserve that business result. |

### Code Changes
- Changed files:
  - `vul/backend/app/integrations/ministry_conn/handlers/register_handler.py`
  - `vul/backend/app/integrations/ministry_conn/handlers/task_handler.py`
  - `vul/backend/app/integrations/ministry_conn/handlers/ticket_handler.py`
  - `vul/backend/app/integrations/ministry_conn/services/dispatcher.py`
  - `vul/backend/app/integrations/ministry_conn/services/file_services.py`
  - `vul/backend/tests/test_ministry_audit_replay.py`
  - `vul/backend/tests/test_ministry_file_endpoint.py`
  - `vul/backend/tests/test_zheng_protocol_business_minimum.py`
  - `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/EVIDENCE.md`
- Summary:
  - Required explicit product callback result fields (`tktResult`, `dstVulStat`, `sucVulNum`) and warning callback result/stat/failure/log fields before DB access.
  - Made file-channel state persistence part of the success boundary and returned non-success on persistence failures.
  - Added completed-transfer retry detection and a no-downgrade guard so completed/failed file states are not overwritten by pending.
  - Stored `innerAck` in audited receive responses and used it for exact data-route replay, preserving interface24 business failure details.

### Verification
- Commands run:
  - RED/GREEN focused: `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_zheng_protocol_business_minimum.py::test_ticket_handler_rejects_product_callback_missing_result_fields backend/tests/test_zheng_protocol_business_minimum.py::test_task_handler_rejects_warning_callback_missing_result_fields backend/tests/test_ministry_file_endpoint.py::test_file_service_rejects_when_chunk_state_persistence_fails backend/tests/test_ministry_file_endpoint.py::test_file_service_replays_completed_chunk_without_downgrading_state backend/tests/test_ministry_audit_replay.py::test_register_handler_replays_prior_business_failure_ack_without_calling_service -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_zheng_protocol_business_minimum.py backend/tests/test_ministry_audit_replay.py backend/tests/test_ministry_file_endpoint.py -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check <changed backend python files>`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest -q` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests/test_cases.py tests/test_fixtures.py` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest --collect-only -q` in `cheng-acceptance-tests`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest -q` in `cheng-acceptance-tests`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests/blackbox/ministry/test_receive_contract.py tests/common/ministry/cases.py` in `cheng-acceptance-tests`
  - `git ls-files --others --exclude-standard` in all three service worktrees
  - `git diff --check` in `vul`
  - `Select-String -Path <changed python files> -Pattern "TODO|FIXME|TBD|XXX|NotImplemented" -CaseSensitive:$false`
- Result:
  - RED set: initially failed as expected on callback partial fields reaching DB; after fixes the focused set passed with `14 passed, 2 warnings`.
  - Backend focused files: `154 passed, 2 warnings`
  - Backend full: `234 passed, 2 warnings`
  - Backend scoped ruff: `All checks passed!`
  - Mock suite: `45 passed`
  - Mock ruff: `All checks passed!`
  - Acceptance collect: `21 tests collected`
  - Acceptance default: `17 passed, 4 skipped`
  - Acceptance ruff: `All checks passed!`
  - New-file check: no untracked files in `vul`, `cheng-mock-suite`, or `cheng-acceptance-tests`.
  - Diff check: no whitespace errors; Git only reported line-ending conversion warnings.
  - Hygiene scan: no TODO/FIXME/TBD/XXX matches; the only `NotImplemented` match is the existing abstract `BaseHandler.handle` contract.

### Deferred / Rejected
- Deferred: none.
- Rejected: none.
- Escalated: none.

### Next Step
- Continue to round 8 because Round 7 had accepted current-feature P2 findings that were fixed after the review; a fresh full review is required to satisfy the stop condition.

## Round 8 - 2026-07-06 03:58

### Inputs
- Feature: `zheng-protocol-interfaces-5-8-15-24-29-32`
- Services reviewed: `vul`, `cheng-mock-suite`, `cheng-acceptance-tests`
- Diff range: uncommitted feature worktree diff after Round 7 fixes
- Plan docs read: `feature.yaml`, `proposal.md`, `design.md`, `contract.md`, `ops.md`, `tasks.md`, `verify/EVIDENCE.md`, `verify/REVIEW_LOOP.md`

### Reviewer Findings
- Reviewer A: 1 finding: interface8 callback accepts null result values.
- Reviewer B: 2 findings: interface8 accepts null callback result values; completed file transfers can leave stale pending chunk rows.
- Reviewer C: 2 findings: warning callback result values can poison task completion; mock negative expectations are not executed by the runner.

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| Interface8 callback accepts null result values | A | P2 | ACCEPT_CURRENT_FEATURE | Round 7 required callback fields, but present null/wrong-typed values could still close tasks; interface8 validation must reject them before DB access. |
| Interface8 accepts null callback result values | B | P2 | DUPLICATE | Same root issue as Reviewer A's interface8 value validation finding. |
| Warning callback result values can poison task completion | C | P2 | DUPLICATE | Same root issue as Reviewer A's interface8 value validation finding. |
| Completed file transfers can leave stale pending chunk rows | B | P2 | ACCEPT_CURRENT_FEATURE | Interface32/33 durable state must not surface pending after completion, including out-of-order upload rows. |
| Mock negative expectations are not executed by the runner | C | P3 | DEFER_OUT_OF_SCOPE | Real issue in live mock-runner coverage, but P3 and not blocking loop stop; backend and mock unit tests cover current negative mutations. |

### Code Changes
- Changed files:
  - `vul/backend/app/integrations/ministry_conn/handlers/task_handler.py`
  - `vul/backend/app/integrations/ministry_conn/services/file_services.py`
  - `vul/backend/tests/test_ministry_file_endpoint.py`
  - `vul/backend/tests/test_zheng_protocol_business_minimum.py`
  - `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/EVIDENCE.md`
- Summary:
  - Validated interface8 callback values as non-null integers for result/count fields and integer lists for failure reason fields before DB access.
  - Updated terminal file-channel state writes to propagate completed/failed aggregate state to all records for the same `(order_id, file_id)`.

### Verification
- Commands run:
  - RED/GREEN focused: `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_zheng_protocol_business_minimum.py::test_task_handler_rejects_warning_callback_invalid_result_values backend/tests/test_ministry_file_endpoint.py::test_file_service_marks_all_file_chunk_records_completed -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_zheng_protocol_business_minimum.py backend/tests/test_ministry_audit_replay.py backend/tests/test_ministry_file_endpoint.py -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check <changed backend python files>`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest -q` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests/test_cases.py tests/test_fixtures.py` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest --collect-only -q` in `cheng-acceptance-tests`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest -q` in `cheng-acceptance-tests`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests/blackbox/ministry/test_receive_contract.py tests/common/ministry/cases.py` in `cheng-acceptance-tests`
  - `git ls-files --others --exclude-standard` in all three service worktrees
  - `git diff --check` in `vul`
  - `Select-String -Path <changed python files> -Pattern "TODO|FIXME|TBD|XXX|NotImplemented" -CaseSensitive:$false`
- Result:
  - RED set: initially failed as expected on interface8 malformed values reaching DB; after fixes the focused set passed with `6 passed, 2 warnings`.
  - Backend focused files: `160 passed, 2 warnings`
  - Backend full: `240 passed, 2 warnings`
  - Backend scoped ruff: `All checks passed!`
  - Mock suite: `45 passed`
  - Mock ruff: `All checks passed!`
  - Acceptance collect: `21 tests collected`
  - Acceptance default: `17 passed, 4 skipped`
  - Acceptance ruff: `All checks passed!`
  - New-file check: no untracked files in `vul`, `cheng-mock-suite`, or `cheng-acceptance-tests`.
  - Diff check: no whitespace errors; Git only reported line-ending conversion warnings.
  - Hygiene scan: no TODO/FIXME/TBD/XXX matches; the only `NotImplemented` match is the existing abstract `BaseHandler.handle` contract.

### Deferred / Rejected
- Deferred: mock negative mutations are not executed by the live runner (P3, coverage enhancement outside stop condition).
- Rejected: none.
- Escalated: none.

### Next Step
- Continue to round 9 because Round 8 had accepted current-feature P2 findings that were fixed after the review; a fresh full review is required to satisfy the stop condition.

## Round 9 - 2026-07-06 04:14

### Inputs
- Feature: `zheng-protocol-interfaces-5-8-15-24-29-32`
- Services reviewed: `vul`, `cheng-mock-suite`, `cheng-acceptance-tests`
- Diff range: uncommitted feature worktree diff after Round 8 fixes
- Plan docs read: `feature.yaml`, `proposal.md`, `design.md`, `contract.md`, `ops.md`, `tasks.md`, `verify/EVIDENCE.md`, `verify/REVIEW_LOOP.md`

### Reviewer Findings
- Reviewer A: 2 findings: completed multi-chunk file retries can fail after terminal propagation; interface8 integer validation still accepts JSON booleans.
- Reviewer B: 2 findings: completed file replay breaks after terminal propagation; interface8 still accepts JSON booleans as integer result values.
- Reviewer C: 3 findings: interface8 boolean values pass integer validation; completed multi-chunk file retries can fail after terminal propagation; file endpoint accepts IDs longer than DB and metadata limits.

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| Interface8 integer validation accepts JSON booleans | A | P2 | ACCEPT_CURRENT_FEATURE | Python `bool` is an `int` subclass; interface8 protocol integers must reject booleans before DB updates. |
| Interface8 still accepts JSON booleans as integer result values | B | P2 | DUPLICATE | Same root issue as Reviewer A's bool/int validation finding. |
| Interface8 boolean values pass integer validation | C | P2 | DUPLICATE | Same root issue as Reviewer A's bool/int validation finding. |
| Completed multi-chunk file retries can fail after terminal propagation | A | P2 | ACCEPT_CURRENT_FEATURE | Terminal state propagation creates multiple completed rows, and retry lookup must tolerate that. |
| Completed file replay breaks after terminal propagation | B | P2 | DUPLICATE | Same root issue as Reviewer A's completed retry lookup finding. |
| Completed multi-chunk file retries can fail after terminal propagation | C | P2 | DUPLICATE | Same root issue as Reviewer A's completed retry lookup finding. |
| File endpoint accepts IDs longer than DB and metadata limits | C | P2 | ACCEPT_CURRENT_FEATURE | Interface32 metadata and `FileTransferRecord.file_id` cap ids at 64; file channel must enforce the same bound. |

### Code Changes
- Changed files:
  - `vul/backend/app/integrations/ministry_conn/handlers/task_handler.py`
  - `vul/backend/app/integrations/ministry_conn/services/file_services.py`
  - `vul/backend/tests/test_ministry_file_endpoint.py`
  - `vul/backend/tests/test_zheng_protocol_business_minimum.py`
  - `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/EVIDENCE.md`
- Summary:
  - Replaced interface8 callback value checks with strict `type(value) is int` checks for scalar/list fields, rejecting JSON booleans.
  - Made completed file retry lookup use the first completed row rather than requiring exactly one terminal row.
  - Aligned `/api/ministry/file` file-id length with the 64-character DB and interface32 metadata limit.

### Verification
- Commands run:
  - RED/GREEN focused: `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_zheng_protocol_business_minimum.py::test_task_handler_rejects_warning_callback_invalid_result_values backend/tests/test_ministry_file_endpoint.py::test_file_service_replays_completed_chunk_when_multiple_completed_rows_exist backend/tests/test_ministry_file_endpoint.py::test_parse_chunk_filename_rejects_file_id_longer_than_db_limit -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_zheng_protocol_business_minimum.py backend/tests/test_ministry_audit_replay.py backend/tests/test_ministry_file_endpoint.py -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check <changed backend python files>`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest -q` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests/test_cases.py tests/test_fixtures.py` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest --collect-only -q` in `cheng-acceptance-tests`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest -q` in `cheng-acceptance-tests`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests/blackbox/ministry/test_receive_contract.py tests/common/ministry/cases.py` in `cheng-acceptance-tests`
  - `git ls-files --others --exclude-standard` in all three service worktrees
  - `git diff --check` in `vul`
  - `Select-String -Path <changed python files> -Pattern "TODO|FIXME|TBD|XXX|NotImplemented" -CaseSensitive:$false`
- Result:
  - RED set: initially failed as expected on bool-as-int acceptance, multi-row completed retry lookup, and 65-character file id acceptance; after fixes the focused set passed with `10 passed, 2 warnings`.
  - Backend focused files: `165 passed, 2 warnings`
  - Backend full: `245 passed, 2 warnings`
  - Backend scoped ruff: `All checks passed!`
  - Mock suite: `45 passed`
  - Mock ruff: `All checks passed!`
  - Acceptance collect: `21 tests collected`
  - Acceptance default: `17 passed, 4 skipped`
  - Acceptance ruff: `All checks passed!`
  - New-file check: no untracked files in `vul`, `cheng-mock-suite`, or `cheng-acceptance-tests`.
  - Diff check: no whitespace errors; Git only reported line-ending conversion warnings.
  - Hygiene scan: no TODO/FIXME/TBD/XXX matches; the only `NotImplemented` match is the existing abstract `BaseHandler.handle` contract.

### Deferred / Rejected
- Deferred: none new. Round 8 P3 mock runner negative execution remains deferred.
- Rejected: none.
- Escalated: none.

### Next Step
- Continue to round 10 because Round 9 had accepted current-feature P2 findings that were fixed after the review; a fresh full review is required to satisfy the stop condition.

## Round 10 - 2026-07-06 04:35

### Inputs
- Feature: `zheng-protocol-interfaces-5-8-15-24-29-32`
- Services reviewed: `vul`, `cheng-mock-suite`, `cheng-acceptance-tests`
- Diff range: uncommitted feature worktree diff after Round 9 fixes
- Plan docs read: `feature.yaml`, `proposal.md`, `design.md`, `contract.md`, `ops.md`, `tasks.md`, `verify/EVIDENCE.md`, `verify/REVIEW_LOOP.md`

### Reviewer Findings
- Reviewer A: 1 finding: interface15 policy thresholds accept JSON booleans as integers.
- Reviewer B: 2 findings: product callback result fields still accept booleans; policy thresholds accept booleans as numbers.
- Reviewer C: 1 finding: product callback result fields still accept booleans.

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| Interface15 policy thresholds accept JSON booleans as integers | A | P2 | ACCEPT_CURRENT_FEATURE | `_parse_policy_int_params` used Python integer coercion, where `True`/`False` become `1`/`0`; malformed policy thresholds must be rejected before persistence. |
| Product callback result fields still accept booleans | B | P2 | ACCEPT_CURRENT_FEATURE | Interface6 callback validation only checked object shape/presence; Pydantic/work-order persistence could coerce boolean result values and close a product workorder. |
| Policy thresholds accept booleans as numbers | B | P2 | DUPLICATE | Same root issue as Reviewer A's interface15 boolean threshold finding. |
| Product callback result fields still accept booleans | C | P2 | DUPLICATE | Same root issue as Reviewer B's interface6 boolean result finding. |

### Code Changes
- Changed files:
  - `vul/backend/app/integrations/ministry_conn/handlers/ticket_handler.py`
  - `vul/backend/app/services/data_transfer_service.py`
  - `vul/backend/tests/test_zheng_protocol_business_minimum.py`
  - `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/EVIDENCE.md`
- Summary:
  - Added strict pre-Pydantic validation for interface6 `vulTktRspParams.tktResult`, `dstVulStat`, and `sucVulNum`, including list-item checks that reject JSON booleans.
  - Rejected boolean interface15 policy threshold values before integer coercion for both canonical `polyReqParams` and legacy `policyReqParams`.
  - Added focused regression coverage for interface6 boolean callback fields and interface15 boolean thresholds.

### Verification
- Commands run:
  - RED/GREEN focused: `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_zheng_protocol_business_minimum.py::test_ticket_handler_rejects_product_callback_missing_result_fields backend/tests/test_zheng_protocol_business_minimum.py::test_policy_negotiation_rejects_invalid_thresholds -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_zheng_protocol_business_minimum.py backend/tests/test_ministry_audit_replay.py backend/tests/test_ministry_file_endpoint.py -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check <changed backend python files>`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests/test_cases.py tests/test_fixtures.py` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest --collect-only -q` in `cheng-acceptance-tests`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-acceptance-tests`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests/blackbox/ministry/test_receive_contract.py tests/common/ministry/cases.py` in `cheng-acceptance-tests`
  - `git ls-files --others --exclude-standard` in all three service worktrees
  - `git diff --check` in `vul`
  - `git diff --name-only -- *.py | ForEach-Object { Select-String -Path $_ -Pattern 'TODO|FIXME|TBD|XXX|NotImplemented' -CaseSensitive:$false }` in all three service worktrees
- Result:
  - RED set: initially failed as expected on interface6/product boolean coercion and interface15 boolean threshold coercion; after fixes the focused set passed with `9 passed, 2 warnings`.
  - Backend focused files: `169 passed, 2 warnings`
  - Backend full: `249 passed, 2 warnings`
  - Backend scoped ruff: `All checks passed!`
  - Mock suite: `45 passed`
  - Mock ruff: `All checks passed!`
  - Acceptance collect: `21 tests collected`
  - Acceptance default: `17 passed, 4 skipped`
  - Acceptance ruff: `All checks passed!`
  - New-file check: no untracked files in `vul`, `cheng-mock-suite`, or `cheng-acceptance-tests`.
  - Diff check: no whitespace errors; Git only reported line-ending conversion warnings.
  - Hygiene scan: no TODO/FIXME/TBD/XXX matches; the only `NotImplemented` match is the existing abstract `BaseHandler.handle` contract.

### Deferred / Rejected
- Deferred: none new. Round 8 P3 mock runner negative execution remains deferred.
- Rejected: none.
- Escalated: none.

### Next Step
- Continue to round 11 because Round 10 had accepted current-feature P2 findings that were fixed after the review; a fresh full review is required to satisfy the stop condition.

## Round 11 - 2026-07-06 04:57

### Inputs
- Feature: `zheng-protocol-interfaces-5-8-15-24-29-32`
- Services reviewed: `vul`, `cheng-mock-suite`, `cheng-acceptance-tests`
- Diff range: uncommitted feature worktree diff after Round 10 fixes
- Plan docs read: `feature.yaml`, `proposal.md`, `design.md`, `contract.md`, `ops.md`, `tasks.md`, `verify/EVIDENCE.md`, `verify/REVIEW_LOOP.md`

### Reviewer Findings
- Reviewer A: 1 finding: interface24 accepts a device command without an explicit action.
- Reviewer B: 3 findings: interface5 request numeric fields still have coercion gaps; interface24 defaults/coerces malformed command action into device state; interface29/30/32 identity fields accept non-string values into correlation state.
- Reviewer C: 2 findings: interface32 accepts boolean file identifiers/names and writes DB state; interface31 accepts non-string hash assertions and records ledger evidence.

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| Interface24 accepts a command without an explicit action | A | P2 | ACCEPT_CURRENT_FEATURE | Contract marks command action as required; defaulting missing `reqAct` to `1` can mutate device state without an explicit ministry command. |
| Interface5 request numeric fields still have coercion gaps | B | P2 | ACCEPT_CURRENT_FEATURE | Product workorder request fields used Pydantic/Python coercion; booleans/strings could become durable workorder integers. |
| Interface24 defaults/coerces malformed command action into device state | B | P2 | DUPLICATE | Same root issue as Reviewer A's interface24 `reqAct` finding, with added bool/string coverage. |
| Interface29/30/32 identity fields accept non-string values into correlation state | B | P2 | ACCEPT_CURRENT_FEATURE | Event/status/file correlation keys must not accept JSON booleans or numbers as durable identifiers. |
| Interface32 accepts boolean file identifiers/names and writes DB state | C | P2 | DUPLICATE | Same root issue as Reviewer B's interface32 non-string identity finding. |
| Interface31 accepts non-string hash assertions and records ledger evidence | C | P2 | ACCEPT_CURRENT_FEATURE | Interface31 protocol assertions are required evidence fields; booleans/numbers must be rejected before ledger record creation. |

### Code Changes
- Changed files:
  - `vul/backend/app/integrations/ministry_conn/handlers/ticket_handler.py`
  - `vul/backend/app/services/data_transfer_service.py`
  - `vul/backend/tests/test_zheng_protocol_business_minimum.py`
  - `cheng-mock-suite/tests/test_cases.py`
  - `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/EVIDENCE.md`
- Summary:
  - Added strict pre-Pydantic integer checks for interface5 `vulTktReqParams` numeric fields.
  - Required interface24 `reqAct` to be present, integer, and in the documented command-action range before querying/updating `DetectionTool`; malformed `engHash/devHash` now returns parameter error, while missing hash keeps the existing business failure result.
  - Added shared non-empty-string validation for protocol identity/correlation fields used by interfaces29/30/31/32, including event identifiers, device hashes, log `dataFileID/hash/chainHash`, file identifiers, and file names.
  - Expanded backend and mock negative mutation coverage for these malformed payloads.

### Verification
- Commands run:
  - RED/GREEN focused: `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_zheng_protocol_business_minimum.py::test_ticket_handler_rejects_product_request_invalid_numeric_fields backend/tests/test_zheng_protocol_business_minimum.py::test_security_device_command_rejects_invalid_requested_action backend/tests/test_zheng_protocol_business_minimum.py::test_platform_event_rejects_non_string_identity_fields backend/tests/test_zheng_protocol_business_minimum.py::test_platform_status_rejects_non_string_device_hash backend/tests/test_zheng_protocol_business_minimum.py::test_platform_log_rejects_non_string_protocol_assertions backend/tests/test_zheng_protocol_business_minimum.py::test_platform_file_upload_rejects_non_string_file_identity -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_zheng_protocol_business_minimum.py backend/tests/test_ministry_audit_replay.py backend/tests/test_ministry_file_endpoint.py -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check <changed backend python files>`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests/test_cases.py tests/test_fixtures.py` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest --collect-only -q` in `cheng-acceptance-tests`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-acceptance-tests`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests/blackbox/ministry/test_receive_contract.py tests/common/ministry/cases.py` in `cheng-acceptance-tests`
  - `git ls-files --others --exclude-standard` in all three service worktrees
  - `git diff --check` in `vul`
  - `git diff --name-only -- *.py | ForEach-Object { Select-String -Path $_ -Pattern 'TODO|FIXME|TBD|XXX|NotImplemented' -CaseSensitive:$false }` in all three service worktrees
- Result:
  - RED set: initially failed as expected on interface5 malformed numeric fields reaching DB session; after fixes the expanded focused set passed with `23 passed, 2 warnings`.
  - Backend focused files: `193 passed, 2 warnings`
  - Backend full: `273 passed, 2 warnings`
  - Backend scoped ruff: `All checks passed!`
  - Mock suite: `45 passed`
  - Mock ruff: `All checks passed!`
  - Acceptance collect: `21 tests collected`
  - Acceptance default: `17 passed, 4 skipped`
  - Acceptance ruff: `All checks passed!`
  - New-file check: no untracked files in `vul`, `cheng-mock-suite`, or `cheng-acceptance-tests`.
  - Diff check: no whitespace errors; Git only reported line-ending conversion warnings.
  - Hygiene scan: no TODO/FIXME/TBD/XXX matches; the only `NotImplemented` match is the existing abstract `BaseHandler.handle` contract.

### Deferred / Rejected
- Deferred: none new. Round 8 P3 mock runner negative execution remains deferred.
- Rejected: none.
- Escalated: none.

### Next Step
- Continue to round 12 because Round 11 had accepted current-feature P2 findings that were fixed after the review; a fresh full review is required to satisfy the stop condition.

## Round 12 - 2026-07-06 05:27

### Inputs
- Feature: `zheng-protocol-interfaces-5-8-15-24-29-32`
- Services reviewed: `vul`, `cheng-mock-suite`, `cheng-acceptance-tests`
- Diff range: uncommitted feature worktree diff after Round 11 fixes
- Plan docs read: `feature.yaml`, `proposal.md`, `design.md`, `contract.md`, `ops.md`, `tasks.md`, `verify/EVIDENCE.md`, `verify/REVIEW_LOOP.md`

### Reviewer Findings
- Reviewer A: 2 findings: interface15 policy thresholds still accept coerced numeric types; interface31 accepts malformed log identity fields before ledger persistence.
- Reviewer B: 2 findings: validators run before replay checks for interfaces5/6/7/8; failed file transfers can later ACK pending success without durable pending state.
- Reviewer C: no P0/P1/P2 current-feature findings; noted only the existing P3 mock-runner negative execution gap.

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| Interface15 policy thresholds accept coerced numeric types | A | P2 | ACCEPT_CURRENT_FEATURE | `int()` accepted numeric strings/floats and could persist a successful policy negotiation for malformed threshold payloads. |
| Interface31 malformed log identity fields reach ledger persistence | A | P2 | ACCEPT_CURRENT_FEATURE | `logID` and `devHash` are ledger identity/correlation fields; non-string values must be rejected before `LedgerLogService.record`. |
| Validators run before replay checks for interfaces5/6/7/8 | B | P2 | ACCEPT_CURRENT_FEATURE | Malformed retries for already completed workorder/task orders could return new validation errors instead of the prior terminal ACK. |
| Failed file transfers can later ACK pending success without durable pending state | B | P2 | ACCEPT_CURRENT_FEATURE | Pending retry after terminal failure could return success/pending while durable state remained failed. |

### Code Changes
- Changed files:
  - `vul/backend/app/integrations/ministry_conn/handlers/ticket_handler.py`
  - `vul/backend/app/integrations/ministry_conn/handlers/task_handler.py`
  - `vul/backend/app/integrations/ministry_conn/services/file_services.py`
  - `vul/backend/app/services/data_transfer_service.py`
  - `vul/backend/tests/test_ministry_file_endpoint.py`
  - `vul/backend/tests/test_zheng_protocol_business_minimum.py`
  - `cheng-mock-suite/tests/test_cases.py`
  - `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/EVIDENCE.md`
- Summary:
  - Made interface15 policy thresholds strict integers only, rejecting numeric strings, floats, and booleans before persistence.
  - Added optional non-empty-string validation for interface31 `logID` and `devHash` before ledger recording.
  - Added malformed-retry replay guards for completed interface5/6/7/8 business rows on the dispatcher/audit path, while leaving valid duplicate handling on the existing path.
  - Changed file-channel pending state recording to surface stored terminal failed/completed state when a pending retry would otherwise be skipped.
  - Added backend and mock negative coverage for these behaviors.

### Verification
- Commands run:
  - RED/GREEN focused: `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_zheng_protocol_business_minimum.py::test_policy_negotiation_rejects_invalid_thresholds backend/tests/test_zheng_protocol_business_minimum.py::test_platform_log_rejects_non_string_protocol_assertions backend/tests/test_zheng_protocol_business_minimum.py::test_ticket_handler_replays_existing_product_request_before_validation backend/tests/test_zheng_protocol_business_minimum.py::test_task_handler_replays_existing_warning_callback_before_validation backend/tests/test_ministry_file_endpoint.py::test_file_service_replays_failed_terminal_state_for_partial_retry -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_zheng_protocol_business_minimum.py backend/tests/test_ministry_audit_replay.py backend/tests/test_ministry_file_endpoint.py -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_ministry_dispatcher_routing.py::test_duplicate_ack_handlers_skip_response_audit_owner_fence -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check <changed backend python files>`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests/test_cases.py tests/test_fixtures.py` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest --collect-only -q` in `cheng-acceptance-tests`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-acceptance-tests`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests/blackbox/ministry/test_receive_contract.py tests/common/ministry/cases.py` in `cheng-acceptance-tests`
  - `git ls-files --others --exclude-standard` in all three service worktrees
  - `git diff --check` in `vul`
  - `git diff --name-only -- *.py | ForEach-Object { Select-String -Path $_ -Pattern 'TODO|FIXME|TBD|XXX|NotImplemented' -CaseSensitive:$false }` in all three service worktrees
- Result:
  - RED set: initially failed as expected on interface15 numeric coercion, interface31 `logID/devHash`, interface5 malformed duplicate replay, and failed-file pending replay; after fixes the focused set passed with `13 passed, 2 warnings`.
  - Backend focused files: `200 passed, 2 warnings`
  - Backend full: `280 passed, 2 warnings`
  - Backend scoped ruff: `All checks passed!`
  - Mock suite: `45 passed`
  - Mock ruff: `All checks passed!`
  - Acceptance collect: `21 tests collected`
  - Acceptance default: `17 passed, 4 skipped`
  - Acceptance ruff: `All checks passed!`
  - New-file check: no untracked files in `vul`, `cheng-mock-suite`, or `cheng-acceptance-tests`.
  - Diff check: no whitespace errors; Git only reported line-ending conversion warnings.
  - Hygiene scan: no TODO/FIXME/TBD/XXX matches; the only `NotImplemented` match is the existing abstract `BaseHandler.handle` contract.

### Deferred / Rejected
- Deferred: none new. Round 8 P3 mock runner negative execution remains deferred.
- Rejected: none.
- Escalated: none.

### Next Step
- Continue to round 13 because Round 12 had accepted current-feature P2 findings that were fixed after the review; a fresh full review is required to satisfy the stop condition.

## Round 13 - 2026-07-06 05:48

### Inputs
- Feature: `zheng-protocol-interfaces-5-8-15-24-29-32`
- Services reviewed: `vul`, `cheng-mock-suite`, `cheng-acceptance-tests`
- Diff range: uncommitted feature worktree diff after Round 12 fixes
- Plan docs read: `feature.yaml`, `proposal.md`, `design.md`, `contract.md`, `ops.md`, `tasks.md`, `verify/EVIDENCE.md`, `verify/REVIEW_LOOP.md`

### Reviewer Findings
- Reviewer A: 1 finding: malformed first interface8 warning callback can replay the interface7 request ACK.
- Reviewer B: 1 finding: failed file terminal state can be bypassed by stale chunk files left on disk.
- Reviewer C: 1 finding: interface29 accepts coercible `eventType` values (`"1001"`, `1001.0`) before persistence.

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| Malformed first interface8 warning callback can replay interface7 request ACK | A | P2 | ACCEPT_CURRENT_FEATURE | `_replay_existing_task_before_validation` treated payloads with `vulInfoLst` but no `tskRspParams` as request duplicates, allowing a first malformed callback to replay an earlier request ACK instead of returning a validation error. |
| Failed file terminal state can be bypassed by stale chunk files | B | P2 | ACCEPT_CURRENT_FEATURE | The file channel prechecked completed transfers only; if failed state existed and stale `.part` files remained, a retry could proceed toward merge/write logic instead of replaying the durable failed terminal state. |
| Interface29 accepts coercible `eventType` values | C | P2 | ACCEPT_CURRENT_FEATURE | `int(raw_event_type)` allowed strings and floats to pass enum validation, so malformed platform event payloads could be persisted. |

### Code Changes
- Changed files:
  - `vul/backend/app/integrations/ministry_conn/services/task_service.py`
  - `vul/backend/app/integrations/ministry_conn/handlers/task_handler.py`
  - `vul/backend/app/services/data_transfer_service.py`
  - `vul/backend/app/integrations/ministry_conn/services/file_services.py`
  - `vul/backend/tests/test_zheng_protocol_business_minimum.py`
  - `vul/backend/tests/test_ministry_file_endpoint.py`
  - `cheng-mock-suite/tests/test_cases.py`
  - `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/EVIDENCE.md`
- Summary:
  - Split interface8 callback detection into callback attempts vs valid callback payloads, so malformed first callbacks with callback-only evidence do not replay request ACKs.
  - Made interface29 `eventType` require a real integer, rejecting strings, floats, and booleans before `PlatformEvent` persistence.
  - Added a failed-file terminal precheck before chunk reads/writes/merge, returning the stored failed response when durable state is already failed.
  - Added backend and mock regression coverage for the three accepted P2 behaviors.

### Verification
- Commands run:
  - RED/GREEN focused: `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_zheng_protocol_business_minimum.py::test_task_handler_rejects_first_malformed_warning_callback_without_replay backend/tests/test_zheng_protocol_business_minimum.py::test_platform_event_rejects_invalid_event_type backend/tests/test_ministry_file_endpoint.py::test_file_service_replays_failed_terminal_state_before_stale_chunk_merge -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_zheng_protocol_business_minimum.py backend/tests/test_ministry_audit_replay.py backend/tests/test_ministry_file_endpoint.py -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check backend/app/integrations/ministry_conn/handlers/task_handler.py backend/app/integrations/ministry_conn/services/task_service.py backend/app/integrations/ministry_conn/services/file_services.py backend/app/services/data_transfer_service.py backend/tests/test_zheng_protocol_business_minimum.py backend/tests/test_ministry_file_endpoint.py`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests fixtures` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest --collect-only tests -q` in `cheng-acceptance-tests`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-acceptance-tests`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests` in `cheng-acceptance-tests`
  - `git diff --check` in all three service worktrees
  - Changed-code hygiene scan for `TODO|FIXME|TBD|XXX`
- Result:
  - RED set: initially failed as expected with `4 failed, 1 passed, 2 warnings`; after fixes the same focused set passed with `5 passed, 2 warnings`.
  - Backend focused files: `204 passed, 2 warnings`
  - Backend full: `284 passed, 2 warnings`
  - Backend scoped ruff: `All checks passed!`
  - Mock suite: `45 passed`
  - Mock ruff: `All checks passed!`
  - Acceptance collect: `21 tests collected`
  - Acceptance default: `17 passed, 4 skipped`
  - Acceptance ruff: `All checks passed!`
  - Diff check: no whitespace errors; Git only reported line-ending conversion warnings.
  - Hygiene scan: no code TODO/FIXME/TBD/XXX matches.

### Deferred / Rejected
- Deferred: none new. Round 8 P3 mock runner negative execution remains deferred.
- Rejected: none.
- Escalated: none.

### Next Step
- Continue to round 14 because Round 13 had accepted current-feature P2 findings that were fixed after the review; a fresh full review is required to satisfy the stop condition.

## Round 14 - 2026-07-06 06:15

### Inputs
- Feature: `zheng-protocol-interfaces-5-8-15-24-29-32`
- Services reviewed: `vul`, `cheng-mock-suite`, `cheng-acceptance-tests`
- Diff range: uncommitted feature worktree diff after Round 13 fixes
- Plan docs read: `feature.yaml`, `proposal.md`, `design.md`, `contract.md`, `ops.md`, `tasks.md`, `verify/EVIDENCE.md`, `verify/REVIEW_LOOP.md`

### Reviewer Findings
- Reviewer A: 1 finding: malformed interface8 callback rejection can be lost at dispatcher/audit response recording.
- Reviewer B: 1 finding: failed file terminal-state replay blocks the documented unambiguous full retry recovery path.
- Reviewer C: 1 finding: file-channel state persistence failure can leave stale non-durable chunks that later merge.

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| Malformed interface8 callback rejection is lost at audit | A | P2 | ACCEPT_CURRENT_FEATURE | Handler validation returned the correct `missing_required_param` ACK, but audit owner fencing only allowed valid `tskRspParams` callbacks, so dispatcher could replace the explicit validation ACK with `system_exception`. |
| Failed file terminal state blocks documented full retry | B | P2 | ACCEPT_CURRENT_FEATURE | The Round 13 failed-terminal precheck replayed failure for every retry; for an unambiguous single-chunk full retry, the same `(order_id, file_id)` should be able to transition through normal pending and terminal writes. |
| File-channel can merge stale chunks after state persistence failure | C | P2 | ACCEPT_CURRENT_FEATURE | Chunk bytes were written before pending-state persistence; if the DB write failed, the `.part` remained and could later count toward merge without durable receipt evidence. |

### Code Changes
- Changed files:
  - `vul/backend/app/integrations/ministry_conn/services/audit.py`
  - `vul/backend/app/integrations/ministry_conn/services/file_services.py`
  - `vul/backend/tests/test_ministry_audit_replay.py`
  - `vul/backend/tests/test_ministry_file_endpoint.py`
  - `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/EVIDENCE.md`
- Summary:
  - Allowed audit response recording for correlated interface8 callback attempts (`tskRspParams` or `vulInfoLst`) so malformed callback validation ACKs preserve the original request owner and do not become `system_exception`.
  - Required each uploaded chunk to have durable pending state before it can participate in merge; merge now rejects disk chunks missing durable pending/completed DB evidence.
  - Removed just-written `.part` files when chunk-state persistence fails before durability is established.
  - Allowed the unambiguous single-chunk full retry after a failed terminal state to restart and write normal pending/completed states, while keeping multi-chunk partial failed retries as failed-state replay.

### Verification
- Commands run:
  - RED/GREEN focused: `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_ministry_audit_replay.py::test_dispatch_malformed_warning_callback_preserves_validation_error_audit backend/tests/test_ministry_file_endpoint.py::test_file_service_rejects_when_chunk_state_persistence_fails backend/tests/test_ministry_file_endpoint.py::test_file_service_rejects_merge_when_stale_chunk_has_no_durable_state backend/tests/test_ministry_file_endpoint.py::test_file_service_allows_single_chunk_full_retry_after_failed_terminal_state -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_zheng_protocol_business_minimum.py backend/tests/test_ministry_audit_replay.py backend/tests/test_ministry_file_endpoint.py -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check backend/app/integrations/ministry_conn/services/audit.py backend/app/integrations/ministry_conn/services/file_services.py backend/tests/test_ministry_audit_replay.py backend/tests/test_ministry_file_endpoint.py`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests fixtures` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest --collect-only tests -q` in `cheng-acceptance-tests`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-acceptance-tests`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests` in `cheng-acceptance-tests`
  - `git diff --check` in all three service worktrees
  - Changed-code hygiene scan for `TODO|FIXME|TBD|XXX`
- Result:
  - RED set: initially failed as expected with `4 failed, 2 warnings`; after fixes the same focused set passed with `4 passed, 2 warnings`.
  - Backend focused files: `207 passed, 2 warnings`
  - Backend full: `287 passed, 2 warnings`
  - Backend scoped ruff: `All checks passed!`
  - Mock suite: `45 passed`
  - Mock ruff: `All checks passed!`
  - Acceptance collect: `21 tests collected`
  - Acceptance default: `17 passed, 4 skipped`
  - Acceptance ruff: `All checks passed!`
  - Diff check: no whitespace errors; Git only reported line-ending conversion warnings.
  - Hygiene scan: no code TODO/FIXME/TBD/XXX matches.

### Deferred / Rejected
- Deferred: none new. Round 8 P3 mock runner negative execution remains deferred.
- Rejected: none.
- Escalated: none.

### Next Step
- Continue to round 15 because Round 14 had accepted current-feature P2 findings that were fixed after the review; a fresh full review is required to satisfy the stop condition.

## Round 15 - 2026-07-06 06:34

### Inputs
- Feature: `zheng-protocol-interfaces-5-8-15-24-29-32`
- Services reviewed: `vul`, `cheng-mock-suite`, `cheng-acceptance-tests`
- Diff range: uncommitted feature worktree diff after Round 14 fixes
- Plan docs read: `feature.yaml`, `proposal.md`, `design.md`, `contract.md`, `ops.md`, `tasks.md`, `verify/EVIDENCE.md`, `verify/REVIEW_LOOP.md`

### Reviewer Findings
- Reviewer A: 1 finding: interface32 metadata can masquerade as durable chunk state.
- Reviewer B: 2 findings: metadata rows can satisfy durable chunk checks; malformed product callbacks can lose validation ACK under audit fencing.
- Reviewer C: 2 findings: product callback validation ACK can still be replaced by `system_exception`; completed file extraction is cleaned up before durable completion state.

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| Interface32 metadata can masquerade as durable chunk state | A | P2 | ACCEPT_CURRENT_FEATURE | Interface32 metadata rows are `FileTransferRecord` rows with `transfer_status=0`, but they are not `/api/ministry/file` chunk receipts. Counting them as durable chunks weakens the Round 14 stale-chunk protection. |
| Metadata rows can satisfy durable chunk checks | B | P2 | DUPLICATE | Same root cause and fix as Reviewer A's metadata/durable-chunk finding. |
| Malformed product callbacks can lose validation ACK under audit fencing | B | P2 | ACCEPT_CURRENT_FEATURE | Round 14 fixed this pattern for interface8 only; interface6 validation ACKs for missing/malformed `vulTktRspParams` could still be replaced by dispatcher `system_exception`. |
| Product callback validation ACK can still be replaced by `system_exception` | C | P2 | DUPLICATE | Same root cause and fix as Reviewer B's malformed interface6 product callback audit finding. |
| Completed file extraction is cleaned up before durable completion state | C | P2 | ACCEPT_CURRENT_FEATURE | The service called `_cleanup` before persisting `transfer_status=1`, so DB failure after extraction removed retryable chunks and could leave output files without durable completion evidence. |

### Code Changes
- Changed files:
  - `vul/backend/app/integrations/ministry_conn/services/audit.py`
  - `vul/backend/app/integrations/ministry_conn/services/file_services.py`
  - `vul/backend/tests/test_ministry_audit_replay.py`
  - `vul/backend/tests/test_ministry_file_endpoint.py`
  - `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/EVIDENCE.md`
- Summary:
  - Treated interface6 product callback attempts (`orderType=1`, `orderSubType=21/22`) as correlated response-audit updates even when `vulTktRspParams` is malformed or missing, preserving explicit validation ACKs without stealing the original request owner.
  - Changed durable chunk checks to count only `FileTransferRecord` rows whose `received_chunks` list contains their own `file_chunk_id`, so interface32 metadata-only rows do not authorize disk chunks.
  - Moved file completion DB persistence before temp chunk cleanup, and remove extracted output if completion persistence fails while leaving chunks retryable.

### Verification
- Commands run:
  - RED/GREEN focused: `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_ministry_audit_replay.py::test_dispatch_malformed_product_callback_preserves_validation_error_audit backend/tests/test_ministry_file_endpoint.py::test_file_service_rejects_merge_when_metadata_row_looks_like_chunk_state backend/tests/test_ministry_file_endpoint.py::test_file_service_keeps_chunks_and_removes_output_when_completion_state_fails backend/tests/test_ministry_file_endpoint.py::test_file_service_rejects_merge_when_stale_chunk_has_no_durable_state -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_zheng_protocol_business_minimum.py backend/tests/test_ministry_audit_replay.py backend/tests/test_ministry_file_endpoint.py -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check backend/app/integrations/ministry_conn/services/audit.py backend/app/integrations/ministry_conn/services/file_services.py backend/tests/test_ministry_audit_replay.py backend/tests/test_ministry_file_endpoint.py`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests fixtures` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest --collect-only tests -q` in `cheng-acceptance-tests`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-acceptance-tests`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests` in `cheng-acceptance-tests`
  - `git diff --check` in all three service worktrees
  - Changed-code hygiene scan for `TODO|FIXME|TBD|XXX`
- Result:
  - RED set: initially failed as expected with `3 failed, 1 passed, 2 warnings`; after fixes the same focused set passed with `4 passed, 2 warnings`.
  - Backend focused files: `210 passed, 2 warnings`
  - Backend full: `290 passed, 2 warnings`
  - Backend scoped ruff: `All checks passed!`
  - Mock suite: `45 passed`
  - Mock ruff: `All checks passed!`
  - Acceptance collect: `21 tests collected`
  - Acceptance default: `17 passed, 4 skipped`
  - Acceptance ruff: `All checks passed!`
  - Diff check: no whitespace errors; Git only reported line-ending conversion warnings.
  - Hygiene scan: no code TODO/FIXME/TBD/XXX matches.

### Deferred / Rejected
- Deferred: none new. Round 8 P3 mock runner negative execution remains deferred.
- Rejected: none.
- Escalated: none.

### Next Step
- Continue to round 16 because Round 15 had accepted current-feature P2 findings that were fixed after the review; a fresh full review is required to satisfy the stop condition.

## Round 16 - 2026-07-06 06:54

### Inputs
- Feature: `zheng-protocol-interfaces-5-8-15-24-29-32`
- Services reviewed: `vul`, `cheng-mock-suite`, `cheng-acceptance-tests`
- Diff range: uncommitted feature worktree diff after Round 15 fixes
- Plan docs read: `feature.yaml`, `proposal.md`, `design.md`, `contract.md`, `ops.md`, `tasks.md`, `verify/EVIDENCE.md`, `verify/REVIEW_LOOP.md`

### Reviewer Findings
- Reviewer A: 1 finding: mock negative matrix skips interface6 callback.
- Reviewer B: 1 finding: product callback audit preservation is broader than the contract path.
- Reviewer C: 2 findings: concurrent duplicate chunk can remove a durable file part; failed multi-chunk transfer can be reset by a one-chunk retry.

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| Mock negative matrix skips interface6 callback | A | P3 | ACCEPT_CURRENT_FEATURE | P3 does not block loop termination, but the missing negative mutation is cheap and directly covers the interface6 validation/audit boundary fixed in Round 15. |
| Product callback audit preservation is broader than the contract path | B | P2 | ACCEPT_CURRENT_FEATURE | Round 15 allowed any `1/21/22` payload to preserve owner state even under a request-scoped outer order id (`1-11/12-*`), which could overwrite the original interface5 audit response. |
| Concurrent duplicate chunk can remove a durable file part | C | P2 | ACCEPT_CURRENT_FEATURE | The service wrote the final `.part` before DB durability; a duplicate unique-key conflict could then delete or overwrite a shared durable part. |
| Failed multi-chunk transfer can be reset by a one-chunk retry | C | P2 | ACCEPT_CURRENT_FEATURE | Single-chunk restart was based only on the incoming filename. A prior failed multi-chunk transfer must not be reset without an explicit reset signal. |

### Code Changes
- Changed files:
  - `vul/backend/app/integrations/ministry_conn/services/audit.py`
  - `vul/backend/app/integrations/ministry_conn/services/file_services.py`
  - `vul/backend/tests/test_ministry_audit_replay.py`
  - `vul/backend/tests/test_ministry_file_endpoint.py`
  - `cheng-mock-suite/tests/test_cases.py`
  - `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/EVIDENCE.md`
- Summary:
  - Restricted product callback owner-preserving audit updates to callback-scoped outer order IDs (`1-21-*` / `1-22-*`); request-scoped outer order IDs now fail closed instead of replacing interface5 audit state.
  - Changed file chunk writes to use a temporary file until pending chunk state is durable; unique-key conflicts remove only the temp file and return pending without touching an existing durable `.part`.
  - Allowed failed-state single-chunk restart only when the existing failed record is also single-chunk; failed multi-chunk transfers keep replaying failed terminal state.
  - Added an interface6 callback missing-`vulTktRspParams` mock negative mutation.

### Verification
- Commands run:
  - RED/GREEN focused: `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_ministry_audit_replay.py::test_dispatch_malformed_product_callback_preserves_validation_error_audit backend/tests/test_ministry_audit_replay.py::test_dispatch_malformed_product_callback_under_request_order_fails_closed backend/tests/test_ministry_file_endpoint.py::test_file_service_preserves_existing_part_when_duplicate_chunk_state_conflicts backend/tests/test_ministry_file_endpoint.py::test_file_service_replays_failed_multichunk_state_for_one_chunk_retry -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_zheng_protocol_business_minimum.py backend/tests/test_ministry_audit_replay.py backend/tests/test_ministry_file_endpoint.py -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check backend/app/integrations/ministry_conn/services/audit.py backend/app/integrations/ministry_conn/services/file_services.py backend/tests/test_ministry_audit_replay.py backend/tests/test_ministry_file_endpoint.py`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests fixtures` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest --collect-only tests -q` in `cheng-acceptance-tests`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-acceptance-tests`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests` in `cheng-acceptance-tests`
  - `git diff --check` in all three service worktrees
  - Changed-code hygiene scan for `TODO|FIXME|TBD|XXX`
- Result:
  - RED set: initially failed as expected with `3 failed, 1 passed, 2 warnings`; after fixes the same focused set passed with `4 passed, 2 warnings`.
  - Backend focused files: `213 passed, 2 warnings`
  - Backend full: `293 passed, 2 warnings`
  - Backend scoped ruff: `All checks passed!`
  - Mock suite: `45 passed`
  - Mock ruff: `All checks passed!`
  - Acceptance collect: `21 tests collected`
  - Acceptance default: `17 passed, 4 skipped`
  - Acceptance ruff: `All checks passed!`
  - Diff check: no whitespace errors; Git only reported line-ending conversion warnings.
  - Hygiene scan: no code TODO/FIXME/TBD/XXX matches.

### Deferred / Rejected
- Deferred: none new. Round 8 P3 mock runner negative execution remains deferred.
- Rejected: none.
- Escalated: none.

### Next Step
- Continue to round 17 because Round 16 had accepted current-feature P2 findings that were fixed after the review; a fresh full review is required to satisfy the stop condition.

## Round 17 - 2026-07-06 07:33

### Inputs
- Feature: `zheng-protocol-interfaces-5-8-15-24-29-32`
- Services reviewed: `vul`, `cheng-mock-suite`, `cheng-acceptance-tests`
- Diff range: uncommitted feature worktree diff after Round 16 fixes
- Plan docs read: `feature.yaml`, `proposal.md`, `design.md`, `contract.md`, `ops.md`, `tasks.md`, `verify/EVIDENCE.md`, `verify/REVIEW_LOOP.md`

### Reviewer Findings
- Reviewer A: no findings requiring code changes.
- Reviewer B: 2 findings: interfaces 5-8 did not fail closed when receive audit reservation failed; file chunk parser rejected valid numeric-leading filenames.
- Reviewer C: 2 findings: duplicate pending chunk retry could overwrite a durable `.part`; file chunk state could clobber interface32 metadata.

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| Audit reservation is not fail-closed for interfaces 5-8 | B | P2 | ACCEPT_CURRENT_FEATURE | The dispatcher only gated `is_data_route_idempotent(...)`; feature routes `1-11/12/21/22` and `2-101` could mutate business state after failed receive audit reservation. |
| File chunk parser rejects valid numeric-leading filenames | B | P2 | ACCEPT_CURRENT_FEATURE | `fileID` is the first segment and forbids `_`; rejecting a numeric first filename segment caused valid protocol filenames such as `file001_20260705_1_1.tar.gz.bin` to fail file-channel upload. |
| Pending chunk retry can overwrite a durable `.part` | C | P2 | ACCEPT_CURRENT_FEATURE | Round 16 protected the `IntegrityError` path, but an existing pending row replay path still wrote retry bytes over an existing durable chunk. |
| File chunk state can clobber interface32 metadata | C | P2 | ACCEPT_CURRENT_FEATURE | Interface32 metadata and `/api/ministry/file` chunk state share `(order_id, file_id, file_chunk_id)` and needed merge semantics, not independent overwrite/insert behavior. |

### Code Changes
- Changed files:
  - `vul/backend/app/integrations/ministry_conn/services/audit.py`
  - `vul/backend/app/integrations/ministry_conn/services/dispatcher.py`
  - `vul/backend/app/integrations/ministry_conn/services/file_services.py`
  - `vul/backend/app/services/data_transfer_service.py`
  - `vul/backend/tests/test_ministry_audit_replay.py`
  - `vul/backend/tests/test_ministry_file_endpoint.py`
  - `vul/backend/tests/test_zheng_protocol_business_minimum.py`
  - `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/EVIDENCE.md`
- Summary:
  - Added `is_receive_route_audit_required` so interfaces 5/6/7/8 fail closed before handler dispatch when receive audit reservation fails, while keeping `is_data_route_idempotent(2, 101)` false.
  - Changed chunk filename parsing to validate `fileID` from the first segment and parse chunk counters from the right, allowing numeric-leading file names.
  - Added pending chunk replay protection so an existing durable pending `.part` is not overwritten by retry bytes.
  - Preserved interface32 protocol metadata when file-channel state updates the same row, and made interface32 metadata merge into existing chunk state instead of adding a duplicate row.

### Verification
- Commands run:
  - RED/GREEN focused: `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_ministry_audit_replay.py::test_data_route_idempotency_policy_covers_t4_required_subtypes backend/tests/test_ministry_audit_replay.py::test_dispatch_feature_order_routes_fail_closed_when_audit_reservation_fails backend/tests/test_ministry_file_endpoint.py::test_file_service_replays_existing_pending_chunk_without_overwriting_part backend/tests/test_ministry_file_endpoint.py::test_parse_chunk_filename_allows_numeric_leading_file_names backend/tests/test_ministry_file_endpoint.py::test_record_file_transfer_state_preserves_interface32_metadata backend/tests/test_zheng_protocol_business_minimum.py::test_platform_file_upload_merges_with_existing_chunk_state -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_zheng_protocol_business_minimum.py backend/tests/test_ministry_audit_replay.py backend/tests/test_ministry_file_endpoint.py -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check <changed backend files>`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests fixtures` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest --collect-only tests -q` in `cheng-acceptance-tests`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-acceptance-tests`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests` in `cheng-acceptance-tests`
  - `git diff --check` in all three service worktrees
  - `git ls-files --others --exclude-standard` in all three service worktrees
  - Changed-code hygiene scan for `TODO|FIXME|TBD|XXX|NotImplemented`
- Result:
  - RED set: audit subset failed with `5 failed, 2 warnings`; file/metadata subsets failed on pending overwrite, numeric filename rejection, metadata overwrite, and metadata duplicate-add behavior.
  - GREEN focused set: `11 passed, 2 warnings`
  - Backend focused files: `222 passed, 2 warnings`
  - Backend full: `302 passed, 2 warnings`
  - Backend scoped ruff: `All checks passed!`
  - Mock suite: `45 passed`
  - Mock ruff: `All checks passed!`
  - Acceptance collect: `21 tests collected`
  - Acceptance default: `17 passed, 4 skipped`
  - Acceptance ruff: `All checks passed!`
  - Diff check: no whitespace errors; Git only reported line-ending conversion warnings.
  - Untracked files: none in service worktrees.
  - Hygiene scan: no code TODO/FIXME/TBD/XXX matches; only existing abstract `BaseHandler.handle` uses `NotImplementedError`.

### Deferred / Rejected
- Deferred: none new. Round 8 P3 mock runner negative execution remains deferred.
- Rejected: none.
- Escalated: none.

### Next Step
- Continue to round 18 because Round 17 had accepted current-feature P2 findings that were fixed after the review; a fresh full review is required to satisfy the stop condition.

## Round 18 - 2026-07-06 08:18

### Inputs
- Feature: `zheng-protocol-interfaces-5-8-15-24-29-32`
- Services reviewed: `vul`, `cheng-mock-suite`, `cheng-acceptance-tests`
- Diff range: uncommitted feature worktree diff after Round 17 fixes
- Plan docs read: `feature.yaml`, `proposal.md`, `design.md`, `contract.md`, `ops.md`, `tasks.md`, `verify/EVIDENCE.md`, `verify/REVIEW_LOOP.md`

### Reviewer Findings
- Reviewer A: no findings requiring code changes.
- Reviewer B: 1 finding: interface32 metadata/chunk race could ACK a lost chunk or fail instead of merging.
- Reviewer C: 2 findings: stale audit reservations could block 5/6/7/8 retries; interface32 retry could skip metadata merge when only chunk state existed.

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| Concurrent interface32 metadata/chunk race can ACK lost chunks | B | P2 | ACCEPT_CURRENT_FEATURE | `/api/ministry/file` could return success after chunk-state `IntegrityError` without durable `.part` plus durable pending row; interface32 metadata also lacked flush conflict recovery. |
| Stale audit reservations can block 5/6/7/8 retries | C | P2 | ACCEPT_CURRENT_FEATURE | Feature order/task handlers did not reclaim stale `received` audit leases before business work, causing retries to roll back during response audit ownership checks. |
| Interface32 retry can skip metadata merge when chunk state exists | C | P2 | ACCEPT_CURRENT_FEATURE | Subtype 306 duplicate detection treated any `FileTransferRecord` row as complete business state, including chunk-only rows that still needed protocol metadata merge. |

### Code Changes
- Changed files:
  - `vul/backend/app/integrations/ministry_conn/services/audit.py`
  - `vul/backend/app/integrations/ministry_conn/services/file_services.py`
  - `vul/backend/app/services/data_transfer_service.py`
  - `vul/backend/app/integrations/ministry_conn/handlers/ticket_handler.py`
  - `vul/backend/app/integrations/ministry_conn/handlers/task_handler.py`
  - `vul/backend/tests/test_ministry_audit_replay.py`
  - `vul/backend/tests/test_ministry_file_endpoint.py`
  - `vul/backend/tests/test_zheng_protocol_business_minimum.py`
  - `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/EVIDENCE.md`
  - `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/REVIEW_LOOP.md`
- Summary:
  - Added stale receive-audit lease reclaim before product workorder and warning-task business mutations, with fail-closed behavior when the stale claim is still owned by another request.
  - Made subtype 306 duplicate detection ignore chunk-only `FileTransferRecord` rows while still replaying metadata-complete file upload records.
  - Added conflict recovery for interface32 metadata flushes so chunk-state rows that win the unique key race are reloaded and merged.
  - Made file-channel chunk-state insert races recover by re-querying and merging metadata/chunk state; success ACK after an `IntegrityError` now requires both a pending row and an existing durable `.part`.
  - Repaired file-service encoding damage from this round's edits by replacing non-behavioral corrupted docstrings/log strings with ASCII and preserving protocol response strings through Unicode escapes.

### Verification
- Commands run:
  - RED focused set: `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_zheng_protocol_business_minimum.py::test_ticket_handler_reclaims_stale_received_audit_before_business_work backend/tests/test_zheng_protocol_business_minimum.py::test_task_handler_reclaims_stale_received_audit_before_business_work backend/tests/test_zheng_protocol_business_minimum.py::test_platform_file_upload_recovers_when_chunk_state_wins_metadata_race backend/tests/test_ministry_file_endpoint.py::test_file_service_merges_metadata_race_before_acknowledging_chunk backend/tests/test_ministry_audit_replay.py::test_register_handler_reclaims_stale_306_with_chunk_only_row -q`
  - GREEN focused set: same command after fixes
  - `conda run --no-capture-output -n vul-backend-py311 python -m py_compile backend/app/integrations/ministry_conn/services/file_services.py`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_zheng_protocol_business_minimum.py backend/tests/test_ministry_audit_replay.py backend/tests/test_ministry_file_endpoint.py -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check backend/app/integrations/ministry_conn/services/file_services.py backend/app/services/data_transfer_service.py backend/app/integrations/ministry_conn/services/audit.py backend/app/integrations/ministry_conn/handlers/ticket_handler.py backend/app/integrations/ministry_conn/handlers/task_handler.py backend/tests/test_zheng_protocol_business_minimum.py backend/tests/test_ministry_file_endpoint.py backend/tests/test_ministry_audit_replay.py`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests fixtures` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest --collect-only tests -q` in `cheng-acceptance-tests`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-acceptance-tests`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests` in `cheng-acceptance-tests`
  - `git diff --check` in all three service worktrees
  - `git ls-files --others --exclude-standard` in all three service worktrees
  - Changed-code hygiene scan for `TODO|FIXME|TBD|XXX`
- Result:
  - RED set: stale audit, metadata race, file chunk race, and 306 chunk-only replay tests failed before fixes.
  - GREEN focused set: `6 passed, 2 warnings`
  - Backend focused files: `228 passed, 2 warnings`
  - Backend full: `308 passed, 2 warnings`
  - Backend scoped ruff: `All checks passed!`
  - Mock suite: `45 passed`
  - Mock ruff: `All checks passed!`
  - Acceptance collect: `21 tests collected`
  - Acceptance default: `17 passed, 4 skipped`
  - Acceptance ruff: `All checks passed!`
  - Diff check: no whitespace errors; Git only reported line-ending conversion warnings.
  - Untracked files: none in service worktrees.
  - Hygiene scan: no code TODO/FIXME/TBD/XXX matches.

### Deferred / Rejected
- Deferred: none new. Round 8 P3 mock runner negative execution remains deferred.
- Rejected: none.
- Escalated: none.

### Next Step
- Continue to round 19 because Round 18 had accepted current-feature P2 findings that were fixed after the review; a fresh full review is required to satisfy the stop condition.

## Round 19 - 2026-07-06 08:42

### Inputs
- Feature: `zheng-protocol-interfaces-5-8-15-24-29-32`
- Services reviewed: `vul`, `cheng-mock-suite`, `cheng-acceptance-tests`
- Diff range: uncommitted feature worktree diff after Round 18 fixes
- Plan docs read: `feature.yaml`, `proposal.md`, `design.md`, `contract.md`, `ops.md`, `tasks.md`, `verify/EVIDENCE.md`, `verify/REVIEW_LOOP.md`

### Reviewer Findings
- Reviewer A: no P0/P1/P2 issues that must block handoff.
- Reviewer B: 1 finding: file chunk `IntegrityError` recovery could downgrade a terminal completed/failed row to pending.
- Reviewer C: 1 finding: file service still emitted mojibake in protocol-facing responses after Round 18 encoding repair.

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| File chunk `IntegrityError` recovery can downgrade terminal state to pending | B | P2 | ACCEPT_CURRENT_FEATURE | The retry-after-conflict branch reloaded an existing row but did not preserve terminal transfer status before merging pending state. |
| Protocol-facing file service responses still contain mojibake | C | P2 | ACCEPT_CURRENT_FEATURE | Signature failure and completed unpack response messages were not comments/logs; they are returned in `/api/ministry/file` response bodies or persisted transfer state. |

### Code Changes
- Changed files:
  - `vul/backend/app/integrations/ministry_conn/services/file_services.py`
  - `vul/backend/tests/test_ministry_file_endpoint.py`
  - `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/EVIDENCE.md`
  - `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/REVIEW_LOOP.md`
- Summary:
  - Added file-service response constants for signature failure, unpack success, and pending chunks to remove protocol-facing mojibake and prevent scattered string regressions.
  - Added signature-failure and completed-replay assertions for response text.
  - Added a terminal-row insert-race regression test for `_record_file_transfer_state`.
  - Preserved terminal completed/failed rows after retrying an insert conflict instead of merging pending state over the terminal row.

### Verification
- Commands run:
  - Focused: `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_ministry_file_endpoint.py::test_file_service_signature_failure_response_is_not_mojibake backend/tests/test_ministry_file_endpoint.py::test_file_service_replays_completed_chunk_without_downgrading_state backend/tests/test_ministry_file_endpoint.py::test_file_service_replays_completed_chunk_when_multiple_completed_rows_exist backend/tests/test_ministry_file_endpoint.py::test_record_file_transfer_state_preserves_terminal_row_after_insert_race -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_ministry_file_endpoint.py -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check backend/app/integrations/ministry_conn/services/file_services.py backend/tests/test_ministry_file_endpoint.py`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests fixtures` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest --collect-only tests -q` in `cheng-acceptance-tests`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-acceptance-tests`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests` in `cheng-acceptance-tests`
  - `git diff --check` in all three service worktrees
  - `git ls-files --others --exclude-standard` in all three service worktrees
  - Changed-code hygiene scan for `TODO|FIXME|TBD|XXX`
- Result:
  - Focused set: `4 passed, 1 warning`
  - File endpoint full: `44 passed, 1 warning`
  - Backend full: `310 passed, 2 warnings`
  - Backend scoped ruff: `All checks passed!`
  - Mock suite: `45 passed`
  - Mock ruff: `All checks passed!`
  - Acceptance collect: `21 tests collected`
  - Acceptance default: `17 passed, 4 skipped`
  - Acceptance ruff: `All checks passed!`
  - Diff check: no whitespace errors; Git only reported line-ending conversion warnings.
  - Untracked files: none in service worktrees.
  - Hygiene scan: no code TODO/FIXME/TBD/XXX matches.

### Deferred / Rejected
- Deferred: none new. Round 8 P3 mock runner negative execution remains deferred.
- Rejected: none.
- Escalated: none.

### Next Step
- Continue to round 20 because Round 19 had accepted current-feature P2 findings that were fixed after the review; a fresh full review is required to satisfy the stop condition.

## Round 20 - 2026-07-06 09:08

### Inputs
- Feature: `zheng-protocol-interfaces-5-8-15-24-29-32`
- Services reviewed: `vul`, `cheng-mock-suite`, `cheng-acceptance-tests`
- Diff range: uncommitted feature worktree diff after Round 19 fixes
- Plan docs read: `feature.yaml`, `proposal.md`, `design.md`, `contract.md`, `ops.md`, `tasks.md`, `verify/EVIDENCE.md`, `verify/REVIEW_LOOP.md`

### Reviewer Findings
- Reviewer A: no P0/P1/P2 findings.
- Reviewer B: 1 finding: duplicate chunk insert-race could still overwrite a durable `.part`.
- Reviewer C: 1 finding: `file_services.py` still contained encoding-corrupted source/log text after protocol-facing strings were fixed.

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| Duplicate chunk insert-race can still overwrite a durable `.part` | B | P2 | ACCEPT_CURRENT_FEATURE | The DB insert-conflict recovery merged the winning row but returned `None`, allowing the caller to publish retry bytes over an existing durable chunk. |
| `file_services.py` still contains encoding-corrupted text | C | P2 | ACCEPT_CURRENT_FEATURE | Runtime logs and changed source comments/docstrings still contained mojibake, so observability and maintainability remained degraded. |

### Code Changes
- Changed files:
  - `vul/backend/app/integrations/ministry_conn/services/file_services.py`
  - `vul/backend/tests/test_ministry_file_endpoint.py`
  - `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/EVIDENCE.md`
  - `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/REVIEW_LOOP.md`
- Summary:
  - Cleaned `file_services.py` header, docstrings, comments, and runtime log messages to ASCII and added a mojibake scan to evidence.
  - Restored clean `_merge_and_process` implementation after removing corrupted text.
  - Made insert-conflict recovery return the winning pending row when it already contains the chunk id, so callers replay the durable winner instead of overwriting `.part`.
  - Added a duplicate chunk insert-race regression proving retry bytes do not overwrite an existing durable part.

### Verification
- Commands run:
  - Focused: `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_ministry_file_endpoint.py::test_file_service_insert_race_replays_winning_pending_chunk_without_overwrite backend/tests/test_ministry_file_endpoint.py::test_file_service_merges_metadata_race_before_acknowledging_chunk backend/tests/test_ministry_file_endpoint.py::test_record_file_transfer_state_preserves_terminal_row_after_insert_race -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m py_compile backend/app/integrations/ministry_conn/services/file_services.py`
  - `rg -n "鍐|鏂|鎺|瑙|澶|鈫|�|锛|銆|娓|绛|閮|鍒|鏀|瀛|浼|杈|寮|涓|褰|鍚|璇|瀹|闄|鍔|姣|蹇|暐|榻|帇|瘑" backend/app/integrations/ministry_conn/services/file_services.py`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_ministry_file_endpoint.py -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check backend/app/integrations/ministry_conn/services/file_services.py backend/tests/test_ministry_file_endpoint.py`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests fixtures` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest --collect-only tests -q` in `cheng-acceptance-tests`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-acceptance-tests`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests` in `cheng-acceptance-tests`
  - `git diff --check` in all three service worktrees
  - `git ls-files --others --exclude-standard` in all three service worktrees
  - Changed-code hygiene scan for `TODO|FIXME|TBD|XXX`
- Result:
  - Focused set: `3 passed, 1 warning`
  - `py_compile`: passed
  - Mojibake scan: no matches
  - File endpoint full: `45 passed, 1 warning`
  - Backend full: `311 passed, 2 warnings`
  - Backend scoped ruff: `All checks passed!`
  - Mock suite: `45 passed`
  - Mock ruff: `All checks passed!`
  - Acceptance collect: `21 tests collected`
  - Acceptance default: `17 passed, 4 skipped`
  - Acceptance ruff: `All checks passed!`
  - Diff check: no whitespace errors; Git only reported line-ending conversion warnings.
  - Untracked files: none in service worktrees.
  - Hygiene scan: no code TODO/FIXME/TBD/XXX matches.

### Deferred / Rejected
- Deferred: none new. Round 8 P3 mock runner negative execution remains deferred.
- Rejected: none.
- Escalated: none.

### Next Step
- Continue to round 21 because Round 20 had accepted current-feature P2 findings that were fixed after the review; a fresh full review is required to satisfy the stop condition.

## Round 21 - 2026-07-06 09:36

### Inputs
- Feature: `zheng-protocol-interfaces-5-8-15-24-29-32`
- Services reviewed: `vul`, `cheng-mock-suite`, `cheng-acceptance-tests`
- Diff range: uncommitted feature worktree diff after Round 20 fixes
- Plan docs read: `feature.yaml`, `proposal.md`, `design.md`, `contract.md`, `ops.md`, `tasks.md`, `verify/EVIDENCE.md`, `verify/REVIEW_LOOP.md`

### Reviewer Findings
- Reviewer A: no P0/P1/P2 findings.
- Reviewer B: 2 findings: DB-pending/no-file duplicate chunk window could still overwrite a later durable `.part`; stale received audit leases were not reclaimed on 5/6/7/8 validation-error paths.
- Reviewer C: no P0/P1/P2 findings.

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| Duplicate chunk retry can still overwrite a durable `.part` in the DB-pending/no-file window | B | P2 | ACCEPT_CURRENT_FEATURE | Pending DB state is committed before `.part` publication; a retry observing the pending row but no file needed no-overwrite publication semantics. |
| Stale received audit leases are not reclaimed on 5/6/7/8 validation-error paths | B | P2 | ACCEPT_CURRENT_FEATURE | Validation error ACKs could be produced before reclaiming a stale `received` row, causing response-audit ownership loss and unstable `system_exception` instead of deterministic validation errors. |

### Code Changes
- Changed files:
  - `vul/backend/app/integrations/ministry_conn/services/file_services.py`
  - `vul/backend/app/integrations/ministry_conn/handlers/ticket_handler.py`
  - `vul/backend/app/integrations/ministry_conn/handlers/task_handler.py`
  - `vul/backend/tests/test_ministry_file_endpoint.py`
  - `vul/backend/tests/test_ministry_audit_replay.py`
  - `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/EVIDENCE.md`
  - `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/REVIEW_LOOP.md`
- Summary:
  - Added `_publish_chunk_without_overwrite` and replaced overwrite-style chunk publication with target-exists replay/fail-closed behavior.
  - Added regression for the DB-pending/no-file duplicate chunk window where another worker publishes the winner before the losing retry writes bytes.
  - Reclaimed stale received audit rows inside the pre-validation replay lookup paths for ticket/task handlers before returning validation error ACKs.
  - Added dispatcher-level tests proving malformed product and warning callbacks after stale leases return deterministic parameter errors and update audit ownership instead of falling into `system_exception`.

### Verification
- Commands run:
  - Focused: `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_ministry_file_endpoint.py::test_file_service_pending_row_without_file_does_not_overwrite_publish_race backend/tests/test_ministry_file_endpoint.py::test_file_service_insert_race_replays_winning_pending_chunk_without_overwrite backend/tests/test_ministry_audit_replay.py::test_dispatch_malformed_warning_callback_reclaims_stale_received_audit backend/tests/test_ministry_audit_replay.py::test_dispatch_malformed_product_callback_reclaims_stale_received_audit -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_ministry_file_endpoint.py backend/tests/test_ministry_audit_replay.py -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check backend/app/integrations/ministry_conn/services/file_services.py backend/app/integrations/ministry_conn/handlers/ticket_handler.py backend/app/integrations/ministry_conn/handlers/task_handler.py backend/tests/test_ministry_file_endpoint.py backend/tests/test_ministry_audit_replay.py`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests fixtures` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest --collect-only tests -q` in `cheng-acceptance-tests`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-acceptance-tests`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests` in `cheng-acceptance-tests`
  - `git diff --check` in all three service worktrees
  - `git ls-files --others --exclude-standard` in all three service worktrees
  - Mojibake scan for `file_services.py`
  - Changed-code hygiene scan for `TODO|FIXME|TBD|XXX`
- Result:
  - Focused set: `4 passed, 2 warnings`
  - Backend file/audit focused files: `106 passed, 2 warnings`
  - Backend full: `314 passed, 2 warnings`
  - Backend scoped ruff: `All checks passed!`
  - Mock suite: `45 passed`
  - Mock ruff: `All checks passed!`
  - Acceptance collect: `21 tests collected`
  - Acceptance default: `17 passed, 4 skipped`
  - Acceptance ruff: `All checks passed!`
  - Diff check: no whitespace errors; Git only reported line-ending conversion warnings.
  - Untracked files: none in service worktrees.
  - Mojibake scan: no matches.
  - Hygiene scan: no code TODO/FIXME/TBD/XXX matches.

### Deferred / Rejected
- Deferred: none new. Round 8 P3 mock runner negative execution remains deferred.
- Rejected: none.
- Escalated: none.

### Next Step
- Continue to round 22 because Round 21 had accepted current-feature P2 findings that were fixed after the review; a fresh full review is required to satisfy the stop condition.

## Round 22 - 2026-07-06 10:25

### Inputs
- Feature: `zheng-protocol-interfaces-5-8-15-24-29-32`
- Services reviewed: `vul`, `cheng-mock-suite`, `cheng-acceptance-tests`
- Diff range: uncommitted feature worktree diff after Round 21 fixes
- Plan docs read: `feature.yaml`, `proposal.md`, `design.md`, `contract.md`, `ops.md`, `tasks.md`, `verify/EVIDENCE.md`, `verify/REVIEW_LOOP.md`

### Reviewer Findings
- Reviewer A: no P0/P1/P2 findings.
- Reviewer B: 2 findings: complete-on-disk final chunk retry could remain permanently pending; terminal validation-error audits for 5/6/7/8 were not replayed when a corrected valid retry arrived.
- Reviewer C: no P0/P1/P2 findings.

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| Final chunk retry can strand a completed-on-disk transfer as forever pending | B | P2 | ACCEPT_CURRENT_FEATURE | A crash after pending DB state and `.part` publication but before merge would make every retry hit the early pending ACK and never complete interface32/33 file processing. |
| Terminal validation-error audits for interfaces 5/6/7/8 are not replayed on corrected retries | B | P2 | ACCEPT_CURRENT_FEATURE | Idempotency for the same `orderID` requires replaying the prior terminal non-success ACK; otherwise corrected retries can start business work and lose audit ownership as `system_exception`. |

### Code Changes
- Changed files:
  - `vul/backend/app/integrations/ministry_conn/services/file_services.py`
  - `vul/backend/app/integrations/ministry_conn/services/audit.py`
  - `vul/backend/app/integrations/ministry_conn/handlers/ticket_handler.py`
  - `vul/backend/app/integrations/ministry_conn/handlers/task_handler.py`
  - `vul/backend/tests/test_ministry_file_endpoint.py`
  - `vul/backend/tests/test_ministry_audit_replay.py`
  - `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/REVIEW_LOOP.md`
- Summary:
  - Added complete pending chunk detection that resumes merge when all durable `.part` chunks exist, without reading or overwriting retry upload bytes.
  - Added dispatcher regressions proving valid corrected retries for warning task and product workorder replay prior terminal validation errors without entering business services.
  - Moved terminal non-success replay into the existing audit-claim query point so stale-lease and duplicate paths keep their previous query order.
  - Hardened `find_completed_message_audit` to ignore non-audit-shaped fake/session results instead of raising on missing `status`.

### Verification
- Commands run:
  - RED focused set before fixes: `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_ministry_file_endpoint.py::test_file_service_resumes_complete_pending_transfer_without_reading_retry_body backend/tests/test_ministry_audit_replay.py::test_dispatch_valid_warning_retry_replays_prior_validation_error_without_business_work backend/tests/test_ministry_audit_replay.py::test_dispatch_valid_product_retry_replays_prior_validation_error_without_business_work -q`
  - GREEN focused set after fixes: same command.
  - Regression focus after query-order fix: `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_ministry_dispatcher_routing.py::test_duplicate_ack_handlers_skip_response_audit_owner_fence backend/tests/test_zheng_protocol_business_minimum.py::test_ticket_handler_reclaims_stale_received_audit_before_business_work backend/tests/test_zheng_protocol_business_minimum.py::test_task_handler_reclaims_stale_received_audit_before_business_work backend/tests/test_ministry_file_endpoint.py::test_file_service_resumes_complete_pending_transfer_without_reading_retry_body backend/tests/test_ministry_audit_replay.py::test_dispatch_valid_warning_retry_replays_prior_validation_error_without_business_work backend/tests/test_ministry_audit_replay.py::test_dispatch_valid_product_retry_replays_prior_validation_error_without_business_work -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_ministry_file_endpoint.py backend/tests/test_ministry_audit_replay.py -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check backend/app/integrations/ministry_conn/services/file_services.py backend/app/integrations/ministry_conn/services/audit.py backend/app/integrations/ministry_conn/handlers/ticket_handler.py backend/app/integrations/ministry_conn/handlers/task_handler.py backend/tests/test_ministry_file_endpoint.py backend/tests/test_ministry_audit_replay.py`
- Result:
  - RED focused set: `3 failed, 2 warnings` for the expected pending/replay failures.
  - GREEN focused set: `3 passed, 2 warnings`.
  - Regression focus after query-order fix: `10 passed, 2 warnings`.
  - Backend file/audit focused files: `109 passed, 2 warnings`.
  - Backend full: `317 passed, 2 warnings`.
  - Backend scoped ruff: `All checks passed!`

### Deferred / Rejected
- Deferred: none new. Round 8 P3 mock runner negative execution remains deferred.
- Rejected: none.
- Escalated: none.

### Next Step
- Continue to round 23 because Round 22 had accepted current-feature P2 findings that were fixed after the review; a fresh full review is required to satisfy the stop condition.

## Round 23 - 2026-07-06 11:19

### Inputs
- Feature: `zheng-protocol-interfaces-5-8-15-24-29-32`
- Services reviewed: `vul`, `cheng-mock-suite`, `cheng-acceptance-tests`
- Diff range: uncommitted feature worktree diff after Round 22 fixes
- Plan docs read: `feature.yaml`, `proposal.md`, `design.md`, `contract.md`, `ops.md`, `tasks.md`, `verify/EVIDENCE.md`, `verify/REVIEW_LOOP.md`

### Reviewer Findings
- Reviewer A: 2 P2 current-feature findings and 1 P3 current-feature finding.
- Reviewer B: original reviewer errored due transport disconnect; replacement Reviewer B found no findings requiring code changes.
- Reviewer C: 4 P2 current-feature findings.

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| Interface24 missing hash returns success instead of parameter error | A | P2 | ACCEPT_CURRENT_FEATURE | `contract.md` and `tasks.md` require missing `engHash`/`devHash` to be an explicit parameter error, not a successful business-level `cmdRslt=1`. |
| Interface8 callback evidence is stored as a JSON string in a JSON object field | A | P2 | ACCEPT_CURRENT_FEATURE | `Task.response_payload` is JSON/JSONB and downstream code expects object access; storing a JSON string weakens callback evidence. |
| Acceptance integration tests are unconditional placeholders | A | P3 | DEFER_OUT_OF_SCOPE | T8 default collect/pass is satisfied; live backend/file integration depends on external env and does not block loop stop as a P3. |
| Interface31 chainHash can fork under concurrent writes | C | P2 | ACCEPT_CURRENT_FEATURE | The feature explicitly calls out interface31 chain hash policy; concurrent appends needed serialization before reading the latest chain hash. |
| Inbound hash and chainHash assertions are discarded | C | P2 | ACCEPT_CURRENT_FEATURE | Contract names inbound `hash`/`chainHash` as shared fields; retaining them separately from local recompute improves traceability without changing authoritative local hash behavior. |
| Interface31 accepts invalid log enums as successful evidence | C | P2 | ACCEPT_CURRENT_FEATURE | Invalid `logType` could create only a parent ledger row and no content evidence, violating interface31 observability. |
| Multi-worker file chunks can remain pending forever | C | P2 | ACCEPT_CURRENT_FEATURE | Process-local locks do not cover multi-worker publication races; after publishing the current chunk, the service needed to re-check durable chunks before returning pending. |

### Code Changes
- Changed files:
  - `vul/backend/app/services/data_transfer_service.py`
  - `vul/backend/app/integrations/ministry_conn/services/task_service.py`
  - `vul/backend/app/services/ledger_log.py`
  - `vul/backend/app/models/ledger_log.py`
  - `vul/backend/app/integrations/ministry_conn/services/file_services.py`
  - `vul/backend/sql/vul.sql`
  - `vul/backend/tests/test_zheng_protocol_business_minimum.py`
  - `vul/backend/tests/test_ministry_file_endpoint.py`
  - `cheng-mock-suite/tests/test_cases.py`
  - `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/REVIEW_LOOP.md`
- Summary:
  - Interface24 missing `engHash`/`devHash` now returns missing-required-param with `dataSubType=309`.
  - Interface8 callback evidence now stores a JSON-compatible dict in `Task.response_payload`.
  - Interface31 now validates `logType`, `logLvl`, `opCode`, and `opRslt` before persistence.
  - Interface31 now passes inbound protocol `hash`/`chainHash` to ledger records as non-authoritative `protocol_hash` / `protocol_chain_hash`, with SQL add-column guards for existing target schemas.
  - `LedgerLogService.record` now requests a PostgreSQL transaction advisory lock before reading the latest chain hash.
  - File upload completion re-checks chunk files after publish so cross-worker races can complete without requiring another retry.

### Verification
- Commands run:
  - RED focused backend set before fixes: `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_zheng_protocol_business_minimum.py::test_security_device_command_rejects_missing_hash backend/tests/test_zheng_protocol_business_minimum.py::test_create_ministry_task_updates_existing_warning_task_callback_payload backend/tests/test_zheng_protocol_business_minimum.py::test_task_handler_applies_warning_callback_after_unique_race backend/tests/test_zheng_protocol_business_minimum.py::test_platform_log_records_protocol_log_fields backend/tests/test_zheng_protocol_business_minimum.py::test_platform_log_rejects_invalid_log_enum_fields backend/tests/test_zheng_protocol_business_minimum.py::test_ledger_log_record_requests_transaction_chain_lock -q`
  - RED file race: `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_ministry_file_endpoint.py::test_file_service_rechecks_chunks_after_publish_to_complete_cross_worker_race -q`
  - GREEN backend focused set: same backend focused command.
  - GREEN file focused set: `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_ministry_file_endpoint.py::test_file_service_rechecks_chunks_after_publish_to_complete_cross_worker_race backend/tests/test_ministry_file_endpoint.py::test_file_service_resumes_complete_pending_transfer_without_reading_retry_body -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_zheng_protocol_business_minimum.py backend/tests/test_ministry_file_endpoint.py backend/tests/test_ministry_audit_replay.py backend/tests/test_ministry_response_payloads.py -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check backend/app/services/data_transfer_service.py backend/app/integrations/ministry_conn/services/task_service.py backend/app/services/ledger_log.py backend/app/models/ledger_log.py backend/app/integrations/ministry_conn/services/file_services.py backend/tests/test_zheng_protocol_business_minimum.py backend/tests/test_ministry_file_endpoint.py`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests fixtures` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest --collect-only tests -q` in `cheng-acceptance-tests`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-acceptance-tests`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests` in `cheng-acceptance-tests`
- Result:
  - RED backend focused set: failed as expected on missing statusCode, string response_payload, missing protocol hash fields, invalid enum reaching record, and missing chain lock.
  - RED file race: `1 failed, 1 warning` with `unpackStatus=pending`.
  - GREEN backend focused set: `12 passed, 2 warnings`.
  - GREEN file focused set: `2 passed, 1 warning`.
  - Backend focused files: `276 passed, 2 warnings`.
  - Backend full: `326 passed, 2 warnings`.
  - Backend scoped ruff: `All checks passed!`
  - Mock suite: `45 passed`
  - Mock ruff: `All checks passed!`
  - Acceptance collect: `21 tests collected`
  - Acceptance default: `17 passed, 4 skipped`
  - Acceptance ruff: `All checks passed!`

### Deferred / Rejected
- Deferred: Round 23 P3 live acceptance placeholders remain deferred because default collect/pass and explicit integration skips satisfy current handoff gate; live env execution should be completed when backend/file encryption environment is available.
- Rejected: none.
- Escalated: none.

### Next Step
- Continue to round 24 because Round 23 had accepted current-feature P2 findings that were fixed after the review; a fresh full review is required to satisfy the stop condition.

## Round 24 - 2026-07-06 11:51

### Inputs
- Feature: `zheng-protocol-interfaces-5-8-15-24-29-32`
- Services reviewed: `vul`, `cheng-mock-suite`, `cheng-acceptance-tests`
- Diff range: uncommitted feature worktree diff after Round 23 fixes
- Plan docs read: `feature.yaml`, `proposal.md`, `design.md`, `contract.md`, `ops.md`, `tasks.md`, `verify/EVIDENCE.md`, `verify/REVIEW_LOOP.md`

### Reviewer Findings
- Reviewer A: transport error before completion; no usable findings collected.
- Reviewer B: 1 P2 current-feature finding and 1 P3 current-feature finding.
- Reviewer C: 2 P2 current-feature findings.

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| Interface31 multi-log payload can partially persist before a later invalid item fails | B | P2 | ACCEPT_CURRENT_FEATURE | A single ministry message should be validated as a unit before ledger evidence is appended; partial rows make a rejected payload leave authoritative-looking evidence. |
| Acceptance integration tests are still placeholder-gated | B | P3 | DEFER_OUT_OF_SCOPE | Same adjudication as Round 23: default collect/pass and explicit skips satisfy the current local gate; live env execution requires external backend/file encryption configuration. |
| Conflicting `orderType`/`dataType` and `orderSubType`/`dataSubType` route aliases are accepted | C | P2 | ACCEPT_CURRENT_FEATURE | The protocol may receive both alias families; if they disagree, dispatching on one while persisting the other can acknowledge the wrong interface. |
| Ledger chain advisory lock failure falls open | C | P2 | ACCEPT_CURRENT_FEATURE | If the PostgreSQL advisory lock cannot be acquired, continuing to append chain-hash evidence risks forks; the failure must roll back instead. |

### Code Changes
- Changed files:
  - `vul/backend/app/integrations/ministry_conn/services/dispatcher.py`
  - `vul/backend/app/services/data_transfer_service.py`
  - `vul/backend/app/services/ledger_log.py`
  - `vul/backend/tests/test_ministry_dispatcher_routing.py`
  - `vul/backend/tests/test_zheng_protocol_business_minimum.py`
  - `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/REVIEW_LOOP.md`
- Summary:
  - Dispatcher now rejects conflicting route aliases before handler invocation.
  - Interface31 validates every `logInfo` item into a normalized list before writing any ledger rows.
  - `LedgerLogService.record` now fails closed if the chain advisory lock cannot be acquired.

### Verification
- Commands run:
  - RED focused set before fixes: `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_ministry_dispatcher_routing.py::test_conflicting_order_and_data_route_fields_are_rejected backend/tests/test_zheng_protocol_business_minimum.py::test_platform_log_validates_all_items_before_recording backend/tests/test_zheng_protocol_business_minimum.py::test_platform_log_records_all_items_after_validation backend/tests/test_zheng_protocol_business_minimum.py::test_ledger_log_record_fails_closed_when_chain_lock_unavailable -q`
  - GREEN focused set after fixes: same command.
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_ministry_dispatcher_routing.py backend/tests/test_zheng_protocol_business_minimum.py backend/tests/test_ministry_audit_replay.py backend/tests/test_ministry_response_payloads.py -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check backend/app/integrations/ministry_conn/services/dispatcher.py backend/app/services/data_transfer_service.py backend/app/services/ledger_log.py backend/tests/test_ministry_dispatcher_routing.py backend/tests/test_zheng_protocol_business_minimum.py`
- Result:
  - RED focused set: `3 failed, 1 passed, 2 warnings` for conflicting aliases, partial interface31 persistence, and lock fail-open.
  - GREEN focused set: `4 passed, 2 warnings`.
  - Related backend focused files: `258 passed, 2 warnings`.
  - Backend full: `330 passed, 2 warnings`.
  - Backend scoped ruff: first run found import ordering in the new test file; after sorting imports, `All checks passed!`

### Deferred / Rejected
- Deferred: Round 23 P3 live acceptance placeholders remain deferred for the same reason; no new blocking P3.
- Rejected: none.
- Escalated: none.

### Next Step
- Continue to round 25 because Round 24 had accepted current-feature P2 findings that were fixed after the review, and Reviewer A did not complete. A fresh full three-reviewer round is required to satisfy the stop condition.

## Round 25 - 2026-07-06 12:15

### Inputs
- Feature: `zheng-protocol-interfaces-5-8-15-24-29-32`
- Services reviewed: `vul`, `cheng-mock-suite`, `cheng-acceptance-tests`
- Diff range: uncommitted feature worktree diff after Round 24 fixes
- Plan docs read: `feature.yaml`, `proposal.md`, `design.md`, `contract.md`, `ops.md`, `tasks.md`, `verify/EVIDENCE.md`, `verify/REVIEW_LOOP.md`

### Reviewer Findings
- Reviewer A: no findings requiring code changes.
- Reviewer B: 1 P2 current-feature finding and 1 P3 current-feature finding.
- Reviewer C: 2 P2 current-feature findings.

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| Outer `orderID` route can disagree with payload route | B | P2 | ACCEPT_CURRENT_FEATURE | `orderID` is the protocol/idempotency route key; accepting a different inner route can persist or ACK evidence under the wrong interface and can smuggle excluded 307 traffic through an in-scope envelope. |
| Mock default send cases omit a new representative feature case | B | P3 | ACCEPT_CURRENT_FEATURE | P3 does not block loop termination, but this is a direct `tasks.md` acceptance item and the fix is a narrow manifest/test update. |
| Route fields are coerced before dispatch | C | P2 | ACCEPT_CURRENT_FEATURE | `int()` accepted booleans, floats, and numeric strings as route identifiers; protocol route fields should fail closed unless they are JSON integers. |
| Interface31 accepts non-hash protocol assertions | C | P2 | ACCEPT_CURRENT_FEATURE | Interface31 treats inbound `hash`/`chainHash` as protocol assertions. Even though local ledger hash remains authoritative, stored protocol assertions must be hash-shaped to preserve evidence integrity. |

### Code Changes
- Changed files:
  - `vul/backend/app/integrations/ministry_conn/services/dispatcher.py`
  - `vul/backend/app/services/data_transfer_service.py`
  - `vul/backend/tests/test_ministry_dispatcher_routing.py`
  - `vul/backend/tests/test_zheng_protocol_business_minimum.py`
  - `vul/backend/tests/ministry_contract_templates.py`
  - `vul/backend/tests/test_ministry_audit_replay.py`
  - `cheng-mock-suite/fixtures/protocol_ministry_platform/manifest.json`
  - `cheng-mock-suite/fixtures/receive/platform_log_305.json`
  - `cheng-mock-suite/tests/test_protocol_ministry_platform_manifest.py`
  - `cheng-acceptance-tests/tests/common/ministry/cases.py`
  - `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/REVIEW_LOOP.md`
- Summary:
  - Dispatcher route fields now require real JSON integers; booleans, floats, and numeric strings are rejected before handler lookup.
  - Dispatcher now rejects inner payload route values that disagree with the outer `orderID` route.
  - Interface31 now requires `hash` and `chainHash` to be 64-character hex strings while still storing them as non-authoritative protocol assertions separate from local ledger hash recomputation.
  - Mock default send cases now include `prod_vul_workorder_5_request` as the new representative feature case.

### Verification
- Commands run:
  - RED focused set before fixes: `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_ministry_dispatcher_routing.py::test_malformed_route_fields_are_rejected_without_coercion backend/tests/test_ministry_dispatcher_routing.py::test_payload_route_must_match_outer_order_id_route backend/tests/test_zheng_protocol_business_minimum.py::test_platform_log_rejects_non_hash_protocol_assertions -q`
  - GREEN focused set after fixes: same command.
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_ministry_dispatcher_routing.py backend/tests/test_zheng_protocol_business_minimum.py backend/tests/test_ministry_contract_templates.py backend/tests/test_ministry_audit_replay.py backend/tests/test_ministry_response_payloads.py -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check backend/app/integrations/ministry_conn/services/dispatcher.py backend/app/services/data_transfer_service.py backend/tests/test_ministry_dispatcher_routing.py backend/tests/test_zheng_protocol_business_minimum.py backend/tests/ministry_contract_templates.py backend/tests/test_ministry_audit_replay.py`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests fixtures` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-acceptance-tests`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests` in `cheng-acceptance-tests`
- Result:
  - RED focused set: failed as expected on the first five route-coercion cases (`5 failed, 2 warnings`) before pytest stopped after the configured failure limit.
  - GREEN focused set: `15 passed, 2 warnings`.
  - Related backend focused files: `289 passed, 2 warnings`.
  - Backend full: `345 passed, 2 warnings`.
  - Backend scoped ruff: `All checks passed!`
  - Mock suite: `45 passed`
  - Mock ruff: `All checks passed!`
  - Acceptance default: `17 passed, 4 skipped`
  - Acceptance ruff: `All checks passed!`

### Deferred / Rejected
- Deferred: Round 23 P3 live acceptance placeholders remain deferred; the Round 25 mock default-case P3 was fixed.
- Rejected: none.
- Escalated: none.

### Next Step
- Continue to round 26 because Round 25 had accepted current-feature P2 findings that were fixed after the review; a fresh full review is required to satisfy the stop condition.

## Round 26 - 2026-07-06 12:51

### Inputs
- Feature: `zheng-protocol-interfaces-5-8-15-24-29-32`
- Services reviewed: `vul`, `cheng-mock-suite`, `cheng-acceptance-tests`
- Diff range: uncommitted feature worktree diff after Round 25 fixes
- Plan docs read: `feature.yaml`, `proposal.md`, `design.md`, `contract.md`, `ops.md`, `tasks.md`, `verify/EVIDENCE.md`, `verify/REVIEW_LOOP.md`

### Reviewer Findings
- Reviewer A: 1 P2 current-feature finding and 1 P3 current-feature finding.
- Reviewer B: 1 P2 current-feature finding.
- Reviewer C: 1 P2 current-feature finding and 1 P3 current-feature finding.

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| Mock platform still accepts coerced or mismatched route fields | A | P2 | ACCEPT_CURRENT_FEATURE | The mock is the contract oracle for this feature; after backend route strictness was added, the mock must reject the same malformed route fields to avoid blessing subtype confusion. |
| Runner default still omits the new representative case | A | P3 | ACCEPT_CURRENT_FEATURE | Same root as Round 25 default manifest fix; runner/CLI default path needed to match manifest. |
| Stale file chunks can become durable after publish conflict | B | P2 | ACCEPT_CURRENT_FEATURE | A stale on-disk `.part` with no pre-existing durable row must not be converted into accepted evidence by the current request's newly inserted pending row. |
| Interface31 can ACK logs with fabricated identity and time | C | P2 | ACCEPT_CURRENT_FEATURE | Interface31 evidence must reflect province/platform-provided `timeStamp`, `logID`, and `devHash`; local fallbacks weaken audit attribution. |
| Mock CLI default still skips the new representative case | C | P3 | DUPLICATE | Duplicate of Reviewer A's runner default finding. |

### Code Changes
- Changed files:
  - `vul/backend/app/services/data_transfer_service.py`
  - `vul/backend/app/integrations/ministry_conn/services/file_services.py`
  - `vul/backend/tests/test_zheng_protocol_business_minimum.py`
  - `vul/backend/tests/test_ministry_file_endpoint.py`
  - `cheng-mock-suite/mock_ministry/mocks/protocol_ministry_platform/envelope.py`
  - `cheng-mock-suite/mock_ministry/mocks/protocol_ministry_platform/runner.py`
  - `cheng-mock-suite/tests/test_protocol_ministry_platform.py`
  - `cheng-mock-suite/tests/test_protocol_refactor_runner.py`
  - `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/REVIEW_LOOP.md`
- Summary:
  - Interface31 now requires protocol `timeStamp`, `logID`, and `devHash`; it rejects missing or malformed values before ledger recording and no longer fabricates UUID/current-time/local-platform fallbacks.
  - File publish conflicts now replay only if a pending durable row existed before the current upload path; otherwise the current pending row is marked failed with empty `received_chunks`.
  - Mock receive inspection now mirrors backend route validation: route fields must be JSON integers, aliases must agree, and inner route values must match the outer `orderID` route.
  - Mock runner default send cases now match the manifest: `policy_302` plus `prod_vul_workorder_5_request`.

### Verification
- Commands run:
  - RED backend identity/time set: `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_zheng_protocol_business_minimum.py::test_platform_log_rejects_missing_or_invalid_identity_and_time backend/tests/test_ministry_file_endpoint.py::test_file_service_rejects_stale_part_publish_conflict_without_existing_durable_row -q`
  - RED file stale conflict only: `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_ministry_file_endpoint.py::test_file_service_rejects_stale_part_publish_conflict_without_existing_durable_row -q`
  - RED mock route/default set: `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests/test_protocol_ministry_platform.py::test_receive_inspector_rejects_coerced_or_mismatched_inner_route tests/test_protocol_refactor_runner.py::test_runner_default_send_cases_match_manifest tests/test_protocol_refactor_runner.py::test_runner_cli_default_suite_uses_manifest_representative_cases -q`
  - GREEN backend focused set: first backend command after fixes.
  - GREEN mock focused set: mock route/default command after fixes.
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests/test_zheng_protocol_business_minimum.py backend/tests/test_ministry_file_endpoint.py backend/tests/test_ministry_dispatcher_routing.py backend/tests/test_ministry_audit_replay.py -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check backend/app/services/data_transfer_service.py backend/app/integrations/ministry_conn/services/file_services.py backend/tests/test_zheng_protocol_business_minimum.py backend/tests/test_ministry_file_endpoint.py backend/app/integrations/ministry_conn/services/dispatcher.py backend/tests/test_ministry_dispatcher_routing.py`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests/test_protocol_ministry_platform.py tests/test_protocol_refactor_runner.py tests/test_protocol_ministry_platform_manifest.py -q` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests fixtures mock_ministry` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q` in `cheng-acceptance-tests`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests` in `cheng-acceptance-tests`
- Result:
  - RED backend identity/time set: failed as expected on the first five interface31 fallback cases before pytest stopped after the configured failure limit.
  - RED file stale conflict only: `1 failed, 1 warning`, returning success/pending for stale `.part` before the fix.
  - RED mock route/default set: `7 failed`, covering mock route coercion/mismatch and runner default mismatch.
  - GREEN backend focused set: `9 passed, 2 warnings`.
  - GREEN mock focused set: `7 passed`.
  - Related backend files: `300 passed, 2 warnings`.
  - Backend full: `354 passed, 2 warnings`.
  - Backend scoped ruff: `All checks passed!`
  - Mock related files: `33 passed`.
  - Mock full suite: `51 passed`.
  - Mock scoped ruff (`tests fixtures mock_ministry`): `All checks passed!`
  - Acceptance default: `17 passed, 4 skipped`
  - Acceptance ruff: `All checks passed!`
  - Additional diagnostic: `ruff check tests fixtures mock_ministry tools` exposed pre-existing E402 import-order findings in unmodified `tools/run_mock_server.py`, `tools/send_case.py`, and `tools/verify_protocol_ministry_platform.py`; this was not fixed in the current-feature patch.

### Deferred / Rejected
- Deferred: Round 23 P3 live acceptance placeholders remain deferred; pre-existing mock `tools/*.py` E402 remains outside the changed verification scope.
- Rejected: none.
- Escalated: none.

### Next Step
- Continue to round 27 because Round 26 had accepted current-feature P2 findings that were fixed after the review; a fresh full review is required to satisfy the stop condition.

## Round 27 - 2026-07-06 13:27

### Inputs
- Feature: `zheng-protocol-interfaces-5-8-15-24-29-32`
- Services reviewed: `vul`, `cheng-mock-suite`, `cheng-acceptance-tests`
- Diff range: uncommitted feature worktree diff after Round 26 fixes
- Plan docs read: `feature.yaml`, `proposal.md`, `design.md`, `contract.md`, `ops.md`, `tasks.md`, `verify/EVIDENCE.md`, `verify/REVIEW_LOOP.md`

### Reviewer Findings
- Reviewer A: 2 P3 current-feature findings; explicitly no P0/P1/P2 findings.
- Reviewer B: no findings requiring code changes.
- Reviewer C: no findings requiring code changes.

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| Invalid-subtype evidence hit route mismatch/envelope parse instead of unknown subtype rejection | A | P3 | ACCEPT_CURRENT_FEATURE | The feature's negative subtype evidence should prove a routable `dataType=2,dataSubType=399` rejection rather than failing earlier on malformed or mismatched route metadata. |
| Mock success fixture IDs drifted from the planned deterministic 20260705 matrix | A | P3 | ACCEPT_CURRENT_FEATURE | The plan uses deterministic 20260705 order IDs for the feature matrix; aligning fixtures avoids confusing acceptance evidence. |

### Code Changes
- Changed files:
  - `cheng-acceptance-tests/tests/common/ministry/cases.py`
  - `cheng-mock-suite/fixtures/receive/policy_302.json`
  - `cheng-mock-suite/fixtures/receive/platform_event_303.json`
  - `cheng-mock-suite/fixtures/receive/device_cmd_309.json`
  - `cheng-mock-suite/fixtures/receive/unknown_subtype_399.json`
  - `cheng-mock-suite/tests/test_cases.py`
  - `cheng-mock-suite/tests/test_protocol_refactor_runner.py`
- Summary:
  - `unknown_subtype_399` now uses routable `2-399-2026070500000000001` evidence in both mock and acceptance suites.
  - Mock negative mutation support can override the outer envelope for route-level invalid subtype cases, so the inner and outer route values remain consistent.
  - `policy_302`, `platform_event_303`, and `device_cmd_309` fixture order IDs and timestamps now align with the 20260705 feature matrix.
  - Mock runner tests were updated to expect the new fixture IDs.

### Verification
- Commands run:
  - Focused mock before expectation cleanup: `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests/test_cases.py tests/test_fixtures.py tests/test_protocol_ministry_platform_manifest.py tests/test_protocol_refactor_runner.py -q`
  - Focused mock after fixes: same command.
  - Focused acceptance: `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests/blackbox/ministry/test_receive_contract.py -q`
  - Mock full: `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q`
  - Mock scoped ruff: `conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests fixtures mock_ministry`
  - Acceptance full: `conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q`
  - Acceptance ruff: `conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests`
- Result:
  - Focused mock before expectation cleanup: `3 failed, 25 passed`, exposing stale expected fixture IDs and the old "outer ID unchanged" assertion.
  - Focused mock after fixes: `28 passed`.
  - Focused acceptance: `13 passed, 1 skipped`.
  - Mock full: `51 passed`.
  - Mock scoped ruff: `All checks passed!`
  - Acceptance full: `17 passed, 4 skipped`.
  - Acceptance ruff: `All checks passed!`

### Deferred / Rejected
- Deferred: Round 23 P3 live acceptance placeholders remain deferred as explicit integration/PG opt-ins; pre-existing mock `tools/*.py` E402 remains outside the changed verification scope.
- Rejected: none.
- Escalated: none.

### Next Step
- Stop: no unresolved P0/P1/P2 issues. Round 27 only had P3 findings, and both current-feature P3 items were fixed and verified.

## Round 28 - 2026-07-06 18:13

### Inputs
- Feature: `zheng-protocol-interfaces-5-8-15-24-29-32`
- Services reviewed: `vul`, `cheng-mock-suite`, `cheng-acceptance-tests`
- Diff range: uncommitted feature worktree diff after resolving all previously deferred/manual P3 items
- Plan docs read: `feature.yaml`, `proposal.md`, `design.md`, `tasks.md`, `contract.md`, `ops.md`, `manual-review-notes.md`, prior `verify/REVIEW_LOOP.md`

### Reviewer Findings
- Reviewer A: no findings requiring code changes.
- Reviewer B: no findings requiring code changes.
- Reviewer C: 1 P3 current-feature finding: opt-in acceptance integration could false-green on business error ACKs.

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| Previously deferred mock negative expectations are not executed by runner | prior loop | P3 | ACCEPT_CURRENT_FEATURE | User requested all P3 resolved; negative mutations now live in `mock_ministry.negative_cases` and `run_protocol_refactor_check` can send `--negative-case` with expected business status checks. |
| Previously deferred acceptance integration tests are placeholder-gated | prior loop | P3 | ACCEPT_CURRENT_FEATURE | User requested all P3 resolved; receive/file integration tests now have real request builders and default skip remains only for opt-in live dependency gates. |
| Manual TaskHandler unused stale-audit helper | manual review | P3 | ACCEPT_CURRENT_FEATURE | Removed the unused helper from `task_handler.py`. |
| Manual TaskHandler direct nonnumeric `orderSubType` can raise `ValueError` | manual review | P3 | ACCEPT_CURRENT_FEATURE | `TaskHandler._validation_error` now returns `param_decode_error` for nonnumeric/bool `orderSubType` without opening a DB session. |
| Manual interface8 orphan callback can create callback-only evidence | manual review | P3 | ACCEPT_CURRENT_FEATURE | Interface8 callbacks now require an existing or late-visible interface7 task; otherwise they return `id_not_found`. |
| Opt-in acceptance integration can false-green on error ACKs | C | P3 | ACCEPT_CURRENT_FEATURE | `assert_ministry_response_contract` now defaults to expected business `statusCode=0`; file live integration explicitly skips unless real encrypted file fixture env vars are present. |

### Code Changes
- Changed files:
  - `D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\vul\backend\app\integrations\ministry_conn\handlers\task_handler.py`
  - `D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\vul\backend\tests\test_zheng_protocol_business_minimum.py`
  - `D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\cheng-mock-suite\mock_ministry\negative_cases.py`
  - `D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\cheng-mock-suite\mock_ministry\mocks\protocol_ministry_platform\runner.py`
  - `D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\cheng-mock-suite\tools\run_protocol_refactor_check.py`
  - `D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\cheng-mock-suite\tests\test_cases.py`
  - `D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\cheng-mock-suite\tests\test_protocol_refactor_runner.py`
  - `D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\cheng-acceptance-tests\tests\common\ministry\live_requests.py`
  - `D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\cheng-acceptance-tests\tests\blackbox\ministry\test_receive_contract.py`
  - `D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\cheng-acceptance-tests\tests\blackbox\ministry\test_file_contract.py`
  - `D:\work\multi-feature_cheng\_hub\plans\zheng-protocol-interfaces-5-8-15-24-29-32\manual-review-notes.md`
- Summary:
  - Promoted mock negative mutations into package code and made the mock runner execute them with expected business status validation.
  - Replaced acceptance integration placeholders with real receive/file request builders, success status assertions, evidence writes, and explicit encrypted-file fixture gating.
  - Tightened TaskHandler interface8 and direct-call boundaries.

### Verification
- Commands run:
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest backend/tests -q`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest -q` in `cheng-mock-suite`
  - `conda run --no-capture-output -n vul-backend-py311 python -m pytest -q` in `cheng-acceptance-tests`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check backend/app/integrations/ministry_conn/handlers/task_handler.py backend/tests/test_zheng_protocol_business_minimum.py`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check mock_ministry/negative_cases.py mock_ministry/mocks/protocol_ministry_platform/runner.py tools/run_protocol_refactor_check.py tests/test_cases.py tests/test_protocol_refactor_runner.py`
  - `conda run --no-capture-output -n vul-backend-py311 python -m ruff check .` in `cheng-acceptance-tests`
- Result:
  - `vul`: 358 passed, 2 third-party deprecation warnings.
  - `cheng-mock-suite`: 55 passed.
  - `cheng-acceptance-tests`: 24 passed, 4 explicitly skipped integration/PG-gated tests.
  - Ruff: all listed checks passed.

### Deferred / Rejected
- Deferred: none.
- Rejected: none.
- Escalated: none.

### Next Step
- Stop: no unresolved P0/P1/P2/P3 issues found in Round 28.

## Round 29 - 2026-07-16 07:52

### Inputs
- Feature: `zheng-protocol-interfaces-5-8-15-24-29-32` additional interfaces 3/4、11/12、17/18/19/21/22、26/27
- Services reviewed: `vul`, `cheng-mock-suite`, `cheng-acceptance-tests`, `_hub` delivery docs
- Diff range: `04ec3af` to current worktree
- Plan docs read: full feature plan plus protocol source and local verification reports

### Reviewer Findings
- Reviewer A: 2 P1 and 4 P2 findings.
- Reviewer B: 1 P1 and 2 P2 findings.
- Reviewer C: 2 P1 and 4 P2 findings.

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| `pwDictRange` decoded but not applied | A | P1 | ACCEPT_CURRENT_FEATURE | Implemented parameterized `sys_vul_password_dict` relation filtering and protocol validation. |
| Interface19/21/22 service mapping is wrong | A | P1 | REJECT_FALSE_POSITIVE | Protocol source defines 19=`11+13`, 21=`12`, 22=`11+13+N*12`; implementation matches it. |
| Interface19/21/22 must ACK before DB planning | A | P2 | REJECT_FALSE_POSITIVE | ACK contains the exact per-request file manifest; bounded planning and frozen file declarations are required before ACK. |
| Interface3 subtype fixes `procMethod` | A | P2 | REJECT_FALSE_POSITIVE | Protocol sample subtype31 uses method1080 and states actual dispatch governs; no fixed subtype mapping exists. |
| `TimePerd` domains differ between backend and mock | A | P2 | ACCEPT_CURRENT_FEATURE | Unified to `perd=-1` or `1..65535`, `unit=1..3`. |
| Interface3 mock fixture is invalid DSL | A | P2 | ACCEPT_CURRENT_FEATURE | Fixture now contains all required DSL groups and is replay-tested. |
| Completed file can regress to failed | B | P1 | ACCEPT_CURRENT_FEATURE | `COMPLETED` is now absorbing for non-completed writes and publish-race responses replay the completed result. |
| Test-data export lacks a frozen DB snapshot | B | P2 | ACCEPT_CURRENT_FEATURE | Export reads now request `REPEATABLE READ`. |
| Interface27 statistics and archive use different snapshots | B | P2 | ACCEPT_CURRENT_FEATURE | Statistics resource creation now requests `REPEATABLE READ` before snapshot construction. |
| Upload path reads the archive and uses oversized chunks | C | P1 | ACCEPT_CURRENT_FEATURE | Upload is stream-based and uses the configured outbound chunk size. |
| System runner can mutate shared/remote DB | C | P1 | ACCEPT_CURRENT_FEATURE | Runner defaults to loopback `codex_*`, disables scheduler, and requires explicit shared-DB override. |
| Test-data outbox ignores `UPLOAD_DIR` | C | P2 | ACCEPT_CURRENT_FEATURE | Outbox now resolves below configured `UPLOAD_DIR`. |
| Replay logs should redact generic business passwords | C | P2 | REJECT_FALSE_POSITIVE | Project owner explicitly requires complete business/response replay logs; authorization headers, cookies, access tokens and SM2/SM4 secrets remain prohibited. |
| Ops document omits worker lifecycle | C | P2 | ACCEPT_CURRENT_FEATURE | Worker purpose, states, deployment check and scheduler distinction are documented. |
| Scope docs and report are incomplete | C | P2 | ACCEPT_CURRENT_FEATURE | Design/contract/ops scope updated; final `run-results.md` remains part of final evidence generation after fresh system runs. |

### Code Changes
- Backend: password-range filtering, time validation, repeatable-read snapshots, streaming uploads, completed-state monotonicity, isolated outbox.
- Mock/acceptance: valid fixtures, matching protocol domains, isolated system-runner guard and scheduler settings.
- Docs/process: additional interface scope, worker operations, fixed reviewer team, shared `REVIEW_CONTEXT.md`, deterministic backend pytest script.

### Verification
- Backend full with local PostgreSQL: `1227 passed, 14 skipped`.
- Mock full: `328 passed`.
- Acceptance full: `288 passed, 47 skipped`; skipped system/integration gates are executed by dedicated runners.
- Unified pytest script forward tests: one focused backend test and one real PostgreSQL concurrency test passed.

### Deferred / Rejected
- Deferred: final system-matrix refresh and `run-results.md` generation remain delivery steps.
- Rejected: incorrect interface19/21/22 mapping, subtype-fixed `procMethod`, manifest-free ACK, and generic business-log redaction findings.
- Escalated: none.

### Next Step
- Continue to Round 30 with the same Reviewer A/B/C after fixes and shared-memory update.

## Round 30 - 2026-07-16 08:15

### Inputs
- Feature and services: same as Round 29, updated worktree after accepted fixes.
- Review team: same persistent Reviewer A/B/C from Round 29.
- Shared memory: `verify/REVIEW_CONTEXT.md`, including Round 29 adjudications and test-environment facts.

### Reviewer Findings
- Reviewer A: 1 P1, 3 P2, 1 P3.
- Reviewer B: 1 P1, 1 P2.
- Reviewer C: 1 P1, 3 P2.

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| Interface3/4 file transaction loop is incomplete | A | P1 | ACCEPT_CURRENT_FEATURE | Protocol includes conditional data files and file-before-business ordering; current workorder flow does not associate or report them. |
| `pwDictID` accepts values above 65535 | A | P2 | ACCEPT_CURRENT_FEATURE | Protocol field is unsigned 16-bit. |
| Interface21/22 ACK precedes strict Base64/DSL validation | A | P2 | ACCEPT_CURRENT_FEATURE | A success ACK has no correction callback; invalid queries must fail before pending export creation. |
| Interface3/4 mock and acceptance file oracle is incomplete | A | P2 | ACCEPT_CURRENT_FEATURE | Harness must accept legal svcTypes and reject illegal file declarations/order. |
| Contract lists only interface3 subtype31 | A | P3 | ACCEPT_CURRENT_FEATURE | Request subtype range is 31..34 with paired 41..44 responses. |
| File finalization lacks cross-process single-flight | B | P1 | ACCEPT_CURRENT_FEATURE | In-process lock and completed-state absorption do not serialize filesystem merge and all-row terminal propagation across workers. |
| Interface27 update snapshot remains READ COMMITTED | B | P2 | ACCEPT_CURRENT_FEATURE | Isolation must be selected before `claim_for_update`, not only on create. |
| Current/historical runners are not bound to a managed dedicated DB backend | C | P1 | ACCEPT_CURRENT_FEATURE | External backend and probe can target different databases; cleanup evidence can be false. |
| Sync archive lock blocks async event loop | C | P2 | ACCEPT_CURRENT_FEATURE | The lock waits with `time.sleep` while an async DB query is pending. |
| Final evidence identity and report links are stale/missing | C | P2 | ACCEPT_CURRENT_FEATURE | Final delivery must record managed runner identity, run ID, isolation and current results. |
| 10 GiB statistics archive limit lacks operations guidance | C | P2 | ACCEPT_CURRENT_FEATURE | Capacity, monitoring, alert and reference-safe cleanup/expansion must be documented. |

### Verification
- Pre-review: backend `1227 passed, 14 skipped`; mock `328 passed`; acceptance `288 passed, 47 skipped`; changed-file Ruff and diff checks passed.
- Fresh additional system matrix during review: `87 passed`, managed run `20260716_080152_9296_798358200` on dedicated local `codex_*` DB.

### Next Step
- Continue with the same three reviewers after TDD fixes; Round 30 has unresolved accepted P1/P2 findings.

## Round 31 - 2026-07-16 12:55

### Inputs
- Feature: `zheng-protocol-interfaces-5-8-15-24-29-32`，含追加接口 3/4、11/12、17/18/19/21/22、26/27。
- Services reviewed: `vul`、`cheng-mock-suite`、`cheng-acceptance-tests`、`_hub` 交付文档。
- Diff range: `04ec3af` to current worktree after Round 30 fixes.
- Review team: same persistent Reviewer A/B/C; all read `verify/REVIEW_CONTEXT.md` before review.

### Reviewer Findings
- Reviewer A: 3 P2 current-feature findings：接口3/4条件文件系统场景未真实覆盖；mock DSL oracle 过松；current/historical runner 默认环境与 `codex_*` guard 冲突。
- Reviewer B: 3 P2 current-feature findings：数据库锁退出异常时本地文件锁泄漏；接口4文件已发送后的失败状态仍允许编辑冻结字段；managed runner 未确认子进程停止就清库/目录。
- Reviewer C: 1 P1、3 P2 current-feature findings：总 `EVIDENCE.md` 过期；runner 清理问题与 B 重复；历史密钥来源不可机械审计；10 GiB 归档配额缺少运维说明。

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| 接口3/4条件文件系统分支未真实覆盖 | A | P2 | ACCEPT_CURRENT_FEATURE | 增加真实文件先决、重试、前端编辑、文件先发和重复上报断言。 |
| Mock DSL oracle 只做局部正则 | A | P2 | ACCEPT_CURRENT_FEATURE | 改为完整语法解析并与生产字段白名单对齐。 |
| Runner 默认 `.env.dev.local` 与 guard 冲突 | A | P2 | ACCEPT_CURRENT_FEATURE | 默认改为 `.env.system.local`，README 同步。 |
| 数据库锁退出异常泄漏本地锁 | B | P2 | ACCEPT_CURRENT_FEATURE | 嵌套 finally 保证本地锁释放。 |
| 接口4失败状态可编辑冻结业务字段 | B | P2 | ACCEPT_CURRENT_FEATURE | 文件已发送后冻结所有会进入重试快照的业务字段。 |
| 子进程未停止仍清理数据库/目录 | B | P2 | ACCEPT_CURRENT_FEATURE | stop 尝试全部进程；任一失败则保留资源并返回错误。 |
| 总证据索引过期 | C | P1 | ACCEPT_CURRENT_FEATURE | 重写当前范围、命令、结果、身份和边界。 |
| Runner 清理问题 | C | P2 | DUPLICATE | 与 Reviewer B 的 runner 清理发现相同。 |
| 历史密钥 profile 与来源不可审计 | C | P2 | ACCEPT_CURRENT_FEATURE | 运行身份加入 profile、source SHA-256、caller 和公钥指纹，不记录私钥。 |
| 10 GiB 归档配额缺运维说明 | C | P2 | ACCEPT_CURRENT_FEATURE | 增加阈值、告警、失败、引用保护、pending 标记和清理/扩容步骤。 |

### Code Changes
- Backend:
  - `app/integrations/ministry_conn/services/file_services.py`
  - `app/services/work_order_crud.py`
  - `tests/test_ministry_file_endpoint.py`
  - `tests/test_additional_ministry_workorders.py`
- Mock:
  - `mock_ministry/mocks/protocol_ministry_platform/payloads.py`
  - `tests/test_additional_ministry_interfaces.py`
- Acceptance:
  - `tools/run_current_feature_system_matrix.py`
  - `tools/run_historical_order_log_replay.py`
  - `tests/blackbox/ministry/test_current_feature_runner_contract.py`
  - `tests/blackbox/ministry/test_historical_runner_contract.py`
  - `tests/scenario/ministry/test_additional_ministry_system_matrix.py`
  - `README.md`
- Docs: `verify/EVIDENCE.md`、`verify/REVIEW_CONTEXT.md`、运维说明、三条测试线报告和 fresh evidence。

### Verification
- Focused production TDD: 3 passed after reproducing lock leak and frozen-field edit failures.
- Focused runner contracts: 11 passed after reproducing five default/cleanup/identity failures.
- Mock focused: 15 passed after reproducing four malformed DSL false accepts.
- Backend full: `1246 passed, 14 skipped, 3 warnings in 164.43s`.
- Mock full: `333 passed in 43.44s`.
- Acceptance default: `298 passed, 47 skipped in 8.71s`.
- Added-interface managed system matrix: `88 passed in 601.95s`, run `20260716_122250_2400_734128400`.
- Original-interface managed system matrix: `22 passed in 28.07s`, run `20260716_123451_26068_846798500`.
- Historical parse: `7 passed in 1.44s`.
- Historical managed system replay: `14 passed in 22.84s`, run `20260716_124135_10256_856523300`.
- Changed-file Ruff: all three repositories passed.

### Deferred / Rejected
- Deferred: none.
- Rejected: none.
- Duplicate: Reviewer C runner-cleanup finding is covered by Reviewer B's finding.
- Escalated: none.

### Next Step
- Continue to Round 32 with the same Reviewer A/B/C. Round 31 findings are fixed and verified; final stop requires a fresh full review with no unresolved P0/P1/P2.

## Round 32 - 2026-07-16 13:35

### Inputs
- Feature: `zheng-protocol-interfaces-5-8-15-24-29-32`，追加接口 3/4、11/12、17/18/19/21/22、26/27。
- Services reviewed: `vul`、`cheng-mock-suite`、`cheng-acceptance-tests`、`_hub` 交付文档。
- Review team: fixed Reviewer A/B/C; all re-read `verify/REVIEW_CONTEXT.md`.

### Reviewer Findings
- Reviewer A: 2 P2、1 P3。接口3 Mock 结构/口令范围校验不完整；接口3 subtype 文档错误；`handle_result` 枚举缺说明。
- Reviewer B: 1 P2。接口4业务阶段人工对账未同步嵌套文件上传终态。
- Reviewer C: 2 P2、1 P3。归档锁可能按 mtime 窃取活跃锁；历史 parse 未受总超时约束；additional runner 缺运行身份文件。

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| 接口3 Mock 未完整校验结构与 `pwDictRange` | A | P2 | ACCEPT_CURRENT_FEATURE | Mock 成功不能接受生产必拒绝的范围表达式。 |
| 接口3 subtype 文档错误 | A | P2 | ACCEPT_CURRENT_FEATURE | 请求范围应为 31..34，回传映射 41..44。 |
| `handle_result` 缺枚举解释 | A | P3 | ACCEPT_CURRENT_FEATURE | 前端交付件需要消除歧义。 |
| 接口4业务对账未同步文件状态 | B | P2 | ACCEPT_CURRENT_FEATURE | 顶层成功/拒绝后嵌套状态仍 uncertain 会误导页面和重试。 |
| 归档锁按 mtime 删除活跃锁 | C | P2 | ACCEPT_CURRENT_FEATURE | 长任务可能被并发进程破坏归档一致性。 |
| parse runner 未约束总超时 | C | P2 | ACCEPT_CURRENT_FEATURE | 子进程可能无限等待。 |
| additional runner 缺运行身份 | C | P3 | ACCEPT_CURRENT_FEATURE | 运维证据需要可追溯运行环境且不得包含秘密。 |

### Code Changes
- Backend：接口4对账同步嵌套终态；统计归档改为 OS 文件锁；新增单元与真实 PG 回归。
- Mock：接口3 DSL AST 结构、别名、uint16、`None` 哨兵与 `IS NULL` 规则对齐生产。
- Acceptance：parse 子进程总超时；additional runner 运行身份契约测试先行。
- Docs：修正接口3/4映射、文件字段、`handle_result` 枚举与对账阶段说明。

### Verification
- 接口4对账单测 `2 passed`；PG 持久化/详情 `2 passed`；工单整组 `194 passed`。
- Mock 新增边界 `11 passed`，阶段性全量 `344 passed`。
- 归档锁回归 `1 passed`；parse runner contract `4 passed`。

### Deferred / Rejected
- Deferred: none.
- Rejected: none.
- Escalated: none.

### Next Step
- Continue to Round 33 with the same Reviewer A/B/C; accepted P2 findings required fresh verification.

## Round 33 - 2026-07-16 14:50

### Inputs
- Same feature, services and fixed Reviewer A/B/C after Round 32 fixes.
- Shared memory includes protocol rulings, dedicated database preflight and known harness pitfalls.

### Reviewer Findings
- Reviewer A: 2 P2、1 P3。Mock 仍接受数值字符串/裸 NULL；文件阶段对账文档不完整；枚举说明不足。
- Reviewer B: 1 P2。任务软删除未与接口11/12上报租约串行化。
- Reviewer C: Round 32 的 OS 锁、parse timeout、run identity findings were rechecked after fixes.

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| Mock 接受生产非法 DSL 值 | A | P2 | ACCEPT_CURRENT_FEATURE | 数值字段必须为十进制 token，比较不得使用裸 NULL。 |
| 文件阶段对账请求/响应不完整 | A | P2 | ACCEPT_CURRENT_FEATURE | 前端必须知道 `fileID`、路由身份及 pending/rejected 结果。 |
| `handle_result` 枚举不足 | A | P3 | ACCEPT_CURRENT_FEATURE | 已补 0/1/2 含义。 |
| 接口11/12上报租约与软删除竞态 | B | P2 | ACCEPT_CURRENT_FEATURE | 删除必须锁定任务行，避免发送中的任务被删除。 |
| additional runner 取第一条 `/receive` 导致假失败 | main-agent system verification | P3 | ACCEPT_CURRENT_FEATURE | 真实记录正确；测试应按 `orderID + orderSubType` 选取最终业务报文。 |

### Code Changes
- Backend：`delete_task` 使用行锁；增加真实 PG 并发回归。
- Mock：补数值类型与 NULL 语义校验及合法字符串回归。
- Acceptance：按业务身份选择系统取证记录；写入公开 `run-identity.json`；补契约测试。
- Docs：补文件/业务阶段三份可直接使用的对账 request/response。

### Verification
- Backend full: `1250 passed, 14 skipped, 5 warnings in 137.93s`。
- Mock full: `348 passed in 29.14s`。
- Acceptance full: `300 passed, 47 skipped in 6.04s`。
- Added managed system matrix: `88 passed in 172.77s`, run `20260716_143922_30576_533976300`。
- Historical parse: `7 passed in 2.28s`。
- Three-repository changed-file Ruff passed; `.env.dev` unchanged; three work-order reconcile examples parsed by the production Pydantic schema.

### Deferred / Rejected
- Deferred: none.
- Rejected: historical E501 protocol-description lines and unchanged `%s` logging calls are baseline, not added-line defects.
- Escalated: none.

### Next Step
- Continue to Round 34 with the same Reviewer A/B/C. Stop only if the fresh full review has no unresolved P0/P1/P2.

## Round 34 - 2026-07-16 18:45

### Inputs
- Feature: `zheng-protocol-interfaces-5-8-15-24-29-32`，追加接口 3/4、11/12、17/18/19/21/22、26/27。
- Services reviewed: `vul`、`cheng-mock-suite`、`cheng-acceptance-tests`、`_hub` 交付文档。
- Diff range: `04ec3af` to current worktree.
- Review team: fixed Reviewer A/B/C; all re-read `verify/REVIEW_CONTEXT.md`.

### Reviewer Findings
- Reviewer A: 1 P1、1 P2、1 P3。接口6 `vulIdLst.idLst` 错误发送对象；Mock/Acceptance oracle 也接受错误形态；文档状态过期。
- Reviewer B: 1 P1、2 P2。Windows 大文件分片临时文件未关闭；接口11/12文件发送后仍可软删除；接口27同步归档阻塞事件循环。
- Reviewer C: 1 P1、1 P2、1 P3。接口4接受任意服务器 `localPath`；失败测试数据工件被自动清理后重试会静默重建；文档锁与状态过期。
- Main-agent system verification: 接口6 `dstVulStat` 协议允许固定槽位使用 `-1`，原模型错误地按纯枚举拒绝；前端保存边界也未提前校验固定槽位。

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| 接口6 `idLst` 使用对象数组 | A | P1 | ACCEPT_CURRENT_FEATURE | 协议原文明确为字符串数组，生产、Mock、Acceptance 一并收紧。 |
| Mock/Acceptance oracle 接受错误接口6载荷 | A | P2 | ACCEPT_CURRENT_FEATURE | 测试必须能阻止生产再次发送对象数组或错误 `svcType`。 |
| Review/交付文档状态过期 | A/C | P3 | ACCEPT_CURRENT_FEATURE | 最终报告统一刷新。 |
| 大文件分片在 Windows 使用未关闭临时文件 | B | P1 | ACCEPT_CURRENT_FEATURE | 改为有路径的命名临时文件，关闭后加密并在 finally 删除。 |
| 文件已送达的接口11/12任务可软删除 | B | P2 | ACCEPT_CURRENT_FEATURE | 有 `fileID` 的 `file_uploaded/business_failed` 任务同样禁止删除。 |
| 接口27归档阻塞事件循环 | B | P2 | ACCEPT_CURRENT_FEATURE | 归档构建通过 `asyncio.to_thread` 执行。 |
| 接口4接受前端任意 `localPath` | C | P1 | ACCEPT_CURRENT_FEATURE | 改为已有 `/api/upload` + 同工单归属的 `ossFileId`；拒绝跨业务、跨工单、文件名/大小不符与符号链接。 |
| FAILED 工件自动清理后重试静默重建 | C | P2 | ACCEPT_CURRENT_FEATURE | FAILED 工件保留；历史 cleaned FAILED 重试 fail-closed。 |
| 接口6固定槽 `-1` 被模型拒绝 | main | P1 | ACCEPT_CURRENT_FEATURE | 原文规定 11 槽未启用值为 `-1`；模型及前端 PUT 边界改为位置值或 `-1` 的严格校验。 |

### Code Changes
- Backend: 接口4改用同工单 OSS 附件；接口6字符串 ID 和固定 11 槽；分片临时文件、任务删除、接口27线程卸载、失败工件保留。
- Mock/Acceptance: 严格接口6 oracle、真实前端上报链、协议 `svcType=3`、非法载荷和系统矩阵覆盖。
- Docs: 前端文档加入 `/api/upload -> ossFileId -> PUT -> report` 完整流程。

### Verification
- Backend full: `1276 passed, 14 skipped, 5 warnings in 134.15s`，使用 `codex_zheng_backend_test`。
- Mock full: `350 passed in 32.35s`。
- Acceptance default: `304 passed, 49 skipped in 5.41s`；显式 PG/integration 场景由 managed runner 覆盖。
- Additional managed system matrix: `90 passed in 166.29s`, run `20260716_175124_13648_001302800`。
- Current-feature managed system matrix: `22 passed`, run `20260716_183801_28264_534526900`。
- Historical parse: `7 passed in 1.40s`。
- Historical managed system replay: `14 passed`, run `20260716_183922_31780_006782700`。

### Deferred / Rejected
- Deferred: none.
- Rejected: none.
- Escalated: none.

### Next Step
- Continue to Round 35 with the same Reviewer A/B/C for a fresh full review of the updated diff.

## Round 35 - 2026-07-16 20:15

### Inputs
- Feature: `zheng-protocol-interfaces-5-8-15-24-29-32`，追加接口 3/4、11/12、17/18/19/21/22、26/27。
- Services reviewed: `vul`、`cheng-mock-suite`、`cheng-acceptance-tests`、`_hub` 交付文档。
- Review team: 固定 Reviewer A/B/C，均已重读 `verify/REVIEW_CONTEXT.md`。

### Reviewer Findings
- Reviewer A: 1 P1、1 P2。接口6未按原请求目标状态校验 `tktResult/prcVulNum/dstVulStat/sucVulNum`；Mock/Acceptance 未覆盖该语义。
- Reviewer B: 1 P1、2 P2。长文件网络阶段租约不会续期；接口4本地 OSS 物化失败遗留假 `reporting`；接口24错误恢复缺失 `reqAct` 默认值。
- Reviewer C: 2 P1、2 P2。普通上报路由缺少独立业务权限；接口4物化失败（与 B 重复）；接口4上传入口缺少有界流式预检；归档业务文件名接受 `..`。

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| 接口6结果未与原请求目标状态一致 | A | P1 | ACCEPT_CURRENT_FEATURE | 原文明确 `tktResult` 取决于到达原工单 `dstVulStat` 的数量；保留不可编辑目标状态并在 claim/网络前校验。原文示例允许完整 0..10 槽，不额外臆造 subtype 状态子集。 |
| Mock/Acceptance 未检查接口6固定槽和结果字段 | A | P2 | ACCEPT_CURRENT_FEATURE | 两个 oracle 增加 11 槽、范围和必填校验；真实系统矩阵按接口5目标状态构造并断言接口6四个结果字段。 |
| 活跃出站网络阶段不续租 | B | P1 | ACCEPT_CURRENT_FEATURE | 公共心跳采用独立数据库会话和 token fencing；接口4/6、11/12、26/27网络操作均在续租保护下执行，续租丢失立即取消操作。 |
| 接口4物化失败留下假 reporting | B/C | P1 | ACCEPT_CURRENT_FEATURE | 发送前文件丢失、变化或复制失败落 `sent=false/retryable=true/file_failed`，原子释放租约，不进入人工对账。 |
| 接口24缺失 `reqAct` 被默认成 0 | B | P2 | ACCEPT_CURRENT_FEATURE | 恢复 Round 11 裁定：缺失返回 `missing_required_param`，Backend/Mock/Acceptance 均要求显式 0/1。 |
| 接口4上传入口无数量/大小限制且整文件读内存 | C | P2 | ACCEPT_CURRENT_FEATURE | `report_workorder` 在任何 OSS 写入前完成数量、单文件和总量预检，使用有界 spool 和流式 OSS 写入，超限返回 413。 |
| 归档名接受 `.`/`..`/路径/控制字符 | C | P2 | ACCEPT_CURRENT_FEATURE | 生产、页面 schema、Mock、Acceptance 使用一致的可移植单文件名约束。 |
| 普通上报/重试路由缺少新业务权限码 | C | P1 | DEFER_OUT_OF_SCOPE | 当前项目普通 CRUD/report 的既有边界是全局 JWT；只有人工对账使用已配置的专门权限。项目没有已约定、前端可获取或 SSO 已配置的上报权限码，代码单方面新增会阻断现有页面。需产品/SSO 先定义权限契约，本 feature 未降低既有认证边界。 |

### Code Changes
- Backend: 接口6原目标状态与结果一致性；出站租约公共心跳及三类资源接入；接口4本地失败终态；接口24严格必填；上传流式限额；安全归档名。
- Mock/Acceptance: 严格接口6、接口24和文件名 oracle；更新系统 fixture 与接口5/6、24真实业务断言。
- Tests: 新增公共心跳取消测试、100ms 短租约跨 PostgreSQL 会话测试、上传 413/无半批写入测试及结果语义边界。

### Verification
- Backend 聚焦业务组：`714 passed, 6 skipped`。
- 接口4短租约真实 PG 并发：`1 passed`；100ms 初始租约、阻塞 200ms 后第二会话仍为 busy。
- 第一次 Backend 全量定位并修复 3 个失败；第二次全量为 `1686 passed, 14 skipped, 2 failed`，两项均为使用不存在文件的旧配置测试夹具；修正后相关 `3 passed`。最终全量留到 Round 36 修复后统一重跑。
- Mock 全量：`362 passed in 43.67s`。
- Acceptance 全量：`316 passed, 49 skipped in 3.68s`。

### Deferred / Rejected
- Deferred: 业务上报独立 RBAC 权限码，等待产品/SSO 权限契约。
- Rejected: 按 subtype 人为限制接口6可出现的全部状态槽；协议解释章节和示例允许完整产品状态槽，当前只严格校验固定槽及原请求目标状态结果。
- Duplicate: Reviewer C 的接口4物化失败与 Reviewer B 同一问题。
- Escalated: none.

### Next Step
- Continue to Round 36 with the same Reviewer A/B/C. Fresh review must verify the updated diff and the deferred RBAC adjudication; stop only when no unresolved current-feature P0/P1/P2 remains.

## Round 36 - 2026-07-16 22:05

### Inputs
- Feature: `zheng-protocol-interfaces-5-8-15-24-29-32`，追加接口 3/4、11/12、17/18/19/21/22、26/27。
- Services reviewed: `vul`、`cheng-mock-suite`、`cheng-acceptance-tests`、`_hub` 交付资料。
- Review team: 固定 Reviewer A/B/C；均重读 `verify/REVIEW_CONTEXT.md`，未更换 agent。

### Reviewer Findings
- Reviewer A: 1 P1、1 P2。接口6两个入站入口仍使用旧宽松模型并可绕过原目标校验；系统夹具把矛盾回调验证为成功。
- Reviewer B: 2 P1、1 P2。操作开始后心跳丢失被记录为可重试未发送；同步文件处理阻塞心跳；100ms PG用例未真正证明周期续租。
- Reviewer C: 1 P1、1 P2、1 P3。心跳丢失分类与B重复；managed证据仍是Round35之前；旧OSS部分失败测试patch了已删除调用路径。

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| 接口6入站绕过严格模型和原目标语义 | A | P1 | ACCEPT_CURRENT_FEATURE | 页面上报修复未覆盖统一入口和兼容直连，可能错误完成工单并丢字段。 |
| 接口6系统夹具接受矛盾回调 | A | P2 | ACCEPT_CURRENT_FEATURE | subtype 11/12必须按各自接口5目标动态生成接口6结果槽。 |
| 操作开始后失租被记录为可重试未发送 | B/C | P1 | ACCEPT_CURRENT_FEATURE | 请求可能已经送达；必须落uncertain并禁止无对账重试。 |
| 同步文件处理阻塞心跳 | B | P1 | ACCEPT_CURRENT_FEATURE | tar/hash/copy/SM4/POC快照占用事件循环会使有效租约失效。 |
| 100ms PG用例未证明周期续租 | B | P2 | ACCEPT_CURRENT_FEATURE | 消费模块导入了旧常量；改为动态读取并断言多次续租。稳定阈值调整为500ms。 |
| managed证据过期 | C | P2 | ACCEPT_CURRENT_FEATURE | 代码收敛后重跑三条真实系统线并刷新最终资料。 |
| OSS部分失败测试patch旧方法 | C | P3 | ACCEPT_CURRENT_FEATURE | 改为patch路由实际持有的 `upload_file_from_stream`，断言一成功一失败及恢复请求。 |

### Code Changes
- Backend：接口6严格模型、完整字段持久化、原目标一致性协议模块；失租阶段化证据；文件I/O工作线程；工单/任务/统计不确定态；终态错误ACK提前重放。
- Acceptance：接口5/6关联夹具按目标状态生成；历史接口24缺 `reqAct` 作为预期协议拒绝。
- Test infrastructure：统一Backend脚本固定本机PG、`codex_*`库和本机Redis；app遗留夹具独立运行。
- P3：OSS部分失败测试覆盖当前流式入口并验证部分结果和后续恢复。

### Verification
- Backend正式全量：`1317 passed, 14 skipped`。
- Mock全量：`362 passed`。
- Acceptance默认全量：`316 passed, 49 skipped`。
- 当前feature managed system：`22 passed`。
- 追加接口 managed system：`90 passed`。
- 历史parse：`7 passed`；历史 managed system：`14 passed`。
- 短租约真实PG、触及的OSS app测试、缓存导入测试均独立通过；Ruff与diff check通过。

### Deferred / Rejected
- Deferred: 普通业务上报独立RBAC权限码，维持Round35产品/SSO契约裁定。
- Rejected: 将历史接口24缺字段改为生产兼容；历史线应记录当前协议的确定拒绝。
- Duplicate: Reviewer C的心跳分类与Reviewer B同一问题。
- Escalated: none.

### Next Step
- Continue to Round 37 with the same Reviewer A/B/C for a fresh full review. Stop only when no unresolved P0/P1/P2 remains; user要求的P3也一并处理。

## Round 37 - 2026-07-16 23:20

### Inputs
- Feature: `zheng-protocol-interfaces-5-8-15-24-29-32`，完整接口3-8、11-12、15、17-19、21-22、24、26-27、29-32。
- Services reviewed: `vul`、`cheng-mock-suite`、`cheng-acceptance-tests`、`_hub`交付资料。
- Review team: 固定 Reviewer A/B/C，全部重读 `verify/REVIEW_CONTEXT.md`，没有新建或替换agent。

### Reviewer Findings
- Reviewer A: 1 P1、3 P2、3 P3。兼容直连路由错配；接口6数字字符串；Acceptance漏必填；证据过期；旧宽松模型、contract和whitespace。
- Reviewer B: 3 P1、1 P3。父取消泄漏子任务；接口27同步哈希；清理异常覆盖失租；计划范围矛盾。
- Reviewer C: 1 P1、2 P2、1 P3。接口4同名归档；OSS孤立文件；证据过期；whitespace。

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| 兼容直连接口未绑定外层orderID和内层路由 | A | P1 | ACCEPT_CURRENT_FEATURE | 可创建或关闭错误subtype工单，统一入口与兼容入口语义不一致。 |
| 接口6模型接受数字字符串/布尔值 | A | P2 | ACCEPT_CURRENT_FEATURE | Mock/合同严格而生产可强制转换，必须统一。 |
| Acceptance接口6漏角色/处置人/部门/额外字段 | A | P2 | ACCEPT_CURRENT_FEATURE | 绿色oracle会放过生产必拒载荷。 |
| 最终证据仍指向旧run | A/C | P2 | ACCEPT_CURRENT_FEATURE | 交付包必须证明当前代码。 |
| 旧宽松接口6模型继续公开 | A | P3 | ACCEPT_CURRENT_FEATURE | 是Round36模型分叉根因。 |
| 中央contract漏接口6必填字段 | A | P3 | ACCEPT_CURRENT_FEATURE | 前端/运维会按错误契约构造报文。 |
| 父任务取消后业务和心跳继续运行 | B | P1 | ACCEPT_CURRENT_FEATURE | 会继续续租/发送并留下reporting或running。 |
| 接口27网关层同步哈希阻塞事件循环 | B | P1 | ACCEPT_CURRENT_FEATURE | 大归档可使有效租约过期。 |
| 文件清理异常覆盖心跳失租 | B | P1 | ACCEPT_CURRENT_FEATURE | 会把不确定发送误记成可重试失败。 |
| proposal/tasks与追加范围矛盾 | B | P3 | ACCEPT_CURRENT_FEATURE | 会导致验收和后续review漏接口。 |
| 接口4允许重复归档成员名 | C | P1 | ACCEPT_CURRENT_FEATURE | 解压覆盖会丢失或混淆处置证据。 |
| 流式OSS失败遗留半文件/孤立文件 | C | P2 | ACCEPT_CURRENT_FEATURE | 元数据不可发现，持续失败可占满磁盘。 |
| feature-base尾部空行 | A/C | P3 | ACCEPT_CURRENT_FEATURE | 修正并用正确base重跑三仓check。 |

### Code Changes
- Backend: 严格接口6模型和直连参数ACK；产品工单路由一致性；删除旧宽松模型；父取消监管；
  失租主异常；等待文件线程；接口27异步哈希；归档名唯一性；OSS临时写/原子发布/失败清理。
- Acceptance: 接口6 oracle补完整字段集、严格类型、缺失/额外字段负例。
- Docs: 对齐完整feature范围、接口6 contract、最终证据和四条managed run链接；不生成ZIP。

### Verification
- TDD聚焦回归：`24 passed`；扩大相关模块：`836 passed, 6 skipped`；Acceptance oracle：`101 passed, 1 skipped`。
- Backend full: `1340 passed, 14 skipped, 5 warnings in 144.95s`。
- Mock full: `362 passed in 33.98s`。
- Acceptance full: `325 passed, 49 skipped in 10.13s`。
- Current managed: `22 passed`；additional managed: `90 passed`；historical parse/system: `7/14 passed`。
- 独立OSS app用例：`1 passed`；Ruff、feature-base diff check和Markdown本地链接通过。

### Deferred / Rejected
- Deferred: Round35已裁定的独立业务上报RBAC权限码，等待产品/SSO权限契约。
- Rejected: none.
- Duplicate: A/C证据过期为同一项；A/C whitespace为同一项。
- Escalated: none.

### Next Step
- Continue to Round 38 with the same Reviewer A/B/C for a fresh full review of the updated diff and final evidence.
## Round 38 - 2026-07-16 23:40

### Reviewer Findings
- Reviewer C: 1 P1（租约丢失与业务异常同时完成时异常优先级）、1 P2（OSS 发布线程取消清理）、1 P3（归档文件名可移植规则）。
- Reviewer A/B 在用户暂停时未形成完整结论，本轮按已确认问题收敛。

### Main-Agent Adjudication
- 三项均为 `ACCEPT_CURRENT_FEATURE`。

### Code Changes
- 租约丢失保持主异常，业务清理异常写入 `cleanupError`。
- OSS 等待发布线程结束后再传播取消，并清理本次发布文件。
- 归档名称规则集中到协议模块，覆盖 Windows 保留名和尾随点/空格。

### Verification
- 定向回归：`24 passed`。

### Next Step
- Continue to round 39。

## Round 39 - 2026-07-17 01:15

### Reviewer Findings
- Reviewer A：1 P1、2 P2、2 P3。
- Reviewer B：2 P1、2 P2、1 P3。
- Reviewer C：1 P1、2 P2、1 P3。

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| OSS 同 key 重试覆盖/删除旧证据，元数据失败仍发送 | A/B/C | P1 | ACCEPT_CURRENT_FEATURE | 公共文件上报链路受影响 |
| 接口32缺少文件与 metadata 阶段心跳 | B | P1 | ACCEPT_CURRENT_FEATURE | 当前 feature 接口 |
| 接口6处理人/部门允许空白 | A | P2 | ACCEPT_CURRENT_FEATURE | 生产与验收 oracle 不一致 |
| 接口6 Mock 样例和严格契约不一致 | A | P2 | ACCEPT_CURRENT_FEATURE | 运维交付样例会被生产拒绝 |
| 测试数据导出同步文件处理阻塞心跳 | B | P2 | ACCEPT_CURRENT_FEATURE | 当前追加接口链路 |
| 文件线程取消后继续运行 | C | P2 | ACCEPT_CURRENT_FEATURE | 当前出站文件链路 |
| 三仓可移植文件名规则不一致 | B/C | P2 | ACCEPT_CURRENT_FEATURE | 会形成假绿 |
| 接口11/12契约映射错误 | A | P3 | ACCEPT_CURRENT_FEATURE | 文档应为 orderType=2、subtype=104/105 |
| cleanupError 原样异常文本 | C | P3 | DEFER_OUT_OF_SCOPE | 当前项目阶段要求保留完整业务异常用于重放；认证头和密钥仍不得记录 |
| Round38尚未写共享记忆 | B | P3 | ACCEPT_CURRENT_FEATURE | 本轮补记 |

### Code Changes
- OSS 使用本次发布所有权清理，同 key 同内容复用元数据，不同内容拒绝覆盖；元数据失败在网络发送前停止。
- 接口32文件准备、文件发送和 metadata 发送纳入持久租约心跳；临时文件始终清理；状态释放改为显式 CAS 更新。
- 接口6拒绝空白处理人/部门，Mock 样例和可选字段规则与生产一致。
- 测试数据编码、分批写入、复制与哈希进入取消安全工作线程；其他三个文件线程入口同步整改。
- Backend、Mock、Acceptance 对齐 Windows 可移植文件名规则；修正文档映射。

### Verification
- Backend 相关扩大回归：`873 passed, 6 skipped`。
- 接口32 app/PG 回归：`60 passed`。
- Mock 定向：`5 passed`。
- Acceptance 契约：`99 passed, 1 integration skipped`。
- Ruff：全部当前改动文件通过。

### Deferred / Rejected
- Deferred：cleanupError 文本脱敏建议，按项目已裁定日志重放要求不在本轮改变。
- Rejected：无。
- Escalated：无。

### Next Step
- Continue to round 40；停止条件仍为新一轮无新增 P0/P1/P2。

## Round 40 - 2026-07-17 02:10

### Reviewer Findings
- Reviewer A：1 P1、3 P2、1 P3。OSS 同 key 并发发布会竞争元数据；工单空白操作人可导致上报异常；Mock/Acceptance 对接口6约束不足；前端文档和证据过期。
- Reviewer B：1 P1、1 P2、2 P3。OSS 并发/崩溃窗口与 A 重复；Acceptance 未拒绝空白字段；逐行 JSON 编码仍占事件循环；Windows 上标设备名未覆盖。
- Reviewer C：3 P2、1 P3。OSS 并发与 A/B 重复；接口32上传缺少流式限额和统一文件名校验；前端文档条件字段过期；证据过期。

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| OSS 同 key 并发发布、元数据竞争和误删 | A/B/C | P1/P2 | ACCEPT_CURRENT_FEATURE | 追加接口共享文件链路，必须原子发布并串行化元数据 |
| 工单空白操作人/部门进入上报 | A | P2 | ACCEPT_CURRENT_FEATURE | 会形成不可上报记录 |
| Mock/Acceptance 接口6约束不足 | A/B | P2 | ACCEPT_CURRENT_FEATURE | oracle 必须与生产模型一致 |
| 接口32整文件读取、无限额、文件名规则分叉 | C | P2 | ACCEPT_CURRENT_FEATURE | 存在资源耗尽和不可移植文件风险 |
| 前端联调文档和最终证据过期 | A/C | P2 | ACCEPT_CURRENT_FEATURE | 旧文档无法用于当前联调 |
| JSON 编码、上标保留名、注册表文档 | A/B | P3 | DEFER_OUT_OF_SCOPE | 记录但不阻塞 P0-P2 收敛 |

### Code Changes
- OSS 使用硬链接原子发布；PostgreSQL advisory transaction lock 串行化同 key 元数据；失败清理先确认元数据归属。
- 工单和历史上报拒绝空白操作人/部门；Mock/Acceptance 同步严格约束。
- 接口32使用有界 spool 分块读取，超限返回 413，并复用协议文件名校验。
- 前端联调文档改为当前 7 个新增业务 URL，并补齐接口32完整表单字段。
- 历史 Apifox tar 构造改为确定性 gzip/tar 元数据。

### Verification
- OSS `4 passed`；上传 API `36 passed`；工单 `231 passed`。
- Mock `6 passed`；Acceptance `110 passed, 1 integration skipped`；Ruff 通过。
- Round 40 前全量基线：Backend `1754 passed, 14 skipped`；Mock `366 passed`；Acceptance `334 passed, 49 skipped`。
- 真实系统基线：当前接口 `22/22 passed`；追加接口 `90/90 passed`。

### Next Step
- Continue to Round 41 with the same Reviewer A/B/C. Stop only when the fresh round has no unresolved P0/P1/P2.

## Round 41 - 2026-07-17 03:00

### Reviewer Findings
- Reviewer A：1 P1、3 P2。OSS 清理并发误删；接口32长文件名；接口6 oracle 边界；前端文档矛盾。
- Reviewer B：1 P1、2 P2。OSS 清理并发误删；接口32文件名；接口32文档字段与发送顺序错误。
- Reviewer C：1 P1、3 P2。OSS 元数据存在但实体缺失时绑定错误内容；接口32 OSS/业务记录孤儿窗口；前端条件契约；最终证据过期。

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| OSS 同 key 保存与清理竞态 | A/B/C | P1 | ACCEPT_CURRENT_FEATURE | 清理查询未使用同一 advisory lock，可形成元数据指向缺失实体 |
| OSS 元数据存在但实体缺失时发布新内容 | C | P1 | ACCEPT_CURRENT_FEATURE | 无摘要历史记录不能安全绑定替换内容，必须 fail-closed |
| 接口32 OSS 已提交但业务记录失败留下孤儿 | C | P2 | ACCEPT_CURRENT_FEATURE | 页面不可见且持续占用存储 |
| 接口32长文件名进入文件系统 key 或超过协议上限 | A/B | P2 | ACCEPT_CURRENT_FEATURE | 可产生500或上传后无法上报 |
| 接口6 Mock/Acceptance 边界弱于生产 | A | P2 | ACCEPT_CURRENT_FEATURE | 会对生产拒绝报文给出假通过 |
| 前端文档字段、状态和发送顺序过期 | A/B/C | P2 | ACCEPT_CURRENT_FEATURE | 示例会返回422并误导联调 |
| EVIDENCE 仍指向 Round38 | C | P2 | ACCEPT_CURRENT_FEATURE | 最终验证后统一刷新 |

### Code Changes
- 元数据失败清理与元数据写入使用同一 PostgreSQL advisory transaction lock；写入在锁内确认实体存在，清理在锁内确认无元数据后删除。
- 发布前若发现元数据但实体缺失则 fail-closed；并发请求在元数据命中后重新检查实体并按内容复用。
- 接口32 OSS key 改为日期目录加 UUID，不嵌入原文件名；原文件名限制为协议的255字符。
- `ReportFileRecord` 提交失败或提交前取消时，确认业务记录未持久化后补偿删除 OSS 文件。
- Mock/Acceptance 对齐接口6文本长度、可选字段类型和99条漏洞上限。
- 两份前端文档补齐接口32五个表单字段、条件矩阵、可执行示例，并更正为文件阶段成功后发送元数据。

### Verification
- OSS 聚焦：`152 passed, 1 skipped`；接口32上传：`38 passed`。
- 真实 PostgreSQL 双请求同 key 并发：`1 passed`。
- Mock 接口6：`10 passed`；Acceptance 接口6：`108 passed, 1 skipped`。
- Mock 全量：`371 passed`；Acceptance 全量：`343 passed, 49 skipped`。
- Backend 最终全量与 managed system 结果在本轮代码固定后刷新。

### Next Step
- Complete fresh full/system evidence, then continue to Round 42 with the same Reviewer A/B/C.

## Round 42 - 2026-07-17 04:20

### Inputs
- Feature: `zheng-protocol-interfaces-5-8-15-24-29-32`，完整接口 3-8、11-12、15、17-19、21-22、24、26-27、29-32。
- Services reviewed: `vul`、`cheng-mock-suite`、`cheng-acceptance-tests`、`_hub` 交付资料。
- Review team: 固定 Reviewer A/B/C，均读取 `verify/REVIEW_CONTEXT.md`，未新建或替换 agent。

### Reviewer Findings
- Reviewer A：2 P2。联调文档仍含旧分支/提交身份，且接口32未说明100 MiB上限与413。
- Reviewer B：2 P2、1 P3。文档中的出站顺序、失败响应和最终状态过期；补偿删除极端失败属于P3。
- Reviewer C：2 P2、1 P3。OSS删除在元数据提交前直接删除实体且取消传播不安全；接口32仅校验 `svcType=99` 的历史记录；文档存在状态矛盾。

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| 联调文档分支、接口32限额/状态/顺序过期 | A/B/C | P2 | ACCEPT_CURRENT_FEATURE | 会直接误导前端和运维联调 |
| OSS删除的文件/元数据原子性与取消安全 | C | P2 | ACCEPT_CURRENT_FEATURE | 取消或提交失败可能造成元数据指向缺失实体 |
| 非 `svcType=99` 历史文件记录绕过协议校验 | C | P2 | ACCEPT_CURRENT_FEATURE | 可能发送无效接口32报文或在网络前抛500 |
| 补偿删除在磁盘恢复也失败的极端场景 | B | P3 | DEFER_OUT_OF_SCOPE | 已采用隔离文件和恢复；双重文件系统故障需运维告警/人工处理，不阻断本轮 |

### Code Changes
- OSS删除先在同 key advisory lock 内把实体原子移动到隔离路径，元数据提交失败或取消时恢复；提交成功后再取消安全地删除隔离文件。
- 接口32上报对全部 `svcType` 的历史记录统一执行 `PlatformReportFileUploadMetadata` 校验，非法记录持久化为 `invalid_local_state` 并返回422，网络调用不发生。
- 补齐接口32合法测试夹具的 `object_id`/`data_type`，并给并发事件门闩增加有界失败诊断；保留4类历史坏数据负例。
- 联调文档补齐100 MiB/413、202/409/422/503、文件后元数据的发送顺序、当前分支与最终证据指针。

### Verification
- 接口32报告文件模块：`64 passed`。
- Backend full：`1771 passed, 14 skipped, 29 warnings in 168.95s`，独立库 `codex_zheng_round42_app2`。
- Mock full：`371 passed`；Acceptance full：`343 passed, 49 skipped`。
- 追加接口系统矩阵：`90 passed`，run `20260717_041127_20276_475274200`。
- 原十接口系统矩阵：`22 passed`，run `20260717_041514_13120_353401900`。
- 历史解析/系统重放：`7/14 passed`，run `parse_20260717_041612_35688` / `20260717_041614_13492_216724600`。
- Round42变更文件 Ruff：通过。

### Deferred / Rejected
- Deferred: 补偿清理遇到数据库提交失败且文件系统恢复同时失败的P3运维场景。
- Rejected: none.
- Duplicate: Reviewer B/C文档状态问题合并处理。
- Escalated: none.

### Next Step
- Continue to Round 43 with the same Reviewer A/B/C. Stop only when the fresh round has no unresolved P0/P1/P2.

## Round 43 - 2026-07-17 04:50

### Reviewer Findings
- Reviewer A：2 P2、1 P3。接口6合法角色0被 `or 1` 改写；前端保存示例缺 `prc_vul_num` 且11槽数组错误；EVIDENCE轮次文字过期。
- Reviewer B：1 P2、1 P3。测试数据worker同时业务失败/失租时业务异常错误优先；入站目录同步清理可能阻塞事件循环。
- Reviewer C：1 P2、1 P3。接口32删除冲突、422响应形状和完整状态字段文档与实现不一致；EVIDENCE轮次文字过期。

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| 接口6角色0被改写为1 | A | P2 | ACCEPT_CURRENT_FEATURE | 协议枚举0是合法超级管理员角色，必须原样反向映射 |
| 接口6前端保存示例不满足11槽契约 | A | P2 | ACCEPT_CURRENT_FEATURE | 照文档保存或上报会422 |
| worker业务错误覆盖真实失租 | B | P2 | ACCEPT_CURRENT_FEATURE | 失租后不得写失败/重试终态，必须保持fencing语义 |
| 接口32错误响应与状态字段文档过期 | C | P2 | ACCEPT_CURRENT_FEATURE | 会导致前端按错误HTTP/JSON结构处理冲突与对账 |
| EVIDENCE轮次文字过期 | A/C | P3 | ACCEPT_CURRENT_FEATURE | 与顶部gate状态统一更新 |
| 入站目录同步递归删除 | B | P3 | DEFER_OUT_OF_SCOPE | 当前feature未修改该入站文件服务；记录但不因P3扩展范围 |

### Code Changes
- 接口6角色反向映射改为显式 `None` 判断，兼容默认值使用 `PlatformRole.security_audit_admin`，合法角色0保持不变。
- 测试数据worker在业务任务与心跳同时结束时优先抛真实 `LeaseLostError`，业务异常写入其 `cleanupError` evidence；`run_once` 不写失败或重试状态。
- 接口6文档补齐 `prc_vul_num`、状态码0..10固定11槽顺序、`-1`占位和可直接保存/上报的完整示例。
- 接口32文档补齐409/422真实响应形状、完整上报状态/回执/租约字段以及前端按钮与对账约定。

### Verification
- TDD角色0：修复前 `2 failed`，修复后 `2 passed`。
- TDD失租并发：修复前主异常为 `RuntimeError`，修复后回归 `1 passed` 且终态写方法未调用。
- 扩大相关模块：`176 passed`。
- Backend full：`1772 passed, 14 skipped, 29 warnings in 167.53s`。
- 追加接口系统矩阵：`90 passed`，run `20260717_044238_24504_487767100`。
- 原十接口系统矩阵：`22 passed`，run `20260717_044614_34204_890973500`。
- Round43变更文件 Ruff 与 `git diff --check`：通过。

### Deferred / Rejected
- Deferred: 入站历史文件服务同步 `rmtree` 的P3事件循环风险。
- Rejected: none.
- Duplicate: Reviewer A/C 的 EVIDENCE 轮次问题。
- Escalated: none.

### Next Step
- Continue to Round 44 with the same Reviewer A/B/C. Stop only when the fresh round has no unresolved P0/P1/P2.

## Round 44 - 2026-07-17 05:20

### Reviewer Findings
- Reviewer A：2 P2。接口6保存边界弱于出站协议；顶层测试报告仍把追加接口标为非交付范围。
- Reviewer B：1 P2。接口32业务记录提交成功后 `refresh()` 失败会把已成功请求响应成失败。
- Reviewer C：1 P2。heartbeat先失租时业务取消清理异常丢失，且失租日志不含evidence。

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| 接口6保存允许10000计数/100个唯一漏洞 | A | P2 | ACCEPT_CURRENT_FEATURE | 会形成保存成功、上报模型500的坏状态 |
| 顶层报告遗漏3/4/11/12并降级追加接口 | A | P2 | ACCEPT_CURRENT_FEATURE | 运维会漏验或误判只有ACK |
| 接口32提交成功后refresh失败窗口 | B | P2 | ACCEPT_CURRENT_FEATURE | 客户端重试会生成重复OSS和待上报记录 |
| heartbeat先失租时清理错误不可观察 | C | P2 | ACCEPT_CURRENT_FEATURE | fencing禁止写库后日志是唯一清理故障证据 |

### Code Changes
- 接口6协议模块集中定义最大已处置数9999、最大回传漏洞数99；保存模型限制计数和唯一ID数量；页面上报将历史Pydantic协议错误映射为结构化HTTP 422。
- 接口32上传改为提交前 `flush()` 获取主键，提交成功后直接返回 `expire_on_commit=False` 的内存对象，不再执行非必要 `refresh()`。
- 测试数据worker两个竞争分支统一附加 `cleanupError`；失租日志输出完整exception evidence，仍不写终态。
- 顶层报告完整列出交付接口 `3-8、11-12、15、17-19、21-22、24、26-27、29-32`，仅16/20/23/25/28/33保留为重构回归。

### Verification
- TDD定向：接口32提交后刷新窗口修复前失败、修复后2项通过；heartbeat先失租修复前缺evidence、修复后2项通过；接口6四个边界/异常映射测试通过。
- 扩大相关模块：`220 passed`。
- Backend full：`1778 passed, 14 skipped, 29 warnings in 186.53s`。
- 追加接口系统矩阵：`90 passed`，run `20260717_050958_30828_913443200`。
- 原十接口系统矩阵：`22 passed`，run `20260717_051338_22276_063377000`。
- Mock/Acceptance未改，最近全量仍为 `371` / `343 passed, 49 skipped`；Round44变更文件Ruff通过。

### Deferred / Rejected
- Deferred: none.
- Rejected: none.
- Duplicate: none.
- Escalated: none.

### Next Step
- Continue to Round 45 with the same Reviewer A/B/C. Stop only when the fresh round has no unresolved P0/P1/P2.

## Round 45 - 2026-07-17 06:05

### Reviewer Findings
- Reviewer A：1 P2。接口4协议中的四位计数字段只校验非负，仍允许 `10000`，与四位协议槽不符。
- Reviewer B：1 P2。接口32对账使用 `synchronize_session=False` 更新后，在 `expire_on_commit=False` 会话中返回已加载旧对象，响应中的上报状态和时间可能过期。
- Reviewer C：无 P0/P1/P2；1 P3，便捷交付文档仍指向上一轮证据。

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| 接口4四位计数字段允许10000 | A | P2 | ACCEPT_CURRENT_FEATURE | 页面可保存协议无法表达的值，最终在上报阶段失败 |
| 接口32对账响应返回旧状态 | B | P2 | ACCEPT_CURRENT_FEATURE | 数据库已完成CAS更新但前端收到过期状态，会造成错误重试或错误展示 |
| 便捷文档证据指针过期 | C | P3 | ACCEPT_CURRENT_FEATURE | 修改成本低，且交付件应始终指向本轮原始证据 |

### Code Changes
- 协议模块集中定义接口4四位计数上限9999；页面保存模型、接口4响应模型和固定槽校验统一拒绝10000。
- 接口32对账CAS提交后使用 SQLAlchemy `set_committed_value` 同步当前 identity-map 对象，再返回真实新状态，避免额外查询和过期响应。
- 前端工单上报继续把历史协议校验失败映射为结构化HTTP 422；补充9999边界通过和10000拒绝测试。
- 真实PG并发测试的测试租约由500ms调整为2s；生产租约仍为15分钟。该调整只消除全量负载下夹具自身过期，不放宽业务断言。
- 所有便捷报告与链接更新到 r13 fresh 证据。

### Verification
- TDD红灯：接口4的10000边界修复前失败；接口32四种CAS终态修复前均返回旧对象。
- 定向回归：接口32对账 `4 passed`；接口4页面边界 `5 passed`；协议/固定槽边界 `12 passed`；扩大相关模块 `355 passed`。
- Backend full：`1788 passed, 14 skipped, 29 warnings in 435.93s`，独立库 `codex_zheng_round42_app2`。
- 追加接口系统矩阵：`90 passed`，run `20260717_054717_1624_885797800`。
- 原十接口系统矩阵：`22 passed`，run `20260717_055316_34844_095228900`。
- Mock/Acceptance未改，最近全量仍为 `371 passed` / `343 passed, 49 skipped`。
- Round45实际修改文件Ruff与 `git diff --check`：通过。

### Deferred / Rejected
- Deferred: none.
- Rejected: none.
- Duplicate: none.
- Escalated: none.

### Next Step
- Continue to Round 46 with the same Reviewer A/B/C. Stop only when the fresh round has no unresolved P0/P1/P2.

## Round 46 - 2026-07-17 06:45

### Reviewer Findings
- Reviewer A：无 P0/P1/P2/P3。
- Reviewer B：2 P2。工单/任务对账CAS提交后用普通 `setattr()` 留下dirty对象，依赖退出二次commit可能绕过CAS覆盖新状态；接口8业务发送未接入已有租约心跳。
- Reviewer C：1 P2、1 P3。接口4页面和协议模型会把布尔、数字字符串、浮点静默转换为整数；原接口验收报告日期和耗时过期。

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| 工单/任务对账对象CAS提交后再次变脏 | B | P2 | ACCEPT_CURRENT_FEATURE | 请求依赖的最终commit可执行无CAS ORM UPDATE并破坏fencing |
| 接口8发送期间不续租 | B | P2 | ACCEPT_CURRENT_FEATURE | 长调用跨租约后并发重试会把仍在发送的请求改成uncertain |
| 接口4静默转换非法数字类型 | C | P2 | ACCEPT_CURRENT_FEATURE | `true`、`"1"`、`1.0` 会变成合法协议值并产生不可识别的数据失真 |
| 原接口报告日期/耗时过期 | C | P3 | ACCEPT_CURRENT_FEATURE | 交付证据必须与r14原始日志一致 |

### Code Changes
- 接口4页面保存模型和协议响应模型增加 `mode="before"` 严格整数/整数列表校验，拒绝bool、数字字符串和浮点数。
- 工单和任务对账CAS提交后使用 `set_committed_value()` 同步identity map，不再产生待flush的无条件ORM更新。
- 接口8业务发送通过 `_run_network_stage()` 复用既有租约心跳与失租语义。
- PG单飞夹具接受“租约忙”或首请求完成后的幂等成功两种合法并发返回，但继续严格断言文件和业务网络各只发送一次。
- Acceptance接口19/21/22失败终态等待窗口由30秒调整为60秒，以覆盖接口22三成员文件在1/2/4/8秒退避后的第5次终态；生产重试策略未改。
- 原接口验收报告日期、耗时、run ID和证据链接统一到r14。

### Verification
- TDD红灯：接口4严格类型前5项立即失败；接口8心跳入口断言失败；CAS dirty测试首次裸跑被共享库缺列污染，随后在专用库验证。
- 聚焦修复：`26 passed`，覆盖22个严格类型变体、工单/任务dirty-state和接口8心跳入口。
- 扩大相关模块：首次 `543 passed, 1 skipped`，唯一失败为PG夹具将幂等成功误判；夹具修正后单例连续3次通过。
- Backend full：`1811 passed, 14 skipped, 29 warnings in 479.14s`。
- 追加接口系统矩阵：首次 `89 passed, 1 failed`，接口22在30秒窗口仍处于第5次processing；窗口修正后 `90 passed in 283.16s`，run `20260717_063734_13648_574700300`。
- 原十接口系统矩阵：`22 passed in 17.81s`，run `20260717_064336_13400_616918400`。
- Mock/Acceptance默认全量未受本轮生产修改，最近结果仍为 `371 passed` / `343 passed, 49 skipped`。
- 本轮修改文件Ruff与 `git diff --check`：通过。

### Deferred / Rejected
- Deferred: none.
- Rejected: none.
- Duplicate: none.
- Escalated: none.

### Next Step
- Continue to Round 47 with the same Reviewer A/B/C. Stop only when the fresh round has no unresolved P0/P1/P2.

## Round 47 - 2026-07-17 07:05

### Reviewer Findings
- Reviewer A：1 P2。生产接口6已限制 `sucVulNum` 每槽 `-1..9999`，但Mock与Acceptance Oracle仍接受10000，文档未写元素范围。
- Reviewer B：无 P0/P1/P2/P3。
- Reviewer C：无 P0/P1/P2；1 P3，r14顶层摘要仍保留旧系统矩阵耗时和追加报告旧日期。

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| 接口6 Mock/Acceptance允许五位成功计数 | A | P2 | ACCEPT_CURRENT_FEATURE | 测试Oracle弱于生产协议模型会制造验收假绿 |
| r14摘要耗时和日期过期 | C | P3 | ACCEPT_CURRENT_FEATURE | 最终交付摘要应可直接与原始日志互证 |

### Code Changes
- Mock与Acceptance Oracle统一把接口6 `sucVulNum` 每槽限制为 `-1..9999`。
- 两仓分别增加9999合法边界和10000拒绝边界测试。
- 前端联调文档明确 `suc_vul_num` 每槽范围；r14/r15摘要日期、耗时、run ID与证据链接同步更新。
- 生产代码未修改；追加接口系统矩阵继续使用r14，受影响的原十接口矩阵刷新为current r15。

### Verification
- TDD红灯：Mock的10000用例在修复前失败；Acceptance存在相同旧条件。
- 聚焦边界：Mock `8 passed`；Acceptance `8 passed`；两仓Ruff通过。
- Mock full：`373 passed in 31.98s`。
- Acceptance default：`345 passed, 49 skipped in 10.68s`。
- 原十接口系统矩阵：`22 passed in 15.59s`，run `20260717_070150_11004_613050100`。
- Backend生产代码未改，fresh结果仍为 `1811 passed, 14 skipped`；追加接口生产链路未改，fresh结果仍为 `90 passed`，run `20260717_063734_13648_574700300`。

### Deferred / Rejected
- Deferred: none.
- Rejected: none.
- Duplicate: none.
- Escalated: none.

### Next Step
- Continue to Round 48 with the same Reviewer A/B/C. Stop only when the fresh round has no unresolved P0/P1/P2.

## Round 48 - 2026-07-17 07:18

### Reviewer Findings
- Reviewer A：无 P0/P1/P2/P3。
- Reviewer B：无 P0/P1/P2/P3。
- Reviewer C：1 P2。新增的接口6“9999合法”Mock/Acceptance样例没有同步 `prcVulNum` 和目标槽，生产关联校验会拒绝该样例。

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| 9999合法边界样例违反接口6业务关联规则 | C | P2 | ACCEPT_CURRENT_FEATURE | 边界Oracle测试自身是假绿，不能作为生产一致性证据 |

### Code Changes
- Mock与Acceptance的合法边界样例统一为：`prcVulNum=9999`、目标状态槽1、对应 `sucVulNum=9999`、其余槽 `-1`、`tktResult=1`。
- 生产代码未修改；仅修正测试数据，使字段范围和跨字段业务规则同时成立。

### Verification
- 聚焦边界：Mock `8 passed`；Acceptance `8 passed`。
- 生产 `product_result_validation_error()` 对修正样例返回 `None`。
- Mock full：`373 passed in 34.97s`。
- Acceptance default：`345 passed, 49 skipped in 14.27s`。
- 原十接口系统矩阵：`22 passed in 18.15s`，run `20260717_071536_25624_771656900`。
- Backend与追加接口生产代码未变，继续使用 `1811 passed, 14 skipped` 和 additional r14 `90 passed` fresh证据。

### Deferred / Rejected
- Deferred: none.
- Rejected: none.
- Duplicate: none.
- Escalated: none.

### Next Step
- Continue to Round 49 with the same Reviewer A/B/C. Stop only when the fresh round has no unresolved P0/P1/P2.

## Round 49 - 2026-07-17 07:25

### Reviewer Findings
- Reviewer A：无 P0/P1/P2；2 P3。原始共享接口5/6 fixture不是可直接配对的生产关联样例；前端详情示例不是可直接保存上报的完整11槽状态。
- Reviewer B：无 P0/P1/P2/P3。
- Reviewer C：无 P0/P1/P2/P3。

### Main-Agent Adjudication
| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| 原始共享5/6 fixture配对语义不完整 | A | P3 | DEFER_NON_BLOCKING | managed system builder发送前已按接口5目标规范化，r16真实系统证据不受影响 |
| 前端详情示例不是完整可上报状态 | A | P3 | DEFER_NON_BLOCKING | 详情示例与保存/上报完整示例分节展示；不构成P0-P2，按明确stop条件不继续扩展 |

### Verification
- Reviewer A：P0/P1/P2均为0，确认Round48的9999边界和r14/r16证据一致。
- Reviewer B：P0/P1/P2均为0，复核生产关联函数、CAS、租约、OSS和重试路径。
- Reviewer C：P0/P1/P2均为0，确认生产关联函数返回 `None` 且证据链一致。
- Final fresh evidence：Backend `1811 passed, 14 skipped`；Mock `373 passed`；Acceptance `345 passed, 49 skipped`；additional/current系统 `90/22 passed`；historical parse/system `7/14 passed`。
- Static/document gates：本轮修改文件Ruff通过、各仓 `git diff --check` 通过、27份交付正文local links通过。

### Deferred / Rejected
- Deferred: 上述2项P3，均不阻断用户明确的P0-P2停止条件。
- Rejected: none.
- Duplicate: none.
- Escalated: none.

### Next Step
- STOP. Round49 has no new or unresolved P0/P1/P2. Review-loop stop condition is satisfied.

## Round 50 - 2026-07-20 20:13

### Inputs
- Feature: `zheng-protocol-interfaces-5-8-15-24-29-32`
- Services reviewed: `vul`，仅接口31“下级平台日志上报”页面业务接口
- Diff range: 当前工作树中 `REVIEW_CONTEXT.md` 指定的四个后端文件；排除其他既有脏改动
- Plan docs read: `feature.yaml`、`proposal.md`、`design.md`、`tasks.md`、`contract.md`、`ops.md`、目标 API 文档和本轮 implementation plan

### Reviewer Findings
- Reviewer A: 4（1 P1、3 P2）：`procTime` 可能反向、缺内容误当合法、列表丢失 latest attempt 编号、同时间分页不稳定。
- Reviewer B: 3（1 P1、2 P2）：成功日志会重复发送、缺内容误上报、上级成功但本地投影失败仍误报完成。
- Reviewer C: 3 P2：查询缺查看权限、展示制品脱敏不足、缺内容不返回 409。

### Main-Agent Adjudication

| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| `procTime` 使用请求顺序首末值 | A | P1 | ACCEPT_CURRENT_FEATURE | 会生成反向或不覆盖全集的协议时间范围 |
| 已成功日志可被再次发送 | B | P1 | ACCEPT_CURRENT_FEATURE | UI 的 `canReport=false` 不能替代服务端幂等保护 |
| 非维护日志缺内容仍生成空 JSON | A | P2 | ACCEPT_CURRENT_FEATURE | 违反详情/下载 409 与逐条失败契约 |
| 同一缺内容问题 | B/C | P2 | DUPLICATE | 与 Reviewer A 的主 finding 相同 |
| 列表未使用 latest attempt 的 order ID | A | P2 | ACCEPT_CURRENT_FEATURE | uncertain/failed 刷新后无法关联对账编号 |
| 同时间分页无唯一排序键 | A | P2 | ACCEPT_CURRENT_FEATURE | PostgreSQL 跨页可能重复或遗漏 |
| 上级完成但本地投影失败仍返回 completed | B | P2 | ACCEPT_CURRENT_FEATURE | 响应和持久化状态不一致 |
| 查询接口缺 `ministry_outbound:view` | C | P2 | ACCEPT_CURRENT_FEATURE | 任意登录用户可枚举平台和事务信息 |
| 展示/下载沿用重放 sanitizer | C | P2 | ACCEPT_CURRENT_FEATURE | 重放策略有意保留业务口令，不适合用户可见制品 |

### Code Changes
- 查询、详情、下载统一查看权限；分页增加 `id DESC`，列表优先展示 latest attempt order ID。
- 新增独立严格展示脱敏，移除认证材料、口令、secret、密钥和本地绝对路径，不改变审计重放 sanitizer 行为。
- 非维护日志缺内容返回 409/逐条失败；维护日志 `1010` 继续允许空 content。
- 批量时间范围改为 min/max；成功日志幂等返回原编号；上级完成后核对本地投影再判定逐条完成。
- 目标文档和 implementation plan 同步为完成后的真实行为。

### Verification
- Pre-review: new contract tests `20 passed`; compatibility tests `4 passed`; Ruff and scoped `git diff --check` passed.
- TDD red: 首轮新增 review 用例因 `maxfail=5` 停在 5 个预期失败；实现后扩大为 `31 passed`。
- Compatibility: `tests/test_frontend_ministry_business_api.py -k platform_log_report` 为 `4 passed`。
- Static: 相关五个生产/测试文件 Ruff 通过。

### Deferred / Rejected
- Deferred: none.
- Rejected: none.
- Duplicate: Reviewer B/C 的缺内容 finding 合并到 Reviewer A 主项。
- Escalated: none.

### Next Step
- Continue to Round 51 with the same Reviewer A/B/C for a fresh full review of the updated diff.

## Round 51 - 2026-07-20 20:42

### Inputs
- Same narrow feature scope and Reviewer A/B/C as Round 50.
- Review the full updated diff after all Round 50 accepted fixes; read updated `REVIEW_CONTEXT.md` first.

### Reviewer Findings
- Reviewer A: 1 P2. `report_code` filtering used only the ledger value, while the list displayed the latest outbound-attempt code.
- Reviewer B: 1 P1. Concurrent requests could still send the same logs twice because the request sequence/idempotency identity changed between calls. Reviewer B also reported the same `report_code` mismatch as Reviewer A.
- Reviewer C: fresh re-review was interrupted when the user explicitly asked to pause after this review round. All security findings from Round 50 were already fixed and covered by tests.

### Main-Agent Adjudication
- Latest visible `reportCode` filtering mismatch: `ACCEPT_CURRENT_FEATURE`.
- Concurrent duplicate delivery: `ACCEPT_CURRENT_FEATURE`.
- Reviewer B's `report_code` item: `DUPLICATE` of Reviewer A.
- No claim of formal review-loop convergence is made because the user stopped further looping.

### Code Changes
- Query filtering now uses the latest correlated outbound-attempt `order_id`, with ledger fallback, matching the value shown in the list.
- Batch reporting now canonicalizes record order and derives a stable request sequence and explicit idempotency key from the selected records, so concurrent identical requests share one upstream identity.
- Added regressions for old/latest report-code filtering and concurrent identical HTTP requests.

### Verification
- Final focused suite: `108 passed, 2 warnings in 17.32s`.
- The suite includes `32` platform-log business API tests, frontend-business compatibility coverage, and ministry-client logging coverage.
- Scoped Ruff and `git diff --check` passed.
- HTTP-level mock coverage verifies query, detail, byte-identical download, batch/partial results, idempotent replay, and concurrent identical requests without contacting the real ministry platform.

### Deferred / Rejected
- Deferred: fresh Reviewer C re-review and any further loop rounds, by explicit user direction.
- Rejected: none.
- Duplicate: Reviewer B's report-code-filter finding.

### Next Step
- STOP by user direction. Continue only after the user selects the next interface to adjust; do not enter another review loop yet.

## Round 52 - 2026-07-21

### Inputs
- Feature: `zheng-protocol-interfaces-5-8-15-24-29-32`.
- Scope: the approved target guide plus the implementation files named by the platform-log, test-data-interaction, task-refresh-adapter, and business-statistics plans. Other dirty worktree changes were excluded.
- Stable reviewers: A requirements/domain/acceptance; B regression/concurrency/persistence/integration; C security/operations/data safety.
- Managed PostgreSQL preflight: `357 passed, 5 skipped`.

### Reviewer Findings
- Reviewer A: 5 P2. Platform-log capability flags ignored missing content; non-success report responses leaked internal attempt fields; test-data filters accepted invalid protocol enum values; non-5/6 interactions could mutate system-vulnerability relations; source-name fields returned internal codes.
- Reviewer B: 2 P1. Platform-log `canReport` contradicted the retry state machine; interface 27 lost its legacy no-pagination default call.
- Reviewer C: 1 P1 and 2 P2. Historical operations/resource endpoints lacked fine-grained RBAC; association requests were unbounded; multi-file ZIP creation blocked the async event loop.
- No P0.

### Main-Agent Adjudication

| Finding | Reviewer | Severity | Decision | Reason |
| --- | --- | --- | --- | --- |
| Missing-content logs expose unusable actions | A | P2 | ACCEPT_CURRENT_FEATURE | Capability fields must match the actual detail/download/report preconditions |
| Non-success report responses expose raw attempt data | A | P2 | ACCEPT_CURRENT_FEATURE | Violates the approved page response and leaks internal evidence |
| Test-data query accepts invalid A.25/log-type values | A | P2 | ACCEPT_CURRENT_FEATURE | Invalid protocol filters must return 422 rather than an empty page |
| Non-5/6 interactions can alter vulnerability relations | A | P2 | ACCEPT_CURRENT_FEATURE | Can corrupt task-vulnerability relations outside the approved product action |
| Source name/method return internal codes | A | P2 | ACCEPT_CURRENT_FEATURE | Target fields are directly displayable Chinese names |
| `canReport` reverses rejected and retryable-failed states | B | P1 | ACCEPT_CURRENT_FEATURE | UI must allow only states the actual claim path can execute |
| Interface 27 no-parameter legacy call returns 422 | B | P1 | ACCEPT_CURRENT_FEATURE | Interface 27 remains a legacy resource API; explicit page parameters still reject target mode |
| 25/26 no-parameter calls should remain legacy | B | P1 | REJECT_FALSE_POSITIVE | Approved target contract intentionally makes 25/26 default to the new page response; old mode is selected by explicit offset/limit |
| Historical retry/create/detail/update endpoints lack fine RBAC | C | P1 | ESCALATE_OUT_OF_SCOPE_SEVERE | These are explicitly moved out of the three product Tabs and predate this scoped cycle; changing their authorization may break operations clients |
| Association ID list has no bound | C | P2 | ACCEPT_CURRENT_FEATURE | Unbounded task × vulnerability writes are avoidable request amplification |
| ZIP creation blocks the event loop | C | P2 | ACCEPT_CURRENT_FEATURE | Authorized large downloads can stall unrelated requests |
| Add a new global archive concurrency/rate limiter | C | P2 | DEFER_OUT_OF_SCOPE | Event-loop blocking was fixed; a system-wide rate-limit policy needs deployment-wide capacity requirements |

### Code and Document Changes
- Platform-log lists now batch-check required content and align `canViewDetail`, `downloadable`, and `canReport` with the real state machine. Rejected/uncertain/reporting records are not retryable; explicit unsent retryable failures are.
- Every platform-log report branch projects the same `status/items` page schema before returning; internal attempt and transport fields are no longer exposed.
- Test-data query filters use protocol enums; system-vulnerability operations require test type 5/6; association IDs are strict positive integers with a maximum of 100.
- Candidate source/source-method values are converted to Chinese labels; unknown historical codes return null rather than leaking an internal code.
- Multi-file ZIP creation runs in a worker thread. Interface 27 keeps its old no-pagination default while explicit target paging remains invalid.
- Target API guide records the capability rules, Chinese-label behavior, and the 100-ID request limit.

### Verification
- First post-fix run: `367 passed, 5 skipped`, with one expected fixture failure because a contract sample claimed detail capability without creating its required content row.
- Fixture corrected to represent a valid log; focused platform-log suite: `35 passed`.
- Final managed PostgreSQL suite: `368 passed, 5 skipped, 2 existing Pydantic deprecation warnings in 50.07s`.
- Scoped Ruff, scoped `git diff --check`, Markdown fences and trailing-whitespace checks passed.

### Next Step
- Continue to Round 53 with the same three reviewers. The out-of-scope P1 RBAC item remains escalated, not silently fixed.
