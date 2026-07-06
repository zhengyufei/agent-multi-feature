# Zheng Device Management Live Replay Integration Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a follow-up feature that turns the maintainer-provided old-system logs and interface documents into a controlled replay/integration path for device management and `dataSubType=307`, without inventing fake production data.

**Architecture:** Keep the completed `zheng-device-management` feature as the contract and local-semantics base. Add tooling and tests that classify old `/deviceManagement` encrypted logs, verify whether current keys/routes can replay them, and document concrete live-data gaps for the next implementation slice. Only add compatibility code when the replay evidence proves it is needed and backward compatible.

**Tech Stack:** PlanX multi-feature workspace, FastAPI backend under `vul/backend`, pytest, Ruff, existing ministry encryption helpers under `app/integrations/ministry_conn`, `cheng-mock-suite` fixtures/tools, `cheng-acceptance-tests` integration markers.

---

## Required First Read

A new session must read these files before making changes:

- `D:/work/multi-feature_cheng/AGENTS.md`
- `D:/work/multi-feature_cheng/_hub/plans/zheng-device-management/device-management-summary.md`
- `D:/work/multi-feature_cheng/_hub/plans/zheng-device-management/verify/EVIDENCE.md`
- `D:/work/multi-feature_cheng/_hub/plans/zheng-device-management/verify/REVIEW_LOOP.md`
- `D:/work/multi-feature_cheng/docs/tmp/对话.txt`
- `D:/work/multi-feature_cheng/docs/tmp/order.txt`
- `D:/work/multi-feature_cheng/features/zheng-device-management/vul/backend/docs/接口示例-字段注释.md`
- `D:/work/multi-feature_cheng/features/zheng-device-management/vul/backend/docs/平台接口示例_text.txt`
- `D:/work/multi-feature_cheng/features/zheng-device-management/vul/backend/docs/下级平台操作手册.md`

Current feature commits to preserve:

- `vul`: `2ca49d9 feat: complete device management 307 handling`
- `cheng-mock-suite`: `2444200 test: add 307 mock fixture coverage`
- `cheng-acceptance-tests`: `c09e608 test: add 307 acceptance contract cases`

## Maintainer Signal Interpreted

The maintainer replied in a mixed group thread. The parts relevant to this feature mean:

- Some upstream/downstream interfaces should be completed first, then testing should record real logs. Otherwise this feature would have to fabricate business data.
- `docs/tmp/order.txt` is old-system log material. It contains encrypted request bodies and headers such as `X-Enc-Auth-Tag`, `X-Enc-Key`, `X-Enc-Nonce`; those can be used to simulate upper-platform dispatch only when the current backend has matching decryption keys.
- Search interface numbers in the docx/pdf/md documents. For this feature, the important interface group is:
  - Interface 17-22: `orderType=2`, `orderSubType/dataSubType=307`, `tstType=1..6`.
  - Interface 23/24: platform security device registration/instruction registration, mapped locally around 308/309.
  - Interface 29/30/31/32: lower-platform event/status/log/file reporting, mapped locally around 303/304/305 and file channel behavior.
- Other remarks about product/artifact vulnerability import are for another feature. Do not absorb that scope here.

Observed `order.txt` facts:

- It has 531 `POST /deviceManagement` log entries.
- It mixes many order prefixes. The frequent ones include `2-301`, `2-307`, `2-302`, `2-308`, `2-309`, `2-303`, `2-304`, `2-305`, and several `1-*` work-order messages.
- It has 30 `uploadSingleChunk` / `multipart/form-data` traces, useful for file-channel replay shape.
- It is not a clean fixture for the current feature; it is source material that must be filtered.

## Current Feature State

The completed `zheng-device-management` feature is ready and should not be reopened for broad changes:

- Backend `307` now covers `tstReqParams.tstType=1..6`.
- Success response uses nested `tstResParams.tstProcRslt=0`.
- Invalid `307` requests return business failure and write `TestDataInteraction(status=2)`.
- `tstType=1/2/4` records inbound file metadata records.
- `tstType=3/5/6` returns `responseFileInfoLst` and degradation metadata.
- Device-management direct API no longer claims real ministry report success; it records local order IDs.
- Mock suite and acceptance suite both cover six `307` cases.

Validation already passed:

