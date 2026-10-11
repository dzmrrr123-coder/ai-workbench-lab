# design-audit.ps1 -- self-detecting design conformance across every project
# that has recorded design decisions.
#
# WHY THIS EXISTS (2026-10-02)
# The first version of this work was two hand-run instruments. That documents
# defects; it does not prevent them. The defects recorded as D1 and D2 survived
# precisely because nothing ran a check when the work was produced. So the
# check has to become part of the standing regression, where it fires on its own.
#
# WHAT IT GUARDS -- and what it deliberately does NOT
# It asserts that the audit RAN and CLASSIFIED every project. It does NOT assert
# that every project passes: the lab fixtures are intentionally defective, so a
# check that demanded green would either be lying or would force someone to "fix"
# fixtures whose defects are the evidence. The guard is on the instrument.
#
# ASCII only (PS 5.1 reads BOM-less files as ANSI).
param(
  [string]$Root = 'C:\laragon\www\ai-workbench-lab',
  [switch]$Quiet
)
$ErrorActionPreference = 'Stop'
$checker = Join-Path $PSScriptRoot 'conformance.ps1'

if (-not (Test-Path -LiteralPath $checker)) {
  Write-Output "FAIL  conformance.ps1 missing; the audit has no engine"
  exit 1
}

# Discover real UI projects only. The first version accepted any directory with a
# stray html/css anywhere beneath it and reported 895 "consistent" rows of
# 0/0/0/0 -- volume that reads like coverage and means nothing. A candidate must
# look like a project: a design note, or a rendered surface it could be checked
# against. Everything else is skipped rather than counted.
$SKIP = '^(rollback-|baseline-|pilot-|dist|_stage|node_modules|__pycache__|attempts|evidence$)'
$candidates = @()
foreach ($d in (Get-ChildItem -LiteralPath $Root -Directory -Recurse -ErrorAction SilentlyContinue)) {
  $rel = $d.FullName.Substring($Root.Length)
  if ($rel -match $SKIP) { continue }
  $files = @(Get-ChildItem -LiteralPath $d.FullName -File -Recurse -ErrorAction SilentlyContinue)
  $noteFiles = @($files | Where-Object { $_.Name -match '^(DESIGN|UI-DESIGN)\.md$' })
  $surfaces  = @($files | Where-Object { $_.Extension -match '^\.(html|htm)$' })
  $styles    = @($files | Where-Object { $_.Extension -eq '.css' })
  # A project is a directory that has BOTH a recorded direction and something to
  # check, OR a rendered surface (which is the D2 shape worth reporting).
  if (($noteFiles.Count -gt 0 -and ($surfaces.Count -gt 0 -or $styles.Count -gt 0)) -or $surfaces.Count -gt 0) {
    $candidates += [PSCustomObject]@{
      Path = $d.FullName; Name = (Split-Path -Leaf $d.FullName)
      HasNote = ($noteFiles.Count -gt 0)
      Surfaces = $surfaces.Count
    }
  }
}
# Drop nested duplicates: keep the shallowest project that contains another.
$candidates = @($candidates | Sort-Object { $_.Path.Length } | Group-Object { Split-Path -Leaf $_.Path } | ForEach-Object { $_.Group[0] })

Write-Output "=== design audit: $($candidates.Count) candidate project(s) ==="
$rows = @()
$engineFailures = 0
$classified = 0
$d2Findings = 0
$notChecked = 0

foreach ($c in $candidates) {
  # Run the engine in-process. Spawning a fresh PowerShell per candidate meant
  # 40 process starts (x ~750 ms each) = ~30 s of pure startup inside every
  # verify run. The engine is read-only, and its final `exit 0` terminates only
  # its own child scope when reached through `&`, so output captures identically
  # -- confirmed by parity against the spawned form. EAP is forced to Continue
  # and restored around the call: the engine is otherwise isolated, and this
  # script runs with Stop, so letting it inherit Stop would turn a non-terminating
  # engine diagnostic into a crash that the spawned form never had.
  $eap = $ErrorActionPreference
  try {
    $ErrorActionPreference = 'Continue'
    $out = (& $checker -Project $c.Path 2>&1 | Out-String)
  } finally {
    $ErrorActionPreference = $eap
  }
  $summary = ($out -split "`r?`n" | Where-Object { $_ -match '^RESULT:' } | Select-Object -Last 1)
  if (-not $summary) { $engineFailures++; continue }
  # Capture into locals immediately: $Matches is global and any later -match in
  # this loop would silently overwrite the values being read here.
  $m = [regex]::Match($summary, 'RESULT:\s*(\d+) pass,\s*(\d+) fail,\s*(\d+) ambiguous,\s*(\d+) unverifiable(?:,\s*checks=(\d+))?')
  if (-not $m.Success) { $engineFailures++; continue }
  $classified++
  $p = [int]$m.Groups[1].Value; $f = [int]$m.Groups[2].Value
  $a = [int]$m.Groups[3].Value; $u = [int]$m.Groups[4].Value
  $ck = if ($m.Groups[5].Success) { [int]$m.Groups[5].Value } else { -1 }
  # A project where too few substantive checks executed is NOT consistent -- it is
  # unchecked. Two guards, because both were false passes in practice: checks=0
  # (nothing ran at all) and checks=1 (only one rule matched, so the note has no
  # machine-checkable tokens and the project was never really examined). A real
  # conformance run against a note with tokens produces several checks; the floor
  # is deliberately conservative rather than flattering.
  $verdict = if ($ck -lt 3) { 'NOT-CHECKED' }
             elseif ($ck -eq 1 -and -not $c.HasNote) { 'no-baseline (D2)' }
             elseif ($f -gt 0 -or $a -gt 0) { 'CONFLICT' }
             else { 'consistent' }
  if ($verdict -eq 'NOT-CHECKED') { $notChecked++ }
  $rows += [PSCustomObject]@{
    Project = $c.Name
    Note = $(if ($c.HasNote) { 'yes' } else { 'NO' })
    Checks = $ck
    Pass = $p; Fail = $f; Amb = $a; Unv = $u
    Verdict = $verdict
  }
  if (-not $c.HasNote) { $d2Findings++ }
}

if (-not $Quiet) {
  foreach ($r in $rows) {
    Write-Output ("  {0,-26} note={1,-4} checks={2,-3} pass={3} fail={4} amb={5} unv={6}  {7}" -f `
      $r.Project, $r.Note, $r.Checks, $r.Pass, $r.Fail, $r.Amb, $r.Unv, $r.Verdict)
  }
  Write-Output ""
  Write-Output "  classified: $classified   engine failures: $engineFailures   NOT-CHECKED: $notChecked   unrecorded-baseline (D2 shape): $d2Findings"
}

Write-Output "AUDIT: $classified classified, $engineFailures engine failures"
if ($engineFailures -gt 0) { exit 1 }
exit 0