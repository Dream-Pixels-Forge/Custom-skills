<#
.SYNOPSIS
  Detects drift between master skills and their deployed copies.

.DESCRIPTION
  Reads .diverge/deployed.manifest.json (written by deploy-skills.ps1) and reports:
    - JUNCTION skills: never drift by construction (one copy). Just confirms the junction is intact.
    - COPY skills: hashes the deployed copy and compares to the recorded sourceHash.
      Reports DRIFT loudly if they differ, plus which side changed.

  Use after editing master to see what needs redeploying, or after editing a deployed
  copy by accident to find what to rescue back to master.

.PARAMETER Source
  Master skills root (same default as deploy-skills.ps1).

.PARAMETER Target
  Agent skills dir (same default as deploy-skills.ps1).
#>
[CmdletBinding()]
param(
    [string]$Source = '',
    [string]$Target = (Join-Path $HOME '.agents\skills')
)

if ([string]::IsNullOrWhiteSpace($Source)) {
    $scriptDir = if ($PSScriptRoot) { $PSScriptRoot } else { Split-Path -Parent $MyInvocation.MyCommand.Path }
    $Source = (Resolve-Path (Join-Path $scriptDir '..')).Path
}

$ErrorActionPreference = 'Stop'
$manifestPath = Join-Path $Source '.diverge\deployed.manifest.json'

if (-not (Test-Path $manifestPath)) {
    Write-Host "No manifest at $manifestPath -- run deploy-skills.ps1 first." -ForegroundColor Red
    exit 2
}

$manifest = Get-Content $manifestPath -Raw | ConvertFrom-Json

function Get-DirHash {
    param([string]$Path)
    $files = Get-ChildItem -Path $Path -File -Recurse | Sort-Object FullName
    $crypto = [System.Security.Cryptography.SHA256]::Create()
    try {
        $bytes = [System.Text.Encoding]::UTF8.GetBytes(($files | ForEach-Object { "$($_.FullName)|$($_.Length)" }) -join "`n")
        return ([BitConverter]::ToString($crypto.ComputeHash($bytes)) -replace '-', '').ToLower()
    } finally { $crypto.Dispose() }
}

$driftCount = 0
$okCount = 0

foreach ($prop in $manifest.deployed.PSObject.Properties) {
    $name = $prop.Name
    $entry = $prop.Value
    $dstPath = Join-Path $Target $name
    $srcPath = Join-Path $Source $name

    if (-not (Test-Path $dstPath)) {
        Write-Host "[$name] MISSING from target" -ForegroundColor Red; $driftCount++; continue
    }
    if (-not (Test-Path $srcPath)) {
        Write-Host "[$name] MISSING from source (deleted in master)" -ForegroundColor Red; $driftCount++; continue
    }

    if ($entry.mode -eq 'junction') {
        Write-Host "[$name] junction (drift-proof)" -ForegroundColor DarkGray; $okCount++; continue
    }

    # Copy mode: compare hashes.
    $srcHash = Get-DirHash -Path $srcPath
    $dstHash = Get-DirHash -Path $dstPath
    if ($srcHash -eq $dstHash) {
        Write-Host "[$name] in sync" -ForegroundColor DarkGray; $okCount++
    } else {
        if ($srcHash -ne $entry.sourceHash -and $dstHash -eq $entry.sourceHash) {
            Write-Host "[$name] DRIFT: master changed, target stale -- redeploy" -ForegroundColor Yellow
        } elseif ($dstHash -ne $entry.sourceHash -and $srcHash -eq $entry.sourceHash) {
            Write-Host "[$name] DRIFT: TARGET changed (edited deployed copy) -- rescue to master or redeploy" -ForegroundColor Red
        } else {
            Write-Host "[$name] DRIFT: BOTH sides changed -- manual merge needed" -ForegroundColor Red
        }
        $driftCount++
    }
}

Write-Host ""
if ($driftCount -eq 0) {
    Write-Host "No drift. $okCount skill(s) in sync." -ForegroundColor Green; exit 0
} else {
    Write-Host "$driftCount skill(s) drifted." -ForegroundColor Red; exit 1
}