- `vul/backend`: `173 passed, 2 warnings`
- direct API suite: `97 passed, 2 warnings`
- `cheng-mock-suite`: `45 passed`
- `cheng-acceptance-tests`: `17 passed, 4 skipped`
- scoped Ruff for changed files: pass
- review loop: pass, no P0/P1/P2

## Follow-Up Feature Boundary

Recommended feature id:

`zheng-device-management-live-replay-integration`

Recommended base:

- If `zheng/20260705/feature/zheng-device-management` is available in all service mirrors or has been merged, base from it.
- Do not base from `zheng/20260702/feature/gate-ministry-entry-contract` unless the owner explicitly says the completed device-management commits were already incorporated elsewhere.

The follow-up feature should produce:

- A filtered and redacted inventory of maintainer-provided `order.txt` entries relevant to `2-307`, `2-303`, `2-304`, `2-305`, `2-308`, and `2-309`.
- A replay preflight that proves whether old encrypted log entries can be decrypted with current local keys.
- A clear compatibility decision for legacy `POST /deviceManagement` versus current `POST /api/ministry/receive`.
- Integration/manual acceptance tests that run when a live backend and replay log are provided.
- Evidence that separates confirmed behavior, key/route blockers, and real-data-source gaps.

The follow-up feature should not:

- Fabricate asset, vulnerability, or platform log facts just to make `tstType=3/5/6` look complete.
- Import product/artifact vulnerability flows from unrelated group-thread replies.
- Perform broad full-Ruff cleanup.
- Replace the existing `307` contract implementation unless replay evidence proves a contract mismatch.

## File Structure

Expected files to create or modify after the new feature workspace exists:

- Root plan:
  - Create: `_hub/plans/zheng-device-management-live-replay-integration/feature.yaml`
  - Create: `_hub/plans/zheng-device-management-live-replay-integration/proposal.md`
  - Create: `_hub/plans/zheng-device-management-live-replay-integration/design.md`
  - Create: `_hub/plans/zheng-device-management-live-replay-integration/tasks.md`
  - Create: `_hub/plans/zheng-device-management-live-replay-integration/verify/EVIDENCE.md`
  - Create: `_hub/plans/zheng-device-management-live-replay-integration/maintainer-materials.md`
- `cheng-mock-suite`:
  - Create: `tools/extract_device_management_orders.py`
  - Create: `tests/test_extract_device_management_orders.py`
  - Optional create after tests justify it: `fixtures/replay/device_management_order_index.sample.jsonl`
- `vul/backend`:
  - Create: `backend/tests/test_ministry_legacy_device_management_route.py`
  - Create: `backend/tests/test_ministry_order_replay_preflight.py`
  - Modify only if tests require it: `backend/app/main.py`
  - Modify only if tests require it: `backend/app/integrations/ministry_conn/routers/inbound.py`
  - Modify only if tests require it: `backend/app/config.py`
  - Modify only if tests require it: `backend/app/integrations/ministry_conn/services/dispatcher.py`
- `cheng-acceptance-tests`:
  - Create: `tests/blackbox/ministry/test_device_management_order_replay.py`
  - Modify: `tests/common/ministry/cases.py` only if reusable replay metadata belongs there.

## Task 1: Create the New Feature Workspace

**Files:**
- Create via `feature-new`: `_hub/plans/zheng-device-management-live-replay-integration/`
- Worktrees: `features/zheng-device-management-live-replay-integration/vul`
- Worktrees: `features/zheng-device-management-live-replay-integration/cheng-mock-suite`
- Worktrees: `features/zheng-device-management-live-replay-integration/cheng-acceptance-tests`

- [ ] **Step 1: Confirm the completed feature branch exists in each service**

```powershell
git -C D:\work\multi-feature_cheng\features\zheng-device-management\vul branch --show-current
git -C D:\work\multi-feature_cheng\features\zheng-device-management\cheng-mock-suite branch --show-current
git -C D:\work\multi-feature_cheng\features\zheng-device-management\cheng-acceptance-tests branch --show-current
```

Expected output for each:

```text
zheng/20260705/feature/zheng-device-management
```

- [ ] **Step 2: Create the follow-up feature workspace**

Run from `D:/work/multi-feature_cheng`:

```powershell
.\_hub\scripts\new-feature.ps1 -Name zheng-device-management-live-replay-integration -Base zheng/20260705/feature/zheng-device-management
```

Expected result:

```text
features/zheng-device-management-live-replay-integration/vul
features/zheng-device-management-live-replay-integration/cheng-mock-suite
features/zheng-device-management-live-replay-integration/cheng-acceptance-tests
```

