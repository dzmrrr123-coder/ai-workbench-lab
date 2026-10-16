# verify-outcome.ps1 -- regression for the Outcome Engineering overlay (LAB)
#
# ASCII only (PS 5.1 reads BOM-less files as ANSI).
# Two sections: REGRESSION (must pass) and PROMOTION-PENDING (informational,
# reported separately so a pending promotion is never read as a green pass).
#
# Counterweight by design: R20-R23 fail if the new rules make the agent timid
# or if the floor grows. A hardening pass that buys honesty with autonomy is a
# failed pass.

$ErrorActionPreference = "Stop"
$Lab    = $PSScriptRoot
$Global = Join-Path $env:USERPROFILE ".config\opencode"
$Overlay = Join-Path $Lab "OUTCOME-ENGINEERING.md"
$GapMap = Join-Path $Lab "CAPABILITY-GAP-MAP.md"

$script:pass = 0
$script:fail = 0
$script:resolved = 0
$script:pending = 0
$script:failMsgs = @()

function Check($name, $cond, $detail) {
  if ($cond) { $script:pass++; Write-Output "PASS  $name" }
  else { $script:fail++; $script:failMsgs += "$name :: $detail"; Write-Output "FAIL  $name  $detail" }
}
function Resolved($name, $cond, $why) {
  # Resolved and pending are different states and were being merged into one
  # "promotion-pending" label. The summary then read "4 promotion-pending" while
  # all four conditions were met -- implying four unfinished items when there
  # were none. A counter that overstates outstanding work is as misleading as a
  # green suite that proves nothing.
  if ($cond) { $script:resolved++; Write-Output "DONE  $name  -- $why" }
  else { $script:pending++; Write-Output "OPEN  $name  -- NOT DONE: $why" }
}

Write-Output "=== verify-outcome.ps1 ==="

if (-not (Test-Path -LiteralPath $Overlay)) { Write-Output "FAIL  overlay missing"; exit 1 }
if (-not (Test-Path -LiteralPath $GapMap))  { Write-Output "FAIL  gap map missing";  exit 1 }

# Read the LAB markdown as UTF-8 explicitly: PS 5.1 otherwise reads these
# BOM-less files as ANSI and mangles the middle-dot in the tally (test defect
# found 2026-10-02, fixed by reading correctly rather than loosening the regex).
$o = Get-Content -LiteralPath $Overlay -Encoding UTF8 -Raw
$g = Get-Content -LiteralPath $GapMap  -Encoding UTF8 -Raw
$a = Get-Content -LiteralPath (Join-Path $Global "AGENTS.md") -Raw
$orch = Get-Content -LiteralPath (Join-Path $Global "agents\orchestrator.md") -Raw
$agentsDir = Join-Path $Global "agents"


Write-Output "--- G1 observe-after-act ---"
Check "G1 loop stages present" (($o -match 'PLAN') -and ($o -match 'ACT') -and ($o -match 'OBSERVE')) "overlay must name the loop"
Check "G1 defines observeAfterAct" ($o -match 'observeAfterAct') "field name must be pinned"
Check "G1 binds to existing modality" ($o -match 'modality') "must extend modality, not add an engine"
Check "G1 states the two claims differ" ($o -match 'only[\s\S]{0,40}second needs a check') "I edited it vs it now does X"
Check "G1 creates no new claim state" ($o -notmatch 'new claim state|adds a state') "must not expand the ladder"
Check "G1 keeps diff-read valid for docs" ($o -match 'docs-wording') "NOT_APPLICABLE branch must exist"


Write-Output "--- G2 outcome scoreboard ---"
Check "G2 block present" ($o -match 'OUTCOME:') "scoreboard shape must be pinned"
Check "G2 forbids count-progress" ($o -match 'Never count') "activity must be banned as progress"
Check "G2 inherits the claim ladder" ($o -match 'inherits') "counts are claims"
Check "G2 does not replace the claim-keyed report" ($o -match 'never instead of it') "must be additive"


