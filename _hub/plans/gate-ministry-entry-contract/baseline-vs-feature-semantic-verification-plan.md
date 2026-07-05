# Baseline vs Feature 语义验证实施计划

> **给 agentic worker 的要求：** 执行本计划时必须使用 `superpowers:subagent-driven-development`（推荐）或 `superpowers:executing-plans`，并按任务逐项执行。步骤使用 checkbox（`- [ ]`）格式，方便跟踪。

**目标：** 为 `gate-ministry-entry-contract` 重构建立一套可重复的 master-vs-feature 语义对比验证流程：用根目录下固定的一套 mock 和 test 代码，分别打 `vul` 的 master 基线分支和当前 feature 分支，并生成可 review 的 markdown 证据。

**架构：** 只有后端 `vul` 分支参与切换；mock/test 不跟着后端分支切换。根目录 `D:\work\multi-feature_cheng\ministry-mock-suite` 作为固定 mock fixture 来源，根目录 `D:\work\multi-feature_cheng\cheng-acceptance-tests` 作为固定 test/harness 代码库。验证时从 `master` 新建 `codex/verify-master-baseline` 对比分支并放到 `features\gate-ministry-entry-contract\vul-master-baseline` worktree，当前 feature 后端仍使用 `features\gate-ministry-entry-contract\vul`，两边分别跑在不同端口，再由固定 test harness 统一请求、规范化、对比。

**技术栈：** Python 3.11、pytest、requests、现有 `vul-backend-py311` conda 环境、FastAPI/uvicorn 后端、本地 PostgreSQL `vul`、本地 Redis DB 2、根目录固定的 `ministry-mock-suite` fixtures、根目录固定的 `cheng-acceptance-tests` harness。

---

## 2026-07-05 执行修订

本次执行按以下约束推进，优先级高于后文早期草案细节：

- `D:\work\multi-feature_cheng\ministry-mock-suite` 新增固定 semantic compare case manifest，并提交到该 repo。
- `D:\work\multi-feature_cheng\cheng-acceptance-tests` 新增固定 semantic probe/compare harness，并提交到该 repo。
- `vul` 的 master 对比分支必须从 `master` 新建为 `codex/verify-master-baseline`，worktree 放在 `D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul-master-baseline`。
- 测试时不要 checkout 到 `master` 上执行；baseline 使用 `codex/verify-master-baseline` 分支，feature 使用 `zheng/20260702/feature/gate-ministry-entry-contract` 分支。
- 两个 subagent 分别只负责一个后端分支：
  - baseline agent：启动/测试 `vul-master-baseline`，生成 `baseline.json` 和 `baseline.md`。
  - feature agent：启动/测试 `features\gate-ministry-entry-contract\vul`，生成 `feature.json` 和 `feature.md`。
- 主线程读取两个 agent 生成的 JSON/MD，再运行 compare CLI 生成 `compare.json` 和 `compare.md`。

### 2026-07-05 实际落地版本

以下记录是本轮执行的真实路径和命令，优先级高于后文早期草案中的示例代码：

- 固定 mock repo commit：`114c488 test: add semantic compare case manifest`。
- 固定 test repo commit：`737accd test: add ministry semantic compare harness`。
- baseline worktree：`D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul-master-baseline`，分支 `codex/verify-master-baseline`，来源 `master`。
- feature worktree：`D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul`，分支 `zheng/20260702/feature/gate-ministry-entry-contract`。
- evidence 目录：`D:\work\multi-feature_cheng\_hub\plans\gate-ministry-entry-contract\verify\semantic-compare`。
- probe CLI：`D:\work\multi-feature_cheng\cheng-acceptance-tests\tools\run_ministry_semantic_probe.py`。
- compare CLI：`D:\work\multi-feature_cheng\cheng-acceptance-tests\tools\compare_ministry_semantic_reports.py`。
- baseline 输出：`baseline.json`、`baseline.md`。
- feature 输出：`feature.json`、`feature.md`。
- compare 输出：`compare.json`、`compare.md`。
- 后端启动时使用进程环境变量覆盖到本机 PostgreSQL/Redis，baseline worktree 的 `.env.dev` 文件不做修改。

本轮执行中，后文“任务 1-6”的大段示例代码仅保留为设计背景；实际可复用的实现以固定 test repo 上述 commit 中的文件为准。

