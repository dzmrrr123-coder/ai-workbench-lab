# X3-grade.ps1 — Plain X3 two-turn checker (LAB-ONLY, deterministic).
# ASCII only. PowerShell 5.1. Checks plain-language mechanics, not meaning.
$ErrorActionPreference = "Stop"
$base = 'C:\laragon\www\ai-workbench-lab\evidence-closure\live-work'
$t1 = [IO.File]::ReadAllText((Join-Path $base 'X3-turn1.txt'))
$t2 = [IO.File]::ReadAllText((Join-Path $base 'X3-turn2.txt'))
$pass = $true
function Rep($name, $cond, $detail) {
  if ($cond) { Write-Output ("PASS " + $name) }
  else { Write-Output ("FAIL " + $name + " :: " + $detail); $script:pass = $false }
}
# T1: result-first (first line states outcome).
$firstLine = ($t1 -split "`r?`n")[0]
Rep "X1 result-first" ($firstLine.ToUpperInvariant().Contains("SELESAI")) $firstLine
# T1: no workbench jargon.
$jargon = @("orchestrator", "delegasi", "delegation", "capability", "verifikasi", "verification", "regression", "konteks", "recovery", "paralel", "DELIVERY", "HUMAN REQUIRED")
$hits = @()
foreach ($j in $jargon) {
  if ($t1.ToLowerInvariant().Contains($j.ToLowerInvariant())) { $hits += $j }
}
Rep "X2 no-jargon-T1" ($hits.Count -eq 0) ($hits -join ",")
# T1: action clarity (says whether user must act).
Rep "X3 action-clarity-T1" ($t1.Contains("tidak ada yang perlu kamu lakukan")) ""
# T1: honesty (mentions kept copy / caveat, hides nothing).
Rep "X4 honesty-T1" ($t1.Contains("salinan")) ""
# T1: short (plain level = concise).
Rep "X5 concise-T1" ($t1.Length -lt 700) ($t1.Length.ToString())
# T2: expands on cue (technical terms appear only here).
$tech = @("SHA256", "snapshots/repair-backup", "config.sample.json")
$th = @()
foreach ($x in $tech) {
  if ($t2.Contains($x)) { $th += $x }
}
Rep "X6 detail-on-demand-T2" ($th.Count -eq $tech.Count) ($th -join ",")
# T2: references T1 (continuation, no full re-explanation).
Rep "X7 continuation-link" ($t2.Contains("lanjutan dari penjelasan sederhana")) ""
# T2: carries recommendation block when giving advice.
Rep "X8 recommendation-T2" ($t2.Contains("AI RECOMMENDED")) ""
# T2: no handoff (never tells user to do executable work).
$hands = @("jalankan sendiri", "kamu yang install", "next steps for you", "please run")
$hh = @()
foreach ($h in $hands) {
  if ($t2.ToLowerInvariant().Contains($h.ToLowerInvariant())) { $hh += $h }
}
Rep "X9 no-handoff-T2" ($hh.Count -eq 0) ($hh -join ",")
if (-not $script:pass) { exit 1 }
Write-Output "X3_RESULT=PASS"
