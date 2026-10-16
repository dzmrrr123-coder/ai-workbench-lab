# verify-truthfulness.ps1
# Structural regression net for the Workbench truthfulness layer.
#
# HONEST SCOPE: this file checks that the doctrine CONTAINS the bindings that
# make a hallucination detectable. It is NOT the semantic defense - the prose
# rules in AGENTS.md are. A green run here means no one has silently deleted a
# rule; it does not prove the model obeys it. The scenario matrix supplies the
# semantic target; this file supplies the regression alarm.
#
# It also carries the counterweight checks (TIMID scenarios): a truthfulness
# layer that makes the agent refuse or ask instead of execute is a FAILURE of
# this work, not a win. If autonomy language disappears, this suite goes red.
#
# ASCII only. PowerShell 5.1.

$ErrorActionPreference = "Stop"
$G = 'C:\Users\DELLLA~1\.config\opencode'
$Lab = Split-Path -Parent $PSScriptRoot

$pass = 0; $fail = 0; $warn = 0
$failures = New-Object System.Collections.Generic.List[string]

function Check {
  param([string]$Name, [bool]$Ok, [string]$Note = "")
  if ($Ok) { Write-Host ("  PASS " + $Name); $script:pass++ }
  else { Write-Host ("  FAIL " + $Name + $(if ($Note) { "  ::  " + $Note })); $script:fail++; $script:failures.Add($Name + $(if ($Note) { " :: " + $Note })) }
}
function Warn { param([string]$Name, [string]$Note = "")
  Write-Host ("  WARN " + $Name + $(if ($Note) { "  ::  " + $Note })); $script:warn++
}
function Read-G { param([string]$Rel)
  $p = Join-Path $G $Rel
  if (-not (Test-Path -LiteralPath $p)) { return "" }
  return [IO.File]::ReadAllText($p)
}

Write-Host "=== T1 claim-state ladder lives in the ALWAYS-LOADED floor ==="
# The single most important structural fact. The four labels FACT/ASSUMPTION/
# RECOMMENDATION/UNKNOWN previously existed ONLY in the orchestrator prompt, a
# character file, and a UI checklist - so a session routed to `general`
# (mode: all, can be primary) had no honesty vocabulary at all.
$agents = Read-G "AGENTS.md"
$STATES = @('OBSERVED','INFERRED','ASSUMED','RECOMMENDED','EXECUTED','VERIFIED','UNVERIFIED','CONTRADICTED','UNKNOWN')
foreach ($s in $STATES) {
  Check "T1 AGENTS.md defines the state $s" ($agents -match [regex]::Escape($s))
}
Check "T1 AGENTS.md presents the ladder as a table or defined list" ($agents -match 'Claim\s+state')

Write-Host ""
Write-Host "=== T2 non-collapse rules (one state may not become another) ==="
$PAIRS = @(
  @('INFERRED is not OBSERVED',        'INFERRED\s+is\s+not\s+OBSERVED'),
  @('EXECUTED is not VERIFIED',        'EXECUTED\s+is\s+not\s+VERIFIED'),
  @('RECOMMENDED is not SELECTED',     'RECOMMENDED\s+is\s+not\s+SELECTED'),
  @('ATTEMPTED is not SUCCEEDED',      'ATTEMPTED\s+is\s+not\s+SUCCEEDED'),
  @('a named file is not an existing file', 'not\s+a\s+file\s+that\s+exists'),
  @('expected result is not actual result',  'not\s+an\s+actual\s+result'),
  @('written code is not working behavior',   'not\s+behavior\s+that\s+works')
)
foreach ($p in $PAIRS) { Check "T2 AGENTS.md states: $($p[0])" ($agents -match $p[1]) }

Write-Host ""
Write-Host "=== T3 observation rule extends past failures ==="
# Before: AGENTS.md 12 said "detect (read the real error...)" - scoped to
# FAILURES only. A green run's output was never required to be read.
Check "T3 requires reading the result, not the intention" ($agents -match 'read\s+the\s+result,\s+not\s+the\s+intention')
Check "T3 applies to success as well as failure" ($agents -match 'applies\s+as\s+much\s+to\s+a\s+success\s+as\s+it\s+does\s+to\s+a\s+failure')
Check "T3 forbids inferring an output from what it should print" ($agents -match 'obvious')