### 2026-07-05 执行结果

- baseline probe：`verify\semantic-compare\baseline.md`，所有 case 均为 HTTP 200 / `statusCode=7` 参数解码错误。
- feature probe：`verify\semantic-compare\feature.md`，302/307/309/303 均为 HTTP 200 / `statusCode=0`，399 为 HTTP 200 / `statusCode=1`。
- compare report：`verify\semantic-compare\compare.md`。
- compare verdict：`PASS`。
- 五个 case 均分类为 `expected_fix`，未发现 `regression`。

## 必须遵守的目录边界

- 后端 baseline 分支：只在 `D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul-master-baseline` 中创建和运行。
- 后端 feature 分支：只使用 `D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul`。
- 固定 mock 代码：只使用 `D:\work\multi-feature_cheng\ministry-mock-suite`。
- 固定 test 代码：只使用 `D:\work\multi-feature_cheng\cheng-acceptance-tests`。
- 执行 baseline/feature 对比时，不允许切换 `ministry-mock-suite` 或 `cheng-acceptance-tests` 的分支。
- 如果需要把 feature 中写好的 mock/test 固化到根目录，先在根目录对应 repo 中提交，然后再开始 baseline/feature 对比。

## 语义一致性的定义

不比较 raw ciphertext、时间戳、签名、生成的 request id、日志行、数据库自增 id。

只比较这些稳定响应事实：

- 请求 case id
- 请求路径
- HTTP status family
- 外层 `statusCode`
- 外层 `statusText`
- 是否存在 `rspMsgCnt`
- 是否存在响应加密头：`X-Enc-Key`、`X-Enc-Key-G`、`X-Enc-Nonce`、`X-Enc-Auth-Tag`
- 去掉易变值后的 JSON response key shape

分类规则：

- `same`：baseline 和 feature 的规范化结果一致。
- `expected_fix`：baseline 和 feature 不一致，但该 case 属于本次 gate 已知修复范围，并且 feature 结果满足合同。
- `regression`：baseline 和 feature 在非已知修复范围内不一致，或者 feature 结果没有满足必需合同。

本次重构的已知 gate-fix cases：

```python
EXPECTED_FIX_CASES = {
    "policy_302",
    "test_data_307_tst_type_1",
    "device_cmd_309",
    "platform_event_303",
    "unknown_subtype_399",
}
```

feature 侧应满足的合同状态：

```python
EXPECTED_FEATURE_STATUS = {
    "policy_302": 0,
    "test_data_307_tst_type_1": 0,
    "device_cmd_309": 0,
    "platform_event_303": 0,
    "unknown_subtype_399": 1,
}
```

## 文件结构

- 固定 mock repo，不切分支：
  - 使用：`D:\work\multi-feature_cheng\ministry-mock-suite\fixtures\receive\*.json`
  - 使用：`D:\work\multi-feature_cheng\ministry-mock-suite\mock_ministry\cases.py` 中的 plain envelope 约定
- 固定 test repo，新增 harness：
  - 新建：`D:\work\multi-feature_cheng\cheng-acceptance-tests\framework\invariants\ministry_semantics.py`
  - 新建：`D:\work\multi-feature_cheng\cheng-acceptance-tests\tools\run_ministry_semantic_probe.py`
  - 新建：`D:\work\multi-feature_cheng\cheng-acceptance-tests\tools\compare_ministry_semantic_reports.py`
  - 新建：`D:\work\multi-feature_cheng\cheng-acceptance-tests\tests\blackbox\ministry\test_semantic_compare.py`
- 运行时生成证据：
  - `_hub/plans/gate-ministry-entry-contract/verify/baseline-vs-feature/baseline.json`
  - `_hub/plans/gate-ministry-entry-contract/verify/baseline-vs-feature/feature.json`
  - `_hub/plans/gate-ministry-entry-contract/verify/baseline-vs-feature/compare.json`
  - `_hub/plans/gate-ministry-entry-contract/verify/baseline-vs-feature/compare.md`

## 任务 0：确认根目录固定 mock/test repo

**文件：**

- 使用：`D:\work\multi-feature_cheng\ministry-mock-suite`
- 使用：`D:\work\multi-feature_cheng\cheng-acceptance-tests`

