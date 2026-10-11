# verify-solution-mvp.ps1 - is the solution earned, the MVP small enough to finish, and every
# feature traceable back to a problem?
#
# Run: powershell -ExecutionPolicy Bypass -File verify-solution-mvp.ps1 [-Solution <file>] [-Brief <file>] [-Ledger <file>]
#
# WHY THIS IS THE STEP THAT PREVENTS THE FAILURE
#
# Solution & Innovation carries 30% of the score, which is the largest single
# weight. But the common way teams lose it is not a weak idea -- it is a strong
# idea inflated until it cannot be finished, demoed or defended. So this does
# not grade creativity. It asks three structural questions:
#
#   1. Is the solution traceable to a stated problem, or invented on the way in?
#   2. Is the MVP the smallest thing that PROVES the solution, or everything?
#   3. Is each technology there because something needs it, or because it looks good?
#
# And the one no judgement call: every feature must name the problem it serves.
# A feature that cannot is not a feature yet -- it is a candidate for deletion.

$ErrorActionPreference = "Continue"
$Lab = Split-Path -Parent $MyInvocation.MyCommand.Path
$S = ""; $B = ""; $L = ""
foreach ($a in $args) {
  if ($a -like "--Solution=*") { $S = $a.Substring(11) }
  if ($a -like "--Brief=*")    { $B = $a.Substring(9) }
  if ($a -like "--Ledger=*")   { $L = $a.Substring(9) }
}
if (-not $S) { $S = Join-Path $Lab "solution.json" }
if (-not $B) { $B = Join-Path $Lab "problem-brief.json" }
if (-not $L) { $L = Join-Path $Lab "ledger.honest.json" }

$script:pass = 0; $script:fail = 0; $script:nv = 0
function Check([string]$n, [bool]$c, [string]$d = "") {
  if ($c) { $script:pass++; Write-Output "PASS  $n" } else { $script:fail++; Write-Output "FAIL  $n  $d" }
}
function NotVerified([string]$n, [string]$r) { $script:nv++; Write-Output "NOTVERIFIED  $n  -- $r" }
function Block([string]$id, [string]$why, [string]$what) {
  $script:fail++; Write-Output ("BLOCK  $id -- " + $what); Write-Output ("       " + $why)
}
function Section([string]$t) { Write-Output ""; Write-Output "== $t ==" }

Section "0. Inputs"
Check "the solution contract exists" (Test-Path $S) "missing: $S"
if (-not (Test-Path $S)) { Write-Output "RESULT: ABORTED"; exit 2 }
$D = (Get-Content $S -Raw) -replace '^\uFEFF','' | ConvertFrom-Json
$brief = $null; $briefPath = Test-Path $B
if ($briefPath) { $brief = (Get-Content $B -Raw) -replace '^\uFEFF','' | ConvertFrom-Json }
$evidenceIds = @()
if (Test-Path $L) { $evidenceIds = @(((Get-Content $L -Raw) -replace '^\uFEFF','' | ConvertFrom-Json).records | ForEach-Object { $_.id }) }
Write-Output ("      solution : " + (Split-Path $S -Leaf))
Write-Output ("      brief    : " + $(if ($briefPath) { (Split-Path $B -Leaf) } else { "(none)" }))
Write-Output ("      ledger   : " + $(if ($evidenceIds.Count) { ($evidenceIds -join ',') } else { "(none)" }))

Section "1. Shape: a Solution Contract, not a pitch"
foreach ($f in @('problem','target_user','core_insight','solution','core_workflow','non_goals','success_criteria','risks','assumptions')) {
  Check "declared: $f" (($null -ne $D.$f) -and (@($D.$f).Count -gt 0)) "missing or empty"
}

# Continuity: the solution must inherit the team's own problem, not a new one.
if ($briefPath -and $D.problem) {
  $bp = ([string]$brief.problem).Trim().ToLower()
  $sp = ([string]$D.problem).Trim().ToLower()
  $shared = @()
  foreach ($w in ($sp -split '\W+')) { if ($w.Length -gt 5 -and $bp -match [regex]::Escape($w)) { $shared += $w } }
  Check "the solution solves the problem the team wrote, not a new one" ($shared.Count -ge 2) ("shared significant words: " + $(if ($shared.Count) { $shared -join ',' } else { "(none)" }))
} else { NotVerified "problem continuity" "no brief to compare against" }