If the base branch is not available to the script, stop and ask the owner to confirm whether the completed `zheng-device-management` commits were pushed or merged. Do not silently fall back to the older gate branch.

- [ ] **Step 3: Commit the initial plan scaffold**

```powershell
git -C D:\work\multi-feature_cheng add -- _hub\plans\zheng-device-management-live-replay-integration _hub\board.md
git -C D:\work\multi-feature_cheng commit -m "plan: start device management live replay integration"
```

Expected: a root commit containing only the new plan folder and regenerated board.

## Task 2: Record Maintainer Material and Current Scope

**Files:**
- Create: `_hub/plans/zheng-device-management-live-replay-integration/maintainer-materials.md`
- Modify: `_hub/plans/zheng-device-management-live-replay-integration/proposal.md`
- Modify: `_hub/plans/zheng-device-management-live-replay-integration/design.md`

- [ ] **Step 1: Write maintainer-materials.md**

The file must include this content:

```markdown
# Maintainer Materials

Date: 2026-07-06

## Source Files

- `D:/work/multi-feature_cheng/docs/tmp/对话.txt`
- `D:/work/multi-feature_cheng/docs/tmp/order.txt`
- `D:/work/multi-feature_cheng/docs/tmp/微信图片_20260706104612.png`
- `D:/work/multi-feature_cheng/docs/tmp/微信图片_20260706104620.png`
- `D:/work/multi-feature_cheng/docs/tmp/微信图片_20260706104625.png`
- `D:/work/multi-feature_cheng/docs/tmp/微信图片_20260706104657.png`

## Interpretation

- The maintainer wants real logs recorded after related upstream/downstream interfaces exist, instead of fake business data.
- `order.txt` contains old-system encrypted `/deviceManagement` envelopes and encryption headers.
- Direct replay requires compatible SM2 private keys or a generated current-key equivalent.
- Interface 17-22 map to `dataSubType=307`, `tstType=1..6`.
- Interface 23/24 map to device registration/instruction paths around 308/309.
- Interface 29/30/31/32 map to lower-platform event/status/log/file reporting around 303/304/305 and file upload.
- Product/artifact vulnerability import comments are unrelated to this feature.

## Replay Principle

Replay should prove transport, routing, decryption, idempotency, and file-transaction shape first. It should not pretend that asset, vulnerability, or log facts exist when the source tables are empty.
```

- [ ] **Step 2: Verify no unrelated scope is pulled into proposal**

Run:

```powershell
rg -n "制品|产品漏洞导入|artifact|import" _hub\plans\zheng-device-management-live-replay-integration
```

Expected: no matches except a sentence explicitly marking those topics as out of scope.

- [ ] **Step 3: Commit the intake docs**

```powershell
git -C D:\work\multi-feature_cheng add -- _hub\plans\zheng-device-management-live-replay-integration
git -C D:\work\multi-feature_cheng commit -m "docs: capture maintainer replay context"
```

## Task 3: Build a Redacted Order Log Extractor

**Files:**
- Create: `features/zheng-device-management-live-replay-integration/cheng-mock-suite/tools/extract_device_management_orders.py`
- Create: `features/zheng-device-management-live-replay-integration/cheng-mock-suite/tests/test_extract_device_management_orders.py`

- [ ] **Step 1: Write failing tests for parser behavior**

Create `tests/test_extract_device_management_orders.py` with these cases:

