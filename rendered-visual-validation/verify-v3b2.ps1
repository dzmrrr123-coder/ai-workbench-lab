# verify-v3b2.ps1 - V3-B2 regression: final-message integrity.
#
# Classification (2026-10-01): NOT a Workbench rendering bug. See
# V3-B2-FIX-REPORT.md. The Workbench never composes the recommendation block -
# the model emits it directly, so corruption of the stream tail is model-side
# generation degeneracy. Run 2 of the same prompt did not reproduce it.
#
# So we do NOT post-process the text (brittle, loses meaning, and explicitly
# rejected). The fix is:
#   1. a doctrine guard that makes the closing structure short and closed;
#   2. this detector, so a recurrence is visible instead of silent.
$ErrorActionPreference = "Stop"
$Lab = 'C:\laragon\www\ai-workbench-lab\rendered-visual-validation'
$EvDir = 'C:\laragon\www\ai-workbench-lab\adaptive-human-experience-v3\evidence'
$G = 'C:\Users\DELLLA~1\.config\opencode'
$Out = Join-Path $Lab 'v3b2-evidence.txt'
$total = 0; $pass = 0; $fail = 0; $log = @()
function Check($n, $c, $d) {
  $script:total++
  if ($c) { $script:pass++; $script:log += "PASS $n" } else { $script:fail++; $script:log += "FAIL $n :: $d" }
}

# Signatures of the V3-B2 corruption, each taken from the observed failure.
$signatures = @(
  @{ id = 'self-referential-drafting-note'; re = 'hmm, let me write|Let me redo|properly in the final message' },
  @{ id = 'fabricated-citation-marker';      re = '\*\[\d+\]\*\*|\*\[\d+\]\*' },
  @{ id = 'word-salad-tail';                 re = 'fourteenth ya|feminine / \*\[' },
  @{ id = 'restarted-numbered-list';         re = '(?m)^\s*1\.\s.*\r?\n[\s\S]{0,400}?^\s*1\.\s' },
  # Second, milder family found 2026-10-01 in probes A2/A3: stray underscore
  # escapes where punctuation belonged (_failednewline, _andai). Same root:
  # model-side tail degeneration, not a Workbench renderer.
  @{ id = 'stray-underscore-escape';         re = '_failednewline|_andai|_\?{2,}' }
)

# 1. Detector must work: run it over every captured probe reply.
$files = @(Get-ChildItem $EvDir -Filter 'V3-*.md' -ErrorAction SilentlyContinue)
Check "detector: probe evidence present to scan" ($files.Count -ge 5) ("files=" + $files.Count)
$flagged = @()
foreach ($f in $files) {
  $t = [IO.File]::ReadAllText($f.FullName, [Text.Encoding]::UTF8)
  foreach ($s in $signatures) {
    if ($t -match $s.re) { $flagged += ((Split-Path -Leaf $f.FullName) + ':' + $s.id) }
  }
}
Check "detector: current probe replies are clean (V3-B2 run 2 did not reproduce)" ($flagged.Count -eq 0) ($flagged -join ', ')

# 2. Self-test: the detector must actually catch a seeded corruption, otherwise
#    it is decorative and a recurrence would pass unnoticed.
$seed = "Here is the work.`r`n`r`n1. ** feminine / **[1]** - hmm, let me write this properly.`r`nLet me redo that list properly in the final message."
$seedHits = @()
foreach ($s in $signatures) { if ($seed -match $s.re) { $seedHits += $s.id } }
Check "detector: catches a seeded V3-B2 corruption" ($seedHits.Count -ge 2) ("caught=" + ($seedHits -join ','))

# 3. The doctrine guard must exist globally, because that is the actual fix.
$soul = [IO.File]::ReadAllText((Join-Path $G 'skills\design-engine\SOUL.md'), [Text.Encoding]::UTF8)
Check "fix: SOUL requires a short, closed ending" (($soul -match '(?i)Close short') -and ($soul -match '(?i)at most two clearly marked\s*\r?\n?\s*optional follow-ups')) ""
Check "fix: SOUL forbids a long trailing offer list" ($soul -match '(?i)long trailing list of offers') ""
Check "fix: SOUL forbids self-referential drafting notes in user-facing text" ($soul -match '(?i)self-referential|drafting note|thinking aloud') ""
Check "fix: SOUL forbids invented citation markers" ($soul -match '(?i)citation marker|footnote marker') ""
Check "fix: guard is about output integrity, not authority" ($soul -match '(?i)integrity') ""

# 4. The guard must not have weakened anything: no permission/routing language.
Check "fix: no permission or gate language smuggled in" (-not ($soul -match '(?i)permission polic|execution polic|gate verdict')) ""

# 5. Regression across the whole baseline must still hold.
$orc = [IO.File]::ReadAllText((Join-Path $G 'agents\orchestrator.md'), [Text.Encoding]::UTF8)
Check "no unrelated change: orchestrator still has 21 sections" (@([regex]::Matches($orc, '(?m)^## ')).Count -eq 21) ""
Check "no unrelated change: jsonc still frozen" ((Get-FileHash -Algorithm SHA256 (Join-Path $G 'opencode.jsonc')).Hash -eq '4C8D44CE2888E65714034E82F89D1A589AE5B563E123370594B3C40FAAA59308') ""

$log | ForEach-Object { Write-Output $_ }
Write-Output ("TOTAL: $total PASSED: $pass FAILED: $fail")
[IO.File]::WriteAllLines($Out, $log)
if ($fail -gt 0) { exit 1 } else { exit 0 }