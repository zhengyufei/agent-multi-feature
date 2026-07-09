# Device Management Local Service Frontend Acceptance Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 把 `zheng-device-management` 从本地 mock/contract 验证推进到真实启动 Python 服务后的前端接口联调验收，并把场景固化进 `cheng-acceptance-tests`。

**Architecture:** 先用 acceptance 工具准备本地 PostgreSQL schema 和可审计种子数据，再启动 `vul/backend` 的 FastAPI 服务并通过真实 HTTP 请求覆盖设备管理接口。后端单测继续验证实现细节，acceptance-tests 负责跨进程、带 JWT、带 PG 的前端联调证据，交付件记录两条线的结果和边界。

**Tech Stack:** FastAPI, SQLModel/SQLAlchemy, PostgreSQL, pytest, requests, PowerShell, conda `vul-backend-py311`。

---

## Scope And Constraints

- Feature id: `zheng-device-management`
- Backend worktree: `D:\work\multi-feature_cheng\features\zheng-device-management\vul\backend`
- Acceptance worktree: `D:\work\multi-feature_cheng\features\zheng-device-management\cheng-acceptance-tests`
- Report package: `D:\work\multi-feature_cheng\_hub\plans\zheng-device-management\verify\local-mock-interface-report`
- Local PG target for this run: `127.0.0.1:5432/dev_test_vul`, user/password `postgres/postgres`
- Backend local env file: `D:\work\multi-feature_cheng\features\zheng-device-management\vul\backend\app\tests\.env.local`
- Live backend URL for frontend simulation: `http://127.0.0.1:8000`
- Backend full pytest may drop SQLModel tables at session end, so DB preparation must run after backend tests and before live service acceptance.
- Real positive OSS upload depends on external/local OSS service behavior and is not required for this feature gate; live tests must still cover upload parameter validation and file record list/report/delete paths with controlled DB prerequisites.

## File Structure

- Create: `D:\work\multi-feature_cheng\features\zheng-device-management\cheng-acceptance-tests\tools\prepare_device_management_local_pg.py`
  - Loads local backend DB settings.
  - Applies SQLModel `create_all`.
  - Ensures `ministry_message_audit.uk_mma_order`.
  - Ensures `file_transfer_record.uk_file_chunk(order_id,file_id,file_chunk_id)`.
  - Seeds a replay audit row required by `tests/whitebox/ministry/test_pg_placeholders.py`.
- Create: `D:\work\multi-feature_cheng\features\zheng-device-management\cheng-acceptance-tests\tests\common\device_management\__init__.py`
  - Package marker for shared device-management acceptance helpers.
- Create: `D:\work\multi-feature_cheng\features\zheng-device-management\cheng-acceptance-tests\tests\common\device_management\live_api.py`
  - Builds local JWT bearer tokens without importing backend code.
  - Provides request payload builders and DB seed helpers for live API tests.
- Create: `D:\work\multi-feature_cheng\features\zheng-device-management\cheng-acceptance-tests\tests\blackbox\device_management\__init__.py`
  - Package marker for live frontend blackbox acceptance tests.
- Create: `D:\work\multi-feature_cheng\features\zheng-device-management\cheng-acceptance-tests\tests\blackbox\device_management\test_live_frontend_api.py`
  - HTTP tests against `http://127.0.0.1:8000/api/miit-report/device-management/...`.
- Modify: `D:\work\multi-feature_cheng\features\zheng-device-management\cheng-acceptance-tests\framework\clients\http.py`
  - Add `delete()` convenience method if the new live tests need it.
- Modify: `D:\work\multi-feature_cheng\_hub\plans\zheng-device-management\verify\local-mock-interface-report\run-results.md`
  - Add DB preparation, PG-enabled acceptance, backend full test, service startup, and live HTTP acceptance outputs.
- Modify: `D:\work\multi-feature_cheng\_hub\plans\zheng-device-management\verify\local-mock-interface-report\REPORT.md`
  - Add local-service frontend acceptance as a first-class verification line.
- Modify: `D:\work\multi-feature_cheng\_hub\plans\zheng-device-management\verify\EVIDENCE.md`
  - Add final evidence summary and remaining boundaries.

---

### Task 1: Write DB Preparation Tool

**Files:**
- Create: `features/zheng-device-management/cheng-acceptance-tests/tools/prepare_device_management_local_pg.py`
- Test: `features/zheng-device-management/cheng-acceptance-tests/tests/whitebox/ministry/test_pg_placeholders.py`

- [x] **Step 1: Write the tool**

Create a Python script that:

```python
def main() -> int:
    backend_root = acceptance_root.parent / "vul" / "backend"
    env_file = backend_root / "app" / "tests" / ".env.local"
    set ENV_FILE, DB_HOST, DB_PORT, DB_USER, DB_PASSWORD, DB_NAME before importing app.config
    import app.models so SQLModel metadata contains all backend models
    SQLModel.metadata.create_all(bind=sync_engine)
    ensure ministry_message_audit has uk_mma_order(order_id)
    ensure file_transfer_record has uk_file_chunk(order_id, file_id, file_chunk_id)
    insert or update order_id='acceptance-pg-replay-seed' with replay_count >= 1
    print a JSON summary with table and constraint results
```

- [x] **Step 2: Run PG placeholder tests before preparation and record the failure**

Run from `features/zheng-device-management/cheng-acceptance-tests`:

```powershell
$env:CHENG_ACCEPT_RUN_PG='1'
$env:CHENG_ACCEPT_PGHOST='127.0.0.1'
$env:CHENG_ACCEPT_PGPORT='5432'
$env:CHENG_ACCEPT_PGUSER='postgres'
$env:CHENG_ACCEPT_PGPASSWORD='postgres'
$env:CHENG_ACCEPT_PGDATABASE='dev_test_vul'
& 'D:\Programs\Miniconda3\condabin\conda.bat' run --no-capture-output -n vul-backend-py311 python -m pytest tests\whitebox\ministry\test_pg_placeholders.py -q
```

Expected red result when the local DB has not been prepared: failure showing missing `uk_mma_order` or `uk_file_chunk`.

- [x] **Step 3: Run the preparation tool**

Run:

```powershell
$env:CHENG_ACCEPT_PGHOST='127.0.0.1'
$env:CHENG_ACCEPT_PGPORT='5432'
$env:CHENG_ACCEPT_PGUSER='postgres'
$env:CHENG_ACCEPT_PGPASSWORD='postgres'
$env:CHENG_ACCEPT_PGDATABASE='dev_test_vul'
& 'D:\Programs\Miniconda3\condabin\conda.bat' run --no-capture-output -n vul-backend-py311 python tools\prepare_device_management_local_pg.py
```

Expected output includes JSON with `"uk_mma_order": ["order_id"]` and `"uk_file_chunk": ["order_id", "file_id", "file_chunk_id"]`.

- [x] **Step 4: Re-run PG placeholder tests**

Run the same pytest command from Step 2.

Expected green result: `2 passed`.

---

### Task 2: Add Live Frontend API Acceptance Tests

**Files:**
- Create: `features/zheng-device-management/cheng-acceptance-tests/tests/common/device_management/__init__.py`
- Create: `features/zheng-device-management/cheng-acceptance-tests/tests/common/device_management/live_api.py`
- Create: `features/zheng-device-management/cheng-acceptance-tests/tests/blackbox/device_management/__init__.py`
- Create: `features/zheng-device-management/cheng-acceptance-tests/tests/blackbox/device_management/test_live_frontend_api.py`
- Modify if useful: `features/zheng-device-management/cheng-acceptance-tests/framework/clients/http.py`

- [x] **Step 1: Write live API helper**

The helper must provide:

```python
def auth_headers() -> dict[str, str]:
    return {"Authorization": f"Bearer {make_jwt_token()}"}

def device_info_payload(run_id: str) -> dict:
    return {"basic_info": {...}, "device_info": {...}, "is_register": 1}

def policy_payload() -> dict:
    return {"perd_type": 1, "syc_perd": 24, "syc_num": 1000, "rept_perd": 12, "rept_num": 500}

def monitor_payload(run_id: str) -> dict:
    return {"monitor_data": {...}, "interface_flows": [...]}

def platform_event_payload(run_id: str) -> dict:
    return {"dev_hash": f"acceptance-{run_id}", "event_id": 1001, "event_source": ..., "event_description": ...}
```

The JWT builder must use HS256 with an explicit `CHENG_ACCEPT_JWT_SECRET`; start the local backend with the matching `JWT_SECRET_KEY` and do not rely on the backend default secret.

- [x] **Step 2: Write failing live tests**

Add tests marked `@pytest.mark.integration`:

```python
def test_device_management_rejects_missing_token(backend_client, evidence):
    response = backend_client.get("/api/miit-report/device-management/device-hash")
    assert response.status_code == 401

def test_device_management_frontend_registration_policy_monitor_flow(backend_client, evidence):
    headers = auth_headers()
    assert backend_client.get("/api/miit-report/device-management/device-hash", headers=headers).status_code == 200
    assert backend_client.post("/api/miit-report/device-management/device-info", json=device_info_payload(run_id), headers=headers).json()["code"] == 200
    assert backend_client.get("/api/miit-report/device-management/device-info", headers=headers).json()["code"] == 200
    assert backend_client.post("/api/miit-report/device-management/policy", json=policy_payload(), headers=headers).json()["code"] == 200
    assert backend_client.get("/api/miit-report/device-management/policy", headers=headers).json()["code"] == 200
    assert backend_client.post("/api/miit-report/device-management/monitor-data?is_report=1", json=monitor_payload(run_id), headers=headers).json()["code"] == 200
    assert backend_client.get("/api/miit-report/device-management/monitor-data", headers=headers).json()["code"] == 200

def test_device_management_frontend_event_and_file_boundaries(backend_client, evidence):
    headers = auth_headers()
    assert backend_client.post("/api/miit-report/device-management/platform-event", json=platform_event_payload(run_id), headers=headers).json()["code"] == 200
    assert backend_client.get("/api/miit-report/device-management/platform-events?page=1&page_size=10", headers=headers).json()["code"] == 200
    assert backend_client.get("/api/miit-report/device-management/report-files?page=1&page_size=10", headers=headers).json()["code"] == 200
    assert backend_client.post("/api/miit-report/device-management/report-files/upload", data={"svc_type": "1"}, headers=headers).status_code == 422
    assert backend_client.post("/api/miit-report/device-management/report-files/999999/report", headers=headers).json()["code"] == 404
    assert backend_client.request("DELETE", "/api/miit-report/device-management/report-files/999999", headers=headers).json()["code"] == 404
```

- [x] **Step 3: Run tests red before service is started**

Run:

```powershell
$env:CHENG_ACCEPT_RUN_INTEGRATION='1'
$env:CHENG_ACCEPT_REPORT_DIR='D:\work\multi-feature_cheng\_hub\plans\zheng-device-management\verify\local-mock-interface-report\docs\acceptance-live-red'
& 'D:\Programs\Miniconda3\condabin\conda.bat' run --no-capture-output -n vul-backend-py311 python -m pytest tests\blackbox\device_management\test_live_frontend_api.py -q
```

Expected red result: connection refused or HTTP client failure because the live backend is not yet running.

---

### Task 3: Run Complete Local Backend And Acceptance Verification

**Files:**
- No code files unless a failure points to a root-cause fix.
- Evidence files under `_hub/plans/zheng-device-management/verify/local-mock-interface-report/`.

- [x] **Step 1: Run backend focused device-management tests**

Run from `features/zheng-device-management/vul/backend`:

```powershell
$env:DB_HOST='127.0.0.1'
$env:DB_PORT='5432'
$env:DB_USER='postgres'
$env:DB_PASSWORD='postgres'
$env:DB_NAME='dev_test_vul'
& 'D:\Programs\Miniconda3\condabin\conda.bat' run --no-capture-output -n vul-backend-py311 python -m pytest app\tests\api\miit_report_device_management -q
```

Expected result: all focused tests pass; warnings are recorded if they are framework deprecations.

- [x] **Step 2: Run backend full tests**

Run from `features/zheng-device-management/vul/backend` with the same DB env:

```powershell
& 'D:\Programs\Miniconda3\condabin\conda.bat' run --no-capture-output -n vul-backend-py311 python -m pytest -q
```

Expected result: all backend tests pass; warnings are recorded.

- [x] **Step 3: Prepare DB again after backend pytest**

Run Task 1 Step 3 again because backend pytest may drop SQLModel tables at session finish.

- [x] **Step 4: Run mock-suite full tests**

Run from `features/zheng-device-management/cheng-mock-suite`:

```powershell
& 'D:\Programs\Miniconda3\condabin\conda.bat' run --no-capture-output -n vul-backend-py311 python -m pytest -q
```

Expected result: all mock-suite tests pass.

- [x] **Step 5: Run acceptance full default tests**

Run from `features/zheng-device-management/cheng-acceptance-tests`:

```powershell
& 'D:\Programs\Miniconda3\condabin\conda.bat' run --no-capture-output -n vul-backend-py311 python -m pytest -q
```

Expected result: default suite passes with integration/PG-only cases skipped by marker.

- [x] **Step 6: Run acceptance PG-enabled tests**

Run:

```powershell
$env:CHENG_ACCEPT_RUN_PG='1'
$env:CHENG_ACCEPT_PGHOST='127.0.0.1'
$env:CHENG_ACCEPT_PGPORT='5432'
$env:CHENG_ACCEPT_PGUSER='postgres'
$env:CHENG_ACCEPT_PGPASSWORD='postgres'
$env:CHENG_ACCEPT_PGDATABASE='dev_test_vul'
& 'D:\Programs\Miniconda3\condabin\conda.bat' run --no-capture-output -n vul-backend-py311 python -m pytest tests\whitebox\ministry\test_pg_placeholders.py -q
```