```python
from pathlib import Path

from tools.extract_device_management_orders import extract_entries


SAMPLE = """logs/sys-console.2026-06-11.log:2026-06-11 12:02:32 [XNIO-1 task-2] INFO  c.z.c.w.i.PlusWebInvokeTimeInterceptor - [PLUS]开始请求 => URL[POST /deviceManagement],参数类型[json],参数:[{"fileChunk":null,"orderID":"2-307-2064919136534159360","ispCode":"cu_zx","orgCode":"000000","ctxCode":7,"reqMsgCnt":"cipher-text"}]
logs/sys-console.2026-06-11.log:X-Enc-Key-G:
logs/sys-console.2026-06-11.log:X-Enc-Nonce: nonce-value
logs/sys-console.2026-06-11.log:X-Enc-Key: key-value
logs/sys-console.2026-06-11.log:X-Enc-Auth-Tag-File:
logs/sys-console.2026-06-11.log:X-Enc-Auth-Tag: tag-value
logs/sys-console.2026-06-11.log:{"fileChunk":null,"orderID":"2-307-2064919136534159360","ispCode":"cu_zx","orgCode":"000000","ctxCode":7,"reqMsgCnt":"cipher-text"}
logs/sys-console.2026-06-11.log:2026-06-11 12:02:33 [XNIO-1 task-3] INFO  c.z.c.w.i.PlusWebInvokeTimeInterceptor - [PLUS]开始请求 => URL[POST /deviceManagement],参数类型[json],参数:[{"fileChunk":null,"orderID":"2-301-2064919136534159361","ispCode":"cu_zx","orgCode":"000000","ctxCode":0,"reqMsgCnt":"other"}]
"""


def test_extract_entries_filters_device_management_order_prefixes(tmp_path: Path) -> None:
    source = tmp_path / "order.txt"
    source.write_text(SAMPLE, encoding="utf-8")

    entries = extract_entries(source, prefixes={"2-307"})

    assert len(entries) == 1
    assert entries[0]["orderID"] == "2-307-2064919136534159360"
    assert entries[0]["url"] == "POST /deviceManagement"
    assert entries[0]["body"]["ctxCode"] == 7


def test_extract_entries_redacts_encryption_headers_by_default(tmp_path: Path) -> None:
    source = tmp_path / "order.txt"
    source.write_text(SAMPLE, encoding="utf-8")

    entry = extract_entries(source, prefixes={"2-307"})[0]

    assert entry["headers"]["X-Enc-Key"] == "<redacted>"
    assert entry["headers"]["X-Enc-Nonce"] == "<redacted>"
    assert entry["headers"]["X-Enc-Auth-Tag"] == "<redacted>"
    assert entry["hasEncryptedHeaders"] is True
```

- [ ] **Step 2: Run the tests and confirm failure**

```powershell
cd D:\work\multi-feature_cheng\features\zheng-device-management-live-replay-integration\cheng-mock-suite
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests/test_extract_device_management_orders.py -q
```

Expected: fails because `tools.extract_device_management_orders` does not exist.

- [ ] **Step 3: Implement the extractor**

Create `tools/extract_device_management_orders.py` with:

```python
from __future__ import annotations

import argparse
import json
import re
from pathlib import Path
from typing import Iterable

ORDER_RE = re.compile(r'"orderID"\s*:\s*"([^"]+)"')
URL_RE = re.compile(r"URL\[([^\]]+)\]")
HEADER_RE = re.compile(r"logs/[^:]+:[^X]*(X-Enc-[A-Za-z-]+):\s*(.*)$")
JSON_RE = re.compile(r"(\{.*\})")


def _order_prefix(order_id: str) -> str:
    parts = order_id.split("-")
    return "-".join(parts[:2]) if len(parts) >= 2 else order_id


def _redact_headers(headers: dict[str, str], *, keep_secret_values: bool) -> dict[str, str]:
    if keep_secret_values:
        return dict(headers)
    return {key: ("<redacted>" if value else "") for key, value in headers.items()}


def extract_entries(
    source: Path,
    *,
    prefixes: Iterable[str],
    keep_secret_values: bool = False,
) -> list[dict[str, object]]:
    wanted = set(prefixes)
    entries: list[dict[str, object]] = []
    pending: dict[str, object] | None = None
    pending_headers: dict[str, str] = {}

    for line_no, line in enumerate(source.read_text(encoding="utf-8", errors="ignore").splitlines(), start=1):
        url_match = URL_RE.search(line)
        order_match = ORDER_RE.search(line)
        if url_match and order_match:
            order_id = order_match.group(1)
            if _order_prefix(order_id) in wanted:
                pending = {
                    "sourceLine": line_no,
                    "url": url_match.group(1),
                    "orderID": order_id,
                    "headers": {},
                    "body": {},
                    "hasEncryptedHeaders": False,
                }
                pending_headers = {}
            else:
                pending = None
                pending_headers = {}
            continue

        if pending is None:
            continue

        header_match = HEADER_RE.search(line)
        if header_match:
            pending_headers[header_match.group(1)] = header_match.group(2).strip()
            continue

        json_match = JSON_RE.search(line)
        if json_match and ORDER_RE.search(json_match.group(1)):
            body = json.loads(json_match.group(1))
            pending["body"] = body
            pending["headers"] = _redact_headers(pending_headers, keep_secret_values=keep_secret_values)
            pending["hasEncryptedHeaders"] = any(bool(value) for value in pending_headers.values())
            entries.append(pending)
            pending = None
            pending_headers = {}

    return entries


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("source", type=Path)
    parser.add_argument("--prefix", action="append", default=["2-307", "2-303", "2-304", "2-305", "2-308", "2-309"])
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--keep-secret-values", action="store_true")
    args = parser.parse_args()

    entries = extract_entries(args.source, prefixes=args.prefix, keep_secret_values=args.keep_secret_values)
    args.output.parent.mkdir(parents=True, exist_ok=True)
    with args.output.open("w", encoding="utf-8") as fh:
        for entry in entries:
            fh.write(json.dumps(entry, ensure_ascii=False, sort_keys=True) + "\n")
    print(f"wrote {len(entries)} entries to {args.output}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
```