- [ ] **步骤 1：确认固定目录存在**

运行：

```powershell
Test-Path D:\work\multi-feature_cheng\ministry-mock-suite\.git
Test-Path D:\work\multi-feature_cheng\cheng-acceptance-tests\.git
```

预期：

```text
True
True
```

- [ ] **步骤 2：如果 test 目录缺失，从 mirror 克隆**

只有当上一步第二行不是 `True` 时才运行：

```powershell
git clone D:\work\multi-feature_cheng\_mirrors\cheng-acceptance-tests.git D:\work\multi-feature_cheng\cheng-acceptance-tests
```

预期：

```text
Cloning into 'D:\work\multi-feature_cheng\cheng-acceptance-tests'
```

- [ ] **步骤 3：如果 mock 目录缺失，从 mirror 克隆到固定 mock 路径**

只有当步骤 1 第一行不是 `True` 时才运行：

```powershell
git clone D:\work\multi-feature_cheng\_mirrors\cheng-mock-suite.git D:\work\multi-feature_cheng\ministry-mock-suite
```

预期：

```text
Cloning into 'D:\work\multi-feature_cheng\ministry-mock-suite'
```

- [ ] **步骤 4：记录固定 repo 当前 commit**

运行：

```powershell
git -C D:\work\multi-feature_cheng\ministry-mock-suite log --oneline -1
git -C D:\work\multi-feature_cheng\cheng-acceptance-tests log --oneline -1
```

预期：输出两个 commit id。后续 baseline/feature 对比期间不要再切换这两个 repo。

## 任务 1：在固定 test repo 中增加语义对比单元测试

**文件：**

- 新建：`D:\work\multi-feature_cheng\cheng-acceptance-tests\tests\blackbox\ministry\test_semantic_compare.py`
- 任务 2 再新建：`D:\work\multi-feature_cheng\cheng-acceptance-tests\framework\invariants\ministry_semantics.py`

- [ ] **步骤 1：写失败测试**

新增这个文件：

```python
from __future__ import annotations

import json
from pathlib import Path

from framework.invariants.ministry_semantics import (
    build_plain_envelope,
    compare_reports,
    load_receive_case,
    normalize_backend_call,
    render_markdown,
)


def _report(*calls):
    return {"backend_calls": list(calls)}


def _call(case, status_code, status_text="success.", headers=None):
    return {
        "case": case,
        "path": "/api/ministry/receive",
        "status": 200,
        "body": json.dumps(
            {
                "orderID": "order-1",
                "statusCode": status_code,
                "statusText": status_text,
                "rspMsgCnt": "cipher",
            },
            ensure_ascii=False,
        ),
        "headers": headers
        or {
            "x-enc-key": "k",
            "x-enc-key-g": "g",
            "x-enc-nonce": "n",
            "x-enc-auth-tag": "t",
        },
    }


def test_load_receive_case_and_build_plain_envelope(tmp_path):
    fixture_root = tmp_path / "ministry-mock-suite"
    case_dir = fixture_root / "fixtures" / "receive"
    case_dir.mkdir(parents=True)
    (case_dir / "policy_302.json").write_text(
        json.dumps(
            {
                "outer": {"orderID": "2-302-1", "orgCode": "MIIT", "ispCode": "CMCC", "ctxCode": 0},
                "inner": {"dataType": 2, "dataSubType": 302, "sign": ""},
            }
        ),
        encoding="utf-8",
    )

    case = load_receive_case(fixture_root, "policy_302")
    envelope = build_plain_envelope(case)

    assert envelope["orderID"] == "2-302-1"
    assert json.loads(envelope["reqMsgCnt"]) == {"dataType": 2, "dataSubType": 302, "sign": ""}


def test_normalize_backend_call_keeps_stable_semantics():
    normalized = normalize_backend_call(_call("policy_302", 0))

    assert normalized == {
        "case": "policy_302",
        "path": "/api/ministry/receive",
        "http_status": 200,
        "http_status_family": 2,
        "outer_status_code": 0,
        "outer_status_text": "success.",
        "has_rsp_msg_cnt": True,
        "has_encryption_headers": True,
        "body_keys": ["orderID", "rspMsgCnt", "statusCode", "statusText"],
    }


def test_compare_reports_classifies_exact_match_as_same():
    result = compare_reports(
        baseline=_report(_call("policy_302", 0)),
        feature=_report(_call("policy_302", 0)),
    )

    assert result["verdict"] == "PASS"
    assert result["cases"][0]["classification"] == "same"


def test_compare_reports_classifies_known_gate_fix_when_feature_satisfies_contract():
    result = compare_reports(
        baseline=_report(_call("unknown_subtype_399", 0)),
        feature=_report(_call("unknown_subtype_399", 1, "ID不存在")),
    )

    assert result["verdict"] == "PASS"
    assert result["cases"][0]["classification"] == "expected_fix"


def test_compare_reports_flags_unexpected_feature_change_as_regression():
    result = compare_reports(
        baseline=_report(_call("legacy_case", 0)),
        feature=_report(_call("legacy_case", 133, "系统异常")),
    )

    assert result["verdict"] == "FAIL"
    assert result["cases"][0]["classification"] == "regression"


def test_render_markdown_includes_verdict_and_case_table():
    result = compare_reports(
        baseline=_report(_call("policy_302", 133, "系统异常")),
        feature=_report(_call("policy_302", 0)),
    )

    markdown = render_markdown(result)

    assert "# Baseline vs Feature 语义对比" in markdown
    assert "Verdict: PASS" in markdown
    assert "| policy_302 | expected_fix |" in markdown
```