Write-Output "--- G3 scope governor ---"
Check "G3 three classes present" (($o -match 'IN-SCOPE') -and ($o -match 'ADJACENT') -and ($o -match 'OUT-OF-SCOPE')) "all three classes"
Check "G3 expansion gates to human" ($o -match 'HUMAN REQUIRED') "expansion is not silent"
Check "G3 keeps the common case silent" ($o -match 'stays silent') "must not add a question per task"
Check "G3 requires naming what was skipped" ($o -match 'did \*not\* do') "declined work is reported"


Write-Output "--- G4 experiments (new concept, gated) ---"
Check "G4 five states present" (($o -match 'MAIN') -and ($o -match 'EXPERIMENT') -and ($o -match 'CANDIDATE') -and ($o -match 'MERGED') -and ($o -match 'REJECTED')) "all five states"
Check "G4 forbids commit machinery" ($o -match 'not a commit') "section 13 must stay intact"
Check "G4 limits to one live experiment" ($o -match 'one live experiment') "merge problems are out of scope"
Check "G4 is not in the first promotion" ($o -match 'Not part of the first promotion') "must be sequenced last"


Write-Output "--- anti-scope: no architectural sprawl ---"
$newSubsystem = @("contract-engine","mission-runtime","reality-engine","drift-engine","context-os","outcome-engine.ps1")
$leaked = @()
foreach ($n in $newSubsystem) {
  if (Test-Path -LiteralPath (Join-Path $Global $n)) { $leaked += $n }
}
Check "no new global subsystem directory" ($leaked.Count -eq 0) ("leaked: " + ($leaked -join ","))
$agentFiles = @(Get-ChildItem -LiteralPath $agentsDir -Filter *.md | Select-Object -ExpandProperty Name)
# RE-BASELINE 2026-10-16 (human decision, this session): four specialist agents
# were added 2026-10-13 (debugger, designer, skill-router, visual-qa). 7 -> 11.
Check "still exactly 11 agents" ($agentFiles.Count -eq 11) ("found " + $agentFiles.Count + ": " + ($agentFiles -join ","))
$skillDirs = @(Get-ChildItem -LiteralPath (Join-Path $Global "skills") -Directory | Select-Object -ExpandProperty Name)
# 63 = 51 (recorded inventory) + 11 installed but never listed + image-sourcing
# (2026-10-09, human decision in conversation).
# Re-baselined 63 -> 70 on 2026-10-11: seven further skills were added to the
# global set that morning (chaos-engineering, contract-testing,
# event-driven-architecture, feature-flags, monorepo-management, observability,
# visual-regression-testing). Still an exact tripwire: 72 fails.
# RE-BASELINE 2026-10-16 (human decision, this session): 70 -> 71 for figma,
# installed 2026-10-13 with the designer agent and the Figma write path.
$ApprovedSkillCount = 71
Check "still exactly $ApprovedSkillCount skills" ($skillDirs.Count -eq $ApprovedSkillCount) ("found " + $skillDirs.Count)
Check "overlay declines duplicate subsystems" ($o -match 'declined on the evidence') "extend-not-rebuild must be explicit"
Check "gap map counts E/P/G/R" ($g -match 'Count:\s*18 E . 11 P . 2 G . 1 R') "the tally must stay honest"


Write-Output "--- posture: frozen decisions preserved ---"
$jsonc = Get-Content -LiteralPath (Join-Path $Global "opencode.jsonc") -Raw
Check "allow-all posture preserved" ($jsonc -match '"permission"\s*:\s*"allow"') "human decision 2026-09-29 must not change"
# Telemetry: N1 is "no telemetry", so the PROTECTING directive must be present
# and no enabling directive may exist. A previous version of this check banned
# the bare word "telemetry", which also banned the protection -- inverted
# polarity, found and fixed 2026-10-02.
Check "telemetry stays disabled in config" ($jsonc -match '"DISABLE_TELEMETRY"\s*:\s*"true"') "N1 protection must survive"
Check "no telemetry enabling directive" ($jsonc -notmatch '"DISABLE_TELEMETRY"\s*:\s*"false"') "must not be turned on"
Check "share stays disabled" ($jsonc -match '"share"\s*:\s*"disabled"') "local-first posture"
Check "subagent_depth still 1" ($jsonc -match '"subagent_depth"\s*:\s*1') "no recursive specialists"
$cap = Get-Content -LiteralPath (Join-Path $Global "capability-graph.json") -Raw
Check "capability registry self-declares staleness" ($cap -match '_stalenessRule') "the cache-not-oracle rule must survive"


