# verify-problem-brief.ps1 - is this problem specific, evidence-backed, and not overclaimed?
#
# Run: powershell -ExecutionPolicy Bypass -File verify-problem-brief.ps1 [-Brief <file>] [-Ledger <file>]
#
# A hackathon loses on problems far more often than on code, and the two ways it
# happens are both preventable by a machine:
#   1. the problem is too broad to build for, so the MVP becomes a wish list
#   2. the problem is described as "validated" when the evidence does not say so
#
# The second is the dangerous one. A jury asks "how do you know?" and a team
# whose brief overclaimed has to either lie again or collapse on stage.
#
# So this checks three things and refuses to let a brief outearn its evidence:
#   shape      - the brief declares the parts of a problem
#   traceability- every load-bearing claim points at an evidence id
#   restraint  - the words used match what the ledger actually supports

$ErrorActionPreference = "Continue"
$Lab = Split-Path -Parent $MyInvocation.MyCommand.Path
$Contract = Join-Path $Lab "evidence-contract.json"

$BriefPath = ""
$LedgerPath = ""
foreach ($a in $args) {
  if ($a -like "--Brief=*")  { $BriefPath  = $a.Substring(8) }
  if ($a -like "--Ledger=*") { $LedgerPath = $a.Substring(9) }
}
if (-not $BriefPath)  { $BriefPath  = Join-Path $Lab "problem-brief.json" }
if (-not $LedgerPath) { $LedgerPath = Join-Path $Lab "ledger.honest.json" }

$script:pass = 0; $script:fail = 0; $script:nv = 0
function Check([string]$n, [bool]$c, [string]$d = "") {
  if ($c) { $script:pass++; Write-Output "PASS  $n" } else { $script:fail++; Write-Output "FAIL  $n  $d" }
}
function NotVerified([string]$n, [string]$r) { $script:nv++; Write-Output "NOTVERIFIED  $n  -- $r" }
function Block([string]$id, [string]$why, [string]$what) {
  $script:fail++; Write-Output ("BLOCK  $id  " + $what); Write-Output ("       " + $why)
}
function Section([string]$t) { Write-Output ""; Write-Output "== $t ==" }

# --- generic phrasing that signals a problem nobody has pinned down yet -------
$VAGUE_USER   = @('^users?$', '^pengguna( umum)?$', '^students?$', '^siswa$', '^orang$', '^masyarakat$', '^umum$', '^everyone$', '^people$')
$VAGUE_PROB   = @('belajar lebih baik', 'lebih efisien', 'lebih(''--)?modern', 'lebih(''--)?baik', 'membantu siswa', 'memperbaiki pembelajaran', '^.?$')

function LooksVague([string]$s) {
  if (-not $s) { return $true }
  $t = $s.Trim().ToLower()
  foreach ($p in $VAGUE_PROB) { if ($t -match $p) { return $true } }
  return $false
}

Section "0. Inputs"
Check "the problem brief exists" (Test-Path $BriefPath) "missing: $BriefPath"
if (-not (Test-Path $BriefPath)) { Write-Output "RESULT: ABORTED"; exit 2 }
$B = (Get-Content $BriefPath -Raw) -replace '^\uFEFF','' | ConvertFrom-Json
Write-Output ("      brief  : " + (Split-Path $BriefPath -Leaf))

$ledgerOk = $false
$directIds = @(); $surveyN = 0; $contradicted = @()
if (Test-Path $LedgerPath) {
  $L = (Get-Content $LedgerPath -Raw) -replace '^\uFEFF','' | ConvertFrom-Json
  $recs = @($L.records)
  $ledgerOk = $true
  $directIds = @($recs | Where-Object { $_.strength -eq 'DIRECT' -and $_.provenance -ne 'AI-INFERRED' } | ForEach-Object { $_.id })
  $surveyN = @($recs | Where-Object { $_.sample -and $_.sample.n } | ForEach-Object { [int]$_.sample.n } | Measure-Object -Sum).Sum
  if ($null -eq $surveyN) { $surveyN = 0 }
  $contradicted = @($recs | Where-Object { $_.status -eq 'CONTRADICTED' } | ForEach-Object { $_.id })
  Write-Output ("      ledger : " + (Split-Path $LedgerPath -Leaf) + "  DIRECT=" + $directIds.Count + "  n=" + $surveyN + "  contradicted=" + $contradicted.Count)
} else {
  NotVerified "the evidence ledger" "no ledger at $LedgerPath -- no claim can be traced"
}

Section "1. Shape: is it a problem, or a wish?"
Check "the brief states a problem" (-not [string]::IsNullOrWhiteSpace([string]$B.problem)) "problem is empty"
if (LooksVague $B.problem) {
  Block "P1" "A problem statement that would fit any product in any competition cannot be built for, because nothing about it says what to build." ("problem reads as a wish: '" + $B.problem + "'")
} else { Check "P1 the problem is specific enough to build against" $true }

Check "an affected user is named" (-not [string]::IsNullOrWhiteSpace([string]$B.affected_user)) "affected_user is empty"
if ($B.affected_user -and $VAGUE_USER -contains $B.affected_user.Trim().ToLower()) {
  Block "P2" "'users' with no qualifier is not a person. A brief that cannot name WHO loses its ability to say what is out of scope." ("affected_user is the generic '" + $B.affected_user + "'")
} else { Check "P2 the affected user is specific" $true }

foreach ($f in @('context','observed_symptoms','possible_root_causes','impact','current_workaround','unknowns','assumptions')) {
  $has = ($null -ne $B.$f) -and ("" -ne [string]$B.$f)
  Check "declared: $f" $has "missing or empty"
}
Check "evidence_status is declared" (-not [string]::IsNullOrWhiteSpace([string]$B.evidence_status)) "missing -- the brief must say how strong its own evidence is"