Expected result: `2 passed`.

---

### Task 4: Start Backend Service And Run Live HTTP Acceptance

**Files:**
- Evidence files under `_hub/plans/zheng-device-management/verify/local-mock-interface-report/`.

- [x] **Step 1: Start the backend service**

Run from `features/zheng-device-management/vul/backend`:

```powershell
$env:ENV_FILE='D:\work\multi-feature_cheng\features\zheng-device-management\vul\backend\app\tests\.env.local'
$env:DB_HOST='127.0.0.1'
$env:DB_PORT='5432'
$env:DB_USER='postgres'
$env:DB_PASSWORD='postgres'
$env:DB_NAME='dev_test_vul'
$env:SCHEDULER_ENABLED='false'
Start-Process -WindowStyle Hidden -FilePath 'D:\Programs\Miniconda3\condabin\conda.bat' -ArgumentList @('run','--no-capture-output','-n','vul-backend-py311','python','-m','uvicorn','app.main:app','--host','127.0.0.1','--port','8000') -WorkingDirectory 'D:\work\multi-feature_cheng\features\zheng-device-management\vul\backend'
```

- [x] **Step 2: Verify health over real HTTP**

Use a generated bearer token and request `GET http://127.0.0.1:8000/health`.

Expected result: HTTP `200`, JSON includes `"status": "ok"`.

- [x] **Step 3: Run live frontend acceptance tests**

Run from `features/zheng-device-management/cheng-acceptance-tests`:

```powershell
$env:CHENG_ACCEPT_RUN_INTEGRATION='1'
$env:CHENG_ACCEPT_REPORT_DIR='D:\work\multi-feature_cheng\_hub\plans\zheng-device-management\verify\local-mock-interface-report\docs\acceptance-live'
& 'D:\Programs\Miniconda3\condabin\conda.bat' run --no-capture-output -n vul-backend-py311 python -m pytest tests\blackbox\device_management\test_live_frontend_api.py -q
```

Expected result: live HTTP tests pass and write an acceptance summary under `docs\acceptance-live`.

---

### Task 5: Update Deliverables And Review

**Files:**
- Modify: `_hub/plans/zheng-device-management/verify/local-mock-interface-report/run-results.md`
- Modify: `_hub/plans/zheng-device-management/verify/local-mock-interface-report/REPORT.md`
- Modify: `_hub/plans/zheng-device-management/verify/EVIDENCE.md`

- [x] **Step 1: Update run results**

Record exact commands and observed outputs for:

```text
prepare_device_management_local_pg.py
test_pg_placeholders.py with CHENG_ACCEPT_RUN_PG=1
backend focused pytest
backend full pytest
cheng-mock-suite pytest
cheng-acceptance-tests default pytest
live service startup health check
test_live_frontend_api.py with CHENG_ACCEPT_RUN_INTEGRATION=1
```

- [x] **Step 2: Update report and evidence**

Add a section explaining:

```text
Warnings: current Pydantic/SQLModel framework deprecation warnings, not test failures.
Skipped: default acceptance marker behavior only; PG and live integration paths were separately enabled and executed.
Frontend contract: existing master/feature backend endpoints are sufficient for frontend integration; no additional endpoint is required by current live scenarios.
Boundary: positive OSS upload still depends on real OSS service and remains outside this feature's local pass condition.
```

- [x] **Step 3: Final scan**

Run scans:

```powershell
$scanPattern = ('TO' + 'DO|FIX' + 'ME|待办|待补|\\?\\?\\?|\\\\u[0-9a-fA-F]{4}')
rg -n $scanPattern features\zheng-device-management\cheng-acceptance-tests\tests\blackbox\device_management features\zheng-device-management\cheng-acceptance-tests\tests\common\device_management features\zheng-device-management\cheng-acceptance-tests\tools\prepare_device_management_local_pg.py _hub\plans\zheng-device-management\verify\local-mock-interface-report
```

Expected result: no stale placeholders or Unicode escape strings in authored files.

- [x] **Step 4: Review feature completeness**

Review the diff and answer:

```text
1. 307 六类测试数据交互是否仍在当前交付矩阵中。
2. PG schema evidence 是否从 skipped 提升为 executed。
3. Live HTTP evidence 是否证明前端可按 `/api/miit-report/device-management/...` 对接。
4. 当前 feature 是否需要新增前端接口。
```

Expected conclusion: current endpoints are enough for the tested frontend integration flow; feature does not need extra frontend-facing routes unless product later requires OSS-independent local upload simulation or a dedicated auth bootstrap endpoint.
