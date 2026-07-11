# 部委接口前端业务 API Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 在不让前端接触部委加密协议入口的前提下，以复用现有业务 API 为主，补齐接口5/6、7/8、15、24、29、30、31、32的页面读取、保存和上报最小闭环。

**Architecture:** 浏览器继续通过 Axios 调用 `/api/*` 普通业务接口；后端业务 service 负责读取数据库、保存页面字段，并在 `report` 动作中组装部委协议模型后调用 `client2.upload()`。工单与任务保留各自资源模型，设备管理继续复用现有 `/miit-report/device-management/*` 路由，不新增平行 CRUD。

**Tech Stack:** FastAPI、SQLModel/SQLAlchemy async、Pydantic v2、PostgreSQL、pytest/pytest-asyncio、现有 SM2/SM4 部委客户端。

---

## Scope

新增 URL 仅限：

```text
GET  /api/work-orders
GET  /api/work-orders/{id}
PUT  /api/work-orders/{id}
POST /api/work-orders/{id}/report
POST /api/tasks/{id}/report
GET  /api/miit-report/device-management/platform-logs
POST /api/miit-report/device-management/platform-logs/report
```

复用现有 URL：接口7任务查询/保存、接口15策略、接口24设备查询、接口29事件、接口30状态、接口32文件。前端代码、协议兼容直连接口和 `/api/ministry/receive` URL 不在本轮修改范围。

## File Map

- Create `backend/app/schemas/work_order_crud.py`: 工单列表、详情、保存和上报的业务 DTO。
- Create `backend/app/services/work_order_crud.py`: 工单查询、关联漏洞保存、接口6协议组装和出站。
- Modify `backend/app/api/work_order.py`: 保留四个协议入口，新增四个 `/work-orders` 业务路由。
- Modify `backend/app/models/work_order.py`: 把已有工单关联模型注册为 SQLModel table，复用现有 SQL 表。
- Modify `backend/app/schemas/task_crud.py`: 明确接口101可保存的回传字段。
- Modify `backend/app/services/task_crud.py`: 组装接口8并出站，成功后保存响应和上报状态。
- Modify `backend/app/api/task.py`: 新增一个任务 `report` 动作。
- Create `backend/app/schemas/device_management/platform_log.py`: 平台日志查询和批量上报 DTO。
- Create `backend/app/services/platform_log_report_service.py`: 日志分页、内容序列化和接口31出站。
- Modify `backend/app/api/miit_report_device_management_api.py`: 挂载平台日志两个业务路由，并修正现有事件/文件上报状态证据。
- Modify `backend/app/services/data_transfer_service.py`: 接口15入站结果同步到现有策略读取数据源。
- Modify `backend/app/integrations/ministry_conn/client2.py`: 文件分片允许调用方指定 `file_id`，保证306元数据和文件通道关联一致。
- Create `backend/tests/test_frontend_ministry_business_api.py`: 七个新增 URL 和复用接口内部行为的合同/业务测试。
- Modify `backend/tests/test_zheng_protocol_business_minimum.py`: 接口15、29、32回归断言。
- Create `_hub/plans/zheng-protocol-interfaces-5-8-15-24-29-32/verify/frontend-business-api/URL_REQUEST_RESPONSE.md`: 第一轮交付件。

### Task 1: Work-order read and save APIs

- [ ] **Step 1: Write failing route/service tests**

在 `backend/tests/test_frontend_ministry_business_api.py` 建立异步测试，断言：

```python
assert (await client.get("/api/work-orders")).status_code == 200
assert (await client.get(f"/api/work-orders/{work_order.id}")).json()["data"]["order_id"] == work_order.order_id
assert (await client.put(f"/api/work-orders/{work_order.id}", json={
    "handler_user_id": "42",
    "handle_result": 0,
    "order_desc": "verified locally",
    "product_vul_ids": [product_vul.id],
})).json()["code"] == 200
```

- [ ] **Step 2: Run RED**

Run from `backend`:

```powershell
& '..\..\.venv\Scripts\python.exe' -m pytest tests/test_frontend_ministry_business_api.py -k work_order -q
```

Expected: 404 because `/api/work-orders` does not exist.

- [ ] **Step 3: Add DTO, service and routes**

Implement list filters `order_id/order_sub_type/priority/status/handle_method/dispatch_time_start/dispatch_time_end/page/page_size`; detail returns `product_vulnerabilities`; PUT replaces `work_order_product_vul` associations in one transaction and updates only explicitly provided disposal fields.

- [ ] **Step 4: Run GREEN**

Run the Step 2 command. Expected: all selected tests pass.

### Task 2: Interface 6 report action

- [ ] **Step 1: Write failing report tests**

Patch `app.services.work_order_crud.upload`, invoke `POST /api/work-orders/{id}/report`, and assert the outbound object is `ProductVulVerifyWorkOrderReplyRequest`, subtype `21/22` matches request subtype `11/12`, `vulIdLst` comes from associated product vulnerabilities, and success updates `status/report_time/response_payload`.

- [ ] **Step 2: Run RED**

