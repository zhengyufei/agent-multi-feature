# T5 contract tests plan

Date: 2026-07-05

## Goal

Build reusable backend contract-test templates for the already refactored ministry entry points. This phase verifies the current unified-entry behavior and does not implement Zheng Yufei's new interface feature work.

## Scope

- Backend only: `features/gate-ministry-entry-contract/vul/backend/tests/`.
- Acceptance basis: `POST /api/ministry/receive` and `POST /api/ministry/file`.
- Minimum contract coverage:
  - Interface 15: policy route, `dataType=2`, `dataSubType=302`.
  - Interface 17: test-data route, `dataType=2`, `dataSubType=307`, `tstType=1`.
  - Interface 24: device command route, `dataType=2`, `dataSubType=309`.
  - Interface 29: platform event route, `dataType=2`, `dataSubType=303`.
  - Interface 33: file channel, `dataType=0`, `dataSubType=0`, `/api/ministry/file`.
- Negative paths:
  - Unknown data subtype does not use fallback routing.
  - Idempotent data routes fail closed when audit reservation fails.
- Template extension points:
  - Work order/task: 5/6 and 7/8.
  - Test data: 17-22 by varying `tstType=1..6`.
  - Platform running: 29-32 by varying `dataSubType=303/304/305/306`.

## TDD Steps

1. Add a contract-test module that imports reusable case builders/helpers that do not exist yet, then run the focused pytest command and confirm RED.
2. Add the reusable test helper module and minimum 15/17/24/29/33 cases.
3. Run the focused contract tests until GREEN.
4. Run the broader backend verification set:
   - `python -m pytest backend/tests/test_ministry_contract_templates.py backend/tests/test_ministry_dispatcher_routing.py backend/tests/test_ministry_file_endpoint.py backend/tests/test_ministry_audit_replay.py`
   - `ruff check backend/tests/test_ministry_contract_templates.py backend/tests/ministry_contract_templates.py`
   - `python -m py_compile backend/tests/test_ministry_contract_templates.py backend/tests/ministry_contract_templates.py`
5. Run post-development review and record the evidence summary in `_hub/plans/gate-ministry-entry-contract/verify/`.

## Completion Criteria

- The minimum 15/17/24/29/33 paths are represented as reusable contract cases.
- No T5 assertion treats old `/ministry/receive` as the acceptance endpoint.
- The helper module is generic enough to add future 5/6, 7/8, 17-22, and 29-32 cases by adding case rows rather than rewriting tests.
- Verification evidence and review notes are kept in markdown for the next phase.