Section "2. Technology test: is it needed, or is it a badge?"
$tech = @($D.technology)
if ($tech.Count -gt 0) {
  $unjustified = @($tech | Where-Object { -not $_.needed_for -or ([string]$_.needed_for).Trim() -eq '' })
  if ($unjustified.Count -gt 0) {
    Block "T1" "A technology nobody can justify is the exact thing 'Problem First, Technology Second' warns about. It still ships as a liability during the demo." ("technologies with no stated need: " + (($unjustified | ForEach-Object { $_.name }) -join ', '))
  } else { Check "T1 every technology names what needs it" $true }
  $aiOnly = @($tech | Where-Object { $_.name -match '(?i)\b(ai|gpt|llm|neural|ml)\b' -and (-not $_.needed_for -or $_.needed_for -match '(?i)ai') })
  if ($aiOnly.Count -gt 0) {
    NotVerified "AI necessity" ("'" + (($aiOnly | ForEach-Object { $_.name }) -join ', ') + "' is justified only by 'AI', which is the circular case. Ask what breaks without it.")
  }
} else { Check "T1 no technology declared, so nothing to justify" $true }

Section "3. MVP compression: is this the smallest thing that proves it?"
$mvp = $D.mvp
$must  = @($mvp.must_have)
$should= @($mvp.should_have)
$could = @($mvp.could_have)
$notnow= @($mvp.not_now)
Write-Output ("      must=" + $must.Count + "  should=" + $should.Count + "  could=" + $could.Count + "  not_now=" + $notnow.Count)
if ($must.Count -eq 0) {
  Block "M1" "An MVP with nothing must-have is a wish list. MVP means minimum viable -- there has to be a minimum." "must_have is empty"
} elseif ($must.Count -gt 4) {
  Block "M2" "More than four must-have features cannot be finished, demoed and defended in a hackathon. Each one you refuse to cut is one that half-works on stage." ("must_have has " + $must.Count + " items: " + (($must | ForEach-Object { $_.name }) -join ', '))
} else {
  Check "M2 must_have is small enough to finish" $true
}
if (@($must).Count -gt 0 -and $notnow.Count -eq 0 -and $could.Count -eq 0) {
  Block "M3" "Nothing is deferred, so nothing was prioritised. A list where everything is 'essential' is a list where nothing was decided." "no could_have or not_now"
} else { Check "M3 work was actually deferred" ($true) }

# A feature sitting in both must and not-now is a contradiction the team has not noticed.
$names = @($must | ForEach-Object { ([string]$_.name).ToLower() })
$clash = @($notnow | Where-Object { $names -contains ([string]$_.name).ToLower() })
if ($clash.Count -gt 0) {
  Block "M4" "The same feature is both essential and deferred. On stage someone will ask, and there is no answer." ("contradiction: " + (($clash | ForEach-Object { $_.name }) -join ', '))
} else { Check "M4 no feature is both must-have and deferred" $true }

Section "4. Problem -> feature trace (the anti-slop spine)"
$feats = @($D.features)
$orphan = @()
foreach ($f in $feats) {
  $why = ([string]$f.why).Trim()
  $ok = $why -ne '' -and ($why -match '(?i)\bE\d+\b' -or $why.Length -ge 40)
  if (-not $ok) { $orphan += $f.name }
}
Check "every feature explains which problem it serves" ($orphan.Count -eq 0) ("orphans: " + ($orphan -join ', '))
$ghost = @()
foreach ($f in $feats) {
  $cited = [regex]::Matches([string]$f.why, '\bE\d+\b') | ForEach-Object { $_.Value }
  foreach ($c in $cited) { if ($evidenceIds.Count -gt 0 -and $evidenceIds -notcontains $c) { $ghost += ($f.name + "->" + $c) } }
}
if ($ghost.Count -gt 0) {
  Block "F1" "A feature is justified by an evidence id that does not exist. At some point someone will open the evidence file and the reason will be missing." ("dangling evidence refs: " + ($ghost -join ', '))
} else { Check "F1 feature justifications point at real evidence" $true }

