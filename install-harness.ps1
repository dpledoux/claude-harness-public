<#
  install-harness.ps1
  Syncs the canonical agent harness from this repo into the user-level
  Claude Code config (~/.claude), so every project inherits it.

  Idempotent: copies repo agents/skills/commands/hooks/safety into ~/.claude,
  overwriting matching files. Re-running with no repo changes is a no-op
  (same bytes copied). Project-local files are never touched here; a project
  overrides any item by defining a same-named file in its own .claude.

  ASCII-only on purpose (Windows PowerShell 5.1 mis-reads UTF-8 as Win-1252).
#>
[CmdletBinding()]
param(
  [string]$Target = (Join-Path $env:USERPROFILE ".claude"),
  [switch]$WhatIf
)

$ErrorActionPreference = "Stop"
$repo = $PSScriptRoot
$dirs = @("agents","skills","commands","hooks","safety")

Write-Host "Installing harness from: $repo"
Write-Host "Target user config:      $Target"
Write-Host ""

if (-not (Test-Path $Target)) {
  if ($WhatIf) { Write-Host "[whatif] would create $Target" }
  else { New-Item -ItemType Directory -Force -Path $Target | Out-Null }
}

$copied = 0
$skipped = 0

foreach ($d in $dirs) {
  $src = Join-Path $repo $d
  if (-not (Test-Path $src)) { continue }
  $files = Get-ChildItem -Path $src -Recurse -File
  foreach ($f in $files) {
    $rel = $f.FullName.Substring($src.Length).TrimStart('\','/')
    $dest = Join-Path (Join-Path $Target $d) $rel
    $destDir = Split-Path $dest -Parent

    $needsCopy = $true
    if (Test-Path $dest) {
      $a = (Get-FileHash $f.FullName -Algorithm SHA256).Hash
      $b = (Get-FileHash $dest -Algorithm SHA256).Hash
      if ($a -eq $b) { $needsCopy = $false }
    }

    if (-not $needsCopy) { $skipped++; continue }

    if ($WhatIf) {
      Write-Host "[whatif] copy $d\$rel"
    } else {
      if (-not (Test-Path $destDir)) { New-Item -ItemType Directory -Force -Path $destDir | Out-Null }
      Copy-Item -Path $f.FullName -Destination $dest -Force
      Write-Host "copied  $d\$rel"
    }
    $copied++
  }
}

# Root-level overlay files (not in a subdir): the goal-session settings overlay
# that registers the generic factory hooks. Same hash-skip idempotency.
$rootFiles = @("settings-automation.json")
foreach ($rf in $rootFiles) {
  $src = Join-Path $repo $rf
  if (-not (Test-Path $src)) { continue }
  $dest = Join-Path $Target $rf
  $needsCopy = $true
  if (Test-Path $dest) {
    $a = (Get-FileHash $src -Algorithm SHA256).Hash
    $b = (Get-FileHash $dest -Algorithm SHA256).Hash
    if ($a -eq $b) { $needsCopy = $false }
  }
  if (-not $needsCopy) { $skipped++; continue }
  if ($WhatIf) { Write-Host "[whatif] copy $rf" }
  else { Copy-Item -Path $src -Destination $dest -Force; Write-Host "copied  $rf" }
  $copied++
}

Write-Host ""
Write-Host "Done. copied=$copied unchanged=$skipped"
if ($copied -eq 0) { Write-Host "No changes - harness already in sync (idempotent no-op)." }
