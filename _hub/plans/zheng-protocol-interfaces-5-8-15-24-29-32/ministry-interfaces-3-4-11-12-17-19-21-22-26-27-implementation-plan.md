# Ministry Interfaces 3/4/11/12/17-19/21-22/26-27 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 在现有部侧统一网关、任务、工单和文件通道上完成接口 3、4、11、12、17、18、19、21、22、26、27 的协议闭环、前端业务 API、mock、acceptance、本地 PostgreSQL 系统验证和可审计交付资料。

**Architecture:** 部侧入站继续走 `POST /api/ministry/receive` 和 `POST /api/ministry/file`，按协议常量分发到专用业务服务并持久化；省侧上报先通过复用的资源 API 编辑本地数据，再上传文件并调用部侧接口。测试数据交互单独实现“业务请求可先 ACK、文件可在 8 小时内到达”以及查询类后台导出，避免把接口 20 纳入本次新增范围。

**Tech Stack:** Python 3.11、FastAPI、SQLModel/SQLAlchemy、PostgreSQL、pytest、httpx、现有 SM2/SM4 部侧信封与分片文件通道、cheng-mock-suite、cheng-acceptance-tests。

---

## Scope And Contract Decisions

| 接口 | 方向 | 协议标识 | 业务落点 | 前端复用接口 |
| --- | --- | --- | --- | --- |
| 3 | 部侧 -> 省侧 | `orderType=1`, `orderSubType=31..34` | 系统漏洞工单、工单漏洞关联 | `/api/work-orders` 资源族 |
| 4 | 省侧 -> 部侧 | `orderType=1`, `orderSubType=41..44` | 系统漏洞工单处置结果 | `POST /api/work-orders/{id}/report` |
| 11 | 省侧 -> 部侧 | `orderType=2`, `orderSubType=104` | 产品漏洞信息上传任务 | `/api/tasks` 资源族及 report 动作 |
| 12 | 省侧 -> 部侧 | `orderType=2`, `orderSubType=105` | 口令字典文件上传任务 | `/api/tasks` 资源族及 report 动作 |
| 17 | 部侧 -> 省侧 | `dataType=2`, `dataSubType=307`, `tstType=1` | 预警资产测试数据导入 | `/api/test-data-interactions` 只读与 retry |
| 18 | 部侧 -> 省侧 | 同上，`tstType=2` | VPT 系统漏洞测试数据导入 | `/api/test-data-interactions` 只读与 retry |
| 19 | 部侧 -> 省侧 | 同上，`tstType=3` | 平台日志查询并导出 | `/api/test-data-interactions` 只读与 retry |
| 21 | 部侧 -> 省侧 | 同上，`tstType=5` | 系统漏洞查询并导出 | `/api/test-data-interactions` 只读与 retry |
| 22 | 部侧 -> 省侧 | 同上，`tstType=6` | 平台日志与系统漏洞组合导出 | `/api/test-data-interactions` 只读与 retry |
| 26 | 省侧 -> 部侧 | `dataType=1`, `dataSubType=202` | 任务与日志统计草稿、保存、上报 | `/api/miit-report/statistics` 资源族 |
| 27 | 省侧 -> 部侧 | `dataType=1`, `dataSubType=203` | 系统漏洞统计及条件文件上报 | `/api/miit-report/statistics` 资源族 |

协议约束：`orderID` 使用一级类型、二级类型和 19 位序列组成；接口 4 与对应接口 3 复用相同序列。通常省侧主动上报先上传文件再发送业务报文；测试数据交互是例外，允许先返回业务 ACK，文件在 8 小时内补达。接口 21/22 的文件类型按协议文件映射表采用系统漏洞文件 `svcType=12`，组合查询另含平台日志文件 `svcType=11`；文档示例中的冲突在验收报告中明示。

## Planned File Structure