Write-Output "--- R1: the live regression is documented, not hidden ---"
$verifyPs1 = Join-Path (Split-Path -Parent $Lab) "verify.ps1"
$v = Get-Content -LiteralPath $verifyPs1 -Raw
Check "bloat guard still present in verify.ps1" ($v -match '675') "the guard must not be deleted to go green"
Check "gap map names the failing check" ($g -match 'conductor stays bounded') "exact failing check recorded"
Check "gap map records 442/1" ($g -match '442 passed, 1 failed') "observed result must be quoted"
Check "gap map records release shipped it" ($g -match 'byte-identical to shipped v1\.4\.0') "release impact recorded"
Check "gap map records verify.ps1 absent from release suites" ($g -match 'not one of them') "the mechanism must be named"


Write-Output "--- R1 mechanism: the release gate must run the suite holding the guard ---"
$nowLines = (Get-Content -LiteralPath (Join-Path $Global "AGENTS.md")).Count
$gate = Join-Path $Lab "RELEASE-GATE.md"
Check "release gate document exists" (Test-Path -LiteralPath $gate) "a guard no release runs is a decoration"
if (Test-Path -LiteralPath $gate) {
  $gt = Get-Content -LiteralPath $gate -Encoding UTF8 -Raw
  Check "release gate names verify.ps1 as mandatory" ($gt -match 'verify\.ps1') "the suite holding the bloat guard"
  Check "release gate forbids suite-omission by selection" ($gt -match 'misrepresentation by selection') "the R1 mechanism"
  Check "release gate forbids mutating an immutable release" ($gt -match 'immutable release') "v1.4.0 stays frozen"
  Check "release gate requires re-baseline to be documented" ($gt -match 'documented, human-approved') "bounded precedent"
}
# The guard must be capable of failing and must not have been inflated: the
# bound is read back out of verify.ps1's own source and must equal the
# compressed floor and stay under the ceiling. A bound of -1 (unparseable) or
# one inflated to a meaningless number fails here.
$boundMatch = [regex]::Match($v, 'conductor stays bounded \(<= (\d+) lines\)')
$bound = if ($boundMatch.Success) { [int]$boundMatch.Groups[1].Value } else { -1 }
Check "bloat bound parsed from verify.ps1" ($bound -gt 0) "could not read the bound"
Check "bloat bound keeps >= 20 lines headroom over the floor" (($bound - $nowLines) -ge 20) "bound $bound - floor $nowLines = $($bound - $nowLines) (D2 human decision 2026-10-02: a bound equal to the floor can never fail)"


Write-Output "--- R20 COUNTERWEIGHT: growth is compression-first and human-bounded ---"
$pre = Get-Content -LiteralPath (Join-Path $Lab "BASELINE-PRE.txt")
$preLines = [int](($pre | Where-Object { $_ -like 'AGENTS_LINES*' }) -split ' ')[1]
# Measure the TRUTH section specifically, not the whole file. An earlier version
# of these checks asserted the file never grows, which was correct only while
# this phase was LAB-only; once G1-G3 were promoted by human decision it became
# a check that forbade the very thing that had been approved. Fixed 2026-10-02.
$aL = Get-Content -LiteralPath (Join-Path $Global "AGENTS.md")
$i70 = ($aL | Select-String '^### 7\.0').LineNumber
$i72 = ($aL | Select-String '^### 7\.2').LineNumber
$i8  = ($aL | Select-String '^## 8\.').LineNumber
$truthNow = $i8 - $i70
Check "truth section shrank vs session baseline" ($truthNow -lt 113) "baseline 113 -> $truthNow"
# The compression step recovered 113 -> ~104 on its own; G1 then added its
# observe-after-act bullet inside the same block, so the net is 110. Asserting a
# hard "<=99" here would encode a stale intermediate measurement and fail for a
# reason that has nothing to do with drift. What matters is that the block is
# SMALLER than baseline even after absorbing a new rule.
Check "compression survived adding G1 (net still below baseline)" ($truthNow -le 112) "expected <=112, got $truthNow"
# D4 re-record (human disposition A, 2026-10-04): the floor grew 812 -> 849
# in the session that imported 19 skills; the human accepted that growth and
# raised the bound to 900, so the snapshot guard re-anchors at 849 (the same
# hardcode pattern D2 used for 834, and BASELINE-PRE.txt stays untouched as
# the pre-D2 history anchor). Growth beyond 849 fails here and forces
# another explicit decision.
Check "floor within the D4 snapshot (849 accepted 2026-10-04)" ($nowLines -le 849) "$preLines -> $nowLines (D4: accepted 849, bound 900)"
Check "floor stays under the ceiling" ($nowLines -le 900) "$nowLines vs 900"
Check "orchestrator.md unchanged (no second orchestrator)" ((Get-Content -LiteralPath (Join-Path $agentsDir "orchestrator.md")).Count -eq 496) "must stay 496"


