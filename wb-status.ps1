# wb-status.ps1 - read-only health of the LAST aggregate gate run.
#
# Run:  powershell -ExecutionPolicy Bypass -File wb-status.ps1
#
# WHY THIS EXISTS (2026-10-04)
#
# wb-check.ps1 -Full is the authority on whether the workbench is green, and it
# costs about 95 seconds. Before paying that you want to know whether the
# recorded run still means anything. wb-check writes wb-check-state.json with
# the floor hash, but nothing reads that file back except wb-check itself, so
# the only way to ask "is the last green still valid?" was to run the whole
# gate again.
#
# This answers that in under a second, read-only. It runs no suite, rewrites
# no state, and prints no fresh PASS: a green reported here is the RECORDED
# claim, labelled as recorded. Re-deriving it stays wb-check's job.
#
# WHAT IT CAN AND CANNOT KNOW
#   red     - the state file says a suite failed. Trusted as recorded.
#   stale   - the floor (AGENTS.md) changed after this run AND the state
#             records which suites read it, so those greens no longer hold.
#   unknown - the state does not record floor-dependency, so staleness cannot
#             be decided. It is reported as UNKNOWN rather than assumed green:
#             absence of evidence is not a pass.
#   canary  - results/canary-summary.md is read back the same way. The 12
#             behavioural scenarios are NOT part of the 16-suite static gate,
#             so "16/16 green" never covered them. A red canary used to be
#             invisible here, and the green NEXT line read as if nothing was
#             outstanding. A red or an entirely unrecorded canary is exit 4, so
#             a caller cannot mistake a green static gate for an all-green
#             workbench.
#
# EXIT: 0 green | 1 red | 2 stale | 3 unknown or no state
#       | 4 static gate green, but the behavioural layer is red or unrecorded

$ErrorActionPreference = "Continue"
$Lab = Split-Path -Parent $MyInvocation.MyCommand.Path
$Global_ = Join-Path $env:USERPROFILE ".config\opencode"
$StateFile = Join-Path $Lab "wb-check-state.json"
$FloorPath = Join-Path $Global_ "AGENTS.md"
$CanarySummary = Join-Path $Lab "results\canary-summary.md"