- `vul/backend/app/core/constants.py`：集中定义本次协议枚举、状态和文件类型映射。
- `vul/backend/app/integrations/ministry_conn/handlers/system_work_order_handler.py`：接口 3 入站分发及兼容接口 4 回执处理。
- `vul/backend/app/services/work_order_service.py`、`work_order_crud.py`：系统漏洞工单持久化、关联、编辑和接口 4 上报。
- `vul/backend/app/integrations/ministry_conn/formatters/upload_formatters.py`、`vul/backend/app/integrations/ministry_conn/services/upload_service.py`、`vul/backend/app/services/task_crud.py`：接口 11/12 报文、文件、状态和任务 report。
- `vul/backend/app/services/test_data_interaction_service.py`：接口 17/18 文件导入、接口 19/21/22 持久任务领取/导出和重试。
- `vul/backend/app/services/data_transfer_service.py`、`file_services.py`：测试数据 ACK、持久化与文件完成钩子。
- `vul/backend/app/api/test_data_interaction.py`：测试数据交互列表、详情和 retry。
- `vul/backend/app/services/statistics_report_service.py`、`vul/backend/app/api/statistics_report.py`：接口 26/27 草稿、统计、编辑、文件先行和上报。
- `vul/backend/app/models/platform_extra.py`、`vul/backend/sql/vul.sql`：统计上报状态、请求/响应证据及兼容 DDL。
- `vul/backend/tests/test_additional_ministry_*.py`：后端单元/契约/持久化测试。
- `cheng-mock-suite/fixtures/protocol_ministry_platform/`、`mock_ministry/mocks/protocol_ministry_platform/contracts.py`：新增 11 个接口 mock 与字段校验。
- `cheng-acceptance-tests/tests/`、`tools/run_additional_ministry_system_matrix.py`：HTTP+PG 系统矩阵和证据采集。
- `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/`：review loop、正式证据、前后端接口文档和本地验收报告。

### Task 1: Protocol Constants And System Vulnerability Work Orders (Interfaces 3/4)

**Files:**
- Create: `vul/backend/app/integrations/ministry_conn/handlers/system_work_order_handler.py`
- Create: `vul/backend/tests/test_additional_ministry_workorders.py`
- Modify: `vul/backend/app/core/constants.py`
- Modify: `vul/backend/app/integrations/ministry_conn/handlers/registry.py`
- Modify: `vul/backend/app/services/work_order_service.py`
- Modify: `vul/backend/app/services/work_order_crud.py`
- Modify: `vul/backend/app/api/work_order.py`
- Modify: `vul/backend/app/schemas/miit/base.py`
- Modify: `vul/backend/app/schemas/work_order_crud.py`
- Modify: `vul/backend/app/schemas/sys_vulnerability.py`
- Modify: `vul/backend/app/models/vulnerability.py`
- Modify: `vul/backend/app/integrations/ministry_conn/models/envelope.py`
- Modify: `vul/backend/utils/mitt_sql/sys_vul.py`
- Modify: `vul/backend/sql/vul.sql`

- [x] **Step 1: Write failing contract and persistence tests**

```python
@pytest.mark.parametrize("request_subtype,response_subtype", [(31, 41), (32, 42), (33, 43), (34, 44)])
async def test_system_work_order_round_trip_keeps_sequence(
    session, request_subtype, response_subtype
):
    request_id = f"1-{request_subtype}-1234567890123456789"
    work_order = await receive_system_work_order(session, request_id)
    reported = await report_system_work_order(session, work_order.id)
    assert reported.order_id == f"1-{response_subtype}-1234567890123456789"
    assert work_order.sys_vulnerabilities
```

- [x] **Step 2: Run the focused tests and confirm the current route/lookup fails**

Run: `..\.venv\Scripts\python.exe -m pytest backend/tests/test_additional_ministry_workorders.py -q`

Expected: FAIL because subtypes 31/32/34 are unregistered and the response lookup compares the full request/response `orderID`.

- [x] **Step 3: Add centralized subtype mapping and dedicated handler**

