# checkpoint-check.ps1 - validate a CHECKPOINT.md against the handoff field contract.
#
# Run:
#   powershell -ExecutionPolicy Bypass -File .\checkpoint-check.ps1 [-Path .\CHECKPOINT.md]
#
# Contract (AGENTS.md section 6): every handoff checkpoint carries OBJECTIVE,
# COMPLETED, ACTIVE, CHANGED, DECISIONS, ASSUMPTIONS, BLOCKERS, EVIDENCE and
# RESUME. Every COMPLETED bullet carries the check that proves it (`evidence:`),
# and RESUME carries the single next step. A checkpoint without those is a
# summary, not a handoff: the next agent cannot tell what was proved.
#
# Bullet rule: a bullet is any line (at any indentation) whose first non-space
# characters are "- ", and its block includes the wrapped continuation lines
# that follow it (blank or indented). The block must contain `evidence:` with
# non-whitespace text after the colon; a bare `evidence:` proves nothing.
#
# WHAT THIS DOES NOT COVER
#   - whether the evidence is true, fresh, or sufficient -- only that the field
#     is present; a fabricated `evidence:` passes this check
#   - field order, duplicate fields, or content outside the nine fields
#   - the other context documents (PRD, DESIGN-DIRECTION, ...)
#
# Output: one `FAIL: <reason>` line per problem (all problems, not the first),
# or `PASS: <path>`. Exit 0 on pass, 1 on any failure or missing file.

param(
  [string]$Path = ".\CHECKPOINT.md"
)

$ErrorActionPreference = "Stop"

$Fields = @(
  "OBJECTIVE",
  "COMPLETED",
  "ACTIVE",
  "CHANGED",
  "DECISIONS",
  "ASSUMPTIONS",
  "BLOCKERS",
  "EVIDENCE",
  "RESUME"
)

if (-not (Test-Path -LiteralPath $Path)) {
  Write-Output ("FAIL: checkpoint file not found: " + $Path)
  exit 1
}
if (Test-Path -LiteralPath $Path -PathType Container) {
  Write-Output ("FAIL: path is a directory, not a file: " + $Path)
  exit 1
}

try {
  $lines = @(Get-Content -LiteralPath $Path -Encoding UTF8 -ErrorAction Stop)
} catch {
  Write-Output ("FAIL: cannot read file: " + $Path + " (" + $_.Exception.Message + ")")
  exit 1
}

$problems = New-Object System.Collections.Generic.List[string]

function Test-FieldLine([string]$line) {
  foreach ($f in $Fields) {
    if ($line -cmatch ('^' + $f + '\s*:')) { return $true }
  }
  return $false
}

# First line on which each required field begins.
$fieldLine = @{}
for ($i = 0; $i -lt $lines.Count; $i++) {
  foreach ($f in $Fields) {
    if (-not $fieldLine.ContainsKey($f) -and $lines[$i] -cmatch ('^' + $f + '\s*:')) {
      $fieldLine[$f] = $i
    }
  }
}

foreach ($f in $Fields) {
  if (-not $fieldLine.ContainsKey($f)) {
    $problems.Add("missing required field: " + $f)
  }
}

if ($fieldLine.ContainsKey("RESUME")) {
  $i = $fieldLine["RESUME"]
  $after = ($lines[$i] -creplace '^RESUME\s*:', '').Trim()
  if ($after.Length -eq 0) {
    $problems.Add("RESUME has no text after ':' (line " + ($i + 1) + ")")
  }
}

if ($fieldLine.ContainsKey("COMPLETED")) {
  $start = $fieldLine["COMPLETED"] + 1
  $end = $lines.Count
  for ($i = $start; $i -lt $lines.Count; $i++) {
    if (Test-FieldLine $lines[$i]) { $end = $i; break }
  }
  $block = ""
  $blockLine = 0
  $blockHead = ""
  $inBlock = $false
  for ($i = $start; $i -lt $end; $i++) {
    $line = $lines[$i]
    $trimmed = $line.TrimStart()
    if ($trimmed.StartsWith("- ")) {
      if ($inBlock -and ($block -inotmatch 'evidence:\s*\S')) {
        $problems.Add("COMPLETED bullet without 'evidence:' (line " + $blockLine + "): " + $blockHead)
      }
      $inBlock = $true
      $block = $line
      $blockLine = $i + 1
      $blockHead = $line
    } elseif ($inBlock -and ($line.Trim().Length -eq 0 -or $line -cmatch '^\s')) {
      $block = $block + " " + $line
    } elseif ($inBlock) {
      if ($block -inotmatch 'evidence:\s*\S') {
        $problems.Add("COMPLETED bullet without 'evidence:' (line " + $blockLine + "): " + $blockHead)
      }
      $inBlock = $false
    }
  }
  if ($inBlock -and ($block -inotmatch 'evidence:\s*\S')) {
    $problems.Add("COMPLETED bullet without 'evidence:' (line " + $blockLine + "): " + $blockHead)
  }
}

if ($problems.Count -eq 0) {
  Write-Output ("PASS: " + $Path)
  exit 0
}

foreach ($p in $problems) { Write-Output ("FAIL: " + $p) }
exit 1