Write-Output "--- R21 COUNTERWEIGHT: autonomy anchors survive ---"
# These three anchors live in the ORCHESTRATOR prompt, not the floor; a first
# version of this check read AGENTS.md and reported them missing. They are
# present (orchestrator.md L271 / L282 / L312). Test defect, fixed 2026-10-02.
Check "question budget still 0" ($orch -match 'Question budget defaults to 0') "autonomy anchor (orchestrator)"
Check "low-risk reversible stays autonomous" ($a -match 'low\s+risk\s+reversible\s+work\s+stays\s+autonomous|Low-risk\s+reversible\s+work\s+stays\s+autonomous') "must not be softened"
Check "AI RECOMMENDED still proceeds" ($orch -match 'RECOMMEND \+ PROCEED') "recommendation must not become a question"
Check "execute-don't-instruct still present" ($orch -match 'never convert executable work into instructions') "autonomy anchor (orchestrator)"
Check "autonomy is not gated behind a human vote" ($a -notmatch 'ask the human before every implementation') "no approval theater"


Write-Output "--- PROMOTION-PENDING (not counted as pass) ---"
Resolved "blender registry entry corrected from UNAVAILABLE" ($cap -notmatch '"name":\s*"blender",\s*"category":\s*"3D",\s*"availability":\s*"UNAVAILABLE"') "live probe 2026-10-02: Blender 5.2.2 LTS, protocol 13 -- entry was false"
Resolved "blender telemetry_consent resolved" ($cap -match 'telemetry consent must be OFF per N1') "consent flipped true at the addon, set OFF 2026-10-02 per human decision; minimal anonymous usage counts remain and cannot be disabled from here -- residual against N1"
Resolved "R1 floor budget resolved" (($nowLines -lt $bound) -and (($bound - $nowLines) -ge 20)) "RESOLVED 2026-10-02: floor compressed 812 -> 803, then promoted G1-G3 to 834 per human decision; D2 same day then compressed 834 -> 829 (whitespace only) and raised the bound to 850 so the guard carries 20 lines of required headroom instead of sitting equal to the floor"
Resolved "G4 promoted" ($a -match '\*\*Experiments\.') "PROMOTED 2026-10-02 after experiment-drill.ps1 passed 13/13 live (MAIN never written in place, REJECTED byte-identical restore, no VCS machinery)"

# ---------------------------------------------------------------------------
# PROMOTED GLOBAL DOCTRINE (2026-10-02, human-approved).
# These read AGENTS.md itself, so they FAIL if the promoted rule is deleted or
# paraphrased into meaninglessness -- that is the deletion alarm.

