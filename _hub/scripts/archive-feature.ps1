# archive-feature.ps1 - remove a feature's worktrees after handoff
# Usage: .\archive-feature.ps1 -Name example-feature [-DeleteBranch] [-Force]
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Name,
    [switch]$DeleteBranch,
    [switch]$Force
)

. "$PSScriptRoot\lib.ps1"

$branch = Get-FeatureBranch -Name $Name
$services = Get-FeatureServices $Name
if (-not $services) { throw "No worktrees found for feature '$Name'." }

$blocked = $false
foreach ($svc in $services) {
    $wt = Get-FeatureWorktree -Name $Name -Service $svc
    $dirty = git -C $wt status --porcelain
    if ($dirty) { Write-Warning "$svc has uncommitted changes."; $blocked = $true }
}
if ($blocked -and -not $Force) {
    throw "Uncommitted changes exist. Commit/stash them or rerun with -Force."
}

foreach ($svc in $services) {
    $mirror = Get-MirrorPath $svc
    $wt = Get-FeatureWorktree -Name $Name -Service $svc
    Write-Host "remove worktree: $svc" -ForegroundColor Cyan
    if ($Force) { git -C $mirror worktree remove --force $wt }
    else { git -C $mirror worktree remove $wt }
    if ($DeleteBranch) { git -C $mirror branch -D $branch }
}

Write-Host "`nRemoved worktrees for '$Name'." -ForegroundColor Green
Write-Host "Next: set status: archived in _hub/plans/$Name/feature.yaml and regenerate board.md."
