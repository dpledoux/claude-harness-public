<#
.SYNOPSIS
  axi-conformance-check.ps1 -- deterministic, zero-token AXI conformance scorer for an
  agent-facing tool's OUTPUT. Part of the 'axi' skill (see SKILL.md + axi.vendored.md).
.DESCRIPTION
  Reads a block of an agent-facing tool's stdout (from -InputFile or stdin) and scores it
  against the machine-checkable AXI principles. Advisory by default. With -Strict it exits
  non-zero when an UNAMBIGUOUS gap is present -- ambiguous blank output (P5) or a leaked
  dependency stack trace (P6), plus a usage-banner no-args response (P8) when -NoArgs is set.
  Those are the only gaps we block on until a soak earns more (see integration roadmap R1).
  Its own output is AXI-compliant (content-first, definitive, aggregated, TOON-ish, help hint).
  ASCII-only on purpose (PS 5.1 mis-reads UTF-8-with-non-ASCII as Windows-1252).
.PARAMETER InputFile
  Path to a captured output sample. If omitted, reads stdin.
.PARAMETER Name
  Optional label for the source tool (shown in the header).
.PARAMETER NoArgs
  Treat the sample as a no-args invocation, making the content-first check blocking.
.PARAMETER Strict
  Exit 2 when any blocking gap (a 'fail' row) is found, for CI gating. Default: advisory, exit 0.
.NOTES
  Exit codes: 0 = ok or advisory-only, 2 = blocking gap under -Strict, 1 = error.
#>
[CmdletBinding()]
param(
  [string]$InputFile,
  [string]$Name = "stdin",
  [switch]$NoArgs,
  [switch]$Strict
)

$ErrorActionPreference = 'Stop'