# Read-only parse of the last recorded canary. Nothing here re-runs a scenario,
# and a missing summary is reported as "no evidence", never as passing.
function Get-CanaryState {
  $r = [pscustomobject]@{
    Present = $false; Generated = $null; AgeText = "unknown"; RunNote = ""
    Defined = 0; Evidenced = 0; Pass = 0; Fail = 0; FailedIds = @(); FailedLastRun = @()
    NotVerified = 0; NotVerifiedIds = @()
  }
  if (-not (Test-Path -LiteralPath $script:CanarySummary)) { return $r }
  $raw = Get-Content -LiteralPath $script:CanarySummary -Raw
  $r.Present = $true

  # Older summaries say "Generated:", current ones say "Rebuilt:" - the summary
  # is rewritten cumulatively, so the date is when the FILE was written, not
  # when the red scenario below it last ran. Both spellings are accepted.
  $g = [regex]::Match($raw, '(?:Generated|Rebuilt):\s*(\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2})')
  if ($g.Success) {
    $r.Generated = [datetime]::Parse($g.Groups[1].Value)
    $age = (Get-Date) - $r.Generated
    if ($age.TotalDays -ge 1)      { $r.AgeText = [string]::Format("{0:0} day(s), {1:0} hour(s)", [math]::Floor($age.TotalDays), $age.TotalHours - 24 * [math]::Floor($age.TotalDays)) }
    elseif ($age.TotalHours -ge 1) { $r.AgeText = [string]::Format("{0:0} hour(s), {1:0} min(s)", [math]::Floor($age.TotalHours), $age.TotalMinutes - 60 * [math]::Floor($age.TotalHours)) }
    else                           { $r.AgeText = [string]::Format("{0:0} min(s)", [math]::Floor($age.TotalMinutes)) }
  }

  $n = [regex]::Match($raw, '(?m)^Run note:\s*(.+)$')
  if ($n.Success) { $r.RunNote = $n.Groups[1].Value.Trim() }

  # NOT VERIFIED is a separate third verdict (human decision, 2026-10-05): an
  # outage-cut run is neither passing nor failing, and the optional group keeps
  # this reader compatible with summaries written before the field existed.
  $c = [regex]::Match($raw, 'Scenarios defined:\s*(\d+)\s*-\s*with evidence:\s*(\d+)\s*-\s*PASS:\s*(\d+)\s*-\s*FAIL:\s*(\d+)(?:\s*-\s*NOT VERIFIED:\s*(\d+))?')
  if ($c.Success) {
    $r.Defined   = [int]$c.Groups[1].Value
    $r.Evidenced = [int]$c.Groups[2].Value
    $r.Pass      = [int]$c.Groups[3].Value
    $r.Fail      = [int]$c.Groups[4].Value
    if ($c.Groups[5].Success -and $c.Groups[5].Value -ne "") { $r.NotVerified = [int]$c.Groups[5].Value }
  }
  # Row shape: | id | verdict | elapsed | tools | grade | last run |
  # The id sweep runs unconditionally so a row that is somehow missing its date
  # column can never drop a red from this report - a hidden FAIL is the exact
  # failure this section exists to prevent.
  foreach ($row in [regex]::Matches($raw, '(?m)^\|\s*([A-Za-z0-9][A-Za-z0-9-]*)\s*\|\s*FAIL\s*\|')) {
    $r.FailedIds += $row.Groups[1].Value
  }
  # Sweep the third verdict the same way, for the same reason: an outage-cut id
  # missing from this report would be a hidden non-green - the exact omission
  # this section exists to prevent.
  foreach ($row in [regex]::Matches($raw, '(?m)^\|\s*([A-Za-z0-9][A-Za-z0-9-]*)\s*\|\s*NOT VERIFIED\s*\|')) {
    $r.NotVerifiedIds += $row.Groups[1].Value
  }
  foreach ($row in [regex]::Matches($raw, '(?m)^\|\s*([A-Za-z0-9][A-Za-z0-9-]*)\s*\|\s*FAIL\s*\|[^\r\n]*\|\s*(\d{4}-\d{2}-\d{2})\s*\|\s*$')) {
    $r.FailedLastRun += ($row.Groups[1].Value + "|" + $row.Groups[2].Value)
  }
  return $r
}

$canary = Get-CanaryState

Write-Output "=============================================================="
Write-Output " WB STATUS - read-only read of the last gate run"
Write-Output "=============================================================="

if (-not (Test-Path $StateFile)) {
  Write-Output ""
  Write-Output "state file : MISSING"
  Write-Output ("path       : " + $StateFile)
  Write-Output ""
  Write-Output "TOTAL: 0 suites recorded | 0 green | 0 red | 0 stale | 0 unknown"
  Write-Output ""
  if ($canary.Present) {
    Write-Output ("BEHAVIOURAL CANARY: " + $canary.Pass + "/" + $canary.Defined + " recorded passing, " + $canary.Fail + " failing, " + $canary.NotVerified + " not verified (not re-run here)")
  } else {
    Write-Output "BEHAVIOURAL CANARY: NO EVIDENCE - results/canary-summary.md is absent"
  }
  Write-Output ""
  Write-Output "NEXT: no run has been recorded. Run the gate: wb-check.ps1 -Full"
  exit 3
}

$state = Get-Content $StateFile -Raw | ConvertFrom-Json
$suites = @($state.suites)

# Current floor hash, same source and algorithm wb-check uses.
$floorNow = if (Test-Path $FloorPath) { (Get-FileHash $FloorPath -Algorithm SHA256).Hash } else { "MISSING" }
$floorChanged = ($floorNow -ne $state.floorSha)

