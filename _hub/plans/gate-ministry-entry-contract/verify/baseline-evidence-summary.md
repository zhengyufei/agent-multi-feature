# Baseline Evidence Summary

Feature: `gate-ministry-entry-contract`
Date: `2026-07-04`
Mode: real local backend + real local PostgreSQL + real local Redis + protocol mock

## Environment

| Component | Status | Evidence |
| --- | --- | --- |
| PostgreSQL | ready | `127.0.0.1:5432`, db `vul`, user `postgres`, base tables `74`, all public relations `76` |
| Redis | ready | WSL `Ubuntu-24.04`, Redis `7.0.15`, Windows endpoint `127.0.0.1:6379`, `PING True` |
| Backend | ready | `http://127.0.0.1:8001`, startup log contains `Redis connected successfully: 127.0.0.1:6379` |
| Mock suite | ready | `python -m pytest` -> `26 passed` |
| Mock target | configured | backend `.env.dev` has `UPSTREAM_BASE_URL=http://127.0.0.1:18080` |

Notes:

- Redis is a real Redis server in WSL, kept alive by `_local/start-wsl-redis.ps1`.
- PostgreSQL is the system PostgreSQL service `postgresql-x64-18`, not the previous portable `_local` instance.
- Backend port is `8001`, so all baseline commands use `--backend-base-url http://127.0.0.1:8001`.

## Commands

Mock suite self-test:

```powershell
cd D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\cheng-mock-suite
D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe -m pytest
```

Inbound observe cases:

```powershell
python tools\run_protocol_refactor_check.py --backend-base-url http://127.0.0.1:8001 --mode observe --send-case policy_302 --record-dir reports\baseline-observe\mock-server --output reports\baseline-observe\policy_302.json
python tools\run_protocol_refactor_check.py --backend-base-url http://127.0.0.1:8001 --mode observe --send-case test_data_307_tst_type_1 --record-dir reports\baseline-observe\mock-server --output reports\baseline-observe\test_data_307_tst_type_1.json
python tools\run_protocol_refactor_check.py --backend-base-url http://127.0.0.1:8001 --mode observe --send-case device_cmd_309 --record-dir reports\baseline-observe\mock-server --output reports\baseline-observe\device_cmd_309.json
python tools\run_protocol_refactor_check.py --backend-base-url http://127.0.0.1:8001 --mode observe --send-case platform_event_303 --record-dir reports\baseline-observe\mock-server --output reports\baseline-observe\platform_event_303.json
python tools\run_protocol_refactor_check.py --backend-base-url http://127.0.0.1:8001 --mode observe --send-case unknown_subtype_399 --record-dir reports\baseline-observe\mock-server --output reports\baseline-observe\unknown_subtype_399.json
```

Outbound observe paths:

```powershell
python tools\run_protocol_refactor_check.py --backend-base-url http://127.0.0.1:8001 --mode observe --outbound-path /api/ministry/register/platform --record-dir reports\baseline-outbound\mock-server --output reports\baseline-outbound\api__ministry__register__platform.json
python tools\run_protocol_refactor_check.py --backend-base-url http://127.0.0.1:8001 --mode observe --outbound-path /api/ministry/register/security-device --record-dir reports\baseline-outbound\mock-server --output reports\baseline-outbound\api__ministry__register__security-device.json
python tools\run_protocol_refactor_check.py --backend-base-url http://127.0.0.1:8001 --mode observe --outbound-path /api/ministry/register/all --record-dir reports\baseline-outbound\mock-server --output reports\baseline-outbound\api__ministry__register__all.json
python tools\run_protocol_refactor_check.py --backend-base-url http://127.0.0.1:8001 --mode observe --outbound-path /api/ministry/upload/product-vul --record-dir reports\baseline-outbound\mock-server --output reports\baseline-outbound\api__ministry__upload__product-vul.json
python tools\run_protocol_refactor_check.py --backend-base-url http://127.0.0.1:8001 --mode observe --outbound-path /api/ministry/upload/pwd-dict --record-dir reports\baseline-outbound\mock-server --output reports\baseline-outbound\api__ministry__upload__pwd-dict.json
python tools\run_protocol_refactor_check.py --backend-base-url http://127.0.0.1:8001 --mode observe --outbound-path /api/ministry/statistics/command --record-dir reports\baseline-outbound\mock-server --output reports\baseline-outbound\api__ministry__statistics__command.json
```

Offline verifier:

```powershell
python tools\verify_protocol_ministry_platform.py --record-dir reports\baseline-observe\mock-server --mode observe --format markdown --output reports\baseline-contract\observe-latest-inbound.md
python tools\verify_protocol_ministry_platform.py --record-dir reports\baseline-observe\mock-server --mode contract --format markdown --output reports\baseline-contract\contract-latest-inbound.md
python tools\verify_protocol_ministry_platform.py --record-dir reports\baseline-outbound\mock-server --mode observe --format markdown --output reports\baseline-contract\observe-latest-outbound.md
python tools\verify_protocol_ministry_platform.py --record-dir reports\baseline-outbound\mock-server --mode contract --format markdown --output reports\baseline-contract\contract-latest-outbound.md
```

