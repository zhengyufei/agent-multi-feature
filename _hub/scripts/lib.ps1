# lib.ps1 - multi-feature workspace shared helpers

$ErrorActionPreference = 'Stop'

function Get-HubRoot {
    return (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
}

function Get-WorkspaceRoot {
    return (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
}

function Get-Config {
    $cfgPath = Join-Path (Get-HubRoot) 'config.json'
    if (-not (Test-Path $cfgPath)) { throw "config.json not found: $cfgPath" }
    return (Get-Content $cfgPath -Raw -Encoding UTF8 | ConvertFrom-Json)
}

function Get-BranchOwner {
    $cfg = Get-Config
    if ($cfg.branchOwner) { return $cfg.branchOwner }
    return 'dev'
}

function New-FeatureBranchName {
    param([Parameter(Mandatory)][string]$Name,
          [string]$Date = (Get-Date -Format 'yyyyMMdd'))
    $owner = Get-BranchOwner
    return "$owner/$Date/feature/$Name"
}

function Get-FeatureBranch {
    param([Parameter(Mandatory)][string]$Name,
          [switch]$ForNew)
    if (-not $ForNew) {
        $manifest = Join-Path (Get-PlanDir $Name) 'feature.yaml'
        if (Test-Path $manifest) {
            $line = Get-Content $manifest -Encoding UTF8 |
                Where-Object { $_ -match '^\s*branch:\s*' } |
                Select-Object -First 1
            if ($line -and $line -match '^\s*branch:\s*(.+?)\s*(#.*)?$') {
                return $matches[1].Trim().Trim('"').Trim("'")
            }
        }
    }
    return New-FeatureBranchName -Name $Name
}

function Get-MirrorPath {
    param([Parameter(Mandatory)][string]$Service)
    return (Join-Path (Get-WorkspaceRoot) "_mirrors\$Service.git")
}

function Get-FeatureRoot {
    param([Parameter(Mandatory)][string]$Name)
    return (Join-Path (Get-WorkspaceRoot) "features\$Name")
}

function Get-FeatureWorktree {
    param([Parameter(Mandatory)][string]$Name,
          [Parameter(Mandatory)][string]$Service)
    return (Join-Path (Get-FeatureRoot $Name) $Service)
}

function Get-PlanDir {
    param([Parameter(Mandatory)][string]$Name)
    return (Join-Path (Get-HubRoot) "plans\$Name")
}

function Get-FeatureServices {
    param([Parameter(Mandatory)][string]$Name)
    $froot = Get-FeatureRoot $Name
    if (-not (Test-Path $froot)) { return @() }
    return Get-ChildItem -Path $froot -Directory |
        Where-Object { Test-Path (Join-Path $_.FullName '.git') } |
        Select-Object -ExpandProperty Name
}