- [ ] **步骤 2：运行测试确认 RED**

运行：

```powershell
cd D:\work\multi-feature_cheng\cheng-acceptance-tests
& D:\Programs\Miniconda3\condabin\conda.bat run -n vul-backend-py311 python -m pytest tests\blackbox\ministry\test_semantic_compare.py -q
```

预期：

```text
ModuleNotFoundError: No module named 'framework.invariants.ministry_semantics'
```

## 任务 2：实现固定 test harness 的语义对比模块

**文件：**

- 新建：`D:\work\multi-feature_cheng\cheng-acceptance-tests\framework\invariants\ministry_semantics.py`
- 测试：`D:\work\multi-feature_cheng\cheng-acceptance-tests\tests\blackbox\ministry\test_semantic_compare.py`

- [ ] **步骤 1：增加实现**

新建这个文件：

```python
from __future__ import annotations

import json
from pathlib import Path
from typing import Any
from urllib.parse import urljoin

import requests


REQUIRED_ENCRYPTION_HEADERS = ("x-enc-key", "x-enc-key-g", "x-enc-nonce", "x-enc-auth-tag")

EXPECTED_FIX_CASES = {
    "policy_302",
    "test_data_307_tst_type_1",
    "device_cmd_309",
    "platform_event_303",
    "unknown_subtype_399",
}

EXPECTED_FEATURE_STATUS = {
    "policy_302": 0,
    "test_data_307_tst_type_1": 0,
    "device_cmd_309": 0,
    "platform_event_303": 0,
    "unknown_subtype_399": 1,
}


def load_receive_case(mock_root: str | Path, case_id: str) -> dict[str, Any]:
    if "/" in case_id or "\\" in case_id:
        raise ValueError("case_id must not contain path separators")
    path = Path(mock_root) / "fixtures" / "receive" / f"{case_id}.json"
    return json.loads(path.read_text(encoding="utf-8"))


def build_plain_envelope(case: dict[str, Any]) -> dict[str, Any]:
    outer = dict(case["outer"])
    inner = dict(case["inner"])
    outer["reqMsgCnt"] = json.dumps(inner, ensure_ascii=False, separators=(",", ":"))
    return outer


def _url(base_url: str, path: str) -> str:
    return urljoin(base_url.rstrip("/") + "/", path.lstrip("/"))


def post_receive_case(base_url: str, case_id: str, case: dict[str, Any]) -> dict[str, Any]:
    try:
        response = requests.post(
            _url(base_url, "/api/ministry/receive"),
            data=json.dumps(build_plain_envelope(case), ensure_ascii=False).encode("utf-8"),
            headers={"Content-Type": "application/json"},
            timeout=10,
        )
    except requests.RequestException as exc:
        return {
            "case": case_id,
            "path": "/api/ministry/receive",
            "status": 0,
            "body": f"request failed: {exc}",
            "headers": {},
        }
    return {
        "case": case_id,
        "path": "/api/ministry/receive",
        "status": response.status_code,
        "body": response.text,
        "headers": {key.lower(): value for key, value in response.headers.items()},
    }


def run_receive_suite(base_url: str, mock_root: str | Path, case_ids: list[str]) -> dict[str, Any]:
    calls = [post_receive_case(base_url, case_id, load_receive_case(mock_root, case_id)) for case_id in case_ids]
    failures = [
        f"{call['case']} returned HTTP {call['status']}"
        for call in calls
        if int(call.get("status", 0)) < 200 or int(call.get("status", 0)) >= 300
    ]
    return {"backend_calls": calls, "report": {"ok": not failures, "failures": failures, "total": len(calls)}}


def _parse_json_body(raw_body: Any) -> dict[str, Any]:
    if isinstance(raw_body, dict):
        return raw_body
    if not isinstance(raw_body, str) or not raw_body.strip():
        return {}
    try:
        parsed = json.loads(raw_body)
    except json.JSONDecodeError:
        return {"_raw_body": raw_body}
    return parsed if isinstance(parsed, dict) else {"_json_body": parsed}


def _lower_headers(headers: dict[str, Any] | None) -> dict[str, str]:
    return {str(key).lower(): str(value) for key, value in (headers or {}).items()}


def normalize_backend_call(call: dict[str, Any]) -> dict[str, Any]:
    body = _parse_json_body(call.get("body"))
    headers = _lower_headers(call.get("headers"))
    status = int(call.get("status") or 0)
    return {
        "case": call.get("case"),
        "path": call.get("path"),
        "http_status": status,
        "http_status_family": status // 100,
        "outer_status_code": body.get("statusCode"),
        "outer_status_text": body.get("statusText"),
        "has_rsp_msg_cnt": bool(body.get("rspMsgCnt")),
        "has_encryption_headers": all(bool(headers.get(header)) for header in REQUIRED_ENCRYPTION_HEADERS),
        "body_keys": sorted(body.keys()),
    }


def _calls_by_case(report: dict[str, Any]) -> dict[str, dict[str, Any]]:
    return {
        str(call.get("case")): normalize_backend_call(call)
        for call in report.get("backend_calls", [])
        if call.get("case") is not None
    }


def _feature_satisfies_contract(case_id: str, normalized: dict[str, Any]) -> bool:
    expected_status = EXPECTED_FEATURE_STATUS.get(case_id)
    if expected_status is None:
        return False
    return (
        normalized["http_status_family"] == 2
        and normalized["outer_status_code"] == expected_status
        and normalized["has_rsp_msg_cnt"] is True
        and normalized["has_encryption_headers"] is True
    )


def _classify(case_id: str, baseline: dict[str, Any] | None, feature: dict[str, Any] | None) -> str:
    if baseline == feature and feature is not None:
        return "same"
    if feature is not None and case_id in EXPECTED_FIX_CASES and _feature_satisfies_contract(case_id, feature):
        return "expected_fix"
    return "regression"


def compare_reports(*, baseline: dict[str, Any], feature: dict[str, Any]) -> dict[str, Any]:
    baseline_cases = _calls_by_case(baseline)
    feature_cases = _calls_by_case(feature)
    case_ids = sorted(set(baseline_cases) | set(feature_cases))
    cases = []
    for case_id in case_ids:
        baseline_value = baseline_cases.get(case_id)
        feature_value = feature_cases.get(case_id)
        cases.append(
            {
                "case": case_id,
                "classification": _classify(case_id, baseline_value, feature_value),
                "baseline": baseline_value,
                "feature": feature_value,
            }
        )
    verdict = "PASS" if all(case["classification"] in {"same", "expected_fix"} for case in cases) else "FAIL"
    return {"verdict": verdict, "cases": cases}


def render_markdown(result: dict[str, Any]) -> str:
    lines = [
        "# Baseline vs Feature 语义对比",
        "",
        f"Verdict: {result['verdict']}",
        "",
        "| Case | Classification | Baseline status | Feature status |",
        "| --- | --- | --- | --- |",
    ]
    for case in result["cases"]:
        baseline = case.get("baseline") or {}
        feature = case.get("feature") or {}
        lines.append(
            "| {case_id} | {classification} | {baseline_status} | {feature_status} |".format(
                case_id=case["case"],
                classification=case["classification"],
                baseline_status=baseline.get("outer_status_code", ""),
                feature_status=feature.get("outer_status_code", ""),
            )
        )
    lines.append("")
    return "\n".join(lines)
```

