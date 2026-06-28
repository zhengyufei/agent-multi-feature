# new-feature.ps1 - create a feature branch, worktrees, and plan skeleton
# Usage: .\new-feature.ps1 -Name example-feature [-Only service-a,service-b] [-Base main]
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Name,
    [string[]]$Only,
    [string]$Base
)

. "$PSScriptRoot\lib.ps1"

if ($Name -notmatch '^[a-z0-9]+(-[a-z0-9]+)*$') {
    throw "Feature name must be kebab-case, such as example-feature: '$Name'"
}

$cfg = Get-Config
if (-not $Base) { $Base = $cfg.defaultBase }
$branch = Get-FeatureBranch -Name $Name -ForNew

$featureRoot = Get-FeatureRoot $Name
if (Test-Path $featureRoot) { throw "Feature already exists: $featureRoot" }
$planDir = Get-PlanDir $Name
if (Test-Path $planDir) { throw "Plan directory already exists: $planDir" }

$services = $cfg.services
if ($Only) { $services = $services | Where-Object { $Only -contains $_.name } }
if (-not $services) { throw "No matching services found in config.json." }

Write-Host "Create feature '$Name' (branch $branch, base $Base)" -ForegroundColor Cyan
New-Item -ItemType Directory -Force -Path $featureRoot | Out-Null

foreach ($svc in $services) {
    $mirror = Get-MirrorPath $svc.name
    if (-not (Test-Path $mirror)) {
        Write-Warning "Mirror missing for $($svc.name): $mirror. Run init-mirrors.ps1 first. Skipping worktree."
        continue
    }
    $svcBase = if ($svc.base) { $svc.base } else { $Base }
    $wt = Get-FeatureWorktree -Name $Name -Service $svc.name
    Write-Host "  worktree: $($svc.name) -> $wt" -ForegroundColor DarkGray
    git -C $mirror fetch origin --quiet
    git -C $mirror worktree add -b $branch $wt "origin/$svcBase"
    if ($LASTEXITCODE -ne 0) { Write-Warning "worktree add failed: $($svc.name)" }
}

$template = Join-Path (Get-HubRoot) 'plans\_TEMPLATE'
Copy-Item -Path $template -Destination $planDir -Recurse
$today = (Get-Date -Format 'yyyy-MM-dd')
Get-ChildItem -Path $planDir -Recurse -File | Where-Object { $_.Name -ne '.gitkeep' } | ForEach-Object {
    $raw = Get-Content $_.FullName -Raw -Encoding UTF8
    $raw = $raw.Replace('{{ID}}', $Name).Replace('{{BRANCH}}', $branch).Replace('{{BASE}}', $Base).Replace('{{DATE}}', $today)
    $raw | Set-Content $_.FullName -Encoding utf8
}

$readme = Join-Path $featureRoot 'README.md'
$readmeBody = @"
# Feature: $Name

- Branch: ``$branch`` (base ``$Base``)
- Plan / manifest: ``_hub/plans/$Name/``
- ``feature.yaml`` is the single source of truth.
- Subagents must read ``_hub/plans/$Name/`` before feature work.
"@
$readmeBody | Set-Content $readme -Encoding utf8

Write-Host "`nDone. Next steps:" -ForegroundColor Green
Write-Host "  1) Fill _hub/plans/$Name/feature.yaml"
Write-Host "  2) Fill _hub/plans/$Name/proposal.md"
Write-Host "  3) Update contract.md / ops.md / tasks.md as needed"
Write-Host "  4) Use the multi-feature skill to check conflicts"
Write-Host "  5) Use the multi-feature skill to refresh board.md"
