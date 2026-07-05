# T3 Ministry File Evidence Summary

Date: 2026-07-05

## Scope

- `/api/ministry/file` is now JWT-exempt like `/api/ministry/receive`.
- The file endpoint passes `X-Enc-Key-G` into `FileService`.
- File metadata decrypt uses ministry crypto `decrypt_inbound(..., enc_key_g_b64=...)`.
- File chunk decrypt uses `SM2_PRIVATE_KEY` for `X-Enc-Key` and falls back to `SM2_GROUP_PRIVATE_KEY` for `X-Enc-Key-G`.
- File metadata signature verification uses the exact resolved caller public key, not this platform public key.
- If no exact caller public key is available, `/api/ministry/file` does not call `FileService` and returns an encrypted error using the group key only as the response recipient.
- `/api/ministry/file` responses now use the same encrypted outer envelope and `X-Enc-*` response headers as `/api/ministry/receive`.

## Verification

```powershell
D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe -m ruff check backend\app\config.py backend\app\integrations\ministry_conn\routers\inbound.py backend\app\integrations\ministry_conn\services\file_services.py backend\app\integrations\ministry_conn\services\dispatcher.py backend\tests\test_ministry_file_endpoint.py backend\tests\test_ministry_dispatcher_routing.py backend\tests\test_ministry_response_payloads.py
```

Result: `All checks passed!`

```powershell
D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe -m pytest backend\tests\test_ministry_file_endpoint.py backend\tests\test_ministry_dispatcher_routing.py backend\tests\test_ministry_response_payloads.py -q
```

Result: `49 passed, 2 warnings`.

```powershell
D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe -m py_compile backend\app\config.py backend\app\integrations\ministry_conn\routers\inbound.py backend\app\integrations\ministry_conn\services\file_services.py backend\app\integrations\ministry_conn\services\dispatcher.py backend\tests\test_ministry_file_endpoint.py
```

Result: passed.

Local backend:

- Restarted with `D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe -m uvicorn app.main:app --host 127.0.0.1 --port 8001`; current PID after the latest run was `26140`.
- Multipart `POST http://127.0.0.1:8001/api/ministry/file` with intentionally invalid encrypted metadata returned HTTP `200`, `statusCode=133`, `statusText=系统异常`, and present `X-Enc-Key`, `X-Enc-Key-G`, `X-Enc-Nonce`, `X-Enc-Auth-Tag`.
- `send_case.py --case policy_302 --base-url http://127.0.0.1:8001` returned HTTP `200`, `statusCode=0`, `statusText=success.`.

## Review

- Volta: found caller-key signature verification issue; fixed and final review reported no findings requiring code changes.
- Laplace: no findings requiring code changes.
- Newton: found group-key fallback must not be used for inbound metadata authentication; fixed and final review reported no findings requiring code changes.

## Notes

- The HTTP spot intentionally uses invalid encrypted metadata to exercise the normalized encrypted error path. A full happy-path encrypted multipart fixture still belongs in the reusable contract-test expansion work.