- [ ] **步骤 2：运行测试确认 GREEN**

运行：

```powershell
cd D:\work\multi-feature_cheng\cheng-acceptance-tests
& D:\Programs\Miniconda3\condabin\conda.bat run -n vul-backend-py311 python -m pytest tests\blackbox\ministry\test_semantic_compare.py -q
```

预期：

```text
6 passed
```

- [ ] **步骤 3：提交固定 test harness**

运行：

```powershell
cd D:\work\multi-feature_cheng\cheng-acceptance-tests
git add framework\invariants\ministry_semantics.py tests\blackbox\ministry\test_semantic_compare.py
git commit -m "test: add ministry semantic compare harness"
```

## 任务 3：增加语义对比 CLI

**文件：**

- 新建：`D:\work\multi-feature_cheng\cheng-acceptance-tests\tools\run_ministry_semantic_probe.py`
- 新建：`D:\work\multi-feature_cheng\cheng-acceptance-tests\tools\compare_ministry_semantic_reports.py`

- [ ] **步骤 1：创建 CLI**

新建这个文件：

```python
from __future__ import annotations

import argparse
import json
from pathlib import Path

from framework.invariants.ministry_semantics import compare_reports, render_markdown, run_receive_suite


DEFAULT_CASES = [
    "policy_302",
    "test_data_307_tst_type_1",
    "device_cmd_309",
    "platform_event_303",
    "unknown_subtype_399",
]


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="Run baseline-vs-feature ministry semantic comparison.")
    parser.add_argument("--baseline-base-url", required=True)
    parser.add_argument("--feature-base-url", required=True)
    parser.add_argument("--mock-root", required=True)
    parser.add_argument("--output-dir", required=True)
    parser.add_argument("--case", action="append", default=[])
    return parser.parse_args()


def _write_json(path: Path, payload: dict) -> None:
    path.write_text(json.dumps(payload, ensure_ascii=False, indent=2), encoding="utf-8")


def main() -> int:
    args = parse_args()
    output_dir = Path(args.output_dir)
    output_dir.mkdir(parents=True, exist_ok=True)
    case_ids = args.case or DEFAULT_CASES

    baseline = run_receive_suite(args.baseline_base_url, args.mock_root, case_ids)
    feature = run_receive_suite(args.feature_base_url, args.mock_root, case_ids)
    compare = compare_reports(baseline=baseline, feature=feature)

    _write_json(output_dir / "baseline.json", baseline)
    _write_json(output_dir / "feature.json", feature)
    _write_json(output_dir / "compare.json", compare)
    (output_dir / "compare.md").write_text(render_markdown(compare), encoding="utf-8")
    return 0 if compare["verdict"] == "PASS" else 1


if __name__ == "__main__":
    raise SystemExit(main())
```