```python
SYSTEM_WORK_ORDER_RESPONSE_SUBTYPE = {
    OrderSubType.SYS_VUL_DISPOSAL_REQUEST: OrderSubType.SYS_VUL_DISPOSAL_RESPONSE,
    OrderSubType.SYS_VUL_RECTIFICATION_REQUEST: OrderSubType.SYS_VUL_RECTIFICATION_RESPONSE,
    OrderSubType.SYS_VUL_VERIFICATION_REQUEST: OrderSubType.SYS_VUL_VERIFICATION_RESPONSE,
    OrderSubType.SYS_VUL_RECHECK_REQUEST: OrderSubType.SYS_VUL_RECHECK_RESPONSE,
}
```

Handler validates typed request bodies including Base64 ranges, `TimePerd` and protocol `-1` sentinels, persists one work order per `orderID`, and decodes the full `vulInfoRange` DSL through the existing ANTLR converter to associate every matching existing system vulnerability. Invalid Base64/DSL returns a parameter ACK without persisting a work order; it never creates an empty vulnerability placeholder. The report action derives the response subtype from the mapping, validates the numeric 19-digit sequence and emits Unix-second protocol timestamps.

- [x] **Step 4: Extend the existing work-order resource without adding a parallel frontend API**

```python
@router.post("/work-orders/{work_order_id}/report")
async def report_work_order(work_order_id: int, session: SessionDep):
    return await WorkOrderCrudService(session).report(work_order_id)
```

List/detail/update must include both existing product vulnerability subtypes and new system vulnerability subtypes; detail exposes associated system vulnerability IDs so the page can reuse the existing `/api/sys-vulnerabilities/{id}` edit API. `WorkOrderUpdate` includes typed interface 4 result/count/reason fields and rejects unknown input. Missing protocol instance snapshot fields are added to `SysVulnerability`, its create/update/detail schemas and idempotent SQL so a real persisted model, rather than a test-only dictionary, can produce the complete `InstVul`; `remedTime` is stored as duration value/unit instead of a datetime.

- [x] **Step 5: Run focused and shared routing tests**

Run: `..\.venv\Scripts\python.exe -m pytest backend/tests/test_additional_ministry_workorders.py backend/tests/test_ministry_response_payloads.py backend/tests/test_ministry_protocol_registration.py -q`

Expected: PASS with all four subtype pairs and unknown subtype protection retained.

### Task 2: Product Vulnerability And Password Dictionary Upload Tasks (Interfaces 11/12)

**Files:**
- Create: `vul/backend/tests/test_additional_ministry_upload_tasks.py`
- Modify: `vul/backend/app/integrations/ministry_conn/formatters/upload_formatters.py`
- Modify: `vul/backend/app/integrations/ministry_conn/services/upload_service.py`
- Modify: `vul/backend/app/services/task_crud.py`
- Modify: `vul/backend/app/api/task.py`

- [ ] **Step 1: Write failing formatter, sequencing and status tests**

```python
async def test_password_dictionary_report_uploads_file_before_business_request(service):
    result = await service.report_task(password_dictionary_task)
    assert service.events == ["upload_file:8", "send_business:105"]
    assert "dictLst" not in service.sent_payload
    assert service.sent_payload["fileInfoLst"]["fileInfo"][0]["svcType"] == 8
    assert result.status == TaskStatus.COMPLETED
```

The interface 11 test also asserts `tskReqParams` is present and an optional `svcType=6` file is uploaded first when configured.

- [ ] **Step 2: Run the focused tests and confirm current payload/status failures**

Run: `..\.venv\Scripts\python.exe -m pytest backend/tests/test_additional_ministry_upload_tasks.py -q`

Expected: FAIL because interface 11 omits required task parameters, interface 12 sends inline dictionary rows, async status updates are not awaited, and success is not recorded as completed.

- [ ] **Step 3: Build typed interface 11/12 payloads and await every persistence update**

```python
body = PasswordDictUploadTaskRequest(
    tskReqParams=TskReqParams(**task_params),
    data=FileInfoList(
        numFiles=1,
        numTgzs=1,
        fileInfoLst=[FileInfo(svcType=SvcType.PASSWORD_DICTIONARY, **file_info)],
    ),
)
```