## Inbound Observe Results

All inbound fixture calls reached `POST /api/ministry/receive` and returned HTTP `200`.
Every response reported backend application-level failure `statusCode=7` with `statusText=参数解码错误`.

| case | HTTP | backend statusCode | statusText | output |
| --- | --- | --- | --- | --- |
| `policy_302` | `200` | `7` | `参数解码错误` | `reports/baseline-observe/policy_302.json` |
| `test_data_307_tst_type_1` | `200` | `7` | `参数解码错误` | `reports/baseline-observe/test_data_307_tst_type_1.json` |
| `device_cmd_309` | `200` | `7` | `参数解码错误` | `reports/baseline-observe/device_cmd_309.json` |
| `platform_event_303` | `200` | `7` | `参数解码错误` | `reports/baseline-observe/platform_event_303.json` |
| `unknown_subtype_399` | `200` | `7` | `参数解码错误` | `reports/baseline-observe/unknown_subtype_399.json` |

Interpretation:

- The unified receive route is reachable.
- Current backend rejects the plain mock envelope before subtype dispatch can be observed.
- No mock-side evidence is expected for pure inbound calls because the runner only records backend outbound calls to the mock.

## Outbound Observe Results

Each outbound attempt also sent the default `policy_302` receive case first, then called the outbound path.
The outbound path itself returned HTTP `401` with `{"code":401,"msg":"缺少认证token","data":null}`.
No call reached the protocol mock, so every `requests.jsonl` remained empty.

| outbound path | HTTP | output | mock records |
| --- | --- | --- | --- |
| `/api/ministry/register/platform` | `401` | `reports/baseline-outbound/api__ministry__register__platform.json` | `0` |
| `/api/ministry/register/security-device` | `401` | `reports/baseline-outbound/api__ministry__register__security-device.json` | `0` |
| `/api/ministry/register/all` | `401` | `reports/baseline-outbound/api__ministry__register__all.json` | `0` |
| `/api/ministry/upload/product-vul` | `401` | `reports/baseline-outbound/api__ministry__upload__product-vul.json` | `0` |
| `/api/ministry/upload/pwd-dict` | `401` | `reports/baseline-outbound/api__ministry__upload__pwd-dict.json` | `0` |
| `/api/ministry/statistics/command` | `401` | `reports/baseline-outbound/api__ministry__statistics__command.json` | `0` |

Offline verifier outputs:

| report | result |
| --- | --- |
| `reports/baseline-contract/observe-latest-inbound.md` | failed: `没有发现 mock evidence 记录` |
| `reports/baseline-contract/contract-latest-inbound.md` | failed: `没有发现 mock evidence 记录` |
| `reports/baseline-contract/observe-latest-outbound.md` | failed: `没有发现 mock evidence 记录` |
| `reports/baseline-contract/contract-latest-outbound.md` | failed: `没有发现 mock evidence 记录` |

## Findings

1. `POST /api/ministry/receive` is reachable but current backend cannot decode the mock plain envelope. This blocks observation of `orderType/orderSubType` and `dataType/dataSubType` routing behavior.
2. The response body is application-level error envelope with encrypted-looking `rspMsgCnt`, but the current runner output does not capture response headers. T2 must add direct backend tests for response headers and encryption semantics.
3. Outbound helper paths are protected by auth and cannot be used as-is by the unauthenticated runner to trigger backend calls to the mock.
4. Because no backend outbound request reached `127.0.0.1:18080`, the mock did not record `/ministry/receive`, `/ministry/file`, or `/api/v1/platformFileUpload`.
5. Current evidence is sufficient to start T1/T2 failing tests, but not sufficient to judge T3 file behavior or T4 idempotency.

## Mapping To T1-T5

| Task | Baseline implication | Suggested next action |
| --- | --- | --- |
| T1 routing | unified route reachable, but decode fails before routing | write failing tests around envelope decode and subtype dispatch; decide whether mock fixtures must be encrypted or backend must support test/plain mode |
| T2 response | backend returns `statusCode=7` and `rspMsgCnt`; headers not captured | add response envelope tests that assert `rspMsgCnt` and `X-Enc-*` behavior directly |
| T3 file | not covered by current evidence | add dedicated `/api/ministry/file` multipart observe case before changing file code |
| T4 audit/idempotency | not covered by current evidence | inspect whether failed receive attempts are recorded; decide if minimal raw-message audit belongs in this feature |
| T5 contract tests | runner can execute against real backend, but evidence is empty for outbound | create backend contract tests first for receive/decode/routing, then extend runner to support authenticated outbound triggers |

## Next Step

Proceed to Task 3 in `next-phase-backend-integration-plan.md`: write the first failing backend test for T1 routing/decode using the observed `statusCode=7 参数解码错误` baseline.

Before T1-T5 source edits, fix the feature worktree Git pointer issue so backend changes are tracked correctly.