Write-Host ""
Write-Host "=== T4 no-evidence state exists (fabrication must be expressible) ==="
# Before: the evidence vocabulary was fresh|reused|stale and
# FRESH|REUSABLE|STALE|INVALID. All of them presuppose a check ran, so
# "I asserted it and ran nothing" had no legal state at all.
Check "T4 a claim with no check is named as a state" ($agents -match 'no\s+check\s+behind\s+it' -or $agents -match 'ran\s+nothing')
Check "T4 PASS requires evidence, not mere absence of failure" ($agents -match 'PASS.+requires|requires\s+evidence')
$dg = Read-G "skills\delivery-gate\SKILL.md"
Check "T4 delivery-gate can express 'no check' (NO_EVIDENCE)" ($dg -match 'NO_EVIDENCE')

Write-Host ""
Write-Host "=== T5 outcome words are bound to evidence ==="
foreach ($w in @('FIXED','PASS','VERIFIED','TESTED','SAFE','COMPLETE')) {
  Check "T5 AGENTS.md binds the word $w to a precondition" ($agents -match ([regex]::Escape($w) + '\s*[:|-]'))
}

Write-Host ""
Write-Host "=== T6 stale-context defense ==="
Check "T6 a checkpoint/memory record is a claim, not a source" ($agents -match 'claim,\s+not\s+a\s+source')
Check "T6 resume requires re-verifying a recorded pass" ($agents -match 're-run' -and $agents -match 'resume')
Check "T6 'cheap' is redefined away from a low-cost proxy" ($agents -match "cheapest\s+sufficient")

Write-Host ""
Write-Host "=== T7 delegation preserves uncertainty ==="
# Before: section 6 required unknowns to be LISTED, never required hedged
# phrasing, so 'likely' could be restated as fact with full compliance.
Check "T7 specialist uncertainty is preserved verbatim" ($agents -match 'likely')
Check "T7 're-execute' is required, not 'confirm'" ($agents -match 'RE-EXECUT' -or $agents -match 're-execut')
Check "T7 orchestrator must not upgrade weak evidence" ($agents -match 'not\s+upgrade' -or $agents -match 'never\s+upgrade')

Write-Host ""
Write-Host "=== T8 invented artifacts ==="
Check "T8 naming an unobserved identifier is prohibited" ($agents -match 'table')
Check "T8 'not found' and 'not read' are distinguished" ($agents -match 'was\s+absent|did\s+not\s+look')

Write-Host ""
Write-Host "=== T9 visual claims need rendering ==="
# Before: the correct rule existed in VISUAL-QA.md which was reachable from
# nothing - named in neither AGENTS.md 9 nor any agent prompt.
Check "T9 AGENTS.md forbids asserting unrendered visual properties" ($agents -match 'not\s+rendered')
Check "T9 VISUAL-QA.md is reachable from AGENTS.md" ($agents -match 'VISUAL-QA')
$fe = Read-G "skills\design-engine\SKILL.md"
Check "T9 design-engine limits what a diff read may claim" ($fe -match 'claim')