- [ ] **Step 4: Verify extractor tests pass**

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests/test_extract_device_management_orders.py -q
```

Expected:

```text
2 passed
```

- [ ] **Step 5: Generate a local redacted inventory**

```powershell
conda run --no-capture-output -n vul-backend-py311 python tools/extract_device_management_orders.py D:\work\multi-feature_cheng\docs\tmp\order.txt --output D:\work\multi-feature_cheng\_hub\plans\zheng-device-management-live-replay-integration\verify\device-management-order-index.redacted.jsonl
```

Expected output should include a nonzero entry count. Commit the extractor and redacted inventory:

```powershell
git add tools\extract_device_management_orders.py tests\test_extract_device_management_orders.py
git commit -m "test: extract device management replay logs"
git -C D:\work\multi-feature_cheng add -- _hub\plans\zheng-device-management-live-replay-integration\verify\device-management-order-index.redacted.jsonl
git -C D:\work\multi-feature_cheng commit -m "docs: record redacted device management replay inventory"
```

## Task 4: Decide and Implement Legacy Route Compatibility

**Files:**
- Create: `features/zheng-device-management-live-replay-integration/vul/backend/tests/test_ministry_legacy_device_management_route.py`
- Modify if needed: `features/zheng-device-management-live-replay-integration/vul/backend/app/main.py`
- Modify if needed: `features/zheng-device-management-live-replay-integration/vul/backend/app/integrations/ministry_conn/routers/inbound.py`
- Modify if needed: `features/zheng-device-management-live-replay-integration/vul/backend/app/config.py`

- [ ] **Step 1: Write a failing route-alias test**

The old logs use `POST /deviceManagement`. The new stack uses `POST /api/ministry/receive`. If the owner wants old-log replay without URL rewriting, add an alias. Start with this test:

```python
from fastapi.testclient import TestClient

from app.main import app


def test_legacy_device_management_route_is_registered() -> None:
    paths = {route.path for route in app.routes}
    assert "/deviceManagement" in paths


def test_legacy_device_management_route_is_auth_exempt() -> None:
    from app.config import settings

    assert "/deviceManagement" in settings.EXEMPT_URLS
```

- [ ] **Step 2: Run and confirm failure**

```powershell
cd D:\work\multi-feature_cheng\features\zheng-device-management-live-replay-integration\vul\backend
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests/test_ministry_legacy_device_management_route.py -q
```

Expected: fails because `/deviceManagement` is not registered and not in `EXEMPT_URLS`.

- [ ] **Step 3: Implement the alias only if replay should preserve old URLs**

Add a root-level router in `app/integrations/ministry_conn/routers/inbound.py`:

```python
legacy_router = APIRouter(tags=["部委通信-旧路径兼容"])


@legacy_router.post("/deviceManagement", response_model=None)
async def receive_legacy_device_management_request(request: Request):
    return await receive_ministry_request(request)
```

Then in `app/main.py`, include it:

```python
from app.integrations.ministry_conn.routers.inbound import legacy_router

app.include_router(legacy_router)
```

Add `"/deviceManagement"` to `settings.EXEMPT_URLS` in `app/config.py`.

- [ ] **Step 4: Verify route tests and existing receive tests**

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests/test_ministry_legacy_device_management_route.py tests/test_ministry_dispatcher_routing.py tests/test_ministry_audit_replay.py -q
```

Expected: all selected tests pass.

- [ ] **Step 5: Commit**

