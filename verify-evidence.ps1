# verify-evidence.ps1 - prove that the workbench's own "green" claim still holds.
#
# Run:  powershell -ExecutionPolicy Bypass -File verify-evidence.ps1
#       powershell -ExecutionPolicy Bypass -File verify-evidence.ps1 -AfterFloorEdit
#
# WHY (goal stated 2026-10-02)
#
#   "An agent report can no longer be believed on trust -- every factual claim in
#    it gets checked against the evidence on disk."
#
# The doctrine already has nine claim states (AGENTS.md 7.0). What it did not have
# was enforcement on the workbench's own green claim. That gap recurred five times
# in this lab, three of them caused by this workbench itself:
#
#   1. v1.4.0 shipped while verify.ps1 was RED (442 passed, 1 failed)
#   2. RELEASE-GATE.md exists because twelve green suites were listed while the
#      suite holding the guard was left out -- misrepresentation by selection
#   3. reality-gate accepted a STALE evidence file after its probe crashed
#   4. a status regex read "84 FAILED: 0" as a failure (it meant 84 passed)
#   5. the D2 floor edit silently invalidated four suites' evidence, and the
#      report was only corrected because it was noticed by hand
#
# So this does NOT parse prose. Prose claims are unreliable to parse and worse to
# trust. It re-derives the truth from artifacts:
#
#   - the floor hash recorded at the last green run must still match
#   - every suite's own script must not have changed since that run
#   - every evidence file must not have been touched since that run
#   - the summary inside each evidence file must still read zero failures
#
# Any of those moving means the green claim is about a state that no longer exists,
# and the answer is NOT VERIFIED -- not PASS, not silence.

$ErrorActionPreference = "Continue"
$Lab = Split-Path -Parent $MyInvocation.MyCommand.Path
$Global_ = Join-Path $env:USERPROFILE ".config\opencode"
$StateFile = Join-Path $Lab "wb-check-state.json"
$FloorPath = Join-Path $Global_ "AGENTS.md"

$script:pass = 0
$script:fail = 0
$script:nv = 0
function Check([string]$name, [bool]$cond, [string]$detail = "") {
  if ($cond) { $script:pass++; Write-Output "PASS  $name" }
  else { $script:fail++; Write-Output "FAIL  $name  $detail" }
}
function NotVerified([string]$name, [string]$reason) {
  $script:nv++; Write-Output "NOTVERIFIED  $name  -- $reason"
}
function Section([string]$t) { Write-Output ""; Write-Output "== $t ==" }

Write-Output "=============================================================="
Write-Output " EVIDENCE-CHAIN INTEGRITY"
Write-Output "=============================================================="
Write-Output "Question: is the recorded green claim still true RIGHT NOW?"
Write-Output ""

Section "1. Is there a green claim to check?"
if (-not (Test-Path $StateFile)) {
  NotVerified "no recorded green run" "run wb-check.ps1 first; there is nothing to verify"
  Write-Output ""
  Write-Output "RESULT: NOT VERIFIED (no baseline)"
  exit 3
}
$state = Get-Content $StateFile -Raw | ConvertFrom-Json
Check "a green run was recorded" ($null -ne $state.ranAt) "ranAt missing"
$ranAt = [datetime]$state.ranAt
Write-Output ("      recorded at : " + $ranAt.ToString("yyyy-MM-dd HH:mm:ss"))
Write-Output ("      floor sha   : " + $state.floorSha.Substring(0,16))
Write-Output ("      suites      : " + @($state.suites).Count)
$greenAtRecord = @($state.suites | Where-Object { $_.status -ne "PASS" }).Count -eq 0
Check "the recorded run was fully green" $greenAtRecord "a red run must not be a baseline"

