<#
.SYNOPSIS
  Vendor or drift-check an external upstream skill file (see skills/vendor-skill/SKILL.md).
.DESCRIPTION
  Keeps a verbatim, SHA-pinned copy of an upstream skill plus a sidecar provenance
  manifest. Without -Apply it only reports IN-SYNC / DRIFTED (the drift-check a cron
  runs, no side effects). With -Apply it refreshes the vendored file + provenance to
  upstream HEAD. Local customizations never go in the vendored file -- they live in a
  sibling overlay (<name>.overlay.md).
.NOTES
  ASCII-only on purpose (PS 5.1 mis-reads UTF-8-with-non-ASCII as Windows-1252).
  Exit codes: 0 = in-sync or applied, 3 = drifted (check-only), 1 = error.
#>
[CmdletBinding()]
param(
  [Parameter(Mandatory = $true)][string]$UpstreamUrl,
  [Parameter(Mandatory = $true)][string]$TargetPath,
  [string]$LicenseUrl,
  [switch]$Apply
)

$ErrorActionPreference = 'Stop'

function Get-Sha256Hex([string]$text) {
  $bytes = [System.Text.Encoding]::UTF8.GetBytes($text)
  $sha = [System.Security.Cryptography.SHA256]::Create()
  try { return (($sha.ComputeHash($bytes) | ForEach-Object { $_.ToString('x2') }) -join '') }
  finally { $sha.Dispose() }
}

try {
  if (-not [System.IO.Path]::IsPathRooted($TargetPath)) {
    $TargetPath = Join-Path (Get-Location).Path $TargetPath
  }
  $provPath = "$TargetPath.provenance.json"

  Write-Host "Fetching upstream: $UpstreamUrl"
  $resp = Invoke-WebRequest -Uri $UpstreamUrl -UseBasicParsing
  $upstream = [string]$resp.Content
  $upstreamSha = Get-Sha256Hex $upstream

  $pinnedSha = $null
  if (Test-Path $provPath) {
    $prov = Get-Content -Raw -Path $provPath | ConvertFrom-Json
    $pinnedSha = $prov.sha256
  }

  if (($pinnedSha -eq $upstreamSha) -and (Test-Path $TargetPath)) {
    Write-Host "IN-SYNC: $TargetPath matches upstream ($upstreamSha)."
    exit 0
  }

  if (-not $Apply) {
    Write-Host "DRIFTED: upstream=$upstreamSha pinned=$pinnedSha"
    Write-Host "Run again with -Apply to refresh (then land the change via PR + CI)."
    exit 3
  }

  $dir = Split-Path -Parent $TargetPath
  if ($dir -and -not (Test-Path $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }

  # Write verbatim upstream + sidecar provenance, both UTF-8 without BOM.
  [System.IO.File]::WriteAllText($TargetPath, $upstream)
  $manifest = [ordered]@{
    source     = $UpstreamUrl
    license    = $LicenseUrl
    sha256     = $upstreamSha
    vendoredAt = (Get-Date).ToUniversalTime().ToString('o')
    note       = 'Verbatim upstream. Do not hand-edit; local deltas go in the sibling .overlay.md.'
  }
  [System.IO.File]::WriteAllText($provPath, ($manifest | ConvertTo-Json))
  Write-Host "APPLIED: refreshed $TargetPath to $upstreamSha (+ provenance sidecar)."
  exit 0
}
catch {
  Write-Host "ERROR: $($_.Exception.Message)"
  exit 1
}
