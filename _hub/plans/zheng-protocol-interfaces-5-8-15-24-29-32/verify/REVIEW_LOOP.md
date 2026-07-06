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
