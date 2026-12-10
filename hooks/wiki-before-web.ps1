# wiki-before-web.ps1
# PreToolUse hook on WebSearch: consult the local wiki BEFORE hitting the web.
#
# Behavior:
#   - First time a given query is seen: run wiki-search, inject the top
#     compiled articles back to Claude (via stderr), and BLOCK the web search
#     (exit 2). Claude reads the wiki hits first.
#   - If Claude still wants the web, it re-issues the SAME WebSearch; a short-
#     lived per-query marker lets the retry through (exit 0), so there is no loop.
#   - If the wiki has no coverage, allow the web search immediately (exit 0) -
#     no friction when there is nothing to offer.
#
# ASCII-only on purpose (PS 5.1 mis-parses UTF-8 .ps1 files).

$ErrorActionPreference = 'Stop'

# --- read the hook payload from stdin ---
$raw = [Console]::In.ReadToEnd()
if (-not $raw) { exit 0 }

try { $payload = $raw | ConvertFrom-Json } catch { exit 0 }

$query = $null
if ($payload.tool_input -and $payload.tool_input.query) {
  $query = [string]$payload.tool_input.query
}
if (-not $query -or $query.Trim().Length -eq 0) { exit 0 }

# --- per-query dedupe marker so a deliberate retry is not blocked again ---
$norm  = ($query.ToLower() -replace '\s+', ' ').Trim()
$sha   = [System.Security.Cryptography.SHA1]::Create()
$bytes = [System.Text.Encoding]::UTF8.GetBytes($norm)
$hash  = ([System.BitConverter]::ToString($sha.ComputeHash($bytes)) -replace '-', '').Substring(0, 16)

$guardDir = Join-Path $env:TEMP 'wiki-before-web'
if (-not (Test-Path $guardDir)) { New-Item -ItemType Directory -Path $guardDir | Out-Null }
$marker = Join-Path $guardDir $hash

$ttlSeconds = 180
if (Test-Path $marker) {
  $age = (Get-Date) - (Get-Item $marker).LastWriteTime
  if ($age.TotalSeconds -lt $ttlSeconds) {
    # Wiki was already served for this query; let the web search proceed.
    Remove-Item $marker -Force -ErrorAction SilentlyContinue
    exit 0
  }
}

# --- run the wiki search ---
# Force UTF-8 so wiki titles with dashes/quotes survive the console boundary.
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch {}
$searchScript = 'C:\AI Projects\wiki\tools\wiki-search\wiki-search.ps1'
$results = ''
if (Test-Path $searchScript) {
  try { $results = (& $searchScript $query 2>$null | Out-String) } catch { $results = '' }
}

# Nothing useful in the wiki -> do not block; let the web search run.
if (-not $results -or $results -match 'No wiki matches' -or $results -match 'No compiled wiki') {
  exit 0
}

# Relevance floor: wiki-search scores ANY common-word overlap, so a weak top
# hit means the wiki has nothing on-topic. Only block when a hit clears the bar;
# otherwise the wiki gets in the way of every unrelated web search.
$minScore = 20
$scores = [regex]::Matches($results, '\[(\d+(?:\.\d+)?)\]') |
  ForEach-Object { [double]$_.Groups[1].Value }
$topScore = 0
if ($scores) { $topScore = ($scores | Measure-Object -Maximum).Maximum }
if ($topScore -lt $minScore) { exit 0 }

# Stamp the marker so the next attempt for this query is allowed through.
New-Item -ItemType File -Path $marker -Force | Out-Null

$msg = @()
$msg += 'wiki-before-web: local knowledge base hits for this query (read these FIRST):'
$msg += ''
$msg += $results.TrimEnd()
$msg += ''
$msg += 'Read the relevant article(s) above (Read the listed paths under C:\AI Projects\wiki\).'
$msg += 'If they answer the question, do NOT web-search. If you still need the web, re-issue'
$msg += 'the SAME WebSearch and it will proceed. File any new web findings to wiki/raw/research/.'

[Console]::Error.WriteLine(($msg -join "`n"))
exit 2
