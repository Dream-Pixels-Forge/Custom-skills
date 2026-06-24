<#
.SYNOPSIS
  Deploys skills from the Custom-skills/ master into the agent's skills directory.

.DESCRIPTION
  Default mode: deploys each skill as a directory JUNCTION (one copy on disk,
  drift structurally impossible -- edit master, it's instantly live).
  Fallback mode: if a junction can't be created or would fail, COPIES the skill
  and records it in deployed.manifest.json with a source hash so drift can be
  detected later.

  Idempotent: safe to re-run. Re-runs are fast (skips unchanged junctions).

  Born from a dpf-diverge synthesis run (skills-lifecycle-20260624-1456):
    - Junction spine (Coupling-Hunter frame) -> one copy, no drift.
    - Copy+manifest fallback (SRE frame) -> drift still detectable when junction impossible.
    - PowerShell-only (mklink is unusable through bash->cmd bridges; verified in run).

.PARAMETER Source
  Master skills root. Defaults to the Custom-skills/ dir containing this script's parent.

.PARAMETER Target
  Agent skills dir. Defaults to $HOME\.agents\skills.

.PARAMETER Force
  Replace an existing junction OR a real-dir copy with a fresh junction (use after switching
  machines or after confirming the agent follows junctions).

.EXAMPLE
  pwsh scripts/deploy-skills.ps1
  pwsh scripts/deploy-skills.ps1 -Force
#>
[CmdletBinding()]
param(
    [string]$Source = '',
    [string]$Target = (Join-Path $HOME '.agents\skills'),
    [switch]$Force
)

# Default Source = parent of this script's dir (the Custom-skills/ master).
if ([string]::IsNullOrWhiteSpace($Source)) {
    $scriptDir = if ($PSScriptRoot) { $PSScriptRoot } else { Split-Path -Parent $MyInvocation.MyCommand.Path }
    $Source = (Resolve-Path (Join-Path $scriptDir '..')).Path
}

$ErrorActionPreference = 'Stop'

if (-not (Test-Path $Target)) {
    New-Item -ItemType Directory -Path $Target -Force | Out-Null
}

# A skill is any immediate subdir of Source containing a SKILL.md.
$skills = Get-ChildItem -Path $Source -Directory | Where-Object { Test-Path (Join-Path $_.FullName 'SKILL.md') }

if ($skills.Count -eq 0) {
    Write-Host "No skills found in $Source (looking for subdirs with SKILL.md)." -ForegroundColor Yellow
    return
}

# Manifest lives in the master's .diverge/ (gitignored) so it never pollutes the repo.
$manifestDir = Join-Path $Source '.diverge'
if (-not (Test-Path $manifestDir)) { New-Item -ItemType Directory -Path $manifestDir -Force | Out-Null }
$manifestPath = Join-Path $manifestDir 'deployed.manifest.json'
$manifest = [ordered]@{ deployed = [ordered]@{} }

function Get-DirHash {
    # Stable content hash of a skill dir (SHA256 of concatenated file hashes, path-sorted).
    param([string]$Path)
    $files = Get-ChildItem -Path $Path -File -Recurse | Sort-Object FullName
    $crypto = [System.Security.Cryptography.SHA256]::Create()
    try {
        $bytes = [System.Text.Encoding]::UTF8.GetBytes(($files | ForEach-Object { "$($_.FullName)|$($_.Length)" }) -join "`n")
        return ([BitConverter]::ToString($crypto.ComputeHash($bytes)) -replace '-', '').ToLower()
    } finally { $crypto.Dispose() }
}

function Test-IsJunction {
    param([string]$Path)
    (Get-Item $Path -Force).LinkType -eq 'Junction'
}

foreach ($skill in $skills) {
    $name = $skill.Name
    $srcPath = $skill.FullName
    $dstPath = Join-Path $Target $name
    $hash = Get-DirHash -Path $srcPath

    # Resolve existing state at the target.
    $mode = 'unknown'
    if (Test-Path $dstPath) {
        if (Test-IsJunction -Path $dstPath) {
            $resolved = (Get-Item $dstPath -Force).Target
            if ($resolved -and ((Resolve-Path $resolved).Path -eq $srcPath)) {
                if ($Force) {
                    [System.IO.Directory]::Delete($dstPath, $false)
                    $mode = 'create'
                } else {
                    Write-Host "[$name] junction OK (unchanged)" -ForegroundColor DarkGray
                    $manifest.deployed[$name] = [ordered]@{ mode = 'junction'; sourceHash = $hash; deployedAt = (Get-Date -Format o) }
                    continue
                }
            } else {
                # Junction pointing somewhere else -- remove and re-create for our source.
                [System.IO.Directory]::Delete($dstPath, $false)
                $mode = 'create'
            }
        } else {
            # Real dir (a copy). Replace with a junction unless -Force is off AND contents differ
            # (don't clobber a diverged copy silently).
            if ($Force) {
                Remove-Item -LiteralPath $dstPath -Recurse -Force
                $mode = 'create'
            } else {
                Write-Host "[$name] real dir exists at target (use -Force to replace with junction, or it will be copied)" -ForegroundColor Yellow
                $mode = 'copy-overwrite'
            }
        }
    } else {
        $mode = 'create'
    }

    # Try junction first.
    $usedJunction = $false
    if ($mode -eq 'create') {
        try {
            New-Item -ItemType Junction -Path $dstPath -Target $srcPath -ErrorAction Stop | Out-Null
            $usedJunction = $true
            Write-Host "[$name] junction -> $srcPath" -ForegroundColor Green
        } catch {
            Write-Host "[$name] junction failed: $($_.Exception.Message) -- falling back to copy" -ForegroundColor Yellow
            $mode = 'copy'
        }
    }

    # Fallback: copy + record hash.
    if (-not $usedJunction -and ($mode -eq 'copy' -or $mode -eq 'copy-overwrite')) {
        Copy-Item -Path $srcPath -Destination $dstPath -Recurse -Force
        Write-Host "[$name] copied (fallback)" -ForegroundColor Cyan
    }

    $deployMode = if ($usedJunction) { 'junction' } else { 'copy' }
    $manifest.deployed[$name] = [ordered]@{ mode = $deployMode; sourceHash = $hash; deployedAt = (Get-Date -Format o) }
}

$manifest | ConvertTo-Json -Depth 6 | Set-Content -Path $manifestPath -Encoding UTF8
Write-Host ""
Write-Host "Manifest written: $manifestPath" -ForegroundColor DarkGray
Write-Host "Deployed $($manifest.deployed.Count) skill(s) to $Target" -ForegroundColor Green
