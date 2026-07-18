# Zheng Ministry Interfaces 3-8/11-12/15/17-19/21-22/24/26-27/29-32 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Complete the minimum verifiable ministry protocol loop for interfaces 3-8, 11-12, 15, 17-19, 21-22, 24, 26-27, and 29-32 without expanding into full device management or full vulnerability-platform scope.

**Architecture:** Reuse the `gate-ministry-entry-contract` dispatcher, encryption, audit, and file channel. The original plan below covers interfaces5-8、15/24、29-32；追加接口3/4、11/12、17/18/19/21/22、26/27以 [追加实现计划](ministry-interfaces-3-4-11-12-17-19-21-22-26-27-implementation-plan.md) 为执行清单，两份计划共同构成当前完成范围。最终命令、结果和交付状态以 [EVIDENCE.md](verify/EVIDENCE.md) 为准，早期 conda 命令仅保留为实施过程记录。

**Tech Stack:** Python, FastAPI-style handlers, SQLModel/SQLAlchemy async sessions, pytest, ruff, `cheng-mock-suite`, `cheng-acceptance-tests`, PowerShell/conda.

---

## 文件结构

- `features/zheng-protocol-interfaces-5-8-15-24-29-32/vul/backend/app/integrations/ministry_conn/handlers/registry.py`：统一入口 subtype 注册。
- `features/zheng-protocol-interfaces-5-8-15-24-29-32/vul/backend/app/integrations/ministry_conn/handlers/ticket_handler.py`：接口5/6 unified entry 工单处理。
- `features/zheng-protocol-interfaces-5-8-15-24-29-32/vul/backend/app/integrations/ministry_conn/handlers/task_handler.py`：接口7/8 unified entry 任务处理。
- `features/zheng-protocol-interfaces-5-8-15-24-29-32/vul/backend/app/services/work_order_service.py`：产品漏洞工单字段映射和回传状态。
- `features/zheng-protocol-interfaces-5-8-15-24-29-32/vul/backend/app/services/task_service.py`：产品漏洞预警任务字段映射和回调状态。
- `features/zheng-protocol-interfaces-5-8-15-24-29-32/vul/backend/app/services/data_transfer_service.py`：接口15/24/29/30/31/32 最小业务语义。
- `features/zheng-protocol-interfaces-5-8-15-24-29-32/vul/backend/tests/ministry_contract_templates.py`：原十个接口及追加接口的 backend contract cases。
- `features/zheng-protocol-interfaces-5-8-15-24-29-32/vul/backend/tests/test_ministry_contract_templates.py`：合同模板断言。
- `features/zheng-protocol-interfaces-5-8-15-24-29-32/vul/backend/tests/test_ministry_dispatcher_routing.py`：路由和 fallback 保护。
- `features/zheng-protocol-interfaces-5-8-15-24-29-32/vul/backend/tests/test_ministry_response_payloads.py`：响应结构、service payload、commit 边界。
- `features/zheng-protocol-interfaces-5-8-15-24-29-32/vul/backend/tests/test_ministry_audit_replay.py`：幂等、审计、业务 replay。
- `features/zheng-protocol-interfaces-5-8-15-24-29-32/cheng-mock-suite/fixtures/receive/*.json`：部侧下发到后端的 fixtures。
- `features/zheng-protocol-interfaces-5-8-15-24-29-32/cheng-mock-suite/fixtures/protocol_ministry_platform/manifest.json`：case manifest。
- `features/zheng-protocol-interfaces-5-8-15-24-29-32/cheng-mock-suite/mock_ministry/mocks/protocol_ministry_platform/runner.py`：mock runner case 矩阵。
- `features/zheng-protocol-interfaces-5-8-15-24-29-32/cheng-acceptance-tests/tests/`：可 collect 的 acceptance skeleton。

## 任务列表

### T0: Baseline Evidence

**Files:**
- Create: `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/baseline-evidence.md`
- Read only: all files listed in 文件结构

- [x] **Step 1: Record branch and base evidence**

Run:

```powershell
git -C features\zheng-protocol-interfaces-5-8-15-24-29-32\vul status --short --branch
git -C features\zheng-protocol-interfaces-5-8-15-24-29-32\cheng-mock-suite status --short --branch
git -C features\zheng-protocol-interfaces-5-8-15-24-29-32\cheng-acceptance-tests status --short --branch
```