```powershell
git add backend\app\main.py backend\app\config.py backend\app\integrations\ministry_conn\routers\inbound.py backend\tests\test_ministry_legacy_device_management_route.py
git commit -m "feat: add legacy deviceManagement replay route"
```

If route alias is rejected by the owner, do not modify code. Instead, update the acceptance replay command to rewrite `POST /deviceManagement` to `POST /api/ministry/receive`, and record that decision in `design.md`.

## Task 5: Add Encrypted Replay Key Preflight

**Files:**
- Create: `features/zheng-device-management-live-replay-integration/vul/backend/tests/test_ministry_order_replay_preflight.py`
- Reuse: `features/zheng-device-management-live-replay-integration/vul/backend/tests/test_task_commands.py`
- Modify if needed: `features/zheng-device-management-live-replay-integration/vul/backend/app/integrations/ministry_conn/services/dispatcher.py`

- [ ] **Step 1: Write a preflight test using current-key generated data**

The test must not depend on old secrets. Use existing crypto helpers to generate a valid current-key envelope, then send it through the same dispatch path the replay will use.

```python
from fastapi.testclient import TestClient

from app.main import app
from tests.test_task_commands import build_encrypted_envelope


def test_current_key_encrypted_307_replay_reaches_receive_route() -> None:
    payload = {
        "dataType": 2,
        "dataSubType": 307,
        "tstReqParams": {"tstType": 3},
        "orderID": "2-307-replay-preflight",
    }
    headers, body = build_encrypted_envelope(
        payload,
        order_id="2-307-replay-preflight",
        org_code="000000",
        isp_code="cu_zx",
        ctx_code=7,
    )

    response = TestClient(app).post("/api/ministry/receive", json=body, headers=headers)

    assert response.status_code == 200
    assert response.json()["orderID"] == "2-307-replay-preflight"
```

This uses an existing helper that builds the correct部→省 inbound envelope: SM4-GCM payload plus `X-Enc-Key` encrypted with the provincial public key.

- [ ] **Step 2: Run and capture current replay behavior**

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests/test_ministry_order_replay_preflight.py -q
```

Expected: pass if current route/decrypt behavior already accepts the generated envelope; otherwise fail with a concrete routing, decryption, or response-contract error that the next step fixes.

- [ ] **Step 3: Keep encryption helper reuse local to tests**

Prefer reusing `build_encrypted_envelope()` from `tests/test_task_commands.py`. Only move helper code if import cycles make direct reuse impossible.

Required behavior:

- Generate `reqMsgCnt`.
- Generate `X-Enc-Key`.
- Generate `X-Enc-Key-G` when configured.
- Generate `X-Enc-Nonce`.
- Generate `X-Enc-Auth-Tag`.
- Keep old-log secret values out of committed fixtures.

- [ ] **Step 4: Add an old-log key compatibility command to evidence, not CI**

Run the extractor with secret values locally only when the machine is allowed to handle those logs:

```powershell
conda run --no-capture-output -n vul-backend-py311 python tools/extract_device_management_orders.py D:\work\multi-feature_cheng\docs\tmp\order.txt --prefix 2-307 --output D:\work\multi-feature_cheng\_local\device-management-307-secret-replay.jsonl --keep-secret-values
```

Then run a local preflight script or manual request against the live backend. Record only the result summary in evidence:

```markdown
Old-log key preflight:
- Input: local uncommitted `_local/device-management-307-secret-replay.jsonl`
- Result: PASS if decrypted, or BLOCKED_BY_KEY_MISMATCH if current SM2 private key cannot decrypt old `X-Enc-Key`
- Secret headers: not committed
```

- [ ] **Step 5: Commit**

```powershell
git add backend\tests\test_ministry_order_replay_preflight.py
git commit -m "test: add ministry order replay key preflight"
```

## Task 6: Verify `307` File-Transaction Shape

**Files:**
- Modify or create: `features/zheng-device-management-live-replay-integration/vul/backend/tests/test_ministry_test_data_307_service.py`
- Modify or create: `features/zheng-device-management-live-replay-integration/vul/backend/tests/test_ministry_file_endpoint.py`
- Modify if needed: `features/zheng-device-management-live-replay-integration/vul/backend/app/services/data_transfer_service.py`
- Modify if needed: `features/zheng-device-management-live-replay-integration/vul/backend/app/integrations/ministry_conn/services/file_services.py`

- [ ] **Step 1: Add a test for maintainer-described transaction order**

The docs say passive response cases like `tstType=3` may finish business response first and upload the file within 8 hours. Add a test that asserts type 3 response metadata is sufficient for a later file upload:

```python
async def test_tst_type_3_response_metadata_can_be_matched_to_later_file_upload(db_session, monkeypatch):
    service = DataTransferService(db_session, "caller-public-key")
    payload = {
        "orderID": "2-307-file-transaction",
        "dataType": 2,
        "dataSubType": 307,
        "tstReqParams": {"tstType": 3, "procTime": "20260701000000-20260706235959"},
    }

    result = await service.handle_test_data_interaction(payload)

    file_info = result["tstResParams"]["responseFileInfoLst"][0]
    assert file_info["fileID"]
    assert file_info["fileName"].endswith(".json")
    assert result["tstResParams"]["degradation"]["reason"] == "source data export is not implemented in this feature"