接口 12 在运行时把关联口令字典转换为协议要求的 JSON 文件，再使用现有文件上传服务先于业务请求上传；不得原样上传本地 txt，也不得发送内联 `dictLst`。任务使用已有 `task.order_id`，上传文件和业务报文共享同一 19 位序列；仅在部侧业务响应成功后更新任务和关联实体状态，失败时保留可重试状态及响应证据。

- [ ] **Step 4: Reuse `POST /api/tasks/{id}/report` for subtypes 104/105**

```python
REPORTERS = {
    OrderSubType.PRODUCT_VUL_UPLOAD: upload_service.upload_product_vulnerabilities,
    OrderSubType.PASSWORD_DICT_UPLOAD: upload_service.upload_password_dictionary,
}
```

Existing direct upload routes remain backward compatible, while list/detail/update/report is the documented frontend path.

- [ ] **Step 5: Run focused task and upload regression tests**

Run: `..\.venv\Scripts\python.exe -m pytest backend/tests/test_additional_ministry_upload_tasks.py backend/tests/test_ministry_audit_replay.py -q`

Expected: PASS; interface 11/12 report results contain the sent request, received response and final task status.

### Task 3: Delayed Test-Data Imports (Interfaces 17/18)

**Files:**
- Create: `vul/backend/app/services/test_data_interaction_service.py`
- Create: `vul/backend/app/api/test_data_interaction.py`
- Create: `vul/backend/tests/test_additional_ministry_test_data.py`
- Modify: `vul/backend/app/services/data_transfer_service.py`
- Modify: `vul/backend/app/integrations/ministry_conn/services/file_services.py`
- Modify: `vul/backend/app/models/platform_extra.py`
- Modify: `vul/backend/app/api/router.py`
- Modify: `vul/backend/sql/vul.sql`

- [ ] **Step 1: Write failing ACK-before-file, import and retry tests**

```python
async def test_warning_asset_request_acknowledges_before_file_and_finishes_after_file(session):
    interaction = await receive_test_data_request(session, tst_type=1, file_id="asset-file")
    assert interaction.status == TestDataStatus.PENDING
    await complete_test_file(session, "asset-file", [{"id": "asset-001", "ip": "10.0.0.1"}])
    assert await warning_asset_exists(session, "asset-001")
    assert await interaction_status(session, interaction.id) == TestDataStatus.COMPLETED
```

The interface 18 test imports system vulnerabilities by `vulInfoID`; malformed JSON marks only the interaction failed while the durable file transfer remains completed, and retry succeeds after valid data is available.

- [ ] **Step 2: Run the focused tests and confirm current premature-file requirement fails**

Run: `..\.venv\Scripts\python.exe -m pytest backend/tests/test_additional_ministry_test_data.py -k "warning_asset or vpt or retry" -q`

Expected: FAIL because the current handler requires a completed file before ACK and has no post-file business import.

- [ ] **Step 3: Persist pending interactions immediately and add idempotent importers**

```python
async def receive_import_request(self, request: TestDataInteractionRequest) -> TestDataInteraction:
    interaction = await self.upsert_pending(request)
    if await self.file_is_complete(interaction.file_id):
        await self.enqueue(interaction.id)
    return interaction
```

`TestDataInteraction` 使用数据库任务状态 `0=PENDING, 1=COMPLETED, 2=FAILED, 3=RUNNING`，并增加 `attempt_count/lease_until/next_retry_time/last_error/update_time`。worker 通过 `FOR UPDATE SKIP LOCKED` 和租约领取任务，应用启动时扫描 pending/过期 running，文件完成和 retry 仅负责唤醒 worker，因此 ACK 后进程重启不会丢任务。JSON reader accepts normal JSON and the protocol file's supported count prefix. Interface 17 upserts `WarningAsset` by protocol asset ID; interface 18 upserts `SysVulnerability` by `vulInfoID`. Repeated request, repeated chunk completion and repeated retry must not duplicate rows.

