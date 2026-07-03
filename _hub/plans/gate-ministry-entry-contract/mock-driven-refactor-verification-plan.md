# Mock-Driven Refactor Verification Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 为 `gate-ministry-entry-contract` 建立一套 mock-driven 验证闭环，先保护局部重构不破坏当前接口行为，再用 contract mode 暴露当前项目和原始协议/产品要求之间的偏差。

**Architecture:** `cheng-mock-suite` 继续保持独立外部模拟仓，只在 `protocol_ministry_platform` mock 下增加 evidence reader、observe/contract assertions 和自动化验证 CLI。`vul` 后端是被测系统，mock 只负责模拟部侧监管平台、记录请求和生成判断结果，不修改后端业务实现，也不触碰 `cheng-acceptance-tests`。

**Tech Stack:** Python 3.11, pytest, requests, pyyaml, standard library `http.server`, JSON Lines evidence。

---

## 范围

本计划只修改以下目录：

```text
G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\cheng-mock-suite\
G:\work\multi-feature_cheng\_hub\plans\gate-ministry-entry-contract\
```

不得修改：

```text
G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\cheng-acceptance-tests\
```

## 验证模型

第一版按双模式执行：

| 模式 | 目的 | 失败策略 |
| --- | --- | --- |
| `observe` | 保护局部重构，记录当前项目行为，保证 URL、envelope、subtype、header 这些关键外部边界没有无意破坏 | 只有非法 JSON、无记录、完全无法识别 `orderID` 这类基础错误才失败；协议偏差作为 warning |
| `contract` | 以原始协议/产品要求为标准答案，判断当前项目是否符合部侧接口契约 | URL 偏差、未知 subtype、缺少必需加密 header、非法 envelope 都失败 |

## 文件结构

计划创建或修改：

```text
G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\cheng-mock-suite\mock_ministry\mocks\protocol_ministry_platform\evidence.py
G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\cheng-mock-suite\mock_ministry\mocks\protocol_ministry_platform\assertions.py
G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\cheng-mock-suite\mock_ministry\mocks\protocol_ministry_platform\runner.py
G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\cheng-mock-suite\tools\verify_protocol_ministry_platform.py
G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\cheng-mock-suite\tools\run_protocol_refactor_check.py
G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\cheng-mock-suite\tests\test_protocol_ministry_platform_evidence.py
G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\cheng-mock-suite\tests\test_protocol_ministry_platform_assertions.py
G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\cheng-mock-suite\tests\test_verify_protocol_ministry_platform_cli.py
G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\cheng-mock-suite\tests\test_protocol_refactor_runner.py
G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\cheng-mock-suite\fixtures\protocol_ministry_platform\manifest.json
G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\cheng-mock-suite\docs\protocol-ministry-platform-mock.md
G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\cheng-mock-suite\README.md
G:\work\multi-feature_cheng\_hub\plans\gate-ministry-entry-contract\tasks.md
```

责任划分：

| 文件 | 责任 |
| --- | --- |
| `evidence.py` | 读取 `requests.jsonl`、定位最新 run、按 path/subtype 过滤记录 |
| `assertions.py` | 生成 observe/contract 检查结果，不启动 HTTP 服务 |
| `runner.py` | 自动启动 mock、调用已运行的后端、收集 evidence、执行 assertions |
| `verify_protocol_ministry_platform.py` | 离线检查已有 `requests.jsonl` |
| `run_protocol_refactor_check.py` | 一键联调入口，假设后端已经启动 |

---

### Task 1: Evidence Reader

**Files:**

- Create: `G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\cheng-mock-suite\mock_ministry\mocks\protocol_ministry_platform\evidence.py`
- Create: `G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\cheng-mock-suite\tests\test_protocol_ministry_platform_evidence.py`

- [ ] **Step 1: Write the failing test**

Create `tests/test_protocol_ministry_platform_evidence.py`:

```python
from __future__ import annotations

import json

from mock_ministry.mocks.protocol_ministry_platform.evidence import (
    filter_records,
    latest_run_dir,
    load_records,
    summarize_records,
)


def _write_record(path, record):
    path.write_text(json.dumps(record, ensure_ascii=False) + "\n", encoding="utf-8")


def test_load_records_reads_jsonl_with_meta(tmp_path) -> None:
    record_file = tmp_path / "requests.jsonl"
    _write_record(
        record_file,
        {
            "method": "POST",
            "path": "/ministry/receive",
            "body": "{}",
            "meta": {
                "mock": "protocol-ministry-platform",
                "endpoint_role": "platform_receive",
                "protocol": {"orderID": "2-301-2026070300000000001", "orderSubType": 301},
                "validation": {"ok": True, "errors": [], "warnings": []},
            },
        },
    )

    records = load_records(record_file)

    assert len(records) == 1
    assert records[0].path == "/ministry/receive"
    assert records[0].order_id == "2-301-2026070300000000001"
    assert records[0].sub_type == 301
    assert records[0].validation_ok is True


def test_latest_run_dir_returns_newest_directory(tmp_path) -> None:
    older = tmp_path / "20260703-100000-000000"
    newer = tmp_path / "20260703-110000-000000"
    older.mkdir()
    newer.mkdir()
    (older / "requests.jsonl").write_text("", encoding="utf-8")
    (newer / "requests.jsonl").write_text("", encoding="utf-8")

    assert latest_run_dir(tmp_path) == newer


def test_filter_and_summarize_records(tmp_path) -> None:
    record_file = tmp_path / "requests.jsonl"
    records = [
        {
            "method": "POST",
            "path": "/ministry/receive",
            "body": "{}",
            "meta": {
                "protocol": {"orderID": "2-301-2026070300000000001", "orderSubType": 301},
                "validation": {"ok": True, "errors": [], "warnings": []},
            },
        },
        {
            "method": "POST",
            "path": "/api/v1/platformFileUpload",
            "body": "file",
            "meta": {
                "protocol": {"orderID": None, "orderSubType": None},
                "validation": {"ok": True, "errors": [], "warnings": ["legacy file path"]},
            },
        },
    ]
    record_file.write_text("\n".join(json.dumps(r, ensure_ascii=False) for r in records), encoding="utf-8")

    loaded = load_records(record_file)
    assert [r.path for r in filter_records(loaded, path="/ministry/receive")] == ["/ministry/receive"]

    summary = summarize_records(loaded)
    assert summary["total"] == 2
    assert summary["paths"]["/ministry/receive"] == 1
    assert summary["subtypes"]["301"] == 1
```

- [ ] **Step 2: Run test to verify it fails**

Run:

```powershell
cd G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\cheng-mock-suite
python -m pytest tests/test_protocol_ministry_platform_evidence.py -q
```

Expected: FAIL with `ModuleNotFoundError: No module named 'mock_ministry.mocks.protocol_ministry_platform.evidence'`.

- [ ] **Step 3: Implement evidence.py**

Create `mock_ministry/mocks/protocol_ministry_platform/evidence.py`:

```python
from __future__ import annotations

import json
from dataclasses import dataclass
from pathlib import Path
from typing import Any, Iterable


@dataclass(frozen=True)
class EvidenceRecord:
    raw: dict[str, Any]
    method: str
    path: str
    body: str
    order_id: str | None
    sub_type: int | None
    validation_ok: bool | None
    errors: tuple[str, ...]
    warnings: tuple[str, ...]


def _record_from_raw(raw: dict[str, Any]) -> EvidenceRecord:
    meta = raw.get("meta") or {}
    protocol = meta.get("protocol") or {}
    validation = meta.get("validation") or {}
    sub_type = protocol.get("orderSubType")
    if sub_type is not None:
        sub_type = int(sub_type)
    return EvidenceRecord(
        raw=raw,
        method=str(raw.get("method") or ""),
        path=str(raw.get("path") or ""),
        body=str(raw.get("body") or ""),
        order_id=protocol.get("orderID"),
        sub_type=sub_type,
        validation_ok=validation.get("ok"),
        errors=tuple(str(item) for item in validation.get("errors") or []),
        warnings=tuple(str(item) for item in validation.get("warnings") or []),
    )


def load_records(path: str | Path) -> list[EvidenceRecord]:
    record_path = Path(path)
    records: list[EvidenceRecord] = []
    for line in record_path.read_text(encoding="utf-8").splitlines():
        if not line.strip():
            continue
        raw = json.loads(line)
        if not isinstance(raw, dict):
            raise ValueError(f"record line must be object: {line}")
        records.append(_record_from_raw(raw))
    return records


def latest_run_dir(record_dir: str | Path) -> Path:
    root = Path(record_dir)
    candidates = [path for path in root.iterdir() if path.is_dir() and (path / "requests.jsonl").is_file()]
    if not candidates:
        raise FileNotFoundError(f"no mock evidence run found under {root}")
    return sorted(candidates, key=lambda path: path.name)[-1]


def filter_records(
    records: Iterable[EvidenceRecord],
    *,
    path: str | None = None,
    sub_type: int | None = None,
) -> list[EvidenceRecord]:
    result: list[EvidenceRecord] = []
    for record in records:
        if path is not None and record.path != path:
            continue
        if sub_type is not None and record.sub_type != sub_type:
            continue
        result.append(record)
    return result


def summarize_records(records: Iterable[EvidenceRecord]) -> dict[str, Any]:
    summary: dict[str, Any] = {"total": 0, "paths": {}, "subtypes": {}, "errors": 0, "warnings": 0}
    for record in records:
        summary["total"] += 1
        summary["paths"][record.path] = summary["paths"].get(record.path, 0) + 1
        if record.sub_type is not None:
            key = str(record.sub_type)
            summary["subtypes"][key] = summary["subtypes"].get(key, 0) + 1
        summary["errors"] += len(record.errors)
        summary["warnings"] += len(record.warnings)
    return summary
```

- [ ] **Step 4: Run test to verify it passes**

Run:

```powershell
python -m pytest tests/test_protocol_ministry_platform_evidence.py -q
```

Expected: `3 passed`.

- [ ] **Step 5: Run full mock suite**

Run:

```powershell
python -m pytest
```

Expected: all tests pass.

---

### Task 2: Observe 和 Contract 断言

**Files:**

- Create: `G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\cheng-mock-suite\mock_ministry\mocks\protocol_ministry_platform\assertions.py`
- Create: `G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\cheng-mock-suite\tests\test_protocol_ministry_platform_assertions.py`

- [ ] **Step 1: Write the failing test**

Create `tests/test_protocol_ministry_platform_assertions.py`:

```python
from __future__ import annotations

from mock_ministry.mocks.protocol_ministry_platform.assertions import evaluate_records
from mock_ministry.mocks.protocol_ministry_platform.evidence import EvidenceRecord


def _record(path="/ministry/receive", subtype=301, ok=True, errors=(), warnings=()):
    return EvidenceRecord(
        raw={},
        method="POST",
        path=path,
        body="{}",
        order_id=f"2-{subtype}-2026070300000000001" if subtype is not None else None,
        sub_type=subtype,
        validation_ok=ok,
        errors=tuple(errors),
        warnings=tuple(warnings),
    )


def test_observe_mode_accepts_legacy_file_path_as_warning() -> None:
    report = evaluate_records(
        [_record(path="/api/v1/platformFileUpload", subtype=None, warnings=("legacy file path",))],
        mode="observe",
    )

    assert report.ok is True
    assert report.failures == []
    assert any("legacy" in warning for warning in report.warnings)


def test_contract_mode_rejects_legacy_file_path() -> None:
    report = evaluate_records(
        [_record(path="/api/v1/platformFileUpload", subtype=None, warnings=("legacy file path",))],
        mode="contract",
    )

    assert report.ok is False
    assert any("/api/v1/platformFileUpload" in failure for failure in report.failures)


def test_contract_mode_requires_known_receive_subtype() -> None:
    report = evaluate_records([_record(path="/ministry/receive", subtype=999)], mode="contract")

    assert report.ok is False
    assert any("999" in failure for failure in report.failures)


def test_observe_mode_fails_when_no_records_exist() -> None:
    report = evaluate_records([], mode="observe")

    assert report.ok is False
    assert report.failures == ["没有发现 mock evidence 记录"]


def test_contract_mode_accepts_known_receive_subtype() -> None:
    report = evaluate_records([_record(path="/ministry/receive", subtype=301)], mode="contract")

    assert report.ok is True
    assert report.failures == []
```