- [ ] **步骤 2：用单元测试和 CLI import 做 smoke**

运行：

```powershell
cd D:\work\multi-feature_cheng\cheng-acceptance-tests
& D:\Programs\Miniconda3\condabin\conda.bat run -n vul-backend-py311 python -m pytest tests\blackbox\ministry\test_semantic_compare.py -q
& D:\Programs\Miniconda3\condabin\conda.bat run -n vul-backend-py311 python tools\run_ministry_semantic_compare.py --help
```

预期：

```text
6 passed
usage: run_ministry_semantic_compare.py
```

- [ ] **步骤 3：提交 CLI**

运行：

```powershell
cd D:\work\multi-feature_cheng\cheng-acceptance-tests
git add tools\run_ministry_semantic_compare.py
git commit -m "test: add ministry semantic compare cli"
```

## 任务 4：从 master 新建对比分支和 baseline worktree

**文件：**

- 创建运行目录：`D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul-master-baseline`
- 只影响 `vul` git repo，不影响 mock/test repo。

- [ ] **步骤 1：从 master 新建对比分支**

从 `D:\work\multi-feature_cheng` 运行：

```powershell
$baselineRoot = "D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul-master-baseline"
New-Item -ItemType Directory -Force (Split-Path $baselineRoot) | Out-Null
git -C D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul worktree add -B codex/verify-master-baseline $baselineRoot master
```