Historical T0 expectation: all three worktrees used the original `zheng/20260705/feature/zheng-protocol-interfaces-5-8-15-24-29-32` branch. Final delivery evidence is from `codex/20260713/zheng-ministry-interfaces-3-4-11-12-17-19-21-22-26-27`.

- [x] **Step 2: Run current backend ministry baseline**

Run from `features/zheng-protocol-interfaces-5-8-15-24-29-32/vul/backend`:

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests\test_ministry_dispatcher_routing.py tests\test_ministry_response_payloads.py tests\test_ministry_audit_replay.py -q
```

Expected: record pass/fail counts exactly; failures are evidence, not blockers for T0.

- [x] **Step 3: Run current mock-suite baseline**

Run from `features/zheng-protocol-interfaces-5-8-15-24-29-32/cheng-mock-suite`:

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q
```

Expected: record pass/fail counts exactly.

- [x] **Step 4: Write baseline evidence**

Write `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/baseline-evidence.md` with:

- branch status for all services
- current tests run and results
- current known coverage: 15, 17, 24, 29 exist in backend templates; 30/31/32 and 5/6/7/8 are incomplete
- current risk: interface5/6 subtype mapping needs audit; 29-32 direction needs explicit evidence

### T1: Backend Contract Templates

**Files:**
- Modify: `vul/backend/tests/ministry_contract_templates.py`
- Modify: `vul/backend/tests/test_ministry_contract_templates.py`
- Modify: `vul/backend/tests/test_ministry_dispatcher_routing.py`

- [x] **Step 1: Add failing contract cases for all target interfaces**

Add cases for:

- interface5 request: `orderType=1`, `orderSubType=11`, payload includes `vulRange` and `vulTktReqParams`
- interface6 callback: `orderType=1`, `orderSubType=21`, payload includes `vulTktRspParams`
- interface7 request: `orderType=2`, `orderSubType=101`, payload includes warning task target/range fields
- interface8 callback: `orderType=2`, `orderSubType=101`, callback-style payload includes result stats
- interface15: `dataType=2`, `dataSubType=302`, canonical `polyReqParams`, plus compatibility `policyReqParams`
- interface24: `dataType=2`, `dataSubType=309`, `registerReqParams`
- interfaces29-32: `dataSubType=303/304/305/306`

- [x] **Step 2: Run contract tests and capture red**

Run:

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests\test_ministry_contract_templates.py tests\test_ministry_dispatcher_routing.py -q
```

Expected: failures identify missing cases/routing, especially 5/6 subtypes and 30/31/32 coverage.

- [x] **Step 3: Implement only test/template fixes needed for green collection**

Do not implement business service behavior in this task. Make template generation, ids, and route assertions consistent.

- [x] **Step 4: Re-run and record green**

Run the same command. Expected: contract template and routing assertions pass or fail only on deliberately unimplemented behavior documented in T0.

### T2: Mock-Suite Fixture Matrix

**Files:**
- Create: `cheng-mock-suite/fixtures/receive/prod_vul_workorder_5_request.json`
- Create: `cheng-mock-suite/fixtures/receive/prod_vul_workorder_6_callback.json`
- Create: `cheng-mock-suite/fixtures/receive/warning_task_7_request.json`
- Create: `cheng-mock-suite/fixtures/receive/warning_task_8_callback.json`
- Create: `cheng-mock-suite/fixtures/receive/platform_status_304.json`
- Create: `cheng-mock-suite/fixtures/receive/platform_log_305.json`
- Create: `cheng-mock-suite/fixtures/receive/platform_file_306.json`
- Modify: `cheng-mock-suite/fixtures/receive/policy_302.json`
- Modify: `cheng-mock-suite/fixtures/receive/device_cmd_309.json`
- Modify: `cheng-mock-suite/fixtures/receive/platform_event_303.json`
- Modify: `cheng-mock-suite/fixtures/protocol_ministry_platform/manifest.json`
- Modify: `cheng-mock-suite/tests/test_fixtures.py`
- Modify: `cheng-mock-suite/tests/test_cases.py`

- [x] **Step 1: Add success fixtures**

Each fixture must include `outer` envelope and plain `inner` payload. Use deterministic order IDs:

- `1-11-2026070500000000001`
- `1-21-2026070500000000001`
- `2-101-2026070500000000001`
- `2-302-2026070500000000001`
- `2-303-2026070500000000001`
- `2-304-2026070500000000001`
- `2-305-2026070500000000001`
- `2-306-2026070500000000001`
- `2-309-2026070500000000001`

- [x] **Step 2: Add negative fixture metadata**

For each interface group, add at least one fixture or test mutation for missing params and invalid subtype. Prefer test mutation over many JSON files when the shape is repetitive.

- [x] **Step 3: Update manifest default/explicit cases**

Add cases under `send_to_backend.fixture_cases`. Keep `default_send_cases` small; include only stable smoke cases such as `policy_302` and one new representative case.

- [x] **Step 4: Run mock tests**

Run:

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q
```

