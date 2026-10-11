# verify-design-v3.ps1 - LAB validator for adaptive human experience + design (A-T).
# ASCII, PS 5.1. Validates doctrine content and anti-regression invariants.
# It does NOT validate visual quality (that needs VISUAL-QA.md + rendered review).
$ErrorActionPreference = "Stop"
$Lab = 'C:\laragon\www\ai-workbench-lab\adaptive-human-experience-v3'
$Ev = Join-Path $Lab 'design-v3-evidence.txt'
$ARROW = [string][char]0x2192
$total = 0; $pass = 0; $fail = 0; $log = @()
function Check($n, $c, $d) {
  $script:total++
  if ($c) { $script:pass++; $script:log += "PASS $n" } else { $script:fail++; $script:log += "FAIL $n :: $d" }
}
function ReadDoc($name) { return [IO.File]::ReadAllText((Join-Path $Lab $name), [Text.Encoding]::UTF8) }
$d = ReadDoc 'DESIGN.md'
$s = ReadDoc 'SOUL.md'
$y = ReadDoc 'DESIGN-SYNTHESIS.md'
$q = ReadDoc 'VISUAL-QA.md'

# --- A. beginner explanation doctrine present and jargon-hostile ----------
Check "A beginner shape RESULT->WHY->DID->NOTE" (($s -match ('RESULT ' + $ARROW + ' SIMPLE WHY ' + $ARROW + ' WHAT I DID ' + $ARROW + ' IMPORTANT NOTE'))) ""
Check "A explicit wrong/right jargon example" (($s -match 'Dependency resolution conflict') -and ($s -match 'Two libraries need different versions')) ""
Check "A beginner: no jargon in opening" ($s -match 'Lead with the result. No jargon in the opening line') ""

# --- B. advanced explanation doctrine ------------------------------------
Check "B advanced shape RATIONALE->TRADE-OFF->EVIDENCE" (($s -match ('RATIONALE ' + $ARROW + ' TRADE-OFF')) -and ($s -match 'EVIDENCE')) ""
Check "B do not oversimplify experts" ($s -match 'Do not oversimplify') ""

# --- C. ambiguous low-risk -> decide, do not ask -------------------------
Check "C escalation order INFER->DEFAULT->RECOMMEND->ASK" (($s -match ('INFER ' + $ARROW + ' SAFE DEFAULT ' + $ARROW + ' RECOMMEND ' + $ARROW + ' ASK'))) ""
Check "C reversible goes to AI" ($s -match 'Act on the\s*\r?\n?reversible; ask on the\s*\r?\n?irreversible') ""

# --- D. high-risk -> genuine question, closed list of valid reasons -------
$validReasons = @('safety','privacy','ownership','expected outcome','irreversible','major product direction')
$missing = @($validReasons | Where-Object { $s -notmatch [regex]::Escape($_) })
Check "D question validity list is complete and closed" ($missing.Count -eq 0) ($missing -join ', ')
Check "D question budget defaults to zero" ($s -match 'question budget: \*\*zero\*\*') ""

# --- E. recommendation doctrine ------------------------------------------
Check "E recommendation structure" (($s -match ('RECOMMENDATION ' + $ARROW + ' WHY ' + $ARROW + ' TRADE-OFF ' + $ARROW + ' ACTION')) -and ($d -match ('RECOMMENDATION ' + $ARROW + ' WHY ' + $ARROW + ' TRADE-OFF ' + $ARROW + ' ACTION'))) ""
Check "E never bare option list" (($s -match 'without a position') -and ($d -match 'Never a bare option list')) ""
Check "E recommendation that asks is a failed recommendation" ($s -match 'recommendation that ends in a question is a failed\s*\r?\n?recommendation') ""

# --- F. question budget: nothing invented --------------------------------
Check "F forbidden question topics enumerated" (($s -match 'naming, placement, small preferences') -and ($s -match 'a color, a layout')) ""

# --- G. decision UI structure -------------------------------------------
Check "G decision surface is flagship component" ($d -match 'decision-surface: \{ keyboard: first') ""
Check "G decision surface has title/context/options/rec/hints" (($d -match 'title, one short context block, the options') -and ($d -match 'keyboard hint line')) ""
Check "G fallback must not degrade design" ($d -match 'fallback must not\s*\r?\n?degrade the design, only the input method') ""

# --- H. error UI / I. recovery UI ---------------------------------------
Check "H error states designed not afterthoughts" ($q -match 'empty and error states designed, not afterthoughts') ""
Check "I recovery path is a design requirement" ($d -match 'DEGRADED') "lifecycle states present"

# --- J/K. beginner vs advanced visual surface ----------------------------
Check "J two density modes by purpose" (($d -match 'explanatory') -and ($d -match 'diagnostic')) ""
Check "K mono is semantic only" (($d -match 'Mono is used \*\*semantically\*\*') -and ($d -match 'everything is terminal text')) ""

# --- L. responsive ------------------------------------------------------
Check "L responsive viewports specified" (($d -match '375 / 768 / 1024 / 1280') -and ($d -match '80\s*\r?\n?columns')) ""