- [ ] **Step 2: Run test to verify it fails**

Run:

```powershell
python -m pytest tests/test_protocol_ministry_platform_assertions.py -q
```

Expected: FAIL with `ModuleNotFoundError: No module named 'mock_ministry.mocks.protocol_ministry_platform.assertions'`.

- [ ] **Step 3: Implement assertions.py**

Create `mock_ministry/mocks/protocol_ministry_platform/assertions.py`:

```python
from __future__ import annotations

from dataclasses import dataclass, field
from typing import Iterable

from .contracts import (
    KNOWN_PROTOCOL_SUBTYPES,
    LEGACY_PLATFORM_FILE_UPLOAD_PATH,
    PLATFORM_FILE_PATH,
    PLATFORM_RECEIVE_PATH,
)
from .evidence import EvidenceRecord, summarize_records


@dataclass(frozen=True)
class CheckReport:
    mode: str
    ok: bool
    summary: dict
    failures: list[str] = field(default_factory=list)
    warnings: list[str] = field(default_factory=list)

    def to_dict(self) -> dict:
        return {
            "mode": self.mode,
            "ok": self.ok,
            "summary": self.summary,
            "failures": self.failures,
            "warnings": self.warnings,
        }


def evaluate_records(records: Iterable[EvidenceRecord], *, mode: str) -> CheckReport:
    record_list = list(records)
    if mode not in {"observe", "contract"}:
        raise ValueError("mode must be observe or contract")

    failures: list[str] = []
    warnings: list[str] = []
    summary = summarize_records(record_list)

    if not record_list:
        failures.append("没有发现 mock evidence 记录")
        return CheckReport(mode=mode, ok=False, summary=summary, failures=failures, warnings=warnings)

    for record in record_list:
        if record.validation_ok is False or record.errors:
            failures.append(f"{record.path} envelope validation failed: {'; '.join(record.errors)}")

        if record.path == LEGACY_PLATFORM_FILE_UPLOAD_PATH:
            message = f"当前后端仍在调用 {LEGACY_PLATFORM_FILE_UPLOAD_PATH}；协议目标应评估为 {PLATFORM_FILE_PATH}"
            if mode == "contract":
                failures.append(message)
            else:
                warnings.append(message)

        if record.path == PLATFORM_RECEIVE_PATH and record.sub_type is None:
            failures.append(f"{record.path} 缺少可识别 subtype")

        if record.sub_type is not None and record.sub_type not in KNOWN_PROTOCOL_SUBTYPES:
            failures.append(f"{record.path} 出现未知 subtype {record.sub_type}")

        for warning in record.warnings:
            warnings.append(f"{record.path}: {warning}")

    return CheckReport(mode=mode, ok=not failures, summary=summary, failures=failures, warnings=warnings)
```

- [ ] **Step 4: Run test to verify it passes**

Run:

```powershell
python -m pytest tests/test_protocol_ministry_platform_assertions.py -q
```

Expected: `5 passed`.

- [ ] **Step 5: Run full mock suite**

Run:

```powershell
python -m pytest
```

Expected: all tests pass.

---

### Task 3: 离线 Evidence 验证 CLI

**Files:**

- Create: `G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\cheng-mock-suite\tools\verify_protocol_ministry_platform.py`
- Create: `G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\cheng-mock-suite\tests\test_verify_protocol_ministry_platform_cli.py`

- [ ] **Step 1: Write the failing test**

Create `tests/test_verify_protocol_ministry_platform_cli.py`:

```python
from __future__ import annotations

import json
import subprocess
import sys


def _write_record(path):
    path.parent.mkdir(parents=True)
    path.write_text(
        json.dumps(
            {
                "method": "POST",
                "path": "/ministry/receive",
                "body": "{}",
                "meta": {
                    "protocol": {"orderID": "2-301-2026070300000000001", "orderSubType": 301},
                    "validation": {"ok": True, "errors": [], "warnings": []},
                },
            },
            ensure_ascii=False,
        )
        + "\n",
        encoding="utf-8",
    )


def test_verify_cli_outputs_json_report(tmp_path) -> None:
    record_file = tmp_path / "run" / "requests.jsonl"
    _write_record(record_file)

    result = subprocess.run(
        [
            sys.executable,
            "tools/verify_protocol_ministry_platform.py",
            "--record-file",
            str(record_file),
            "--mode",
            "contract",
            "--format",
            "json",
        ],
        text=True,
        capture_output=True,
        check=False,
    )

    assert result.returncode == 0
    payload = json.loads(result.stdout)
    assert payload["ok"] is True
    assert payload["mode"] == "contract"


def test_verify_cli_returns_nonzero_on_contract_failure(tmp_path) -> None:
    record_file = tmp_path / "run" / "requests.jsonl"
    record_file.parent.mkdir(parents=True)
    record_file.write_text(
        json.dumps(
            {
                "method": "POST",
                "path": "/api/v1/platformFileUpload",
                "body": "file",
                "meta": {
                    "protocol": {"orderID": None, "orderSubType": None},
                    "validation": {"ok": True, "errors": [], "warnings": []},
                },
            },
            ensure_ascii=False,
        )
        + "\n",
        encoding="utf-8",
    )

    result = subprocess.run(
        [
            sys.executable,
            "tools/verify_protocol_ministry_platform.py",
            "--record-file",
            str(record_file),
            "--mode",
            "contract",
            "--format",
            "json",
        ],
        text=True,
        capture_output=True,
        check=False,
    )

    assert result.returncode == 1
    payload = json.loads(result.stdout)
    assert payload["ok"] is False
```

- [ ] **Step 2: Run test to verify it fails**

Run:

```powershell
python -m pytest tests/test_verify_protocol_ministry_platform_cli.py -q
```

Expected: FAIL because `tools/verify_protocol_ministry_platform.py` does not exist.

- [ ] **Step 3: Implement CLI**

Create `tools/verify_protocol_ministry_platform.py`:

```python
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from mock_ministry.mocks.protocol_ministry_platform.assertions import evaluate_records
from mock_ministry.mocks.protocol_ministry_platform.evidence import latest_run_dir, load_records


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="Verify protocol ministry platform mock evidence.")
    parser.add_argument("--record-file")
    parser.add_argument("--record-dir", default="reports/mock-server")
    parser.add_argument("--mode", choices=["observe", "contract"], default="observe")
    parser.add_argument("--format", choices=["json", "markdown"], default="markdown")
    parser.add_argument("--output")
    return parser.parse_args()


def _resolve_record_file(args: argparse.Namespace) -> Path:
    if args.record_file:
        return Path(args.record_file)
    return latest_run_dir(args.record_dir) / "requests.jsonl"


def _to_markdown(payload: dict) -> str:
    lines = [
        f"# protocol-ministry-platform {payload['mode']} report",
        "",
        f"- ok: `{payload['ok']}`",
        f"- total: `{payload['summary']['total']}`",
        f"- failures: `{len(payload['failures'])}`",
        f"- warnings: `{len(payload['warnings'])}`",
        "",
        "## Failures",
    ]
    lines.extend(f"- {item}" for item in payload["failures"] or ["无"])
    lines.extend(["", "## Warnings"])
    lines.extend(f"- {item}" for item in payload["warnings"] or ["无"])
    return "\n".join(lines) + "\n"


def main() -> int:
    args = parse_args()
    records = load_records(_resolve_record_file(args))
    report = evaluate_records(records, mode=args.mode)
    payload = report.to_dict()

    if args.format == "json":
        content = json.dumps(payload, ensure_ascii=False, indent=2)
    else:
        content = _to_markdown(payload)

    if args.output:
        Path(args.output).write_text(content, encoding="utf-8")
    else:
        print(content)

    return 0 if report.ok else 1


if __name__ == "__main__":
    raise SystemExit(main())
```

