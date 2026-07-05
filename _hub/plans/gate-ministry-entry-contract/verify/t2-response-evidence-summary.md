# T2 Response Envelope Evidence Summary

Date: 2026-07-05

## Scope

- Unified `/api/ministry/receive` response construction in `dispatcher.py`.
- Response body now uses the outer fields `orderID/statusCode/statusText/rspMsgCnt`.
- Response headers now include `X-Enc-Key`, `X-Enc-Key-G`, `X-Enc-Nonce`, and `X-Enc-Auth-Tag`.
- `DataTransferService`, `TaskService`, and `WorkOrderService` now return plain inner response payloads. Final encryption happens at the HTTP boundary.
- Legacy direct API wrappers in `app/api/data_transfer.py` and `app/api/work_order.py` encrypt once at the API boundary.
- Unified task/work-order ACK handlers now return plain inner ACK payloads instead of outer response dictionaries.
- Data-transfer inner responses use `dataType/dataSubType`; task/work-order inner ACKs use `orderType/orderSubType`.
- Unified receive now routes `dataType=1,dataSubType=201/202/203` to the data-transfer handler family and keeps `dataType=2,dataSubType=301-309` on the same handler family.
- Response encryption uses the resolved caller public key from `Platform.public_key`, falling back only to `SM2_GROUP_PUBLIC_KEY`; it no longer uses this platform's `SM2_PUBLIC_KEY` as the recipient key.
- Successful inner response signatures use the same `success.` text as the outer response envelope.
- Caller-key lookup errors fall back to the group public key so error responses still use the encrypted envelope.
- Malformed decrypted/plain inner payloads now return encrypted `param_decode_error` without routing into handlers.
- Invalid or non-object outer envelopes now return encrypted `param_decode_error` before any `body.get()` access.
- Ministry receive logs now keep route metadata only; decrypted payload bodies are not logged verbatim.
- Unified receive handler persistence commits only after response encryption succeeds. This now covers data-transfer, ticket/task commands, password-dictionary sync, and vulnerability sync ACK paths; encryption failure rolls back pending handler sessions before returning an encrypted `system_exception` where possible.
- Ticket/task scheduler registration and vulnerability-sync background dispatch are deferred until after the pending DB commit succeeds.
- Platform extra SQLModel classes used by ministry receive handlers are mapped as `table=True`.

## Verification

Backend unit checks:

```powershell
D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe -m ruff check backend\app\api\data_transfer.py backend\app\api\work_order.py backend\app\integrations\ministry_conn\handlers\base.py backend\app\integrations\ministry_conn\handlers\pwd_dict_sync_handler.py backend\app\integrations\ministry_conn\handlers\register_handler.py backend\app\integrations\ministry_conn\handlers\registry.py backend\app\integrations\ministry_conn\handlers\task_handler.py backend\app\integrations\ministry_conn\handlers\ticket_handler.py backend\app\integrations\ministry_conn\handlers\vul_sync_handler.py backend\app\integrations\ministry_conn\services\dispatcher.py backend\app\integrations\ministry_conn\services\task_service.py backend\app\integrations\ministry_conn\services\ticket_service.py backend\app\models\platform_extra.py backend\app\services\data_transfer_service.py backend\app\services\task_service.py backend\app\services\work_order_service.py backend\tests\test_ministry_dispatcher_routing.py backend\tests\test_ministry_response_payloads.py
```

Result: `All checks passed!`

```powershell
D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe -m py_compile backend\app\api\data_transfer.py backend\app\api\work_order.py backend\app\integrations\ministry_conn\handlers\base.py backend\app\integrations\ministry_conn\handlers\pwd_dict_sync_handler.py backend\app\integrations\ministry_conn\handlers\register_handler.py backend\app\integrations\ministry_conn\handlers\registry.py backend\app\integrations\ministry_conn\handlers\task_handler.py backend\app\integrations\ministry_conn\handlers\ticket_handler.py backend\app\integrations\ministry_conn\handlers\vul_sync_handler.py backend\app\integrations\ministry_conn\services\dispatcher.py backend\app\integrations\ministry_conn\services\task_service.py backend\app\integrations\ministry_conn\services\ticket_service.py backend\app\models\platform_extra.py backend\app\services\data_transfer_service.py backend\app\services\task_service.py backend\app\services\work_order_service.py
```

Result: passed.

```powershell
$env:PYTHONPATH='.'
D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe -m pytest backend\tests\test_ministry_dispatcher_routing.py backend\tests\test_ministry_response_payloads.py -q
```

Result: `44 passed, 2 warnings`.

Local backend:

- Restarted with `D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe -m uvicorn app.main:app --host 127.0.0.1 --port 8001`; current PID after the latest run was `41968`.
- `GET http://127.0.0.1:8001/api/ministry/receive` returned `405`, confirming the route is live.
- `send_case.py --case policy_302 --base-url http://127.0.0.1:8001 --plain` returned HTTP `200`, `statusCode=0`, `statusText=success.`.
- `send_case.py --case unknown_subtype_399 --base-url http://127.0.0.1:8001 --plain` returned HTTP `200`, `statusCode=1`, `statusText=ID不存在`.
- Fresh header spot check for `policy_302` returned HTTP `200` and present `X-Enc-Key`, `X-Enc-Key-G`, `X-Enc-Nonce`, and `X-Enc-Auth-Tag`.

Mock observe after fix:

Record directory:

```text
D:\work\multi-feature_cheng\features\gate-ministry-entry-contract\cheng-mock-suite\reports\t2-observe-after-fix
```

| case | HTTP | statusCode | statusText |
| --- | ---: | ---: | --- |
| `policy_302` | 200 | 0 | `success.` |
| `test_data_307_tst_type_1` | 200 | 0 | `success.` |
| `device_cmd_309` | 200 | 0 | `success.` |
| `platform_event_303` | 200 | 0 | `success.` |
| `unknown_subtype_399` | 200 | 1 | `ID not found` |

Fresh orderID response-header spot check:

```json
{
  "http_status": 200,
  "statusCode": 0,
  "statusText": "success.",
  "rspMsgCnt_present": true,
  "headers_present": {
    "X-Enc-Key": true,
    "X-Enc-Key-G": true,
    "X-Enc-Nonce": true,
    "X-Enc-Auth-Tag": true
  }
}
```

## Notes

- `verify_protocol_ministry_platform.py --mode contract` only reads mock receiver evidence. The T2 receive cases do not trigger backend outbound calls, so the generated `t2-contract-after-fix.md` reports no mock evidence records. This is a tool-scope limitation for inbound-only response checks, not a T2 response-envelope failure.
- Re-running the same fixed fixture orderID can still return `133` because `test_data_interaction.order_id` is unique. That is an idempotency/replay issue and belongs to the later audit/idempotency task.