- [ ] **Step 4: Invoke the business completion hook only after file transaction commit**

```python
await file_service.commit_completed_transfer(record)
test_data_worker.wake_for_file(record.order_id, record.file_id)
```

The hook runs only after durable file-transfer commit and does not execute the import inside the file HTTP transaction. Worker errors are recorded on the interaction and preserve successful file receipt semantics.

- [ ] **Step 5: Expose list/detail/retry APIs and run tests**

Run: `..\.venv\Scripts\python.exe -m pytest backend/tests/test_additional_ministry_test_data.py -k "warning_asset or vpt or retry" -q`

Expected: PASS; immutable ministry request fields are not editable through the frontend API.

### Task 4: Test-Data Query Export (Interfaces 19/21/22)

**Files:**
- Modify: `vul/backend/app/services/test_data_interaction_service.py`
- Modify: `vul/backend/app/services/data_transfer_service.py`
- Modify: `vul/backend/tests/test_additional_ministry_test_data.py`

- [ ] **Step 1: Write failing immediate-ACK and background-export tests**

```python
@pytest.mark.parametrize("tst_type,svc_types", [(3, [11]), (5, [12]), (6, [11, 12])])
async def test_query_ack_then_exports_expected_files(service, tst_type, svc_types):
    response = await service.receive_query(tst_type)
    assert response["code"] == 200
    await service.wait_for_background_jobs()
    assert service.uploaded_svc_types == svc_types
```

- [ ] **Step 2: Run and confirm the existing explicit unavailable response fails**

Run: `..\.venv\Scripts\python.exe -m pytest backend/tests/test_additional_ministry_test_data.py -k "query or export" -q`

Expected: FAIL with the current `test data query export is unavailable` response.

- [ ] **Step 3: Implement bounded background export and evidence state**

```python
TEST_QUERY_FILE_TYPES = {
    TestType.PLATFORM_LOG_QUERY: (SvcType.PLATFORM_LOG,),
    TestType.SYSTEM_VUL_QUERY: (SvcType.SYSTEM_VULNERABILITY,),
    TestType.COMBINED_QUERY: (SvcType.PLATFORM_LOG, SvcType.SYSTEM_VULNERABILITY),
}
```

After request persistence commits, wake the database-backed worker; never make the in-memory task the sole source of truth. Reuse existing platform-log serialization, serialize current system vulnerabilities using protocol field names, create deterministic file IDs from `(order_id, svcType)`, compress/upload each file, and atomically record completed or failed state plus request/response evidence. Retry only changes failed/expired work back to pending, and the worker guarantees at-least-once processing with idempotent database keys and deterministic upload IDs.

- [ ] **Step 4: Run all test-data tests including interface 20 regression**

Run: `..\.venv\Scripts\python.exe -m pytest backend/tests/test_additional_ministry_test_data.py backend/tests/test_ministry_data_subtype_routes.py -q`

Expected: PASS for 17/18/19/21/22 and unchanged interface 20 route behavior.

### Task 5: Editable Statistics And Outbound Reports (Interfaces 26/27)

**Files:**
- Create: `vul/backend/app/api/statistics_report.py`
- Create: `vul/backend/app/schemas/statistics_report.py`
- Create: `vul/backend/tests/test_additional_ministry_statistics.py`
- Modify: `vul/backend/app/services/statistics_report_service.py`
- Modify: `vul/backend/app/schemas/miit/base.py`
- Modify: `vul/backend/app/models/platform_extra.py`
- Modify: `vul/backend/app/api/router.py`
- Modify: `vul/backend/sql/vul.sql`

- [ ] **Step 1: Write failing CRUD, aggregation, file-ordering and prerequisite tests**

```python
async def test_interface_27_uploads_missing_product_vul_and_file_before_statistics(service):
    result = await service.report_statistics(interface_no=27, record_id=1)
    assert service.events == ["interface11", "upload_file:12", "send_business:203"]
    assert result.status == ReportStatus.COMPLETED
```