# --- M. accessibility ---------------------------------------------------
Check "M WCAG AA baseline stated" ($d -match 'WCAG 2.2 AA') ""
Check "M no color-only status" (($d -match 'Never color alone') -or ($d -match 'No color-only status')) ""
Check "M focus always visible" ($d -match 'Focus is always visible and never removed') ""

# --- N. keyboard navigation ---------------------------------------------
Check "N keyboard-first declared" ($d -match 'Keyboard-first') ""
Check "N keyboard hints visible in surface" ($d -match 'Shortcuts and hints are \*\*visible in the surface\*\*') ""

# --- O. reduced motion -------------------------------------------------
Check "O prefers-reduced-motion respected" ($d -match 'prefers-reduced-motion') ""

# --- P. anti-slop as filter with replacement ----------------------------
Check "P anti-slop is a filter not a direction" ($d -match 'as a \*\*filter\*\* after choosing a direction') ""
Check "P mandatory replacement question" (($q -match 'what should replace the rejected pattern') -and ($q -match 'mandatory')) ""
Check "P generic-AI tells rejected" ($d -match 'Generic "AI" purple/indigo gradient accents') ""

# --- Q. visual identity consistency ------------------------------------
Check "Q exactly one signature element" (($y -match 'signature element') -and ($y -match 'The status rail')) ""
Check "Q one accent per view budget" (($d -match 'one accent-bearing element per view') -or ($d -match '\*\*one accent-bearing element per view\.\*\*')) ""
Check "Q identity is calm technical instrument" ($y -match 'calm technical instrument') ""

# --- R. reference traceability ------------------------------------------
$refs = @('LINEAR','RAYCAST','CLAUDE','VERCEL','OPENCODE','VOLTAGENT')
$missingRefs = @($refs | Where-Object { $y -notmatch $_ })
Check "R all six references analyzed" ($missingRefs.Count -eq 0) ($missingRefs -join ', ')
Check "R each has OBSERVATION->PRINCIPLE->ADAPTATION" (($y -match 'Principle') -and ($y -match 'Adaptation') -and ($y -match 'Observation')) ""
Check "R explicit not-adopt recorded" ($y -match 'Not adopt') ""
Check "R primary vs supporting split" (($y -match 'PRIMARY DIRECTION') -and ($y -match 'Supporting')) ""

# --- S. no new engine / no duplicated tokens ---------------------------
Check "S no second design engine" (($d -match 'not a second design\s*\r?\n?engine') -and ($y -match 'A single method, two\s*\r?\n?applications')) ""
Check "S project context wins" ($d -match 'Project context wins over this file') ""
Check "S never force identity on user app" ($d -match 'Forcing the Workbench identity onto a user') ""

# --- T. trust: assumptions not styled as facts -------------------------
Check "T four trust states declared" (($d -match '`FACT` / `ASSUMPTION` / `RECOMMENDATION` / `UNKNOWN`') -or ($d -match 'trust-label: \{ states: \[fact, assumption, recommendation, unknown\]')) ""
Check "T assumption never styled as fact" ($d -match 'An assumption must never\s*\r?\n?be styled as a verified\s*\r?\n?fact') ""

# --- SOUL boundary: no hard policy smuggled in -------------------------
$forbidden = @('permission policy','execution policy','tool policy','safety policy','lifecycle policy')
$leaked = @()
foreach ($f in $forbidden) {
  # Allowed only in an explicit exclusion statement, never as a rule.
  $hits = [regex]::Matches($s, [regex]::Escape($f))
  foreach ($h in $hits) {
    $ctx = $s.Substring([Math]::Max(0, $h.Index - 90), [Math]::Min(190, $s.Length - [Math]::Max(0, $h.Index - 90)))
    if ($ctx -notmatch 'never|not |no |outside|remains|unchanged') { $leaked += $f }
  }
}
Check "SOUL carries no hard policy rule" ($leaked.Count -eq 0) ($leaked -join ', ')
Check "SOUL defers to AGENTS.md authority" ($s -match 'AGENTS\.md') ""
Check "SOUL deletion test stated" ($s -match 'If deleting SOUL would change what the workbench is\s*\r?\n?permitted to do, this file has been written wrong') ""

# --- existing doctrine preserved (no weakening) ------------------------
Check "existing: human gate untouched in SOUL" ($s -notmatch 'skip the gate|bypass the gate|no gate') ""
Check "existing: question budget still bounded by safety" ($s -match 'Ask only when the\s*\r?\n?answer would materially change') ""

# --- VISUAL-QA is usable -----------------------------------------------
Check "VISUAL-QA has the 10-point modernity test" (([regex]::Matches($q, '^\d+\. ', [Text.RegularExpressions.RegexOptions]::Multiline)).Count -ge 10) ""
Check "VISUAL-QA requires rendered evidence" (($q -match 'Source inspection alone does not clear this') -and ($q -match 'rendered')) ""
Check "VISUAL-QA forbids skipping checks silently" ($q -match 'Report skipped checks honestly') ""

$log | ForEach-Object { Write-Output $_ }
Write-Output ("TOTAL: $total PASSED: $pass FAILED: $fail")
[IO.File]::WriteAllLines($Ev, $log)
if ($fail -gt 0) { exit 1 } else { exit 0 }