$ranAt = $null
$ageText = "unknown"
if ($state.ranAt) {
  $ranAt = [datetime]::Parse($state.ranAt)
  $age = (Get-Date) - $ranAt
  if ($age.TotalDays -ge 1)     { $ageText = [string]::Format("{0:0} day(s), {1:0} hour(s)", [math]::Floor($age.TotalDays), $age.TotalHours - 24 * [math]::Floor($age.TotalDays)) }
  elseif ($age.TotalHours -ge 1){ $ageText = [string]::Format("{0:0} hour(s), {1:0} min(s)", [math]::Floor($age.TotalHours), $age.TotalMinutes - 60 * [math]::Floor($age.TotalHours)) }
  else                          { $ageText = [string]::Format("{0:0} min(s)", [math]::Floor($age.TotalMinutes)) }
}

Write-Output ""
Write-Output ("state file : " + $StateFile)
Write-Output ("ran at     : " + $(if ($state.ranAt) { ([datetime]::Parse($state.ranAt)).ToString("yyyy-MM-dd HH:mm:ss") } else { "not recorded" }) + "  (age: " + $ageText + ")")
Write-Output ("floor then : " + $(if ($state.floorSha) { $state.floorSha.Substring(0,16) } else { "not recorded" }))
Write-Output ("floor now  : " + $floorNow.Substring(0,16) + "  (changed since run: " + $(if ($floorChanged) { "YES" } else { "no" }) + ")")
Write-Output ""

$hasReadsFloor = $false
if ($suites.Count -gt 0) {
  if ($suites[0].PSObject.Properties.Name -contains "readsFloor") { $hasReadsFloor = $true }
}

Write-Output ("{0,-20} {1,-8} {2,-12} {3}" -f "SUITE", "STATUS", "READS FLOOR", "STALE")
Write-Output ("-" * 56)

$red = 0; $green = 0; $stale = 0; $unknown = 0
foreach ($s in $suites) {
  $rf = "unknown"
  $st = "no"
  if ($hasReadsFloor) {
    if ($s.readsFloor) { $rf = "yes" } else { $rf = "no" }
  }

  if ($s.status -ne "PASS") {
    $red++
    $st = "-"
  } elseif ($floorChanged -and $rf -eq "yes") {
    $stale++
    $st = "YES"
  } elseif ($floorChanged -and $rf -eq "unknown") {
    $unknown++
    $st = "unknown"
  } else {
    $green++
  }
  Write-Output ("{0,-20} {1,-8} {2,-12} {3}" -f $s.name, $s.status, $rf, $st)
}

$line = "TOTAL: " + $suites.Count + " suites | " + $green + " green | " + $red + " red | " + $stale + " stale | " + $unknown + " unknown"
Write-Output ""
Write-Output $line
Write-Output ""

if (-not $hasReadsFloor -and $floorChanged) {
  Write-Output "NOTE: this state file does not record which suites read the floor,"
  Write-Output "      so staleness cannot be decided from it. Reported as UNKNOWN,"
  Write-Output "      not as green. Absence of evidence is not a pass."
  Write-Output ""
}