Interface 26 asserts `staReqParams.tasStaObj` and task/log counts for the selected period. CRUD tests assert create/list/detail/update/report for only interface numbers 26 and 27 and preserve request/response evidence.

- [ ] **Step 2: Run focused tests and confirm outbound/report API is absent**

Run: `..\.venv\Scripts\python.exe -m pytest backend/tests/test_additional_ministry_statistics.py -q`

Expected: FAIL because current code only receives 202/203 and has no editable outbound resource.

- [ ] **Step 3: Add compatible model fields and idempotent SQL**

```sql
ALTER TABLE IF EXISTS tas_statistics
  ADD COLUMN IF NOT EXISTS ctx_code SMALLINT NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS status VARCHAR(32) NOT NULL DEFAULT 'received',
  ADD COLUMN IF NOT EXISTS status_code INTEGER,
  ADD COLUMN IF NOT EXISTS status_text TEXT,
  ADD COLUMN IF NOT EXISTS request_payload JSONB,
  ADD COLUMN IF NOT EXISTS response_payload JSONB,
  ADD COLUMN IF NOT EXISTS report_time TIMESTAMP WITHOUT TIME ZONE,
  ADD COLUMN IF NOT EXISTS update_time TIMESTAMP WITHOUT TIME ZONE;
ALTER TABLE IF EXISTS sys_vul_statistics
  ADD COLUMN IF NOT EXISTS ctx_code SMALLINT NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS status VARCHAR(32) NOT NULL DEFAULT 'received',
  ADD COLUMN IF NOT EXISTS status_code INTEGER,
  ADD COLUMN IF NOT EXISTS status_text TEXT,
  ADD COLUMN IF NOT EXISTS request_payload JSONB,
  ADD COLUMN IF NOT EXISTS response_payload JSONB,
  ADD COLUMN IF NOT EXISTS report_time TIMESTAMP WITHOUT TIME ZONE,
  ADD COLUMN IF NOT EXISTS update_time TIMESTAMP WITHOUT TIME ZONE;
CREATE INDEX IF NOT EXISTS idx_tas_statistics_status ON tas_statistics(status);
CREATE INDEX IF NOT EXISTS idx_sys_vul_statistics_status ON sys_vul_statistics(status);
```

`status` 的数据库默认值为 `received`，保持既有 202/203 入站记录语义；前端创建的出站记录显式写 `draft`，资源列表不把 received 记录误当草稿。Also persist `ctx_code`, `status_code`, `status_text`, `report_time` and `update_time`; indexes use `IF NOT EXISTS`. Database timestamps follow the project convention: Beijing wall-clock values in `timestamp without time zone` columns. `StaReqParams` 的计数字段允许协议未知值 `-1`，真实统计值 0 不得转换为 -1。

- [ ] **Step 4: Implement one generic frontend statistics resource and outbound protocol services**

```text
POST /api/miit-report/statistics/{interface_no}
GET  /api/miit-report/statistics?interface_no=26|27
GET  /api/miit-report/statistics/{interface_no}/{id}
PUT  /api/miit-report/statistics/{interface_no}/{id}
POST /api/miit-report/statistics/{interface_no}/{id}/report
```

Interface 26 aggregates task and ledger-log counts and sends `dataType=1/dataSubType=202`. Interface 27 aggregates system vulnerabilities, assets, product vulnerabilities and password dictionaries and sends `dataType=1/dataSubType=203`; only protocol context scenarios 2/5/6 upload `svcType=12` before the business request. Product vulnerabilities whose `vul_id` does not match the ministry unified-ID format are sent through interface 11 first with the same persisted 19-digit sequence; the interface 11 response does not authorize rewriting the local `vul_id`.

- [ ] **Step 5: Run statistics tests and SQL syntax checks**

Run: `..\.venv\Scripts\python.exe -m pytest backend/tests/test_additional_ministry_statistics.py -q`