# map suite name -> script path, so we can ask whether the CHECK ITSELF moved
$paths = @{
  # wb-audit is the one suite whose script lives in the global workbench rather
  # than the lab, so this entry is absolute. It used to be missing entirely,
  # which made its freshness unjudgeable and printed one permanent NOTVERIFIED
  # in section 3 (found 2026-10-16). The rest stay lab-relative.
  "wb-audit"         = (Join-Path $Global_ "scripts\wb-audit.ps1")
  "verify"           = "verify.ps1"
  "truthfulness"     = "truthfulness-hardening\verify-truthfulness.ps1"
  "outcome"          = "outcome-engineering\verify-outcome.ps1"
  "reality"          = "reality-gate\verify-reality.ps1"
  "design-v3"        = "adaptive-human-experience-v3\verify-design-v3.ps1"
  "decision-ui"      = "interactive-decision-ui\verify-decision-ui.ps1"
  "design-direction" = "design-judgment-lab\design-direction-check.ps1"
  "design-commitment"= "design-judgment-lab\design-commitment-check.ps1"
  "track-belajar"    = "reality-gate\verify-track-belajar.ps1"
  "lifecycle-drills" = "product-maturity-program\verify-lifecycle-drills.ps1"
  "release-v15"      = "real-product-lifecycle\verify-release-v15.ps1"
  "skills-spec"      = "skills-spec\verify-skills-spec.ps1"
  "evidence-ledger"  = "hackathon\verify-evidence-ledger.ps1"
  "problem-brief"    = "hackathon\verify-problem-brief.ps1"
  "solution-mvp"     = "hackathon\verify-solution-mvp.ps1"
  "anti-fabrication" = "hackathon\verify-anti-fabrication.ps1"
}
# A map entry may be absolute (the global wb-audit above) or lab-relative.
function Resolve-SuiteScript([string]$p) {
  if ([System.IO.Path]::IsPathRooted($p)) { return $p }
  return (Join-Path $Lab $p)
}

Section "2. Has the floor moved since that run?"
# The floor is the always-loaded doctrine. Editing it invalidates every suite
# that reads it, which is exactly what happened during D2.
$floorShaNow = if (Test-Path $FloorPath) { (Get-FileHash $FloorPath -Algorithm SHA256).Hash } else { "MISSING" }
$floorMoved = ($floorShaNow -ne $state.floorSha)
if ($floorMoved) {
  Write-Output "FAIL  the floor changed since the recorded green run"
  Write-Output ("        recorded " + $state.floorSha.Substring(0,16) + " now " + $floorShaNow.Substring(0,16))
  $script:fail++
  # Name which suites are now unbacked. Reading the scripts, not a kept list.
  foreach ($s in $state.suites) {
    if (-not $paths.ContainsKey($s.name)) { continue }
    $scriptPath = Resolve-SuiteScript $paths[$s.name]
    if (Test-Path $scriptPath) {
      if (Select-String -LiteralPath $scriptPath -Pattern 'AGENTS\.md' -Quiet) {
        NotVerified "$($s.name) recorded green is STALE" "its script reads AGENTS.md and the floor moved"
      }
    }
  }
} else {
  Check "the floor has not moved since the recorded green run" $true
}

Section "3. Has any CHECK ITSELF changed since that run?"
# A green verdict describes the code that produced it. If the checker moved, the
# verdict describes something that no longer exists.
foreach ($s in $state.suites) {
  if (-not $paths.ContainsKey($s.name)) { NotVerified "$($s.name)" "no script path is known for this suite, so its freshness cannot be judged"; continue }
  $scriptPath = Resolve-SuiteScript $paths[$s.name]
  if (-not (Test-Path $scriptPath)) { NotVerified "$($s.name)" "script not found at " + $paths[$s.name]; continue }
  $mtime = (Get-Item $scriptPath).LastWriteTime
  if ($mtime -gt $ranAt) {
    Check "$($s.name): checker unchanged since the green run" $false "script modified " + $mtime.ToString("yyyy-MM-dd HH:mm:ss") + ", after the run"
  } else {
    Check "$($s.name): checker unchanged since the green run" $true
  }
}

Section "4. Has any recorded EVIDENCE been touched since?"
# The reality layer writes its own evidence files, which is where the stale-read
# bug lived. Anything written after the run is not what was judged.
$evidenceGlobs = @("reality-evidence\*.json", "results\*.txt")
$evidenceFiles = @()
foreach ($g in $evidenceGlobs) {
  $evidenceFiles += Get-ChildItem -Path (Join-Path $Lab $g) -File -ErrorAction SilentlyContinue
}
$evidenceFiles += Get-ChildItem -Path $Lab -Recurse -File -Filter "*.json" -ErrorAction SilentlyContinue |
  Where-Object { $_.Name -ne "wb-check-state.json" -and $_.FullName -match 'reality-evidence|reference-coverage|conformance' }
# The state file is EXCLUDED: it is the record of the run, written moments after
# its own ranAt stamp. Comparing it to that stamp is self-referential and always
# reports a false positive.
$touched = @($evidenceFiles | Where-Object { $_.LastWriteTime -gt $ranAt })
Check "no evidence file was modified after the green run" ($touched.Count -eq 0) (($touched | ForEach-Object { $_.Name }) -join ", ")

