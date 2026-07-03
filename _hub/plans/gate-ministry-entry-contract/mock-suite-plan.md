# Ministry Mock Suite 骨架计划

> **For agentic workers:** REQUIRED SUB-SKILL: Use `superpowers:executing-plans` to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 在 `G:\work\multi-feature_cheng\ministry-mock-suite` 新建一个本地部侧监管平台 mock + contract fixture 骨架，支持无 PG/Redis 的协议验证。

**Architecture:** mock 套独立于后端和 `cheng-acceptance-tests`。它提供 fixture、轻量 HTTP receiver、发送工具和 pytest 自检；第一阶段只做固定样例、固定成功/失败、请求记录，不模拟完整部侧业务。

**Tech Stack:** Python 3.11, pytest, requests, pyyaml, standard library `http.server`。不依赖 FastAPI、PG、Redis、web3。

---

## 写入范围

只能创建或修改：

- `G:\work\multi-feature_cheng\ministry-mock-suite\**`

不能修改：

- `G:\work\multi-feature_cheng\cheng-acceptance-tests\**`
- `G:\work\multi-feature_cheng\features\**`
- `G:\work\multi-feature_cheng\_hub\plans\gate-ministry-entry-contract\**`

## Mock 范围

第一阶段支持：

- 接收当前后端主动上报：`/ministry/receive`
- 接收当前后端文件上报占位：`/ministry/file`
- 发送样例到当前后端：`/api/ministry/receive`
- 提供固定样例：
  - `policy_302`
  - `test_data_307_tst_type_1`
  - `device_cmd_309`
  - `platform_event_303`
  - `unknown_subtype_399`

不做：

- 不做真实 SM2/SM4 加密。
- 不做真实部侧业务状态机。
- 不做扫描器 mock。
- 不依赖 PG/Redis。

## 任务

### Task 1: Create project skeleton

**Files:**

- Create: `README.md`
- Create: `pyproject.toml`
- Create: `configs/env.example.yaml`
- Create: `mock_ministry/__init__.py`
- Create: `tools/run_mock_server.py`
- Create: `tools/send_case.py`
- Create: `tests/test_fixtures.py`

- [ ] **Step 1: pyproject**

Use dependencies:

```toml
dependencies = [
    "pytest",
    "pyyaml",
    "requests",
]
```

- [ ] **Step 2: README**

Document:

```powershell
python tools/run_mock_server.py --host 127.0.0.1 --port 18080
python tools/send_case.py --case policy_302 --base-url http://127.0.0.1:8000
python -m pytest
```

### Task 2: Add fixture model and sample cases

**Files:**

- Create: `mock_ministry/cases.py`
- Create: `fixtures/receive/policy_302.json`
- Create: `fixtures/receive/test_data_307_tst_type_1.json`
- Create: `fixtures/receive/device_cmd_309.json`
- Create: `fixtures/receive/platform_event_303.json`
- Create: `fixtures/receive/unknown_subtype_399.json`

- [ ] **Step 1: Case structure**

Each fixture should contain:

```json
{
  "name": "policy_302",
  "description": "策略协商 dataSubType=302 样例",
  "outer": {
    "orderID": "2-302-2026070300000000001",
    "orgCode": "MIIT",
    "ispCode": "CMCC",
    "ctxCode": 0
  },
  "inner": {
    "dataType": 2,
    "dataSubType": 302,
    "timeStamp": "20260703100000",
    "sign": ""
  }
}
```

Add business params per case, but keep them minimal.

- [ ] **Step 2: Loader**

`mock_ministry/cases.py` exposes:

- `list_cases() -> list[str]`
- `load_case(name: str) -> dict`
- `build_plain_envelope(case: dict) -> dict`

`build_plain_envelope` may put raw JSON inner into `reqMsgCnt` for the first skeleton. It must document that real crypto is owned by `gate-ministry-entry-contract`.

### Task 3: Add receiver and recorder

**Files:**

- Create: `mock_ministry/recorder.py`
- Create: `mock_ministry/server.py`
- Modify: `tools/run_mock_server.py`

- [ ] **Step 1: Recorder**

Implement file-based records under `reports/mock-server/<timestamp>/requests.jsonl`.

Each record includes:

- `time`
- `method`
- `path`
- `headers`
- `body`

- [ ] **Step 2: Receiver**

Use standard library `http.server`.

Support:

- `POST /ministry/receive`
- `POST /ministry/file`
- `GET /health`

Return JSON:

```json
{"statusCode": 0, "statusText": "mock accepted", "rspMsgCnt": ""}
```

### Task 4: Add sender tool

**Files:**

- Modify: `tools/send_case.py`

- [ ] **Step 1: CLI**

Arguments:

- `--case`
- `--base-url`
- `--path` default `/api/ministry/receive`
- `--plain` default true

- [ ] **Step 2: Behavior**

Load fixture, build plain envelope, POST to target. Print status code and response body.

If the target backend requires encrypted data, this first skeleton may fail with decode error; that is acceptable and must be documented. Later gate work will replace plain envelope with real crypto.

### Task 5: Add self-tests

**Files:**

- Create: `tests/test_cases.py`
- Create: `tests/test_recorder.py`
- Create: `tests/test_server_contract.py`

- [ ] **Step 1: Fixture tests**

Assert all required cases load and include `outer.orderID`, `inner.dataType` or `inner.orderType`.

- [ ] **Step 2: Recorder tests**

Write one record and assert jsonl file exists.

- [ ] **Step 3: Server contract test**

Start receiver on an ephemeral port in a background thread, POST `/ministry/receive`, assert JSON response shape.

### Task 6: Run and self-review

- [ ] **Step 1: Run tests**

Run:

```powershell
python -m pytest
```

Expected: all tests pass without PG/Redis/backend.

- [ ] **Step 2: Review**

Check:

- No files outside `ministry-mock-suite` changed.
- No web3/PG/Redis dependency.
- README states first skeleton uses plain envelope and real crypto belongs to gate feature.