Expected: PASS for draft/edit/report, aggregation, prerequisite upload, file ordering and failure evidence.

### Task 6: Ministry Mock Contracts And Fixtures

**Files:**
- Create/Modify: `cheng-mock-suite/fixtures/protocol_ministry_platform/*.json`
- Modify: `cheng-mock-suite/fixtures/protocol_ministry_platform/manifest.json`
- Modify: `cheng-mock-suite/mock_ministry/mocks/protocol_ministry_platform/contracts.py`
- Create: `cheng-mock-suite/tests/test_additional_ministry_interfaces.py`

- [ ] **Step 1: Write failing direction and field-validation tests**

```python
@pytest.mark.parametrize("subtype", [41, 42, 43, 44, 104, 105, 202, 203])
def test_outbound_contracts_have_business_validators(subtype):
    validator = outbound_validator_for(subtype)
    assert validator is not None
```

Also assert inbound fixtures exist for 31..34 and `tstType=1,2,3,5,6`, and that 26/27 are classified outbound rather than current-feature inbound ACK cases.

- [ ] **Step 2: Run mock tests and confirm missing/incorrect classifications fail**

Run: `..\.venv\Scripts\python.exe -m pytest tests/test_additional_ministry_interfaces.py -q`

Expected: FAIL for missing subtype validators and direction metadata.

- [ ] **Step 3: Add deterministic fixtures and validate protocol fields**

Fixtures use unique 19-digit sequences, explicit expected ACK/response, file metadata and expected file ordering. Validators check mandatory nested objects (`tskReqParams`, `staReqParams.tasStaObj`, `fileInfoLst`) rather than only recognizing a subtype.

- [ ] **Step 4: Run focused and full mock suites**

Run: `..\.venv\Scripts\python.exe -m pytest tests/test_additional_ministry_interfaces.py tests -q`

Expected: PASS with no regression in interfaces already covered by the shared gateway.

### Task 7: Acceptance And Real HTTP + PostgreSQL System Matrix

**Files:**
- Create: `cheng-acceptance-tests/tests/scenario/ministry/test_additional_ministry_system_matrix.py`
- Create: `cheng-acceptance-tests/tools/run_additional_ministry_system_matrix.py`
- Modify: `cheng-acceptance-tests/tests/common/ministry/cases.py`
- Modify: `cheng-acceptance-tests/config/envs/local-feature.yaml`

- [ ] **Step 1: Add failing contract cases for all 11 interfaces**

```python
ADDITIONAL_INTERFACE_CASES = (
    interface_3_cases,
    interface_4_cases,
    interface_11_case,
    interface_12_case,
    interface_17_case,
    interface_18_case,
    interface_19_case,
    interface_21_case,
    interface_22_case,
    interface_26_case,
    interface_27_case,
)
```

Each case records the plaintext business input, encrypted HTTP request, observed response, database query and resulting rows; file cases also record upload order and resulting file/interaction state.

- [ ] **Step 2: Run contract collection and confirm absent cases fail**

Run: `..\.venv\Scripts\python.exe -m pytest tests/blackbox/ministry tests/scenario/ministry/test_additional_ministry_system_matrix.py --collect-only -q`

Expected: collection exposes every required interface and fails until the runner/cases are implemented.

- [ ] **Step 3: Implement the system runner using the long-lived shared venv**

```python
env.update(
    CHENG_ACCEPT_RUN_INTEGRATION="1",
    CHENG_ACCEPT_RUN_PG="1",
    CHENG_ACCEPT_SUITE="additional-ministry-system-matrix",
)
```

The runner starts the real backend against `vul/backend/.env.dev.local`, starts the ministry mock, waits for health checks, runs the selected pytest nodes, and always terminates child processes. It does not modify production configuration files.

- [ ] **Step 4: Run the real system matrix against local PostgreSQL**

Run: `..\.venv\Scripts\python.exe tools/run_additional_ministry_system_matrix.py`

Expected: PASS for all 11 interfaces, evidence rows visible in local PostgreSQL, and no skipped integration/PG cases.

