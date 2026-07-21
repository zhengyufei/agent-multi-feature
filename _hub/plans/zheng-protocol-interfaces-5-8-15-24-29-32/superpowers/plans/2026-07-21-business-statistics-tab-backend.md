# Business Statistics Tab Backend Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implement the approved interface 25/26 business-statistics page contract without changing frontend code or weakening the existing ministry reporting workflow.

**Architecture:** Add a focused page adapter service on top of `StatisticsReportResourceService`. The adapter owns page filters, display summaries, one-click create-and-report orchestration, reporter metadata, and deterministic download bytes; the existing resource service remains authoritative for snapshots, protocol payloads, leases, transport, and reconciliation.

**Tech Stack:** FastAPI, Pydantic v2, SQLModel/SQLAlchemy async, PostgreSQL JSONB, pytest/pytest-asyncio.

---

## File map

- Create `backend/app/services/statistics_report_page_service.py`: page query, formatting, one-click report, and download behavior.
- Create `backend/tests/test_business_statistics_page_api.py`: pure, service, and HTTP contract tests for the third Tab.
- Modify `backend/app/schemas/statistics_report.py`: page request/response schemas and 25/26-only enum.
- Modify `backend/app/api/statistics_report.py`: target list mode, compatibility list mode, one-click report, and download routes.
- Modify `backend/app/integrations/ministry_conn/services/statistics_report_service.py`: aggregate protocol A.22 exclusion reasons from task rows.
- Modify `backend/app/services/statistics_report_resource_service.py`: make interface 26 reuse the common task statistics for the same protocol period.
- Modify `backend/tests/test_additional_ministry_statistics.py`: preserve legacy resource-route assertions with explicit `offset/limit` and add interface 26 common-count coverage.
- Modify `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/manual-review-notes.md`: record the accepted third-Tab implementation and its evidence.

### Task 1: Add page contract schemas and pure display rules

**Execution status:** completed

**Files:**
- Modify: `backend/app/schemas/statistics_report.py`
- Create: `backend/tests/test_business_statistics_page_api.py`

- [ ] **Step 1: Write failing schema and formatter tests**

Add tests that require:

```python
def test_business_report_period_rejects_non_increasing_time():
    with pytest.raises(ValidationError):
        BusinessStatisticsReportRequest(
            startTime="2026-07-20 00:00:00",
            endTime="2026-07-20 00:00:00",
        )


def test_business_statistics_item_uses_one_object_field_and_a22_labels():
    item = serialize_business_statistics_item(_command_record())
    assert item.statisticsObject == "产品漏洞验证工单请求：32"
    assert item.uninspectReasonDistribution == "资产白名单：5；网络波动：3"
    assert not hasattr(item, "instructionObject")
    assert not hasattr(item, "ledgerObject")
```

- [ ] **Step 2: Run the focused tests and confirm RED**

Run:

```powershell
..\.venv\Scripts\python.exe -m pytest tests/test_business_statistics_page_api.py -q
```

Expected: collection/import failure because the page schemas and serializer do not exist.

- [ ] **Step 3: Implement the minimal schemas**

Add these public models with aliases and `extra="forbid"`:

```python
class BusinessStatisticsInterfaceNo(IntEnum):
    COMMAND_STATISTICS = 25
    TAS_STATISTICS = 26


class BusinessStatisticsReportRequest(BaseModel):
    start_time: datetime = Field(alias="startTime")
    end_time: datetime = Field(alias="endTime")

    @model_validator(mode="after")
    def validate_period(self):
        if self.start_time >= self.end_time:
            raise ValueError("startTime must be before endTime")
        return self


class BusinessStatisticsListItem(BaseModel):
    id: int
    report_time: Optional[datetime] = Field(alias="reportTime")
    report_no: Optional[str] = Field(alias="reportNo")
    statistics_object: str = Field(alias="statisticsObject")
    local_sys_vuln_count: int = Field(alias="localSysVulnCount")
    local_asset_count: int = Field(alias="localAssetCount")
    local_common_vuln_count: int = Field(alias="localCommonVulnCount")
    dict_weak_pwd_count: int = Field(alias="dictWeakPwdCount")
    disposal_asset_count: int = Field(alias="disposalAssetCount")
    uninspect_reason_distribution: Optional[str] = Field(alias="uninspectReasonDistribution")
    reporter: Optional[str]
```

Also add `BusinessStatisticsPage` and `BusinessStatisticsReportResult` exactly matching the approved document.

- [ ] **Step 4: Implement pure formatter helpers in the new page service**

Implement deterministic helpers for:

- interface 25 `workOrderDataObj.localTotal` → Chinese-label count text with a numeric fallback;
- interface 26 `tasStaObj.taskType/logType` → one display string;
- A.22 reason/count arrays → paired text, omitting zero/invalid entries;
- internal report status → `completed|uncertain|failed`, `statusName`, and `lastError`.

- [ ] **Step 5: Run focused tests and confirm GREEN**