```

Use the actual fixture/session names from existing tests. The expected degradation reason must match the current code or be updated consistently.

- [ ] **Step 2: Run focused tests**

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests/test_ministry_test_data_307_service.py tests/test_ministry_file_endpoint.py -q
```

Expected: pass after any metadata mismatch is corrected.

- [ ] **Step 3: Record remaining real-data gaps**

Update `_hub/plans/zheng-device-management-live-replay-integration/verify/EVIDENCE.md` with a table:

```markdown
| tstType | Live data source | Current status | Next action |
| --- | --- | --- | --- |
| 1 | asset file svcType=9 | contract and metadata ready | parse real file after source sample is available |
| 2 | sys_vulnerability svcType=10 | contract and metadata ready | map real fields to table columns |
| 3 | platform_log svcType=11 | response metadata ready | generate real export when platform_log contains real records |
| 4 | VPT file svcType=5 | contract and metadata ready | parse real VPT file sample |
| 5 | sys_vulnerability query | response metadata ready | generate real export when query criteria are confirmed |
| 6 | platform_log + sys_vulnerability | response metadata ready | combine type 3 and 5 outputs after both sources are live |
```

- [ ] **Step 4: Commit**

```powershell
git add backend\tests\test_ministry_test_data_307_service.py backend\tests\test_ministry_file_endpoint.py
git commit -m "test: document 307 file transaction replay shape"
git -C D:\work\multi-feature_cheng add -- _hub\plans\zheng-device-management-live-replay-integration\verify\EVIDENCE.md
git -C D:\work\multi-feature_cheng commit -m "docs: record 307 live data gaps"
```

## Task 7: Add Acceptance Replay Entry Point

**Files:**
- Create: `features/zheng-device-management-live-replay-integration/cheng-acceptance-tests/tests/blackbox/ministry/test_device_management_order_replay.py`

- [ ] **Step 1: Write an integration test that is skipped by default**

```python
import json
import os
from pathlib import Path

import pytest
import requests


@pytest.mark.integration
@pytest.mark.feature("device-management-live-replay")
def test_replay_first_307_order_against_live_backend():
    backend_url = os.environ.get("CHENG_ACCEPT_BACKEND_URL")
    replay_file = os.environ.get("CHENG_ACCEPT_ORDER_REPLAY_JSONL")
    if not backend_url or not replay_file:
        pytest.skip("set CHENG_ACCEPT_BACKEND_URL and CHENG_ACCEPT_ORDER_REPLAY_JSONL to run replay")

    entries = [json.loads(line) for line in Path(replay_file).read_text(encoding="utf-8").splitlines() if line.strip()]
    entry = next(item for item in entries if str(item["orderID"]).startswith("2-307-"))
    path = "/deviceManagement" if entry["url"] == "POST /deviceManagement" else "/api/ministry/receive"

    response = requests.post(
        backend_url.rstrip("/") + path,
        json=entry["body"],
        headers=entry["headers"],
        timeout=30,
    )

    assert response.status_code == 200
    assert response.json()["orderID"] == entry["orderID"]
```

This test is only for local/live replay with a secret JSONL file. Do not commit a secret JSONL file.

- [ ] **Step 2: Run default acceptance suite**

```powershell
cd D:\work\multi-feature_cheng\features\zheng-device-management-live-replay-integration\cheng-acceptance-tests
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q
```

Expected: the new integration test is skipped unless `CHENG_ACCEPT_RUN_INTEGRATION=1` and the required env vars are present.

