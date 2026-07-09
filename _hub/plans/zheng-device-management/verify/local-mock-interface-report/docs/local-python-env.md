# Local Python Test Environment

- Feature: `zheng-device-management`
- Date: `2026-07-09`
- Workspace: `D:\work\multi-feature_cheng`
- Python entry: `conda run --no-capture-output -n vul-backend-py311 python`
- Python executable: `D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe`
- Python version: `3.11.15`
- pytest version: `9.1.1`

## Environment Check

Command:

```powershell
cd D:\work\multi-feature_cheng
conda run --no-capture-output -n vul-backend-py311 python -c "import sys, select, pytest; print(sys.executable); print(sys.version.split()[0]); print(select.__file__); print(pytest.__version__)"
```

Observed output:

```text
D:\Programs\Miniconda3\envs\vul-backend-py311\python.exe
3.11.15
D:\Programs\Miniconda3\envs\vul-backend-py311\DLLs\select.pyd
9.1.1
```

## Notes

- This feature worktree does not contain a local `.venv`.
- All commands in this report use `conda run --no-capture-output -n vul-backend-py311 ...`.
- Do not use bare `python` or bare `pytest` when reproducing the evidence.
- Direct API tests under `vul/backend/app/tests/api/miit_report_device_management` require a local PostgreSQL-compatible test database endpoint at `localhost:54321`.
- On this machine PostgreSQL is available at `localhost:5432`; direct API verification used a temporary local TCP proxy `127.0.0.1:54321 -> 127.0.0.1:5432`.