Run the same focused pytest command. Expected: all Task 1 tests pass.

### Task 2: Implement target list filters and exact pagination

**Execution status:** completed; Review 修正为按原因码及对应正数数量联合筛选，并增加查看权限与列投影。

**Files:**
- Modify: `backend/app/services/statistics_report_page_service.py`
- Modify: `backend/tests/test_business_statistics_page_api.py`

- [ ] **Step 1: Write failing service tests against compiled SQL and returned page data**

Cover:

```python
page = await service.list_statistics(
    interface_no=25,
    report_start=datetime(2026, 7, 1),
    report_end=datetime(2026, 7, 20, 23, 59, 59),
    report_no="1-201",
    uninspect_reason=1,
    page=2,
    page_size=20,
)
assert page.total == 41
assert page.page == 2
assert page.pageSize == 20
```

Assert the SQL includes report-time bounds, substring matching on `order_id`, JSONB containment for the A.22 reason, deterministic `report_time DESC, id DESC`, a count query, and offset `20`.

- [ ] **Step 2: Run focused tests and confirm RED**

Expected: missing `list_statistics` or missing filters/count.

- [ ] **Step 3: Implement the page query**

Use `SqlStatisticsRepository.model_for(interface_no)` and build shared conditions:

```python
conditions = [model.status.in_(OUTBOUND_REPORT_STATUSES)]
if report_start is not None:
    conditions.append(model.report_time >= report_start)
if report_end is not None:
    conditions.append(model.report_time <= report_end)
if report_no:
    conditions.append(model.order_id.contains(report_no.strip()))
if uninspect_reason is not None:
    conditions.append(model.ex_rsn_lst.contains([int(uninspect_reason)]))
```

Run a separate `COUNT(id)`, then load only the requested page and serialize every row through the pure page serializer. Reject reversed report-time filters.

- [ ] **Step 4: Run focused tests and confirm GREEN**

Expected: service filter and page tests pass.

### Task 3: Populate common counts and A.22 distributions for interface 26

**Execution status:** completed

**Files:**
- Modify: `backend/app/integrations/ministry_conn/services/statistics_report_service.py`
- Modify: `backend/app/services/statistics_report_resource_service.py`
- Modify: `backend/tests/test_business_statistics_page_api.py`
- Modify: `backend/tests/test_additional_ministry_statistics.py`

- [ ] **Step 1: Write failing aggregation tests**

Require task reason rows such as:

```python
([1, 3, -1, -1, -1, -1, -1, -1], [5, 2, 0, 0, 0, 0, 0, 0])
([3, 99, -1, -1, -1, -1, -1, -1], [1, 4, 0, 0, 0, 0, 0, 0])
```

to aggregate to canonical arrays:

```python
exRsnLst == [0, 1, 2, 3, 4, 5, 6, 99]
exRsnNumLst == [0, 5, 0, 3, 0, 0, 0, 4]
```

Also require interface 26 snapshots to copy `numVulInfo/astNum/vulNum/pwdNum/prcAstNum` and the A.22 arrays from the same-period task statistics rather than returning all `-1`.

- [ ] **Step 2: Run the two focused test modules and confirm RED**

Run:

```powershell
..\.venv\Scripts\python.exe -m pytest tests/test_business_statistics_page_api.py tests/test_additional_ministry_statistics.py -q
```

- [ ] **Step 3: Implement task A.22 aggregation**

Keep the existing grouped count query. Add a bounded second query for overlapping, non-deleted task rows' `ex_rsn_lst/ex_rsn_num_lst`, validate paired arrays, sum only protocol codes `0,1,2,3,4,5,6,99`, and emit either the canonical eight-code arrays or the existing not-applicable arrays when no valid reason exists.

- [ ] **Step 4: Reuse common task statistics in interface 26 snapshots**

In the interface 26 branch, call `_query_task_statistics` for the identical start/end period and combine its `statistics` with the existing bounded ledger `tasStaObj`. Do not change interface 26 ledger aggregation or interface 27 behavior.

- [ ] **Step 5: Run focused tests and confirm GREEN**

Expected: both modules pass.

### Task 4: Implement one-click page reporting and reporter persistence

**Execution status:** completed

**Files:**
- Modify: `backend/app/services/statistics_report_page_service.py`
- Modify: `backend/tests/test_business_statistics_page_api.py`

- [ ] **Step 1: Write failing orchestration tests**

Assert one call:

```python
result = await page_service.report_statistics(
    interface_no=25,
    request=BusinessStatisticsReportRequest(
        startTime="2026-07-01 00:00:00",
        endTime="2026-07-20 23:59:59",
    ),
    current_user={"user_id": 7, "username": "admin", "nick_name": "管理员"},
)
```

performs, in order:

1. `create_statistics(25, StatisticsCreate(procTime="20260701000000-20260720235959", ctxCode=0))`;
2. stores `snapshot_payload.pageMetadata.reporter` without changing protocol statistics;
3. persists the record;
4. `report_statistics(25, record.id)`;
5. returns the compact page result.