- [ ] **Step 4: Run test to verify it passes**

Run:

```powershell
python -m pytest tests/test_verify_protocol_ministry_platform_cli.py -q
```

Expected: `2 passed`.

- [ ] **Step 5: Manual CLI smoke with existing evidence**

Start the mock in one terminal and send one request, or use an existing test-generated record file. Then run:

```powershell
python tools/verify_protocol_ministry_platform.py --mode observe --format markdown
```

Expected: command exits `0` when latest `requests.jsonl` contains valid records.

---

### Task 4: 自动联调 Runner

**Files:**

- Create: `G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\cheng-mock-suite\mock_ministry\mocks\protocol_ministry_platform\runner.py`
- Create: `G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\cheng-mock-suite\tools\run_protocol_refactor_check.py`
- Create: `G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\cheng-mock-suite\tests\test_protocol_refactor_runner.py`

- [ ] **Step 1: Write the failing test**

Create `tests/test_protocol_refactor_runner.py`:

```python
from __future__ import annotations

import json
import threading
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

from mock_ministry.mocks.protocol_ministry_platform.runner import run_refactor_check


class FakeBackendHandler(BaseHTTPRequestHandler):
    received_paths: list[str] = []

    def do_POST(self):
        FakeBackendHandler.received_paths.append(self.path)
        length = int(self.headers.get("Content-Length", "0") or "0")
        self.rfile.read(length)
        body = json.dumps({"statusCode": 0, "statusText": "fake backend accepted", "rspMsgCnt": ""}).encode("utf-8")
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def log_message(self, format, *args):
        return


def test_runner_sends_selected_fixture_to_running_backend(tmp_path) -> None:
    FakeBackendHandler.received_paths = []
    backend = ThreadingHTTPServer(("127.0.0.1", 0), FakeBackendHandler)
    thread = threading.Thread(target=backend.serve_forever, daemon=True)
    thread.start()

    try:
        host, port = backend.server_address
        result = run_refactor_check(
            backend_base_url=f"http://{host}:{port}",
            record_dir=tmp_path / "mock-server",
            mode="observe",
            send_cases=["policy_302"],
            outbound_paths=[],
            mock_port=0,
        )
    finally:
        backend.shutdown()
        thread.join(timeout=5)
        backend.server_close()

    assert result["backend_calls"][0]["case"] == "policy_302"
    assert FakeBackendHandler.received_paths == ["/api/ministry/receive"]
    assert Path(result["record_file"]).is_file()
    assert result["report"]["ok"] is True
```

- [ ] **Step 2: Run test to verify it fails**

Run:

```powershell
python -m pytest tests/test_protocol_refactor_runner.py -q
```

Expected: FAIL with `ModuleNotFoundError: No module named 'mock_ministry.mocks.protocol_ministry_platform.runner'`.

- [ ] **Step 3: Implement runner.py**

Create `mock_ministry/mocks/protocol_ministry_platform/runner.py`:

```python
from __future__ import annotations

import json
import threading
from pathlib import Path
from typing import Any
from urllib.parse import urljoin

import requests

from mock_ministry.cases import build_plain_envelope, load_case
from mock_ministry.recorder import FileRecorder

from .assertions import evaluate_records
from .evidence import load_records
from .server import create_server


def _url(base_url: str, path: str) -> str:
    return urljoin(base_url.rstrip("/") + "/", path.lstrip("/"))


def _post_json(base_url: str, path: str, payload: dict[str, Any]) -> dict[str, Any]:
    response = requests.post(
        _url(base_url, path),
        data=json.dumps(payload, ensure_ascii=False).encode("utf-8"),
        headers={"Content-Type": "application/json"},
        timeout=10,
    )
    return {"path": path, "status": response.status_code, "body": response.text}


def run_refactor_check(
    *,
    backend_base_url: str,
    record_dir: str | Path,
    mode: str,
    send_cases: list[str],
    outbound_paths: list[str],
    mock_host: str = "127.0.0.1",
    mock_port: int = 18080,
) -> dict[str, Any]:
    recorder = FileRecorder(base_dir=record_dir)
    server = create_server(host=mock_host, port=mock_port, recorder=recorder)
    thread = threading.Thread(target=server.serve_forever, daemon=True)
    thread.start()

    backend_calls: list[dict[str, Any]] = []
    try:
        for case_name in send_cases:
            payload = build_plain_envelope(load_case(case_name))
            result = _post_json(backend_base_url, "/api/ministry/receive", payload)
            result["case"] = case_name
            backend_calls.append(result)

        for path in outbound_paths:
            result = _post_json(backend_base_url, path, {})
            result["case"] = None
            backend_calls.append(result)
    finally:
        server.shutdown()
        thread.join(timeout=5)
        server.server_close()

    record_file = recorder.path
    records = load_records(record_file) if record_file.is_file() else []
    report = evaluate_records(records, mode=mode)
    return {
        "mock_url": f"http://{server.server_address[0]}:{server.server_address[1]}",
        "record_file": str(record_file),
        "backend_calls": backend_calls,
        "report": report.to_dict(),
    }
```

- [ ] **Step 4: Implement run_protocol_refactor_check.py**

Create `tools/run_protocol_refactor_check.py`:

```python
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from mock_ministry.mocks.protocol_ministry_platform.runner import run_refactor_check


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="Run mock-driven protocol refactor verification.")
    parser.add_argument("--backend-base-url", required=True)
    parser.add_argument("--record-dir", default="reports/mock-server")
    parser.add_argument("--mode", choices=["observe", "contract"], default="observe")
    parser.add_argument("--mock-host", default="127.0.0.1")
    parser.add_argument("--mock-port", type=int, default=18080)
    parser.add_argument("--send-case", action="append", default=["policy_302"])
    parser.add_argument("--outbound-path", action="append", default=[])
    parser.add_argument("--output")
    return parser.parse_args()


def main() -> int:
    args = parse_args()
    result = run_refactor_check(
        backend_base_url=args.backend_base_url,
        record_dir=args.record_dir,
        mode=args.mode,
        send_cases=args.send_case,
        outbound_paths=args.outbound_path,
        mock_host=args.mock_host,
        mock_port=args.mock_port,
    )
    content = json.dumps(result, ensure_ascii=False, indent=2)
    if args.output:
        Path(args.output).write_text(content, encoding="utf-8")
    else:
        print(content)
    return 0 if result["report"]["ok"] else 1


if __name__ == "__main__":
    raise SystemExit(main())
```

- [ ] **Step 5: Run test to verify it passes**

Run:

```powershell
python -m pytest tests/test_protocol_refactor_runner.py -q
```

Expected: `1 passed`.

- [ ] **Step 6: Run full mock suite**

Run:

```powershell
python -m pytest
```

Expected: all tests pass.

---

### Task 5: 文档和 Manifest 更新

**Files:**

- Modify: `G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\cheng-mock-suite\fixtures\protocol_ministry_platform\manifest.json`
- Modify: `G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\cheng-mock-suite\docs\protocol-ministry-platform-mock.md`
- Modify: `G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\cheng-mock-suite\README.md`
- Modify: `G:\work\multi-feature_cheng\_hub\plans\gate-ministry-entry-contract\tasks.md`

- [ ] **Step 1: Update manifest with verification modes**

Modify `fixtures/protocol_ministry_platform/manifest.json` to include this top-level object:

```json
"verification_modes": {
  "observe": {
    "purpose": "保护局部重构，记录当前项目行为，协议偏差只作为 warning",
    "expected_exit_code_when_warnings_only": 0
  },
  "contract": {
    "purpose": "以原始协议/产品要求为标准答案，协议偏差作为 failure",
    "expected_exit_code_when_warnings_only": 1
  }
}
```