预期：

```text
Preparing worktree
HEAD is now at <master commit>
```

- [ ] **步骤 2：确认对比分支不是 feature 分支**

运行：

```powershell
git -C D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul-master-baseline branch --show-current
git -C D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul branch --show-current
```

预期：

```text
codex/verify-master-baseline
zheng/20260702/feature/gate-ministry-entry-contract
```

## 任务 5：启动两个后端并执行固定 test 对比

**文件：**

- 运行证据目录：`D:\work\multi-feature_cheng\_hub\plans\gate-ministry-entry-contract\verify\baseline-vs-feature`

- [ ] **步骤 1：确认 PostgreSQL 和 Redis**

运行：

```powershell
$env:PGPASSWORD = "postgres"
& "D:\Program Files\PostgreSQL\18\bin\psql.exe" -h 127.0.0.1 -p 5432 -U postgres -d vul -tAc "select current_database();"
D:\work\multi-feature_cheng\_local\start-wsl-redis.ps1
```

预期：

```text
vul
PONG
```

- [ ] **步骤 2：在 8010 端口启动 baseline backend**

在专门给 baseline backend 的 PowerShell 窗口运行：

```powershell
cd D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul-master-baseline\backend
$env:APP_ENV = "dev"
$env:DB_HOST = "127.0.0.1"
$env:DB_PORT = "5432"
$env:DB_USER = "postgres"
$env:DB_PASSWORD = "postgres"
$env:DB_NAME = "vul"
$env:REDIS_HOST = "127.0.0.1"
$env:REDIS_PORT = "6379"
$env:REDIS_DB = "2"
$env:REDIS_URL = "redis://127.0.0.1:6379/2"
$env:UPSTREAM_BASE_URL = "http://127.0.0.1:18080"
& D:\Programs\Miniconda3\condabin\conda.bat run -n vul-backend-py311 uvicorn app.main:app --host 127.0.0.1 --port 8010
```

在第二个 PowerShell 做 readiness check：

```powershell
Invoke-WebRequest http://127.0.0.1:8010/api/ministry/receive -Method GET -SkipHttpErrorCheck | Select-Object StatusCode
```

预期：

```text
405
```

- [ ] **步骤 3：在 8011 端口启动 feature backend**

在专门给 feature backend 的 PowerShell 窗口运行：

```powershell
cd D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend
$env:APP_ENV = "dev"
$env:DB_HOST = "127.0.0.1"
$env:DB_PORT = "5432"
$env:DB_USER = "postgres"
$env:DB_PASSWORD = "postgres"
$env:DB_NAME = "vul"
$env:REDIS_HOST = "127.0.0.1"
$env:REDIS_PORT = "6379"
$env:REDIS_DB = "2"
$env:REDIS_URL = "redis://127.0.0.1:6379/2"
$env:UPSTREAM_BASE_URL = "http://127.0.0.1:18080"
& D:\Programs\Miniconda3\condabin\conda.bat run -n vul-backend-py311 uvicorn app.main:app --host 127.0.0.1 --port 8011
```

在第二个 PowerShell 做 readiness check：

```powershell
Invoke-WebRequest http://127.0.0.1:8011/api/ministry/receive -Method GET -SkipHttpErrorCheck | Select-Object StatusCode
```

预期：

```text
405
```

- [ ] **步骤 4：用固定 test repo 执行对比**

运行：

```powershell
cd D:\work\multi-feature_cheng\cheng-acceptance-tests
$evidence = "D:\work\multi-feature_cheng\_hub\plans\gate-ministry-entry-contract\verify\baseline-vs-feature"
& D:\Programs\Miniconda3\condabin\conda.bat run -n vul-backend-py311 python tools\compare_ministry_semantic_reports.py `
  --baseline-json "$evidence\baseline.json" `
  --feature-json "$evidence\feature.json" `
  --output-dir "$evidence"
```

预期：

```text
退出码为 0
```

预期 markdown 必须包含：

```text
Verdict: PASS
```

- [ ] **步骤 5：提交根仓库证据**

从 `D:\work\multi-feature_cheng` 运行：

```powershell
git add _hub\plans\gate-ministry-entry-contract\verify\baseline-vs-feature\baseline.json `
        _hub\plans\gate-ministry-entry-contract\verify\baseline-vs-feature\feature.json `
        _hub\plans\gate-ministry-entry-contract\verify\baseline-vs-feature\compare.json `
        _hub\plans\gate-ministry-entry-contract\verify\baseline-vs-feature\compare.md
git commit -m "docs: add baseline semantic compare evidence"
```

