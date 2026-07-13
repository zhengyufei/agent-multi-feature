@echo off
setlocal

set "SCRIPT_DIR=%~dp0"
set "PYTHON_EXE=D:\work\multi-feature_cheng\features\zheng-protocol-interfaces-5-8-15-24-29-32\.venv\Scripts\python.exe"

if not exist "%PYTHON_EXE%" (
  echo Python virtual environment was not found:
  echo %PYTHON_EXE%
  exit /b 1
)

"%PYTHON_EXE%" "%SCRIPT_DIR%query-test-ledger-log.py" %*
exit /b %errorlevel%