- [ ] **Step 2: Document the offline verification command**

Append to `docs/protocol-ministry-platform-mock.md`:

````markdown
## 离线验证 evidence

```powershell
python tools/verify_protocol_ministry_platform.py --mode observe --format markdown
python tools/verify_protocol_ministry_platform.py --mode contract --format markdown
```

`observe` 用于重构保护，`contract` 用于协议契约检查。
````

- [ ] **Step 3: Document the one-command runner**

Append to `docs/protocol-ministry-platform-mock.md`:

````markdown
## 自动联调入口

当前后端已经启动后，执行：

```powershell
python tools/run_protocol_refactor_check.py --backend-base-url http://127.0.0.1:8000 --mode observe --send-case policy_302
```

如果需要触发后端 outbound，可显式传入路径：

```powershell
python tools/run_protocol_refactor_check.py --backend-base-url http://127.0.0.1:8000 --mode observe --outbound-path /api/ministry/register/platform
```

后端必须自行配置 `UPSTREAM_BASE_URL=http://127.0.0.1:<mock-port>`，否则后端 outbound 不会打到 mock。
````

- [ ] **Step 4: Update README quick start**

Add these commands under `Quick Start`:

```powershell
python tools/verify_protocol_ministry_platform.py --mode observe --format markdown
python tools/run_protocol_refactor_check.py --backend-base-url http://127.0.0.1:8000 --mode observe --send-case policy_302
```

- [ ] **Step 5: Update feature tasks.md**

Append to `T7` in `_hub/plans/gate-ministry-entry-contract/tasks.md`:

```markdown
  - 下一步验证计划：见 `mock-driven-refactor-verification-plan.md`。该计划把 mock 分成 `observe` 和 `contract` 两种验证模式，用于局部重构保护和协议偏差识别。
```

- [ ] **Step 6: Run documentation-related tests**

Run:

```powershell
python -m pytest tests/test_protocol_ministry_platform_manifest.py -q
```

Expected: manifest test passes. If it fails because the test expects an exact manifest shape, update the test assertion to also verify `verification_modes.observe` and `verification_modes.contract` exist.

---

### Task 6: 最终验证和交付

**Files:**

- No new source files.

- [ ] **Step 1: Run full mock suite**

Run:

```powershell
cd G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\cheng-mock-suite
python -m pytest
```

Expected: all tests pass.

- [ ] **Step 2: Dependency scan**

Run:

```powershell
rg -n "redis|psycopg|postgres|fastapi|uvicorn|web3|staking|eth-account" .
```

Expected: no matches. Exit code `1` from `rg` is acceptable because it means no matches.

- [ ] **Step 3: Confirm cheng-acceptance-tests remains untouched**

Run:

```powershell
git -C G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\cheng-acceptance-tests status --short --branch
```

Expected:

```text
## zheng/20260702/feature/gate-ministry-entry-contract...origin/main
```

- [ ] **Step 4: Review changed files in mock suite**

Run:

```powershell
git -C G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\cheng-mock-suite status --short --branch
git -C G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\cheng-mock-suite diff --stat
```

Expected: changed files are limited to `cheng-mock-suite` files listed in this plan.

- [ ] **Step 5: Commit when the user asks**

Do not commit automatically unless the user explicitly asks. When asked to commit, run:

```powershell
git -C G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\cheng-mock-suite add .
git -C G:\work\multi-feature_cheng\features\gate-ministry-entry-contract\cheng-mock-suite commit -m "feat: add protocol mock verification modes"
```

---

## Self-Review

- Spec coverage: plan covers the agreed direction of “第一版 mock 服务于局部重构，同时尽量以原始协议/产品要求为标准答案”。
- Scope check: implementation is isolated to `cheng-mock-suite` plus current feature plan docs. `cheng-acceptance-tests` remains untouched.
- Type consistency: `EvidenceRecord`, `CheckReport`, `evaluate_records`, `load_records`, `run_refactor_check` names are consistent across tasks.
- Verification coverage: each source task starts with a failing test, then adds minimal implementation, then runs focused and full tests.