- [ ] **Step 3: Commit**

```powershell
git add tests\blackbox\ministry\test_device_management_order_replay.py
git commit -m "test: add device management order replay acceptance entry"
```

## Task 8: Run Verification and Review Loop

**Files:**
- Modify: `_hub/plans/zheng-device-management-live-replay-integration/verify/EVIDENCE.md`
- Modify: `_hub/plans/zheng-device-management-live-replay-integration/tasks.md`
- Modify: `_hub/plans/zheng-device-management-live-replay-integration/feature.yaml`

- [ ] **Step 1: Run backend tests**

```powershell
cd D:\work\multi-feature_cheng\features\zheng-device-management-live-replay-integration\vul\backend
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests/test_ministry_legacy_device_management_route.py tests/test_ministry_order_replay_preflight.py tests/test_ministry_test_data_307_service.py tests/test_ministry_file_endpoint.py -q
```

Expected: pass.

- [ ] **Step 2: Run backend scoped Ruff**

```powershell
conda run --no-capture-output -n vul-backend-py311 python -m ruff check app\main.py app\config.py app\integrations\ministry_conn\routers\inbound.py app\integrations\ministry_conn\services\dispatcher.py tests\test_ministry_legacy_device_management_route.py tests\test_ministry_order_replay_preflight.py tests\test_ministry_test_data_307_service.py tests\test_ministry_file_endpoint.py
```

Expected: `All checks passed!`

- [ ] **Step 3: Run mock suite tests**

```powershell
cd D:\work\multi-feature_cheng\features\zheng-device-management-live-replay-integration\cheng-mock-suite
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests/test_extract_device_management_orders.py tests -q
conda run --no-capture-output -n vul-backend-py311 python -m ruff check tools\extract_device_management_orders.py tests\test_extract_device_management_orders.py
```

Expected: tests pass and Ruff passes.

- [ ] **Step 4: Run acceptance tests**

```powershell
cd D:\work\multi-feature_cheng\features\zheng-device-management-live-replay-integration\cheng-acceptance-tests
conda run --no-capture-output -n vul-backend-py311 python -m pytest tests -q
conda run --no-capture-output -n vul-backend-py311 python -m ruff check tests\blackbox\ministry\test_device_management_order_replay.py
```

Expected: default acceptance suite passes with integration replay skipped unless live env vars are set.

- [ ] **Step 5: Start review loop**

Use the `feature-review-loop` skill. Stop only when reviewers report no P0/P1/P2. Review lenses should be:

- Correctness: replay extraction, route compatibility, and key preflight semantics.
- Security: no committed secret headers, no old log secrets in fixtures, no broad auth exemption beyond `/deviceManagement`.
- Regression: existing `/api/ministry/receive`, `/api/ministry/file`, `307` contract, mock defaults, and acceptance skip behavior.

- [ ] **Step 6: Mark feature ready only after evidence is explicit**

`EVIDENCE.md` must state one of these outcomes:

```text
PASS: generated current-key replay works, old-log replay either works or is blocked by key mismatch with evidence, and no P0/P1/P2 remains.
```

or:

```text
FAIL: list each P0/P1/P2 and keep feature phase at verify.
```

Do not mark `ready` when old-log replay secretly failed without explanation.

## Final Acceptance Criteria

The follow-up feature is complete when:

- The maintainer material is summarized in the feature plan folder.
- The `order.txt` filter produces a redacted inventory for relevant device-management and `307` entries.
- Secret replay files remain local and uncommitted.
- The team has an explicit decision for `POST /deviceManagement` compatibility.
- Current-key encrypted replay works in tests.
- Old-log replay status is recorded as pass or key mismatch, not left ambiguous.
- `307` live data gaps are documented per `tstType=1..6`.
- Default backend, mock, and acceptance tests pass.
- Review loop has no P0/P1/P2.

## Suggested Follow-On After This Feature

If live data samples become available, open separate focused features:

- `zheng-307-asset-file-import`: parse `tstType=1` svcType 9 asset files.
- `zheng-307-sys-vul-export`: implement real `tstType=2/5` system vulnerability import/export.
- `zheng-307-platform-log-export`: implement real `tstType=3/6` platform log export.
- `zheng-device-management-real-reporting`: connect 303/304/305/308/309 to real upstream acknowledgements.

Keep these separate so replay transport, data parsing, and production reporting do not become one unreviewable feature.