Expected: all fixture loading and case tests pass.

### T3: Routing and Error Boundaries

**Files:**
- Modify: `vul/backend/app/integrations/ministry_conn/handlers/registry.py`
- Modify: `vul/backend/app/integrations/ministry_conn/handlers/register_handler.py`
- Modify: `vul/backend/tests/test_ministry_dispatcher_routing.py`
- Modify: `vul/backend/tests/test_ministry_response_payloads.py`

- [x] **Step 1: Write failing routing tests**

Cover:

- orderType 1 subtypes `11/12/21/22` route to `TicketHandler`
- orderType 2 subtype `101` routes to `TaskHandler`
- dataSubType `302/303/304/305/306/309` routes to `RegisterHandler`
- unknown subtype returns explicit error, not fallback ACK

- [x] **Step 2: Update registry/map**

Register missing product workorder subtypes and keep existing 33/43/11/21 behavior compatible.

- [x] **Step 3: Re-run routing tests**

Run:

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests\test_ministry_dispatcher_routing.py tests\test_ministry_response_payloads.py -q
```

Expected: routing and response boundary tests pass.

### T4: Interfaces 5/6 Product Vulnerability Workorders

**Files:**
- Modify: `vul/backend/app/integrations/ministry_conn/handlers/ticket_handler.py`
- Modify: `vul/backend/app/services/work_order_service.py`
- Modify: `vul/backend/app/schemas/work_order.py`
- Modify: `vul/backend/tests/test_ministry_audit_replay.py`
- Modify: `vul/backend/tests/test_ministry_response_payloads.py`

- [x] **Step 1: Write failing business tests**

Tests must assert:

- interface5 stores `vulRange`, `vulTktReqParams`, `procTime`, and outer `orderID`
- interface6 updates the same workorder by `orderID`
- duplicate `orderID` returns idempotent audited response
- missing `vulTktReqParams` returns parameter error

- [x] **Step 2: Implement minimal mapping**

Use existing `WorkOrder` fields first. If a required field does not fit, use an existing JSON/description field before adding DDL.

- [x] **Step 3: Re-run focused tests**

Run:

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests\test_ministry_audit_replay.py tests\test_ministry_response_payloads.py -q
```

Expected: interface5/6 tests pass and existing gate tests remain green.

### T5: Interfaces 7/8 Warning Task Loop

**Files:**
- Modify: `vul/backend/app/integrations/ministry_conn/handlers/task_handler.py`
- Modify: `vul/backend/app/integrations/ministry_conn/formatters/to_detection_task.py`
- Modify: `vul/backend/app/services/task_service.py`
- Modify: `vul/backend/app/schemas/task.py`
- Modify: `vul/backend/tests/test_task_commands.py`
- Modify: `vul/backend/tests/test_ministry_audit_replay.py`

- [x] **Step 1: Write failing request/callback tests**

Tests must assert:

- interface7 creates a local task with ministry order metadata
- target/range fields are preserved
- interface8 callback updates result fields or creates deterministic callback evidence
- no real scanner is required for tests

- [x] **Step 2: Implement minimal warning task mapping**

Keep the behavior deterministic. If a scanner integration is unavailable, store fixture-backed result fields and mark the task as callback-ready.

- [x] **Step 3: Re-run focused tests**

