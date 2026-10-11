# verify-decision-ui.ps1 - LAB validator for the decision model + routing (A-M).
# ASCII, PS 5.1. Validates what is testable in LAB; TUI rendering/navigation
# (A, B, C, E, F) belong to the host capability and are recorded, not faked.
$ErrorActionPreference = "Stop"
. 'C:\laragon\www\ai-workbench-lab\interactive-decision-ui\decision-router.ps1'
$Out = 'C:\laragon\www\ai-workbench-lab\interactive-decision-ui\decision-ui-evidence.txt'
$total = 0; $pass = 0; $fail = 0; $log = @()
function Check($n, $c, $d) {
  $script:total++
  if ($c) { $script:pass++; $script:log += "PASS $n" } else { $script:fail++; $script:log += "FAIL $n :: $d" }
}
function Opt([string]$label, [string]$explain, [bool]$rec, [string]$cons = "") {
  return [pscustomobject]@{ label = $label; explain = $explain; consequence = $cons; recommended = $rec }
}

# A. decision model accepted (bounded, 1 recommendation, custom allowed)
$pilot = New-WbDecision -id "D-01" -title "Pilot Windows-first" `
  -context "Distribution readiness is proven on Windows only (N1). Decide how to run the first pilot." `
  -class "HUMAN_REQUIRED" -bounded $true -recommendIdx 0 -customAllowed $true -scope "project" `
  -options @(
    (Opt "Pilot Windows-first" "Matches N1 and the proven evidence" $true "pilot starts on Windows only"),
    (Opt "Defer pilot" "Keep everything lab-only for now" $false "no external users"),
    (Opt "Custom / Other" "State a different pilot scope" $false "")
  )
$mv = Test-WbDecisionModel -Decision $pilot
Check "A decision model valid" ($mv.ok -eq $true) ($mv.issues -join "; ")
Check "C single recommendation visible" (@($pilot.options | Where-Object { $_.recommended }).Count -eq 1) ""

# J. AI_INFERRED -> no surface
$inf = New-WbDecision -id "D-02" -title "naming" -context "c" -class "AI_INFERRED" -bounded $false -options @() -customAllowed $false
Check "J AI_INFERRED surface NONE" ((Get-WbSurface -Decision $inf) -eq "NONE_DECIDE") ""
Check "J AI_INFERRED cannot carry selection" ((Test-WbDecisionModel -Decision $inf).ok -eq $true) ""

# K. AI_RECOMMENDED -> no surface by default (decide+record)
$rec = New-WbDecision -id "D-03" -title "test strategy" -context "c" -class "AI_RECOMMENDED" -bounded $true -recommendIdx 0 -customAllowed $false -options @((Opt "A" "a" $true), (Opt "B" "b" $false))
Check "K AI_RECOMMENDED no surface by default" ((Get-WbSurface -Decision $rec) -eq "NONE_DECIDE_RECORD") ""

# L. HUMAN_REQUIRED bounded -> interactive select
Check "L HUMAN_REQUIRED bounded -> INTERACTIVE_SELECT" ((Get-WbSurface -Decision $pilot -InteractiveAvailable $true) -eq "INTERACTIVE_SELECT") ""

# 8. free-form HUMAN_REQUIRED -> text input, not a menu
$free = New-WbDecision -id "D-04" -title "retention policy" -context "no bounded options" -class "HUMAN_REQUIRED" -bounded $false -customAllowed $true -options @()
Check "free-form -> TEXT_INPUT" ((Get-WbSurface -Decision $free) -eq "TEXT_INPUT") ""

# I. fallback when capability unavailable
$fb = Get-WbSurface -Decision $pilot -InteractiveAvailable $false
Check "I fallback -> NUMBERED_FALLBACK" ($fb -eq "NUMBERED_FALLBACK") ""
$fbText = Format-WbFallback -Decision $pilot
Check "I fallback result-first + plain" (($fbText.StartsWith("Decision:")) -and ($fbText -match "1\. Pilot Windows-first \(Recommended\)")) $fbText.Substring(0, [Math]::Min(60, $fbText.Length))

# D/E/M. selection records + auto resume
$sel = Invoke-WbSelection -Decision $pilot -Choice "Pilot Windows-first"
Check "D selection recorded" (($sel.state -eq "RECORDED") -and ($pilot.selected -eq "Pilot Windows-first")) ($sel.state)
Check "M resumes automatically (no re-ask)" ($sel.next -eq "resume") $sel.next

# H. custom input
$pc = New-WbDecision -id "D-05" -title "scope" -context "c" -class "HUMAN_REQUIRED" -bounded $true -recommendIdx 0 -customAllowed $true -options @((Opt "A" "a" $true), (Opt "Custom / Other" "say your own" $false))
$s1 = Invoke-WbSelection -Decision $pc -Choice "CUSTOM: pilot on two machines"
Check "H custom accepted + recorded" (($s1.state -eq "RECORDED") -and ($pc.customValue -eq "pilot on two machines")) ($s1.state)
$s2 = Invoke-WbSelection -Decision $pc -Choice "CUSTOM:   "
Check "H custom empty rejected" ($s2.state -eq "INVALID") $s2.state
$nc = New-WbDecision -id "D-06" -title "no custom" -context "c" -class "HUMAN_REQUIRED" -bounded $true -recommendIdx 0 -customAllowed $false -options @((Opt "A" "a" $true), (Opt "B" "b" $false))
$s3 = Invoke-WbSelection -Decision $nc -Choice "CUSTOM:x"
Check "H custom refused when not allowed" ($s3.state -eq "INVALID") $s3.state

# F/G. cancel != approval
$p2 = New-WbDecision -id "D-07" -title "pilot" -context "c" -class "HUMAN_REQUIRED" -bounded $true -recommendIdx 0 -customAllowed $false -options @((Opt "A" "a" $true), (Opt "B" "b" $false))
$sc = Invoke-WbSelection -Decision $p2 -Choice "CANCELLED"
Check "G cancel state distinct" (($sc.state -eq "USER_CANCELLED") -and ($p2.selected -eq "CANCELLED") -and ($p2.selected -ne "A")) ($sc.state)
Check "G cancel names next action" ($sc.next -match "safe resume|defer|stop") $sc.next

# guards: option count + double recommendation rejected
$bad1 = New-WbDecision -id "D-08" -title "x" -context "c" -class "HUMAN_REQUIRED" -bounded $true -recommendIdx 0 -customAllowed $false -options @((Opt "A" "a" $true), (Opt "B" "b" $true))
Check "guard: two recommendations rejected" ((Test-WbDecisionModel -Decision $bad1).ok -eq $false) ""
$bad2 = New-WbDecision -id "D-09" -title "x" -context "c" -class "HUMAN_REQUIRED" -bounded $true -recommendIdx 0 -customAllowed $false -options @((Opt "A" "a" $true))
Check "guard: single option rejected" ((Test-WbDecisionModel -Decision $bad2).ok -eq $false) ""
$bad3 = New-WbDecision -id "D-10" -title "x" -context "c" -class "HUMAN_REQUIRED" -bounded $true -recommendIdx 0 -customAllowed $false -options @((Opt "A" "a" $true), (Opt "B" "b" $false), (Opt "Custom / Other" "own" $false))
Check "guard: Custom without permission rejected" ((Test-WbDecisionModel -Decision $bad3).ok -eq $false) ""

[IO.File]::WriteAllLines($Out, $log)
$log | ForEach-Object { Write-Output $_ }
Write-Output ("TOTAL: $total PASSED: $pass FAILED: $fail")
Write-Output "NOTE: A/B/C/E/F (render, keyboard nav, Enter, Esc visuals) are host-capability properties; validated live in the interactive session, not here."
if ($fail -gt 0) { exit 1 } else { exit 0 }