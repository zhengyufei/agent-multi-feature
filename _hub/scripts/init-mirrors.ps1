# init-mirrors.ps1 - clone configured repositories as bare mirrors
# Usage: .\init-mirrors.ps1 [-Only service-a,service-b]
[CmdletBinding()]
param([string[]]$Only)

. "$PSScriptRoot\lib.ps1"

$cfg = Get-Config
$services = $cfg.services
if ($Only) { $services = $services | Where-Object { $Only -contains $_.name } }
if (-not $services) { throw "No matching services found in config.json." }

foreach ($svc in $services) {
    if (-not $svc.remote -or $svc.remote -like '*FILL*') {
        Write-Warning "Skipping $($svc.name): remote is not set in config.json."
        continue
    }
    $mirror = Get-MirrorPath $svc.name
    if (Test-Path $mirror) {
        Write-Host "Already exists: $($svc.name)" -ForegroundColor DarkGray
        continue
    }
    Write-Host "clone --bare $($svc.name)" -ForegroundColor Cyan
    git clone --bare $svc.remote $mirror
    if ($LASTEXITCODE -ne 0) { Write-Warning "clone failed: $($svc.name)"; continue }
    git -C $mirror config remote.origin.fetch '+refs/heads/*:refs/remotes/origin/*'
    git -C $mirror fetch origin --quiet
}

Write-Host "init-mirrors done." -ForegroundColor Green