# The one rule the prompt calls core: build because the user needs it, not
# because the model could make it.
$byAI = @($feats | Where-Object { $_.why -match '(?i)^(ai bisa|karena ai|bisa dibuat oleh ai|ai bisa membuat)' })
if ($byAI.Count -gt 0) {
  Block "F2" "This feature exists because AI could build it. That is capability, not need. The prompt names this as the core rule of the mode." ("features justified by capability: " + (($byAI | ForEach-Object { $_.name }) -join ', '))
} else { Check "F2 no feature is justified by 'AI can build it'" $true }

# Vanity features the prompt explicitly names.
$vanity = @($feats | Where-Object { $_.name -match '(?i)(dashboard|chart|graph|analytics|streak|leaderboard|badge|point|level|confetti|mascot|avatar)' })
if ($vanity.Count -gt 0) {
  $justified = @($vanity | Where-Object { $_.why -and ([string]$_.why).Length -ge 40 -and $_.why -match '(?i)\bE\d+\b' })
  $bare = @($vanity | Where-Object { $justified -notcontains $_ })
  if ($bare.Count -gt 0) {
    Block "V1" "Dashboards, streaks, gamification and analytics are the features hackathon teams add because they look impressive and because the tooling makes them free. Unless one traces to a stated problem, it is decoration on stage." ("unjustified: " + (($bare | ForEach-Object { $_.name }) -join ', '))
  } else { Check "V1 any vanity-sounding feature is traceable to a problem" $true }
} else { Check "V1 no vanity features present" $true }

Section "5. Success criteria must not be invented numbers"
$sc = @($D.success_criteria)
$bad = @($sc | Where-Object { $_.metric -match '\d+\s*%' -and (-not $_.basis) })
if ($bad.Count -gt 0) {
  Block "S1" "A percentage with no basis behind it is the easiest claim for a jury to break, and the easiest to have invented by accident." ("metrics with a number and no basis: " + (($bad | ForEach-Object { $_.metric }) -join ' | '))
} else { Check "S1 no success metric states a number without a basis" $true }
$inferred = @($sc | Where-Object { $_.status -eq 'MEASURED' })
if ($inferred.Count -gt 0) {
  NotVerified "a metric marked MEASURED" ("'" + (($inferred | ForEach-Object { $_.metric }) -join "', '") + "' is labelled MEASURED; nothing here can confirm that")
}

Section "6. Drift: does the solution still answer the recorded problem?"
$txt = Get-Content $S -Raw
$goals = @($D.non_goals | ForEach-Object { ([string]$_).ToLower() })
$bleed = @($must | Where-Object { $g = ([string]$_.name).ToLower(); @($goals | Where-Object { $_ -match [regex]::Escape($g) -or $g -match [regex]::Escape($_) }).Count -gt 0 })
if ($bleed.Count -gt 0) {
  Block "D1" "The must-have list has re-entered something the team wrote down as excluded. This is how a hackathon becomes a different project two days before the demo." ("must-have inside non-goals: " + (($bleed | ForEach-Object { $_.name }) -join ', '))
} else { Check "D1 must_have has not re-entered non_goals" $true }

Write-Output ""
Write-Output "=============================================================="
Write-Output " WHAT THIS DOES NOT COVER"
Write-Output "=============================================================="
Write-Output "  - whether the solution is INNOVATIVE; it checks structure, not novelty"
Write-Output "  - whether the core insight is correct; only that it is stated"
Write-Output "  - whether the MVP would actually work when built"
Write-Output "  - official competition rules: the SIFest guidebook was unavailable"
Write-Output ""
if ($script:fail -gt 0) { Write-Output "RESULT: $script:pass passed, $script:fail BLOCKED, $script:nv noted"; exit 1 }
Write-Output "RESULT: $script:pass passed, 0 blocked, $script:nv noted"; exit 0