Write-Output "--- P1 PROMOTED TO GLOBAL: G1/G2/G3 are in the always-loaded floor ---"
Check "G1 observe-after-act is in the floor" ($a -match 'Observe\s+after\s+act') "rule absent from AGENTS.md"
Check "G1 names both claims as different" ($a -match 'it\s+now\s+does\s+X') "I edited it vs it now does X"
Check "G1 ties to an existing modality" ($a -match 'run.{0,3}or.{0,3}render.\s+modality|render.\s+modality') "must extend modality, not add an engine"
Check "G1 makes unused capability UNVERIFIED" ($a -match 'UNVERIFIED`\s+by\s*\r?\n?omission') "available-but-unused is still a gap"
Check "G2 outcome status is in the floor" ($a -match 'Outcome\s+status') "scoreboard shape absent"
Check "G2 forbids count-progress" ($a -match 'activity,\s+not\s+outcome') "must ban activity as progress"
Check "G2 is additive, never a replacement" ($a -match 'never\s*\r?\n?instead of it') "claim-keyed report still owns the delivery"
Check "G3 scope governor is in the floor" ($a -match 'Scope\s+governor') "no scope classification"
Check "G3 has all three classes" (($a -match 'IN-SCOPE') -and ($a -match 'ADJACENT') -and ($a -match 'OUT-OF-SCOPE')) "all three"
Check "G3 gates expansion to a bounded human decision" ($a -match 'bounded\s*\r?\n?`HUMAN REQUIRED` decision') "expansion is not silent"
Check "G3 keeps the common case silent" ($a -match 'only\s*\r?\n?expansion triggers a question') "must not add a question per task"
Check "G3 requires naming declined work" ($a -match 'deliberately\s*\r?\n?did \*not\* do') "declined work is reported"
# The promoted rules must not have cost autonomy: the anchors are unchanged.
Check "promotion did not soften the autonomy tier" ($a -match 'Low-risk\s*\r?\n?reversible work stays autonomous') "the key anchor survived"
# The claim is "no subsystem was added": both counts still match the declared
# baseline (11 agents / 71 skills as of the 2026-10-16 re-baseline).
Check "promotion did not add a subsystem" ($agentFiles.Count -eq 11 -and $skillDirs.Count -eq $ApprovedSkillCount) "still 11 agents / $ApprovedSkillCount skills"


Write-Output "--- P2 PROMOTED TO GLOBAL: G4 experiments, live-drill verified ---"
Check "G4 experiments rule is in the floor" ($a -match '\*\*Experiments\.') "rule absent from AGENTS.md"
Check "G4 covers the user's actual phrases" (($a -match 'coba\s+cara\s+lain') -and ($a -match 'balik')) "match the way people ask"
Check "G4 forbids commit machinery" ($a -match 'snapshot, not a\s*\r?\n?commit') "section 13 must stay intact"
Check "G4 keeps checkpoints outside the project" ($a -match 'store\s+it\s+outside\s+the\s+project\s+tree') "a checkpoint inside pollutes the project"
Check "G4 allows only one live experiment" ($a -match 'one\s+experiment\s+may\s+be\s*\r?\n?live') "two open branches is a merge problem nobody asked for"
Check "G4 forbids a dangling outcome" ($a -match 'dangling\s+state') "must end in a visible decision"
Check "G4 requires a user-visible decision" ($a -match 'merged,\s+rejected') "merged / rejected / candidate"
# The drill is what earned this promotion; its absence would mean the rule was
# promoted on structure alone, which is exactly the failure E1 warns about.
$drill = Join-Path $Lab "experiment-drill.ps1"
$drillEv = Join-Path $Lab "experiment-drill-evidence.txt"
Check "G4 live drill exists" (Test-Path -LiteralPath $drill) "structural checks alone cannot promote G4"
if (Test-Path -LiteralPath $drillEv) {
  $dEv = Get-Content -LiteralPath $drillEv
  Check "G4 live drill was green when promoted" ($dEv -notmatch '^FAIL') "drill evidence contains a failure"
  Check "G4 drill covered MAIN never written in place" (($dEv | Where-Object { $_ -match 'D3 MAIN byte-identical' }).Count -eq 1) "D3 missing"
  Check "G4 drill covered a verifiable revert" (($dEv | Where-Object { $_ -match 'D4 REJECTED' }).Count -eq 1) "D4 missing"
  Check "G4 drill proved no VCS machinery" (($dEv | Where-Object { $_ -match 'D7 no .git' }).Count -eq 1) "D7 missing"
} else {
  Check "G4 live drill evidence exists" $false "no evidence file"
}


Write-Output "RESULT: $script:pass passed, $script:fail failed, $script:resolved resolved, $script:pending pending"
if ($script:fail -gt 0) {
  Write-Output ""
  Write-Output "FAILURES:"
  foreach ($m in $script:failMsgs) { Write-Output "  - $m" }
  exit 1
}
exit 0
