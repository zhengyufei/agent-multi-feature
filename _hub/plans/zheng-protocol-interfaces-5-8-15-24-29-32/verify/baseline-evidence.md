# Baseline Evidence - zheng-protocol-interfaces-5-8-15-24-29-32

Generated: 2026-07-05

## Branch Status

```text
vul: ## zheng/20260705/feature/zheng-protocol-interfaces-5-8-15-24-29-32
cheng-mock-suite: ## zheng/20260705/feature/zheng-protocol-interfaces-5-8-15-24-29-32...origin/zheng/20260702/feature/gate-ministry-entry-contract [ahead 2]
cheng-acceptance-tests: ## zheng/20260705/feature/zheng-protocol-interfaces-5-8-15-24-29-32
```

All three worktrees are on the feature branch created from local `zheng/20260702/feature/gate-ministry-entry-contract`.

## Baseline Commands

Backend ministry focused baseline:

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests\test_ministry_dispatcher_routing.py tests\test_ministry_response_payloads.py tests\test_ministry_audit_replay.py -q
```

Result:

```text
98 passed, 2 warnings
```

Mock-suite baseline:

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q
```

Result:

```text
43 passed
```

## Current Coverage

- Backend contract templates currently cover interface 15 (`302`), interface 17 (`307/tstType=1`), interface 24 (`309`), interface 29 (`303`), and file interface 33.
- Backend tests already cover gate behavior for dispatcher routing, response envelope construction, audit replay, and file endpoint behavior.
- Mock-suite currently covers policy `302`, test data `307/tstType=1`, device command `309`, platform event `303`, unknown subtype `399`, and file `103`.

## Known Gaps For This Feature

- Interfaces 5/6 product vulnerability work orders need explicit unified-entry contract cases and subtype routing coverage for request/callback variants.
- Interfaces 7/8 warning task request/callback need explicit contract and mock cases for `orderType=2, orderSubType=101`.
- Interfaces 30/31/32 need backend contract templates and mock send cases.
- Interface 15 must reconcile canonical `polyReqParams` with existing `policyReqParams`.
- Interface 24 must stay a minimal command-registration loop and not expand into full device management.
- Interfaces 29-32 need explicit evidence for inbound contract behavior and outbound/mock direction, because the protocol describes lower-platform reporting.