Section "2. Narrow enough to finish: what is deliberately excluded?"
Check "non_goals are declared" (@($B.non_goals).Count -ge 2) ("found " + @($B.non_goals).Count + "; a brief with no non-goals becomes a wish list by default")
$symptoms = @($B.observed_symptoms)
Check "at least two concrete symptoms are listed" ($symptoms.Count -ge 2) "a single symptom is usually an anecdote, not a pattern"

Section "3. Traceability: does the claim point at evidence?"
$refs = @()
foreach ($p in @('problem','observed_symptoms','possible_root_causes','impact','current_workaround')) {
  $v = [string]$B.$p
  $refs += [regex]::Matches($v, '\bE\d+\b') | ForEach-Object { $_.Value }
}
$refs = @($refs | Sort-Object -Unique)
if ($ledgerOk -and $directIds.Count -gt 0) {
  $known = @($refs | Where-Object { $directIds -contains $_ })
  Check "the brief cites evidence ids that exist in the ledger" ($known.Count -ge 1) ("cited: " + ($(if ($refs.Count) { $refs -join ',' } else { "(none)" })) + "; ledger has: " + ($directIds -join ','))
  $ghost = @($refs | Where-Object { $directIds -notcontains $_ })
  if ($ghost.Count -gt 0) { NotVerified "some cited ids are not DIRECT records" ("ids: " + ($ghost -join ', ') + " -- verify they really back the claim") }
} else {
  NotVerified "claims traceable to evidence" "no ledger, so nothing can be traced"
}

Section "4. Restraint: do the words match the evidence?"
# This is the check that stops a brief outrunning its own ledger.
$claim = ([string]$B.evidence_status).Trim().ToUpper()
$hasDirect = ($directIds.Count -gt 0)
$hasSurvey = ($surveyN -gt 0)
$anyBlock  = @($recs | Where-Object { $_.strength -eq 'ASSUMPTION' }).Count

if ($claim -match 'VALIDATED') {
  if (-not ($hasDirect -and $hasSurvey -and $contradicted.Count -eq 0)) {
    Block "R1" "The word VALIDATED is the one claim a jury tests hardest. With the current ledger it is not earned: DIRECT=" + $directIds.Count + " surveyed=" + $hasSurvey + " contradictions=" + $contradicted.Count ("brief says evidence_status='$($B.evidence_status)'")
  } else {
    Check "R1 'validated' is earned by the ledger" $true
  }
} elseif ($claim -match 'OBSERVED|HYPOTHES') {
  Check "R1 the brief claims only what it can support" $true ("evidence_status='" + $B.evidence_status + "'")
} else {
  NotVerified "evidence_status meaning" ("'" + $B.evidence_status + "' matches no known level -- does it mean what the team thinks it means?")
}

if ($contradicted.Count -gt 0) {
  $txt = Get-Content $BriefPath -Raw
  $shown = @($contradicted | Where-Object { $txt -match $_ }).Count -eq $contradicted.Count
  if (-not $shown) {
    Block "R2" "Evidence marked CONTRADICTED exists (" + ($contradicted -join ', ') + ") but the brief does not mention it. Quietly dropping inconvenient evidence is dishonest, not illegal." "contradiction not shown in the brief"
  } else { Check "R2 contradictions are shown, not hidden" $true }
}

# A brief that presents assumptions in the same voice as findings is the subtle
# failure: nothing is false, everything is just flattened.
if ($anyBlock -gt 0 -and -not ([string]$B.assumptions)) {
  Check "assumptions are held separate from findings" $false "the ledger carries assumptions and the brief declares none"
} else { Check "assumptions are held separate from findings" $true }

Section "5. Pressure test: was the problem attacked before it was agreed?"
# The brief must show the team argued with itself. A brief with no recorded
# objection is a brief that was never tested.
$pt = @($B.pressure_test)
if ($pt.Count -ge 3) {
  Check "the brief records at least three pressure questions" $true
  $answered = @($pt | Where-Object { $_.answer -and ([string]$_.answer).Trim() -ne '' })
  Check "at least one objection is answered, not just listed" ($answered.Count -ge 1) ("$($pt.Count) listed, $($answered.Count) answered")
  $openQ = @($pt | Where-Object { $_.answer -match '(?i)^(unknown|belum tahu|open|todo|n/a)' })
  if ($openQ.Count -gt 0) { Write-Output ("      " + $openQ.Count + " pressure question(s) honestly still OPEN -- that is a finding, not a failure") ; $script:nv++ }
} else {
  Block "P3" "Nobody pressure-tested this problem. The prompt for a hackathon problem is 'is this real', not 'what should we build'." ("pressure_test has " + $pt.Count + " entries; expected at least 3")
}

Write-Output ""
Write-Output "=============================================================="
Write-Output " WHAT THIS DOES NOT COVER"
Write-Output "=============================================================="
Write-Output "  - whether the problem is actually important to those people"
Write-Output "  - whether the stated root causes are the real ones"
Write-Output "  - whether the team talked to anybody; only that they recorded it"
Write-Output "  - competition rules: the SIFest guidebook was not available, so no"
Write-Output "    rule here is verified against the official document"
Write-Output ""
if ($script:fail -gt 0) {
  Write-Output "RESULT: $script:pass passed, $script:fail BLOCKED, $script:nv noted"
  exit 1
} else {
  Write-Output "RESULT: $script:pass passed, 0 blocked, $script:nv noted"
  exit 0
}