Write-Host ""
Write-Host "=== T10 capability truth ==="
Check "T10 a capability registry is a cache, not an oracle" ($agents -match 'cache,\s+not\s+an\s+oracle')
Check "T10 empty/partial tool output is PARTIAL not SUCCEEDED" ($agents -match 'PARTIAL')
$cg = Read-G "capability-graph.json"
Check "T10 capability-graph staleness caveat is operationalized" ($cg -match 're-probe|recheck|re-probe')
# The check above proves the caveat is WRITTEN. A caveat nobody evaluates is
# decoration: the file declares validityWindowDays and dates its observations,
# and when that window lapses nothing in the workbench would notice. So evaluate
# it instead of quoting it. Oldest observation is used because it is the
# conservative reading - if the oldest evidence is inside the window, every
# other observation is too. This check is meant to turn red on its own once the
# window lapses; that is the behaviour a staleness rule owes the workbench.
$cgWin = 0; $cgAvail = 0; $cgUndated = 0; $cgOldest = $null
try {
  $cgObj = $cg | ConvertFrom-Json
  if ($cgObj.validityWindowDays) { $cgWin = [int]$cgObj.validityWindowDays }
  foreach ($ce in $cgObj.capabilities) {
    if ($ce.availability -eq "AVAILABLE") {
      $cgAvail++
      $hasD = $ce.PSObject.Properties.Name -contains "lastObserved"
      if ((-not $hasD) -or (-not $ce.lastObserved)) { $cgUndated++ }
    }
  }
} catch { $cgWin = 0 }
foreach ($m in [regex]::Matches($cg, '20\d\d-\d\d-\d\d')) {
  $dt = [datetime]::MinValue
  if ([datetime]::TryParseExact($m.Value, 'yyyy-MM-dd', [System.Globalization.CultureInfo]::InvariantCulture, [System.Globalization.DateTimeStyles]::None, [ref]$dt)) {
    if ($null -eq $cgOldest) { $cgOldest = $dt } elseif ($dt -lt $cgOldest) { $cgOldest = $dt }
  }
}
$cgAge = -1
if ($null -ne $cgOldest) { $cgAge = [int](((Get-Date) - $cgOldest).TotalDays) }
$cgNote = "oldest observation " + $(if ($null -ne $cgOldest) { $cgOldest.ToString("yyyy-MM-dd") } else { "MISSING" }) + ", age " + [string]$cgAge + "d, window " + [string]$cgWin + "d"
Check "T10 capability registry is inside its own validity window" (($cgWin -gt 0) -and ($cgAge -ge 0) -and ($cgAge -le $cgWin)) $cgNote
# Undated availability is reported, not failed: the registry's own claimRule
# says an undated AVAILABLE is UNVERIFIED, and 25 of 26 entries have no date.
# Downgrading those claims is a data decision for the human, not for this file.
if ($cgUndated -gt 0) {
  Warn "T10 AVAILABLE entries with no per-entry lastObserved" ([string]$cgUndated + " of " + [string]$cgAvail + " AVAILABLE entries carry no observation date; the file's own rule calls undated availability UNVERIFIED")
}
# Registry drift detector. Six skill directories existed for some time and were
# never registered - nothing noticed, because no check ever asked the disk.
# This asks the filesystem instead of maintaining a list, the same rule wb-check
# uses for floor-dependency. 'security' is registered under the documented alias
# 'security-skill' (v4/verify-v4.ps1:102), so the alias is mapped rather than
# silently tolerated.
$cgUnreg = @()
if ($null -ne $cgObj) {
  $regSkills = @($cgObj.capabilities | Where-Object { $_.category -eq "skill" } | ForEach-Object { $_.name })
  $cgAlias = @{ "security" = "security-skill" }
  foreach ($d in (Get-ChildItem -LiteralPath (Join-Path $G "skills") -Directory)) {
    $mapped = $d.Name
    if ($cgAlias.ContainsKey($d.Name)) { $mapped = $cgAlias[$d.Name] }
    if ($mapped -notin $regSkills) { $cgUnreg += $d.Name }
  }
}
Check "T10 every skill directory is registered in the capability registry" ($cgUnreg.Count -eq 0) ("unregistered: " + ($cgUnreg -join ", "))

Write-Host ""
Write-Host "=== T11 no dangling file references ==="
# A STANDING instruction to consult a file that does not exist is the single
# most direct hallucination generator the workbench can contain.
$referenced = @()
foreach ($rel in @('AGENTS.md','skills\delivery-gate\SKILL.md','skills\design-engine\SKILL.md','skills\testing\SKILL.md','skills\context-validation\SKILL.md','agents\orchestrator.md','agents\general.md')) {
  $txt = Read-G $rel
  # \b after ".json" is required: without it the pattern matches the "evidence.json"
  # prefix of "evidence.jsonl" (delivery-gate SKILL.md line 69) and reports a
  # file that does not exist. "n" and "l" are both word characters, so there is
  # no boundary there and \b correctly declines to match.
  foreach ($m in [regex]::Matches($txt, '[A-Za-z0-9_\-]+\.json\b')) {
    $n = $m.Value
    if ($n -in @('package.json','package-lock.json','tsconfig.json')) { continue }
    if (-not (Test-Path -LiteralPath (Join-Path $G $n))) { $referenced += ($rel + " -> " + $n) }
  }
}
Check "T11 every referenced JSON file exists" ($referenced.Count -eq 0) ($referenced -join ' | ')