```powershell
& '..\..\.venv\Scripts\python.exe' -m pytest tests/test_frontend_ministry_business_api.py -k work_order_report -q
```

Expected: 404 for missing report route.

- [ ] **Step 3: Implement report service**

Reject missing work order, unsupported subtype, empty handler identity, and duplicate completed report with explicit `DataResponse` errors. Call `client2.upload()` only after protocol DTO validation; commit local completed state only when `ResponseBody.is_success()` is true.

- [ ] **Step 4: Run GREEN**

Run the Step 2 command. Expected: report success and failure tests pass.

### Task 3: Reuse Task APIs and add interface 8 report

- [ ] **Step 1: Write failing task report tests**

Create a `Task(order_sub_type="101")`, save callback fields through existing PUT, invoke `POST /api/tasks/{id}/report`, and assert `ProductVulWarningTaskReplyRequest` contains `tskRspParams` and `vulInfoLst` from the same task.

- [ ] **Step 2: Run RED**

```powershell
& '..\..\.venv\Scripts\python.exe' -m pytest tests/test_frontend_ministry_business_api.py -k warning_task -q
```

Expected: 404 for missing task report route.

- [ ] **Step 3: Implement minimal task report action**

Reuse `TaskCrudService`; do not create another task resource. Validate subtype `101`, required callback counts/lists, and update `response_payload/status/report_time` only after upstream success.

- [ ] **Step 4: Run GREEN**

Run the Step 2 command. Expected: task PUT and report tests pass.

### Task 4: Reuse policy, event and file APIs

- [ ] **Step 1: Write failing regression tests**

Assert interface15 inbound writes the existing `sync_policy_{perd_type}` key read by GET `/policy`; event POST stores generated `order_id/report_time` only after successful upload; file report sends 306 metadata with the same `file_id` used by the following file chunks.

- [ ] **Step 2: Run RED**

```powershell
& '..\..\.venv\Scripts\python.exe' -m pytest tests/test_frontend_ministry_business_api.py -k "policy or platform_event or report_file" -q
```

Expected: current storage/metadata assertions fail.

- [ ] **Step 3: Modify internals without adding URLs**

Upsert the existing policy key/value record during successful interface15 handling; persist event evidence after upload success; add optional `file_id` to `compress_and_upload()` and send validated `PlatformFileUploadRequest` metadata before file chunks.

- [ ] **Step 4: Run GREEN and focused legacy tests**

```powershell
& '..\..\.venv\Scripts\python.exe' -m pytest tests/test_frontend_ministry_business_api.py tests/test_zheng_protocol_business_minimum.py -q
```

Expected: all selected tests pass.

### Task 5: Platform-log read and report APIs

- [ ] **Step 1: Write failing list/report tests**

Create immutable `LedgerLog` rows, assert paged GET filters by `log_id/order_id/log_type/time range`, then POST `{"log_ids": [1, 2], "log_req_note": "manual report"}` and verify one `PlatformLogReportRequest` containing both logs.

- [ ] **Step 2: Run RED**

```powershell
& '..\..\.venv\Scripts\python.exe' -m pytest tests/test_frontend_ministry_business_api.py -k platform_log -q
```

Expected: 404 because platform-log business routes do not exist.

- [ ] **Step 3: Implement immutable log APIs**

GET returns full row data needed by the existing detail dialog; POST accepts 1-100 local IDs, preserves stored hashes, serializes subtype content as protocol JSON text, calls `client2.upload()`, and never exposes PUT/DELETE for ledger logs.

- [ ] **Step 4: Run GREEN**

Run the Step 2 command. Expected: list, validation, success and upstream-failure tests pass.

### Task 6: Review and first-round delivery

- [ ] **Step 1: Run conventions scan**

```powershell
git diff --check
rg -n '\\u[0-9A-Fa-f]{4}|\.format\(|%[sd]' backend/app backend/tests
```

Review protocol numbers, comments, response codes, transaction boundaries and retry behavior against `cheng-backend-conventions`.

- [ ] **Step 2: Run focused tests and route inventory**

```powershell
& '..\..\.venv\Scripts\python.exe' -m pytest tests/test_frontend_ministry_business_api.py tests/test_zheng_protocol_business_minimum.py -q
```

Export FastAPI OpenAPI entries for all URLs in Scope and compare method/path/request schema/response schema with the plan.

- [ ] **Step 3: Write delivery document**

Create `verify/frontend-business-api/URL_REQUEST_RESPONSE.md` with one chapter per URL: status (`新增/已有复用/已有内部修改`), purpose, request example, success response, validation failure response, associated ministry interface and database evidence.

- [ ] **Step 4: Record manual review**

Append the review conclusion and unresolved findings, if any, to `manual-review-notes.md`. No TODO or deferred correctness item may remain in production changes.

## Stop Point

本轮在 URL/request/response 交付件生成并完成一次代码 review 后停止。更复杂的多轮 review、完整 mock/acceptance、外部 PostgreSQL 和部侧模拟联调，等待用户审阅交付件后再启动。
