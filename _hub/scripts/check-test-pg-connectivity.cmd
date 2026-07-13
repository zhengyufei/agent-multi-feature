@echo off
setlocal

set "PG_HOST=192.168.1.201"
set "PG_PORT=5432"
set "PG_DATABASE=vul"
set "PG_USER=postgres"

echo.
echo === 1. TCP network connectivity ===
echo Target: %PG_HOST%:%PG_PORT%
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$client = New-Object System.Net.Sockets.TcpClient; try { $task = $client.ConnectAsync('%PG_HOST%', %PG_PORT%); if (-not $task.Wait(5000)) { throw 'Connection timed out after 5 seconds.' }; if (-not $client.Connected) { throw 'TCP connection was not established.' }; Write-Host 'PASS: TCP port is reachable.' -ForegroundColor Green } catch { Write-Host ('FAIL: ' + $_.Exception.Message) -ForegroundColor Red; exit 1 } finally { $client.Dispose() }"
if errorlevel 1 (
  echo.
  echo PostgreSQL TCP port is unreachable. Check VPN connection, route, and firewall.
  exit /b 1
)

echo.
echo === 2. PostgreSQL authentication and query ===
where psql >nul 2>nul
if errorlevel 1 (
  echo psql was not found on PATH, so only the TCP check was run.
  echo Install PostgreSQL client tools or run this from a terminal that has psql available.
  exit /b 0
)

echo psql will request the password interactively; it is not stored in this script.
psql -h %PG_HOST% -p %PG_PORT% -U %PG_USER% -d %PG_DATABASE% -v ON_ERROR_STOP=1 -c "SELECT current_database(), current_user, inet_server_addr(), inet_server_port(), version();"
if errorlevel 1 (
  echo.
  echo FAIL: TCP is reachable, but PostgreSQL authentication or the database query failed.
  exit /b 1
)

echo.
echo PASS: PostgreSQL connection and query succeeded.
exit /b 0