Also test `nick_name` and `user_id` fallback and timezone-aware inputs converted to Asia/Shanghai wall-clock time.

- [ ] **Step 2: Run focused tests and confirm RED**

- [ ] **Step 3: Implement minimal orchestration**

Inject/reuse `StatisticsReportResourceService`; do not copy snapshot, transport, lease, or reconciliation logic. Persist page metadata through the existing repository before reporting.

- [ ] **Step 4: Run focused tests and confirm GREEN**

Expected: orchestration and status projection tests pass.

### Task 5: Implement routes, legacy list compatibility, and deterministic download

**Execution status:** completed

**Files:**
- Modify: `backend/app/api/statistics_report.py`
- Modify: `backend/tests/test_business_statistics_page_api.py`
- Modify: `backend/tests/test_additional_ministry_statistics.py`

- [ ] **Step 1: Write failing HTTP tests**

Cover:

- target `GET` with `page/page_size` returns `{"code":200,"msg":"success","data":...}`;
- `interface_no=27` is rejected in target mode;
- explicit `offset/limit` preserves the old bare resource page and allows 27;
- page `POST /25/report` and `/26/report` return compact envelopes and correct HTTP 200/202/422/503;
- page POST rejects 27 and invalid/reversed dates;
- download returns `application/json`, attachment filename, exact canonical bytes, 404 for missing record, and 409 when `request_payload` is absent;
- existing record-level `/25/{id}/report` remains reachable.

- [ ] **Step 2: Run focused tests and confirm RED**

- [ ] **Step 3: Implement dual list mode**

When either legacy `offset` or `limit` is explicitly supplied, call the existing resource list and return the old shape. Otherwise require `BusinessStatisticsInterfaceNo`, apply target filters and return `DataResponse.success(page)`.

- [ ] **Step 4: Implement page report route**

Add `POST /{interface_no}/report` before generic resource routes, depend on `require_ministry_outbound_sender`, and return `JSONResponse` with the compact `DataResponse` envelope and the status selected from the resulting page status.

- [ ] **Step 5: Implement download route**

Load the record through the page service, require a persisted `request_payload`, encode it with stable UTF-8 JSON (`ensure_ascii=False`, sorted keys, compact separators), and return bytes with safe `Content-Disposition`.

- [ ] **Step 6: Run focused tests and confirm GREEN**

Expected: page HTTP tests and existing statistics route tests pass.

### Task 6: Run regression verification and record the human-review result

**Execution status:** completed

**Files:**
- Modify: `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/manual-review-notes.md`

- [ ] **Step 1: Run code-rule scans**

Run scoped searches over changed Python files for `%` formatting, `.format(`, `\\u` human text, and bare naive timestamp writes. Expected: no new violations.

- [ ] **Step 2: Run focused and PostgreSQL-backed tests**

Run:

```powershell
..\.venv\Scripts\python.exe -m pytest tests/test_business_statistics_page_api.py tests/test_additional_ministry_statistics.py tests/test_frontend_ministry_business_api.py -q
```

Then run the relevant PostgreSQL suite through:

```powershell
& 'D:\work\multi-feature_cheng\_hub\scripts\run-feature-backend-pytest.ps1' -FeatureId 'zheng-protocol-interfaces-5-8-15-24-29-32' -PytestArgs @('tests/test_additional_ministry_statistics.py','tests/test_business_statistics_page_api.py','-q')
```

Expected: zero failures.

- [ ] **Step 3: Check the complete scoped diff**

Run `git diff --check` and inspect only third-Tab files plus overlapping files changed by earlier work. Do not rewrite unrelated dirty changes.

- [ ] **Step 4: Record evidence**

Append one review item with the accepted API decisions, touched files, test commands/results, and any explicit evidence gaps. Do not start or update `verify/REVIEW_LOOP.md`.

## Execution record

- Implemented the target page query, one-click report, deterministic download, interface 26 common statistics, and bounded A.22 aggregation.
- Preserved the legacy resource list when callers explicitly pass `offset` or `limit`; interface 27 remains outside the target page contract.
- One independent Review was performed. Accepted fixes: A.22 reason filtering now requires the matching count to be positive; target list/download require viewer permission; list queries defer unused large evidence columns; fractional A.22 values are rejected.
- Review findings not adopted as part of this contract: cross-request period deduplication requires a defined idempotency policy; preflight deliberately remains before the per-record claim; new production indexes require an evidence-backed deployment migration rather than an unplanned schema change.
- Verification results are recorded in `manual-review-notes.md` R11.

- [ ] **Step 5: Request exactly one independent code review**

Give the reviewer this plan, the approved target guide, and the scoped working-tree diff. Fix all valid Critical/Important findings, note Minor findings, and do not start another review round.

- [ ] **Step 6: Re-run final verification after review fixes**

Freshly rerun the focused suite, relevant PostgreSQL suite, code-rule scans, and `git diff --check` before claiming completion.