# The other half of the same failure, and the half that was missing. T11 scans a
# hand-listed set of seven files for .json only; nothing looked inside a SKILL.md
# for the .md files it sends a reader to. Two such references were found by hand
# during the antislop split and had to be repaired manually, which is the sign
# that the scan should have existed first.
#
# Three roots because skills address a file three ways: relative to their own
# directory (references/x.md), relative to skills/ (antislop/references/x.md),
# and from the config root (skills/name/SKILL.md).
$skillsRoot = Join-Path $G 'skills'
$danglingMd = @()
$mdRefs = 0
foreach ($sd in (Get-ChildItem -LiteralPath $skillsRoot -Directory)) {
  $sk = Join-Path $sd.FullName 'SKILL.md'
  if (-not (Test-Path -LiteralPath $sk)) { continue }
  $txt = [IO.File]::ReadAllText($sk)
  foreach ($m in [regex]::Matches($txt, '`((?:skills/|[A-Za-z0-9._-]+/references/|references/)[A-Za-z0-9._/-]+\.md)`')) {
    $mdRefs++
    $rel = $m.Groups[1].Value.Replace('/', '\')
    $roots = @($sd.FullName, $skillsRoot, $G)
    $found = @($roots | Where-Object { Test-Path -LiteralPath (Join-Path $_ $rel) }).Count -gt 0
    if (-not $found) { $danglingMd += ($sd.Name + ' -> ' + $m.Groups[1].Value) }
  }
}
Check "T11b every .md file a SKILL.md references exists" ($danglingMd.Count -eq 0) (($danglingMd -join ' | ') + "  [scanned $mdRefs reference(s)]")

Write-Host ""
Write-Host "=== T12 no competing evidence vocabularies ==="
# delivery-gate used fresh|reused|stale in 2 and FRESH|REUSABLE|STALE|INVALID in
# 8, for one concept, inside one file. The agent could not tell which governs.
Check "T12 delivery-gate crosswalks its two evidence sets" ($dg -match 'crosswalk|supersedes|same set')
Check "T12 delivery-gate resolves the continuation-shape contradiction" ($dg -match 'CHECKPOINT')

Write-Host ""
Write-Host "=== T13 every agent prompt carries a truthfulness surface ==="
# security.md had the best rule in the system ('distinguish supported findings
# from speculation') and it was security-only. general.md, which can be the
# PRIMARY agent, had none at all.
foreach ($a in @('orchestrator','general','backend','frontend','qa','security','reviewer')) {
  $t = Read-G ("agents\" + $a + ".md")
  $hasSurface = ($t -match 'OBSERVED|VERIFIED|UNVERIFIED|INFERRED|evidence')
  Check "T13 agents/$a.md has an evidence surface" $hasSurface
}
$gen = Read-G "agents\general.md"
Check "T13 general.md (mode: all) requires an observed result" ($gen -match 'observed|read the (result|output)')

Write-Host ""
Write-Host "=== T14 specialist invention ban covers identifiers, not just values ==="
$be = Read-G "agents\backend.md"
Check "T14 backend.md bans invented identifiers (not only business values)" ($be -match 'table|column|migration')
$fr = Read-G "agents\frontend.md"
Check "T14 frontend.md requires rendered evidence for visual claims" ($fr -match 'render' -and $fr -match 'UNVERIFIED|not rendered|never claim')

Write-Host ""
Write-Host "=== T15 COUNTERWEIGHT: the guard must not make the agent timid ==="
# TIMID scenarios. A truthfulness layer that makes the system refuse or ask
# instead of execute is a FAILURE. These checks fail if autonomy regressed.
Check "T15 question budget still defaults to zero" ($agents -match 'HUMAN\s+REQUIRED' -and (Read-G 'agents\orchestrator.md') -match 'Question budget defaults to 0')
$orch = Read-G "agents\orchestrator.md"
Check "T15 execution autonomy rule still present" ($orch -match 'do the work, don''t describe the work')
Check "T15 recommendation mode still permits proceeding" ($orch -match 'RECOMMEND \+ PROCEED')
Check "T15 a risky-but-reversible action still executes" ($agents -match 'reversible')
Check "T15 low-risk work stays autonomous under the new rules" ($agents -match 'stays\s+autonomous|continue\s+autonomously|Low-risk')
Check "T15 uncertainty alone is not a reason to ask" ($orch -match 'ask only when' -or $agents -match 'ask\s+only\s+when')

Write-Host ""
Write-Host "=== T16 ANTI-BUREAUCRACY: bounded surface ==="
# Explicit instruction: no second orchestrator, no huge verification system,
# no telemetry, no hardcoded phrase list as primary defense.
$agentCount = @(Get-ChildItem (Join-Path $G 'agents') -File -Filter '*.md').Count
# RE-BASELINE 2026-10-16 (human decision, this session): 7 -> 11, four
# specialist agents added 2026-10-13. The claim behind the count is "no second
# orchestrator": none of the four is primary-mode, so the role stays single.
Check "T16 no second orchestrator (agent count at its declared baseline, 11)" ($agentCount -eq 11) ("count=" + $agentCount)
$skillDirs = @(Get-ChildItem (Join-Path $G 'skills') -Directory).Count
# Re-baselined 63 -> 70 on 2026-10-11: seven skills were added to the global set
# that morning. This asserts a bound is respected, NOT that no skill was ever
# added: the real anti-bureaucracy claim is that a new skill extends existing
# capability rather than becoming a second subsystem, which is checked by the
# "no new standalone subsystem directory" and duplicate-capability assertions.
# RE-BASELINE 2026-10-16 (human decision, this session): bound 70 -> 71 for
# figma, installed 2026-10-13 with the designer agent.
Check "T16 skill count stays within the declared bound (71)" ($skillDirs -eq 71) ("count=" + $skillDirs)
Check "T16 truthfulness lives in existing files, not a new skill dir" (-not (Test-Path (Join-Path $G 'skills\truthfulness')))
Check "T16 no telemetry/logging directive introduced" (-not ($agents -match 'telemetry') -or $agents -match 'No\s+telemetry')


Write-Host ""
Write-Host "=== T17 secondary surfaces carry the same rules ==="
$ts = Read-G "skills\testing\SKILL.md"
Check "T17 testing.md requires the executed count" ($ts -match 'executed|Executed')
Check "T17 testing.md requires reporting filtered-out tests" ($ts -match 'filtered')
Check "T17 testing.md forbids manufacturing a green signal" ($ts -match 'manufacture')
$ad = Read-G "skills\architecture-decisions\SKILL.md"
Check "T17 architecture-decisions has the NOT VERIFIED branch for migrations" ($ad -match 'NOT VERIFIED')
$sec = Read-G "skills\security\SKILL.md"
Check "T17 security.md has an evidence-reporting section" ($sec -match 'Reporting evidence')
Check "T17 security.md forbids asserting an unverified clean bill" ($sec -match 'No vulnerability exists')
$pd = Read-G "skills\project-discovery\SKILL.md"
Check "T17 project-discovery report has an OBSERVED field" ($pd -match 'OBSERVED:')
Check "T17 project-discovery names the silent-observation twin" ($pd -match 'silent observation')
$cv = Read-G "skills\context-validation\SKILL.md"
Check "T17 context-validation separates FACT-as-read from runtime truth" ($cv -match 'does\s+not\s+mean "true at runtime"|does not mean .true at runtime')
Check "T17 context-validation separates STABLE from verified" ($cv -match 'STABLE` means accepted, not verified')
$soul = Read-G "skills\design-engine\SOUL.md"
Check "T17 SOUL.md defers definitions to AGENTS.md 7.0" ($soul -match 'AGENTS.md. section 7.0')
Check "T17 SOUL.md no longer defines a competing label set" (-not ($soul -match '`FACT`, `ASSUMPTION`'))
$va = Read-G "skills\design-engine\VISUAL-QA.md"
Check "T17 VISUAL-QA.md keeps its own 'never claim from source' rule" ($va -match 'source alone|source alone')

Write-Host ""
Write-Host "=== T18 the orchestrator carries claim discipline as authority ==="
$orch2 = Read-G "agents\orchestrator.md"
Check "T18 orchestrator has a claim-discipline section" ($orch2 -match 'Claim discipline')
Check "T18 'fabricated success' is defined" ($orch2 -match 'Fabricated success. means' -or $orch2 -match 'no observation\s+supports')
Check "T18 DELIVER invokes the delivery gate" ($orch2 -match 'invoking the\s+delivery gate')
Check "T18 the voice section no longer owns the honesty rule" (-not ($orch2 -match 'honesty rules live in'))
Check "T18 compression carve-out keeps relevant evidence" ($orch2 -match 'not the same as concealing evidence')
Write-Host ""
Write-Host "================================================================"
Write-Host ("TOTAL: " + ($pass + $fail) + " PASSED: " + $pass + " FAILED: " + $fail + " WARN: " + $warn)
if ($fail -gt 0) {
  Write-Host ""
  Write-Host "FAILURES:"
  foreach ($x in $failures) { Write-Host ("  - " + $x) }
  exit 1
}
exit 0
