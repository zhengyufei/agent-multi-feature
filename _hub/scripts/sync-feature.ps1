# sync-feature.ps1 - rebase feature worktrees onto the latest base
# Usage: .\sync-feature.ps1 -Name example-feature [-Base master]
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Name,
    [string]$Base
)

. "$PSScriptRoot\lib.ps1"

$cfg = Get-Config
$baseOverride = $PSBoundParameters.ContainsKey('Base')
if (-not $Base) { $Base = $cfg.defaultBase }
$branch = Get-FeatureBranch -Name $Name

$services = Get-FeatureServices $Name
if (-not $services) { throw "No worktrees found for feature '$Name'." }

$conflicts = @()
foreach ($svc in $services) {
    $wt = Get-FeatureWorktree -Name $Name -Service $svc
    $svcCfg = $cfg.services | Where-Object { $_.name -eq $svc } | Select-Object -First 1
    $svcBase = if ($baseOverride) { $Base } elseif ($svcCfg.base) { $svcCfg.base } else { $Base }
    Write-Host "sync $svc ($branch) -> origin/$svcBase" -ForegroundColor Cyan
    git -C $wt fetch origin --quiet
    git -C $wt rebase "origin/$svcBase"
    if ($LASTEXITCODE -ne 0) {
        $files = git -C $wt diff --name-only --diff-filter=U
        $conflicts += [pscustomobject]@{ Service = $svc; Files = ($files -join ', ') }
        git -C $wt rebase --abort
        Write-Warning "$svc rebase conflict; aborted. Resolve manually: $files"
    }
}

if ($conflicts) {
    Write-Host "`nConflicts found. Resolve in the listed worktrees and rerun:" -ForegroundColor Yellow
    $conflicts | Format-Table -AutoSize
} else {
    Write-Host "`nAll worktrees rebased to current base." -ForegroundColor Green
}