Section "5. Does each recorded verdict still hold?"
# wb-check derives each suite's `status` FROM its own summary line, then persists
# both. Re-derive the verdict here from the suite's words rather than trusting the
# runner's conclusion: wb-check has had exactly that bug before (the note at
# wb-check.ps1:111, where a regex read "84 passed, 0 failed" as a failure).
# An absent or unparseable summary is NOT VERIFIED, never silence.
foreach ($s in $state.suites) {
  $sum = $null
  if ($s.PSObject.Properties['summary']) { $sum = $s.summary }
  if ([string]::IsNullOrWhiteSpace($sum)) {
    NotVerified "$($s.name) summary" "state carries no summary line, so its recorded verdict cannot be re-derived"
    continue
  }
  $fc = $null
  if ($sum -match '(?i)RESULT:\s*\d+\s+passed,?\s*(\d+)\s+failed') { $fc = [int]$Matches[1] }
  elseif ($sum -match '(?i)TOTAL:.*PASSED:\s*\d+\s*FAILED:\s*(\d+)') { $fc = [int]$Matches[1] }
  # The hackathon checkers count blockers, not failures ("n passed, m blocked").
  # wb-check grew this arm when they were wired into the gate; the re-derivation
  # here must speak the same words, or the same suite reads green to the runner
  # and UNKNOWN to the evidence chain -- two verdicts from one summary.
  elseif ($sum -match '(?i)RESULT:\s*\d+\s+passed,?\s*(\d+)\s+blocked') { $fc = [int]$Matches[1] }
  if ($null -eq $fc) {
    NotVerified "$($s.name) summary" "summary line is unparseable: $sum"
    continue
  }
  $agree = (($fc -eq 0) -and ($s.status -eq "PASS")) -or (($fc -gt 0) -and ($s.status -ne "PASS"))
  Check "$($s.name): summary re-derives to the recorded status" $agree ("summary reports $fc failure(s), state says '$($s.status)'")
}

# reality gets a second, stronger re-derivation: straight from its probe
# artifacts on disk, independent of anything the runner recorded.
$ev = Join-Path $Lab "reality-gate\reality-evidence\known-bad.json"
$ev2 = Join-Path $Lab "reality-gate\reality-evidence\conformant.json"
if ((Test-Path $ev) -and (Test-Path $ev2)) {
  $failCount = 0
  foreach ($f in @($ev, $ev2)) {
    $j = Get-Content $f -Raw | ConvertFrom-Json
    $failCount += @($j.viewports | ForEach-Object { $_.contrast } | Where-Object { $_.verdict -eq "FAIL" }).Count
    $failCount += @($j.viewports | ForEach-Object { $_.breakpoint } | Where-Object { $_.verdict -eq "FAIL" }).Count
  }
  # The known-bad fixture is SUPPOSED to contain failures; what must hold is
  # that the suite's verdict still matches the artifact on disk. Recompute the
  # suite's own logic: bad must have failures, good must have none.
  $badFails = $failCount -gt 0
  $good = Get-Content $ev2 -Raw | ConvertFrom-Json
  $goodFails = @($good.viewports | ForEach-Object { $_.contrast } | Where-Object { $_.verdict -eq "FAIL" }).Count + @($good.viewports | ForEach-Object { $_.breakpoint } | Where-Object { $_.verdict -eq "FAIL" }).Count
  Check "reality: artifacts still match a green verdict" ($badFails -and $goodFails -eq 0) "known-bad must have failures, conformant must have none (good=$goodFails)"
} else {
  NotVerified "reality evidence" "one or both probe artifacts are missing, so its verdict cannot be re-derived"
}

Write-Output ""
Write-Output "=============================================================="
Write-Output " WHAT THIS DOES NOT COVER"
Write-Output "=============================================================="
Write-Output "  - prose claims in a delivery report (only artifacts are re-derived)"
Write-Output "  - suites not listed in wb-check-state.json; they are UNKNOWN, not green"
Write-Output "  - whether a green check was the RIGHT check for the change made"
Write-Output "  - behavioural obedience: a rule present in the floor is still only"
Write-Output "    'present', never proven 'obeyed'"

Write-Output ""
if ($script:fail -gt 0) {
  Write-Output "RESULT: $script:pass passed, $script:fail failed, $script:nv not-verified"
  Write-Output "The recorded green claim does NOT describe the current state."
  exit 1
} elseif ($script:nv -gt 0) {
  Write-Output "RESULT: $script:pass passed, $script:fail failed, $script:nv not-verified"
  Write-Output "PARTIALLY VERIFIED -- see the NOTVERIFIED lines. Not a full pass."
  exit 0
} else {
  Write-Output "RESULT: $script:pass passed, $script:fail failed, $script:nv not-verified"
  Write-Output "The recorded green claim is consistent with what is on disk right now."
  exit 0
}