Run:

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests\test_task_commands.py tests\test_ministry_audit_replay.py -q
```

Expected: interface7/8 tests pass without external scanner.

### T6: Interfaces 15/24 Policy and Device Command

**Files:**
- Modify: `vul/backend/app/services/data_transfer_service.py`
- Modify: `vul/backend/app/schemas/data_transfer.py`
- Modify: `vul/backend/tests/test_ministry_audit_replay.py`
- Modify: `vul/backend/tests/test_ministry_response_payloads.py`

- [x] **Step 1: Write failing policy negotiation tests**

Tests must assert:

- `polyReqParams` is accepted as canonical
- legacy `policyReqParams` remains accepted
- requested periods below local minimum are adjusted upward
- requested counts above local maximum are adjusted downward
- response includes agreed params

- [x] **Step 2: Write failing device command tests**

Tests must assert:

- `registerReqParams` with known `engHash` links to `DetectionTool`
- missing hash returns explicit parameter error
- unknown hash returns explicit not-found or documented fixture fallback
- response payload uses `dataSubType=309`

- [x] **Step 3: Implement minimal service behavior**

Do not add complete device management. Only store command registration state needed for interface24 and tests.

- [x] **Step 4: Re-run focused tests**

Run:

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests\test_ministry_audit_replay.py tests\test_ministry_response_payloads.py -q
```

Expected: interface15/24 tests pass.

### T7: Interfaces 29/30/31/32 Runtime Evidence

**Files:**
- Modify: `vul/backend/app/services/data_transfer_service.py`
- Modify: `vul/backend/app/services/ledger_log.py`
- Modify: `vul/backend/app/models/platform_extra.py`
- Modify: `vul/backend/tests/test_ministry_audit_replay.py`
- Modify: `vul/backend/tests/test_ministry_response_payloads.py`
- Modify: `vul/backend/tests/test_ministry_file_endpoint.py`

- [x] **Step 1: Write failing runtime evidence tests**

Tests must assert:

- interface29 stores event id/source/description/dev hash
- interface30 stores status and device info objects
- interface31 stores inline logs and records `dataFileID` when log file mode is used
- interface31 hash/chainHash policy is either verified or documented as local recompute
- interface32 creates `FileTransferRecord` entries linked to `data.fileInfoLst`
- interface32/33 file upload can be correlated by order/file id

- [x] **Step 2: Implement minimal evidence behavior**

Keep payloads small and deterministic. Reuse current `LedgerLogService` and `FileTransferRecord`.

- [x] **Step 3: Re-run focused tests**

Run:

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests\test_ministry_audit_replay.py tests\test_ministry_response_payloads.py tests\test_ministry_file_endpoint.py -q
```

Expected: interface29-32 and file-channel tests pass.

### T8: Acceptance Skeleton

**Files:**
- Modify/Create: `cheng-acceptance-tests/tests/test_ministry_zheng_protocol_interfaces.py`
- Modify: `cheng-acceptance-tests/pytest.ini` or suite marker config if present
- Modify: `cheng-acceptance-tests/tools/run.py` only if suite discovery needs explicit registration

- [x] **Step 1: Add collectable smoke tests**

Add tests that can collect without live DB/backend. Mark live tests with existing integration marker.

- [x] **Step 2: Add optional live smoke path**

Use environment variables or existing suite config for backend URL. Do not make live backend mandatory for default `pytest -q`.

- [x] **Step 3: Verify collection and default suite**

Run:

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest --collect-only
conda run --no-capture-output -n vul-backend-py311 python -m pytest -q
```

Expected: collect succeeds; default tests pass or skip live-only cases with explicit reason.

### T9: Full Verification and Review

**Files:**
- Create/Modify: `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/EVIDENCE.md`
- Create/Modify: `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/REVIEW_LOOP.md`

- [x] **Step 1: Run backend full suite**

Run from `vul/backend`:

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q
conda run --no-capture-output -n vul-backend-py311 ruff check <changed app/tests files>
```

- [x] **Step 2: Run mock-suite full suite**

Run from `cheng-mock-suite`:

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q
conda run --no-capture-output -n vul-backend-py311 ruff check <changed mock/test files>
```

- [x] **Step 3: Run acceptance checks**

Run from `cheng-acceptance-tests`:

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest --collect-only
conda run --no-capture-output -n vul-backend-py311 python -m pytest -q
```

- [x] **Step 4: Use review and verify skills**

Run `feature-review-loop`, then `feature-verify`. The feature can move to `ready` only after `feature-verify` writes PASS evidence.

## 依赖关系

- Must run serially: T0 -> T1 -> T3 -> T4/T5/T6/T7 -> T9.
- Can run in parallel after T1: T2 mock fixtures and T8 acceptance skeleton.
- T4, T5, T6, and T7 can be implemented by separate agents if each reads this plan directory first.

## Gate 清单

- [x] 每个任务都有文件、测试、验证命令和完成标准
- [x] Runtime/config/data 任务与 `ops.md` 一致
- [x] 跨 service 任务与 `contract.md` 一致