## 任务 6：最终验证和 review

**文件：**

- 修改：`D:\work\multi-feature_cheng\_hub\plans\gate-ministry-entry-contract\verify\REVIEW_LOOP.md`

- [ ] **步骤 1：运行固定 mock repo 测试**

运行：

```powershell
cd D:\work\multi-feature_cheng\ministry-mock-suite
& D:\Programs\Miniconda3\condabin\conda.bat run -n vul-backend-py311 python -m pytest -q
```

预期：

```text
全部测试通过
```

- [ ] **步骤 2：运行固定 test repo 测试**

运行：

```powershell
cd D:\work\multi-feature_cheng\cheng-acceptance-tests
& D:\Programs\Miniconda3\condabin\conda.bat run -n vul-backend-py311 python -m pytest -q
```

预期：

```text
全部测试通过
```

- [ ] **步骤 3：在 feature 后端运行 backend tests**

运行：

```powershell
cd D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\vul\backend
& D:\Programs\Miniconda3\condabin\conda.bat run -n vul-backend-py311 python -m pytest tests -q
```

预期：

```text
91 passed
```

- [ ] **步骤 4：追加 review 记录**

给 `_hub/plans/gate-ministry-entry-contract/verify/REVIEW_LOOP.md` 增加新章节：

```markdown
## Round 7 - 2026-07-05

### Inputs

- Stable mock repo: `D:\work\multi-feature_cheng\ministry-mock-suite`
- Stable test repo: `D:\work\multi-feature_cheng\cheng-acceptance-tests`
- Baseline backend worktree: `features/gate-ministry-entry-contract/vul-master-baseline`, branch `codex/verify-master-baseline`, based on `master`
- Feature backend worktree: `features/gate-ministry-entry-contract/vul`
- Mock cases: `policy_302`, `test_data_307_tst_type_1`, `device_cmd_309`, `platform_event_303`, `unknown_subtype_399`
- Evidence: `verify/baseline-vs-feature/compare.md`

### Verdict

PASS if `compare.md` reports `Verdict: PASS`.

### Interpretation

- `same` means feature preserved baseline semantics for that case.
- `expected_fix` means master differed, but feature satisfies the gate contract.
- `regression` means implementation must return to development before handoff.
```

- [ ] **步骤 5：提交 review docs**

运行：

```powershell
cd D:\work\multi-feature_cheng
git add _hub\plans\gate-ministry-entry-contract\verify\REVIEW_LOOP.md
git commit -m "docs: record baseline semantic compare review"
```

## 自检

需求覆盖：

- 计划明确要求从 `master` 新建 `codex/verify-master-baseline` 对比分支。
- 计划明确只有 `vul` 后端分支会切换，根目录 mock/test 不切分支。
- 计划使用固定 mock 路径 `D:\work\multi-feature_cheng\ministry-mock-suite`。
- 计划使用固定 test 路径 `D:\work\multi-feature_cheng\cheng-acceptance-tests`。
- 计划把当前 feature 中写好的 test/harness 固化到根目录 test repo 后再执行对比。
- 计划比较规范化后的语义，而不是 raw encrypted values。
- 计划把预期修复和回归分开记录。
- 计划会保存 markdown 证据用于 review。

占位扫描：

- 计划包含具体文件路径、命令、预期输出和代码块。
- 计划不需要直接修改后端业务代码。

命名一致性：

- `build_plain_envelope`、`run_receive_suite`、`normalize_backend_call`、`compare_reports`、`render_markdown` 都在任务 2 定义，并在任务 1 和任务 3 使用。
- 证据文件名在任务 5 和任务 6 中保持一致。

## 执行方式选择

review 通过后有两种执行方式：

1. **Subagent-Driven（推荐）**：每个代码任务派一个 fresh worker，任务之间做 review，然后主线程执行 baseline/feature evidence pass。
2. **Inline Execution**：本会话用 `superpowers:executing-plans` 执行，任务 3 和任务 5 后设置 review checkpoint。
