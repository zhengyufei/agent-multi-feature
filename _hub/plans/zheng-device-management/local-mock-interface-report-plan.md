# Zheng Device Management Local Mock Interface Report Plan

> For agentic workers: use `cheng-interface-report`, `cheng-backend-conventions`,
> `superpowers:executing-plans`, and verification-before-completion style checks
> while executing this plan.

## Goal

Produce the current feature delivery report package for `zheng-device-management`,
promote the 307 six-case historical regression matrix into the current delivery
matrix at the real evidence level, verify current test evidence, and review
whether the existing master/device-management direct APIs are sufficient for
frontend integration.

## Scope

Feature plan root:

- `D:\work\multi-feature_cheng\_hub\plans\zheng-device-management`

Feature worktrees:

- `D:\work\multi-feature_cheng\features\zheng-device-management\vul`
- `D:\work\multi-feature_cheng\features\zheng-device-management\cheng-mock-suite`
- `D:\work\multi-feature_cheng\features\zheng-device-management\cheng-acceptance-tests`

Primary deliverable:

- `D:\work\multi-feature_cheng\_hub\plans\zheng-device-management\verify\local-mock-interface-report`

## Evidence Policy

- Mark local mock and pytest evidence as local evidence only.
- Do not present mock ACK or placeholder file metadata as live ministry joint-test evidence.
- For 307 `tstType=1..6`, distinguish protocol contract coverage from real business closed-loop ingestion/query/export.
- Preserve known environmental limitations, especially direct API tests that require a local PostgreSQL-compatible test database/proxy.
- Avoid open-ended placeholder markers in final deliverables.

## Task 1: Scope And Matrix Review

- [x] Read current `feature.yaml`, `proposal.md`, `design.md`, `contract.md`, `ops.md`, `tasks.md`, and existing `verify/EVIDENCE.md`.
- [x] Inspect 307 implementation and tests in `vul/backend`, `cheng-mock-suite`, and `cheng-acceptance-tests`.
- [x] Inspect device-management direct API routes under `app/api/miit_report_device_management_api.py`.
- [x] Decide the evidence level for each 307 `tstType=1..6` case and for the device-management direct APIs.

## Task 2: Build Report Package

- [x] Create `verify/local-mock-interface-report/` from the shared deliverable template.
- [x] Add `REPORT.md` with feature scope, delivery matrix, honest evidence levels, limitations, and verdict.
- [x] Add `OPS_INTERFACE_GUIDE.md` with local run commands, environment notes, and operations handoff guidance.
- [x] Add `run-results.md` with exact verification commands and latest observed results.
- [x] Add request and response JSON evidence for 307 six cases and relevant device-management cases.
- [x] Add supporting docs, including local environment and frontend API review notes.

## Task 3: Verification

- [x] Run backend focused 307 tests.
- [x] Run backend full pytest suite when practical.
- [x] Run direct device-management API tests or record the precise environmental blocker if the local DB/proxy is unavailable.
- [x] Run mock-suite focused/current tests and full tests.
- [x] Run acceptance focused/current tests and full tests.
- [x] Run scoped lint checks for changed backend/mock/acceptance code, and record known full-repo lint debt separately.

## Task 4: Feature Completeness Review

- [x] Confirm whether 307 six cases are all covered at protocol/local contract level.
- [x] Confirm which parts remain intentionally not production-closed-loop.
- [x] Review whether frontend can use existing direct APIs from master/current branch.
- [x] Decide whether this feature needs new frontend-facing API endpoints or only API documentation/contract handoff.

## Task 5: Evidence And Final Checks

- [x] Update `verify/EVIDENCE.md` with the new report package location and fresh verification addendum.
- [x] Check report links, stale paths, forbidden placeholder markers, and workspace diff.
- [x] Perform one final code/report review and summarize the implementation status.

## Execution Summary

- 307 interfaces 17-22 were promoted to the current delivery matrix in mock-suite and acceptance metadata.
- The report package was created at `verify/local-mock-interface-report/`.
- Current verification: backend full `410 passed, 2 warnings`; mock-suite `58 passed`; acceptance `64 passed, 4 skipped`; scoped ruff clean.
- Direct API pytest requires `localhost:54321`; with a temporary `54321 -> 5432` proxy it passed as `97 passed, 2 warnings`.
- Existing `/miit-report/device-management/*` APIs are sufficient for current frontend integration; no new direct API is required in this feature.