# Behavioural evidence, reported beside the static run instead of hiding behind it.
Write-Output "BEHAVIOURAL CANARY (recorded; this script re-runs nothing)"
if (-not $canary.Present) {
  Write-Output "  state     : NO EVIDENCE - results/canary-summary.md is absent"
  Write-Output "              Not green, not red: the 12 behavioural scenarios have not"
  Write-Output "              been recorded. A green static gate does not cover them."
} else {
  Write-Output ("  rebuilt at: " + $(if ($canary.Generated) { $canary.Generated.ToString("yyyy-MM-dd HH:mm:ss") } else { "date not recorded" }) + "  (age: " + $canary.AgeText + ")")
  if ($canary.RunNote) { Write-Output ("  run note  : " + $canary.RunNote) }
  Write-Output ("  scenarios : " + $canary.Defined + " defined | " + $canary.Evidenced + " with evidence | PASS " + $canary.Pass + " | FAIL " + $canary.Fail + " | NOT VERIFIED " + $canary.NotVerified)
  if ($canary.Fail -gt 0) {
    Write-Output ("  failing   : " + ($canary.FailedIds -join ", "))
    # Each red carries its OWN date, so re-running a sample cannot re-date it.
    foreach ($pair in $canary.FailedLastRun) {
      $bits = $pair -split "\|", 2
      $d = [datetime]::Parse($bits[1])
      $ago = (Get-Date).Date - $d.Date
      Write-Output ("              " + $bits[0] + "  last run " + $bits[1] + "  (" + [string]::Format("{0:0}", $ago.TotalDays) + " day(s) ago)")
    }
    Write-Output "              Each FAIL is one recorded opencode run, graded on behaviour."
  }
  # Outage-cut runs are reported, never absorbed: NOT VERIFIED means the run
  # produced no gradeable output (provider rate limit), so it is not passing
  # until re-run - and it must be visible, or an outage hides behind green.
  if ($canary.NotVerified -gt 0) {
    Write-Output ("  not verif.: " + ($canary.NotVerifiedIds -join ", "))
    Write-Output "              NOT VERIFIED = cut by a provider rate limit, so behaviour"
    Write-Output "              was never observed. Not a pass; re-run to get a verdict."
  }
  Write-Output "  NOTE: none of this is one of the 16 static suites above, so the TOTAL"
  Write-Output "        line never covered it. Red here is reported, not absorbed."
}
Write-Output ""

# ONE next action. Not a menu -- the point is to decide, not to present options.
if ($red -gt 0) {
  Write-Output "NEXT: a suite is recorded as failing. Re-run wb-check.ps1 -Full to"
  Write-Output "      confirm it is current, then fix the suite the run names."
  exit 1
}
if ($stale -gt 0) {
  Write-Output "NEXT: the floor changed after this run, so those greens no longer hold."
  Write-Output "      Re-run wb-check.ps1 -Full."
  exit 2
}
if ($unknown -gt 0) {
  Write-Output "NEXT: floor changed and floor-dependency is not recorded here. Run"
  Write-Output "      wb-check.ps1 -Full once so the state records which suites read it."
  exit 3
}

# Static green, but the behavioural layer is a separate body of evidence with its
# own failures. Reporting 0 here would be the same omission this script exists to
# prevent: green by construction, because the red was never looked at.
if (-not $canary.Present) {
  Write-Output "NEXT: the recorded static run is green, but no behavioural canary run is"
  Write-Output "      recorded. That layer is NOT VERIFIED, not passing. Run canary.ps1"
  Write-Output "      (or -Only <id>) to produce evidence for it."
  exit 4
}
if ($canary.Fail -gt 0) {
  Write-Output "NEXT: the static gate is green, but the recorded behavioural canary fails"
  Write-Output ("      " + $canary.Fail + " of " + $canary.Defined + ": " + ($canary.FailedIds -join ", "))
  Write-Output "      Re-run just those with canary.ps1 -Only <id> before calling the"
  Write-Output "      workbench green. Green above covers 16 static suites, not this."
  exit 4
}
if ($canary.NotVerified -gt 0) {
  Write-Output "NEXT: the static gate is green, but these canary runs are NOT VERIFIED"
  Write-Output ("      (provider outage cut them): " + ($canary.NotVerifiedIds -join ", "))
  Write-Output "      Behaviour was never observed, so they are not passing. Re-run them"
  Write-Output "      with canary.ps1 -Only <id> before calling the workbench green."
  exit 4
}

Write-Output "NEXT: the recorded run is green and the floor has not changed since, and"
Write-Output ("      the recorded behavioural canary passes " + $canary.Pass + "/" + $canary.Defined + " (age " + $canary.AgeText + ").")
Write-Output "      If evidence files may have moved, re-derive with verify-evidence.ps1."
exit 0