try {
  if ($InputFile) {
    if (-not (Test-Path -LiteralPath $InputFile)) {
      Write-Output "error: input file not found: $InputFile"
      Write-Output "help: axi-conformance-check.ps1 -InputFile <path> [-Name x] [-NoArgs] [-Strict]"
      exit 1
    }
    $text = Get-Content -LiteralPath $InputFile -Raw
    if ($Name -eq 'stdin') { $Name = Split-Path -Leaf $InputFile }
  } else {
    $text = [Console]::In.ReadToEnd()
  }
  if ($null -eq $text) { $text = '' }

  $lines = $text -split "`r?`n"
  $nonEmpty = @($lines | Where-Object { $_.Trim().Length -gt 0 })
  $firstLine = if ($nonEmpty.Count -gt 0) { $nonEmpty[0].Trim() } else { '' }

  $checks = New-Object System.Collections.ArrayList
  function Add-Check($principle, $status, $note) {
    [void]$checks.Add([pscustomobject]@{ principle = $principle; status = $status; note = $note })
  }

  # P5 -- definitive empty state (BLOCKING): pure-blank output is ambiguous.
  if ($text.Trim().Length -eq 0) {
    Add-Check 'P5-empty-state' 'fail' 'output is blank; emit an explicit "0 / none found"'
  } elseif (($text -match '(?im)\b(no\s+\w+\s+(found|matches)|none\s+found|found\s+0|no\s+results|no\s+matching\s+\w+)\b') -and $nonEmpty.Count -le 3) {
    Add-Check 'P5-empty-state' 'pass' 'explicit zero-state phrase present'
  } else {
    Add-Check 'P5-empty-state' 'pass' 'non-empty output'
  }

  # P6 -- no leaked dependency errors / stack traces (BLOCKING).
  $leak = ($text -match 'Traceback \(most recent call last\)') -or `
          ($text -match '(?m)^\s+at\s+\S+\s*\(.+:\d+:\d+\)') -or `
          ($text -match 'System\.[A-Za-z0-9_.]+Exception') -or `
          ($text -match '(?m)^\s+File ".+", line \d+')
  if ($leak) {
    Add-Check 'P6-no-leaked-errors' 'fail' 'raw stack trace / dependency error leaked to stdout'
  } else {
    Add-Check 'P6-no-leaked-errors' 'pass' 'no stack traces detected'
  }

  # P8 -- content-first (advisory; blocking under -NoArgs).
  if ($firstLine -match '(?i)^(usage:|usage\b|commands:|options:|available commands)') {
    $st = if ($NoArgs) { 'fail' } else { 'advisory' }
    Add-Check 'P8-content-first' $st 'first line looks like a usage/help banner, not data'
  } else {
    Add-Check 'P8-content-first' 'pass' 'first line is data, not a manual'
  }

  # P4 -- pre-computed aggregates (advisory).
  if ($text -match '(?im)\b(\d+\s+of\s+\d+|\d+\s+\w+\s+(found|results|total|matches)|total\s*[:=]?\s*\d+|count\s*[:=]?\s*\d+|showing\s+\d+)\b') {
    Add-Check 'P4-aggregates' 'pass' 'a count/total aggregate is present'
  } else {
    Add-Check 'P4-aggregates' 'advisory' 'no count/total; add "N" or "N of M" so the agent need not re-run'
  }

  # P9 -- contextual next-steps (advisory).
  if (($text -match '(?im)^\s*(help|hint|next|try|run)\b') -or ($text -match '(?im)help\[\d')) {
    Add-Check 'P9-next-steps' 'pass' 'a next-step / help hint is present'
  } else {
    Add-Check 'P9-next-steps' 'advisory' 'add a next-step hint (e.g. "run X for details")'
  }

  # P1 -- token-efficient output (advisory): a large raw JSON blob.
  if (($firstLine.StartsWith('{') -or $firstLine.StartsWith('[')) -and ($text.Length -gt 600)) {
    Add-Check 'P1-token-efficient' 'advisory' 'large raw JSON; consider TOON or a minimal schema'
  } else {
    Add-Check 'P1-token-efficient' 'pass' 'not a large raw JSON dump'
  }

  # P3 -- truncation hint on large output (advisory).
  if ($nonEmpty.Count -gt 60) {
    if ($text -match '(?i)(truncated|\.\.\.|--full|show all|see all)') {
      Add-Check 'P3-truncation' 'pass' 'large output includes a truncation/--full hint'
    } else {
      Add-Check 'P3-truncation' 'advisory' ("{0} lines, no truncation hint; add a size hint + --full" -f $nonEmpty.Count)
    }
  } else {
    Add-Check 'P3-truncation' 'pass' 'output small enough to not need truncation'
  }

  $pass = @($checks | Where-Object { $_.status -eq 'pass' }).Count
  $adv  = @($checks | Where-Object { $_.status -eq 'advisory' }).Count
  $fail = @($checks | Where-Object { $_.status -eq 'fail' }).Count
  $mode = if ($Strict) { 'strict' } else { 'advisory' }

  # AXI-compliant output: content-first verdict, definitive aggregate, TOON table, help hint.
  Write-Output ("axi-conformance: {0} pass / {1} advisory / {2} fail  (mode={3}, source={4})" -f $pass, $adv, $fail, $mode, $Name)
  Write-Output ("checks[{0}]{{principle,status,note}}:" -f $checks.Count)
  foreach ($c in $checks) {
    Write-Output ("  {0},{1},{2}" -f $c.principle, $c.status, $c.note)
  }
  if ($fail -gt 0) {
    Write-Output "help[1]: fix the 'fail' rows (blocking); -Strict gates CI on them"
  } elseif ($adv -gt 0) {
    Write-Output "help[1]: 'advisory' rows are non-blocking polish; -Strict gates only on 'fail'"
  } else {
    Write-Output "help[1]: fully conformant"
  }

  if ($Strict -and $fail -gt 0) { exit 2 }
  exit 0
}
catch {
  Write-Output ("error: " + $_.Exception.Message)
  exit 1
}
