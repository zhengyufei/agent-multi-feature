import hashlib
import json
import sys
from pathlib import Path


FEATURE_ID = "zheng-protocol-interfaces-5-8-15-24-29-32"
REPLAY_DIR = Path(__file__).resolve().parent
REPORT_DIR = REPLAY_DIR.parent
EXTRACTED_DIR = REPLAY_DIR / "extracted"
ENVELOPE_DIR = REPLAY_DIR / "current-ministry-receive-envelopes"
SOURCE_COPY = REPLAY_DIR / "source" / "raw-apifox-export.json"


def load_json(path: Path):
    return json.loads(path.read_text(encoding="utf-8"))


def workspace_root() -> Path:
    for parent in Path(__file__).resolve().parents:
        if (parent / "features" / FEATURE_ID / "vul" / "backend").exists():
            return parent
    raise AssertionError("workspace root not found")


def backend_root() -> Path:
    return workspace_root() / "features" / FEATURE_ID / "vul" / "backend"


def check_raw_copy():
    index = load_json(EXTRACTED_DIR / "index.json")
    source_info = index["source_copy"]

    assert SOURCE_COPY.exists()
    assert source_info["file"] == "source/raw-apifox-export.json"
    assert source_info["bytes"] == SOURCE_COPY.stat().st_size
    assert source_info["sha256"] == hashlib.sha256(SOURCE_COPY.read_bytes()).hexdigest()
    assert not list((REPORT_DIR / "docs").glob("*apifox*.json"))


def check_path_separation():
    historical_case_names = {
        "case-password-dict-sync-103.json",
        "case-system-workorder-check-3.json",
    }
    report_request_names = {path.name for path in (REPORT_DIR / "requests").glob("*.json")}

    assert historical_case_names.isdisjoint(report_request_names)
    assert all((EXTRACTED_DIR / name).exists() for name in historical_case_names)


def check_legacy_routes():
    password_case = load_json(EXTRACTED_DIR / "case-password-dict-sync-103.json")
    workorder_case = load_json(EXTRACTED_DIR / "case-system-workorder-check-3.json")

    assert password_case["orderID"].startswith("2-103-")
    assert password_case["orderType"] == 2
    assert password_case["orderSubType"] == 103
    assert "tskReqParams" in password_case
    assert "data" in password_case

    assert workorder_case["orderID"].startswith("1-3-")
    assert workorder_case["orderType"] == 1
    assert workorder_case["orderSubType"] == 3
    assert "vulInfoTktReqParams" in workorder_case
    assert "data" in workorder_case


def check_current_receive_envelopes():
    for envelope_path in ENVELOPE_DIR.glob("*.json"):
        envelope = load_json(envelope_path)
        outer = envelope["outer"]
        inner = json.loads(outer["reqMsgCnt"])
        order_type, order_sub_type, _sequence = outer["orderID"].split("-", 2)

        assert envelope["verificationLine"] == "historical-apifox-replay"
        assert envelope["targetPath"] == "/api/ministry/receive"
        assert "local DEBUG plaintext reqMsgCnt" in envelope["mode"]
        assert int(order_type) == inner["orderType"] == envelope["route"]["orderType"]
        assert int(order_sub_type) == inner["orderSubType"] == envelope["route"]["orderSubType"]
        assert outer["orgCode"] == inner["orgCode"]
        assert outer["ispCode"] == inner["ispCode"]


def check_current_source_route_status():
    sys.path.insert(0, str(backend_root()))
    from app.core.constants import OrderSubType, OrderType

    registry_source = (
        backend_root()
        / "app"
        / "integrations"
        / "ministry_conn"
        / "handlers"
        / "registry.py"
    ).read_text(encoding="utf-8")

    assert OrderType.TASK.value == 2
    assert OrderSubType.PWD_SYNC_TASK.value == 103
    assert "OrderSubType.PWD_SYNC_TASK" in registry_source
    assert "PwdDictSyncHandler" in registry_source

    assert OrderType.WORK_ORDER.value == 1
    assert OrderSubType.SYS_VUL_CHECK_REQ.value == 31
    assert OrderSubType.SYS_VUL_VERIFY_REQ.value == 32
    assert 3 not in {
        OrderSubType.SYS_VUL_CHECK_REQ.value,
        OrderSubType.SYS_VUL_VERIFY_REQ.value,
        OrderSubType.SYS_VUL_FIX_REQ.value,
        OrderSubType.SYS_VUL_REVIEW_REQ.value,
    }


def main():
    checks = [
        check_raw_copy,
        check_path_separation,
        check_legacy_routes,
        check_current_receive_envelopes,
        check_current_source_route_status,
    ]
    for check in checks:
        check()
        print(f"PASS {check.__name__}")
    print("historical-apifox-replay checks passed")


if __name__ == "__main__":
    main()
