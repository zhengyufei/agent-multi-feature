[CmdletBinding(PositionalBinding = $false)]
param(
    [Parameter(Mandatory = $true)]
    [string]$FeatureId,

    [string]$Database = "codex_zheng_backend_test",

    [string]$HostName = "127.0.0.1",

    [int]$Port = 54321,

    [string]$User = "postgres",

    [string]$Password = "postgres",

    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]]$PytestArgs
)

$ErrorActionPreference = "Stop"

if ($HostName -notin @("127.0.0.1", "localhost", "::1")) {
    throw "Backend pytest must use a loopback PostgreSQL host."
}
if (-not $Database.StartsWith("codex_", [System.StringComparison]::OrdinalIgnoreCase)) {
    throw "Backend pytest must use a dedicated codex_* database."
}

$hubRoot = Split-Path -Parent $PSScriptRoot
$workspaceRoot = Split-Path -Parent $hubRoot
$featureRoot = Join-Path $workspaceRoot "features\$FeatureId"
$backendRoot = Join-Path $featureRoot "vul\backend"
$python = Join-Path $featureRoot ".venv\Scripts\python.exe"

if (-not (Test-Path -LiteralPath $python -PathType Leaf)) {
    throw "Feature Python was not found: $python"
}
if (-not (Test-Path -LiteralPath $backendRoot -PathType Container)) {
    throw "Feature backend was not found: $backendRoot"
}

if (-not $PytestArgs -or $PytestArgs.Count -eq 0) {
    $PytestArgs = @("tests", "-q")
}

$env:DB_HOST = $HostName
$env:DB_PORT = [string]$Port
$env:DB_USER = $User
$env:DB_PASSWORD = $Password
$env:DB_NAME = $Database
$env:CHENG_TEST_LOCAL_PG_DSN = "postgresql+asyncpg://${User}:${Password}@${HostName}:${Port}/${Database}"
$env:SCHEDULER_ENABLED = "false"
$env:REDIS_HOST = "127.0.0.1"
$env:REDIS_PORT = "6379"

Push-Location $backendRoot
try {
    & $python -m pytest @PytestArgs
    exit $LASTEXITCODE
}
finally {
    Pop-Location
}