- [ ] **Step 5: Run broad backend, mock and acceptance regression suites**

Run from `vul`: `..\.venv\Scripts\python.exe -m pytest backend/tests -q`

Run from `cheng-mock-suite`: `..\.venv\Scripts\python.exe -m pytest tests -q`

Run from `cheng-acceptance-tests`: `..\.venv\Scripts\python.exe -m pytest tests -q`

Expected: zero failures; externally gated cases may skip only in the broad default run, while the explicit system matrix has both gates enabled and no gate skips.

### Task 8: Review Loop, Formal Verification And Delivery Documents

**Files:**
- Create/Append: `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/REVIEW_LOOP.md`
- Create/Update: `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/EVIDENCE.md`
- Create: `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/local-mock-interface-report/additional-ministry-interfaces/REPORT.md`
- Create: `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/local-mock-interface-report/additional-ministry-interfaces/FRONTEND_INTEGRATION_GUIDE.md`
- Create: `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/local-mock-interface-report/additional-ministry-interfaces/run-results.md`
- Create: `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/local-mock-interface-report/additional-ministry-interfaces/requests/*.json`
- Create: `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/local-mock-interface-report/additional-ministry-interfaces/responses/*.json`
- Append: `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/manual-review-notes.md`

- [ ] **Step 1: Run the feature-review-loop with exactly three read-only reviewers per round**

Reviewer A checks protocol direction, ordering, field semantics and acceptance coverage. Reviewer B checks idempotency, transaction boundaries, delayed file arrival, retries, background tasks and persistence. Reviewer C checks security, operations, logging/replay evidence, failures and data safety. Main-agent adjudication and every fix/test command are appended to `REVIEW_LOOP.md`.

- [ ] **Step 2: Repeat review rounds until the stop condition is met**

Stop only when the latest documented round has no unresolved current-feature P0/P1/P2 and no severe out-of-scope issue awaiting a decision. P3 findings are recorded and do not independently prolong the loop.

- [ ] **Step 3: Generate frontend and operations deliverables**

`FRONTEND_INTEGRATION_GUIDE.md` starts with one linked URL table, marks existing unchanged/existing modified/new routes, and then gives complete request/query/path parameter tables with required/optional labels and complete response examples for every route. `REPORT.md` has a compact summary linked to one detailed section per mock/system case and distinguishes local evidence from ministry production joint testing.

- [ ] **Step 4: Run fresh formal verification and write PASS/FAIL evidence**

Record exact Python executables, commands, exit codes, test counts, service URLs, database identity, request/response file links and reviewer verdicts in `EVIDENCE.md` and `run-results.md`. A PASS requires backend, mock, acceptance and explicit HTTP+PG system matrix evidence.

- [ ] **Step 5: Verify authored documents and repository hygiene**

Run link checks and scan authored code/docs for unresolved markers, Unicode escapes, `.format(`, `%s` logging, protocol magic numbers, cache files and accidental `.env.dev` changes. Do not generate a ZIP; the project owner packages deliverables manually.

## Final Acceptance Checklist

- [ ] Interfaces 3/17/18/19/21/22 accept current V2.2 protocol requests through the unified gateway and persist an auditable business state.
- [ ] Interfaces 4/11/12/26/27 are sent in the correct direction with correct subtype, 19-digit correlation, mandatory fields and file-before-business ordering where required.
- [ ] Interface 17/18 ACK-before-file, delayed file completion and retry are idempotent; interface 19/21/22 ACK-before-background-export is observable and retryable.
- [ ] Existing `/api/work-orders` and `/api/tasks` resources are reused; only test-data interaction and statistics resource families are added.
- [ ] Mock validators inspect required business fields, and acceptance captures raw input, response and PostgreSQL effects for every scoped interface.
- [ ] Interface 20 and previously delivered interface families pass shared-route regressions without being described as new delivery scope.
- [ ] Review loop meets its stop condition, formal verification is PASS, docs contain working local links, and production `.env.dev` remains unchanged.
