# design-direction-check.ps1 - prove that a design DECISION was made, before pixels.
#
# Run: powershell -ExecutionPolicy Bypass -File design-direction-check.ps1
#
# The workbench's doctrine is that claims need evidence. "I decided on a design
# direction" is a claim, so it gets checked like one. Everything here is
# deterministic and source-level: it can prove the seven commitments are present,
# concrete and non-reskinned. It cannot prove the decision is any good -- that is
# what the human judging the first screen is for, and saying so out loud is part
# of the check.
#
# The negative cases are the lab's existing corpus projects: they have a
# DESIGN.md and no DESIGN-DIRECTION.md, which is exactly the state that produced
# 20 identical mediocre apps.

$ErrorActionPreference = "Continue"
$Lab = Split-Path -Parent $MyInvocation.MyCommand.Path   # design-judgment-lab/
$Root = Split-Path -Parent $Lab                          # ai-workbench-lab/
$GlobalSkills = Join-Path $env:USERPROFILE ".config\opencode\skills"

$script:pass = 0; $script:fail = 0; $script:nv = 0
function Check([string]$n, [bool]$c, [string]$d = "") {
  if ($c) { $script:pass++; Write-Output "PASS  $n" } else { $script:fail++; Write-Output "FAIL  $n  $d" }
}
function NotVerified([string]$n, [string]$r) { $script:nv++; Write-Output "NOTVERIFIED  $n  -- $r" }
function Section([string]$t) { Write-Output ""; Write-Output "== $t ==" }

Section "1. The generator exists and is discoverable"
$skillPath = Join-Path $GlobalSkills "design-engine\SKILL.md"
Check "design-direction content is installed inside design-engine" (Test-Path $skillPath) "missing: " + $skillPath
if (Test-Path $skillPath) {
  $s = Get-Content $skillPath -Raw
  Check "skill declares when it fires (before implementation)" ($s -match 'before writing any markup, CSS or component') "no trigger condition"
  Check "skill requires the direction be written before code" ($s -match 'before implementation|before implementation') "no ordering rule"
  Check "skill defines the six task shapes" (($s -match 'list-at-volume') -and ($s -match 'monitor-over-time') -and ($s -match 'single-focus')) "task-shape taxonomy missing"
  Check "skill demands numeric scales, not adjectives" ($s -match 'Numbers, not adjectives') "concreteness rule missing"
  Check "skill makes the signature anchor mandatory" ($s -match 'mandatory, and it is the whole point') "anchor is not mandatory"
  Check "skill states honest limits" ($s -match '## Honest limits') "no limits section -- a skill with no stated limits reads as infallible"
}

Section "2. The regression case: the bare prompt that failed 20/20"
$caseDir = Join-Path $Root "design-lab-corpus\track-belajar"
$dd = Join-Path $caseDir "DESIGN-DIRECTION.md"
Check "regression case exists" (Test-Path $dd) "missing: $dd"
if (Test-Path $dd) {
  $d = Get-Content $dd -Raw
  Check "case names the failure it reproduces" ($d -match '20 people|20/20') "does not record why it exists"

  # Split the file into its numbered commitment sections. Checking only that a
  # heading string exists is how the previous version of this file gave FALSE
  # PASSES: `^\s*1\.` matched the unrelated "1. **Thread strip**" layout list,
  # so commitments 1-3 "passed" while their actual sections were never read.
  # Each commitment is now checked for the heading AND for content only that
  # section could contain.
  $sect = @{}
  for ($i = 1; $i -le 7; $i++) {
    $m = [regex]::Match($d, "(?s)(?m)^##\s*$i[\.\)].*?\r?\n(.*?)(?=^##\s*\d[\.\)]|\z)")
    $sect[$i] = if ($m.Success) { $m.Groups[1].Value } else { "" }
  }

  $shapes = @('list-at-volume','record-at-entry','monitor-over-time','compare-side-by-side','single-focus','browse-hierarchy')
  $expect = @{
    1 = @{ what = "task shape from the taxonomy"; test = { ($shapes | Where-Object { $sect[1] -match [regex]::Escape($_) }).Count -gt 0 } }
    2 = @{ what = "layout skeleton naming regions"; test = { ($sect[2] -match '(?i)region|column|strip|rail|ordered') -and ($sect[2].Trim().Length -ge 80) } }
    3 = @{ what = "numeric scales"; test = { ([regex]::Matches($sect[3], '\b\d+(\.\d+)?(px|ch|%|:1)\b')).Count -ge 5 } }
    4 = @{ what = "colour roles with values"; test = { ([regex]::Matches($sect[4], '#[0-9a-fA-F]{3,6}')).Count -ge 3 } }
    5 = @{ what = "a signature anchor"; test = { ($sect[5].Trim().Length -ge 60) -and ($sect[5] -match '(?i)streak|run of days|day') } }
    6 = @{ what = "at least three defaults refused"; test = { ([regex]::Matches($sect[6], '(?m)^\s*\d+\.')).Count -ge 3 } }
    7 = @{ what = "density per region"; test = { $sect[7] -match '(?i)dense|airy' } }
  }
  foreach ($i in 1..7) {
    $body = $sect[$i]
    if ([string]::IsNullOrWhiteSpace($body)) {
      Check "commitment $i ($($expect[$i].what))" $false "section $i missing or empty"
    } else {
      Check "commitment $i ($($expect[$i].what))" (& $expect[$i].test) "section present but the content does not satisfy it"
    }
  }

  # The reskin trap, caught mechanically. DESIGN-SYNTHESIS.md's identity values
  # must not reappear: its own file calls borrowing them a way to look like a
  # Linear reskin, and a fresh product that inherits them is the exact failure.
  $reskin = @('#5e6ad2','#08090a','#0f1011','510')
  $hit = @($reskin | Where-Object { $d -match [regex]::Escape($_) })
  Check "case does not inherit the locked reference identity" ($hit.Count -eq 0) ("borrowed: " + ($hit -join ', '))
}

Section "3. Negative cases: projects that never made a decision"
# These have a DESIGN.md (recorded direction for an existing surface) and no
# DESIGN-DIRECTION.md. That is precisely the gap that lets a bare prompt reach
# implementation undecided.
$corpus = Get-ChildItem (Join-Path $Root "design-lab-corpus") -Directory -ErrorAction SilentlyContinue
$undirected = @()
foreach ($p in $corpus) {
  if ($p.Name -eq "track-belajar") { continue }
  if (-not (Test-Path (Join-Path $p.FullName "DESIGN-DIRECTION.md"))) { $undirected += $p.Name }
}
Write-Output ("      projects without a direction: " + $(if ($undirected.Count) { $undirected -join ", " } else { "(none)" }))
Check "the detector is not always-pass: at least one undirected project is visible" ($undirected.Count -ge 1) "every corpus project has a direction, so this check proves nothing"

Write-Output ""
Write-Output "=============================================================="
Write-Output " WHAT THIS DOES NOT COVER"
Write-Output "=============================================================="
Write-Output "  - whether the direction was implemented (needs rendered verification)"
Write-Output "  - whether the decision is GOOD; only that one was made and recorded"
Write-Output "  - projects that legitimately match an existing design system"
Write-Output "    (those report DISCOVERABLE instead, per the skill)"
Write-Output "  - obedience: presence is checkable, following it is not"

Write-Output ""
if ($script:fail -gt 0) {
  Write-Output "RESULT: $script:pass passed, $script:fail failed, $script:nv not-verified"
  exit 1
}
Write-Output "RESULT: $script:pass passed, $script:fail failed, $script:nv not-verified"
exit 0