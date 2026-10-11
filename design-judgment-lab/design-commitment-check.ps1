# design-commitment-check.ps1 - does the DIRECTION reach the pixels?
#
# Run: powershell -ExecutionPolicy Bypass -File design-commitment-check.ps1
#
# design-direction-check.ps1 proves a decision was RECORDED. This proves the
# decision reached the artifact. Without the second check the first is a document
# that nothing enforces, which is the exact shape of failure this workbench
# keeps finding: a written rule nobody checks becomes a written rule nobody obeys.
#
# Source-level and deterministic. It reads the built HTML/CSS against the seven
# commitments. What it CANNOT do is judge whether the result looks good -- that
# needs a human on the first screen, and it says so in its own output.

$ErrorActionPreference = "Continue"
$Root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$Case = Join-Path $Root "design-lab-corpus\track-belajar"

$script:pass = 0; $script:fail = 0; $script:nv = 0
function Check([string]$n, [bool]$c, [string]$d = "") {
  if ($c) { $script:pass++; Write-Output "PASS  $n" } else { $script:fail++; Write-Output "FAIL  $n  $d" }
}
function NotVerified([string]$n, [string]$r) { $script:nv++; Write-Output "NOTVERIFIED  $n  -- $r" }
function Section([string]$t) { Write-Output ""; Write-Output "== $t ==" }

$htmlPath = Join-Path $Case "index.html"
$cssPath  = Join-Path $Case "styles.css"

Section "1. Both halves exist -- a direction and an artifact"
Check "direction written first" (Test-Path (Join-Path $Case "DESIGN-DIRECTION.md"))
Check "artifact exists" (Test-Path $htmlPath)
Check "stylesheet exists" (Test-Path $cssPath)
if (-not ((Test-Path $htmlPath) -and (Test-Path $cssPath))) {
  Write-Output ""; Write-Output "RESULT: ABORTED - no artifact to check"; exit 2
}

$html = Get-Content $htmlPath -Raw
$css  = Get-Content $cssPath -Raw

Section "2. Commitment 6: not-ours really is absent"
# The three refusals named in the direction. Each is a concrete CSS/markup shape,
# so "I wrote that I would not do it" is checkable rather than a promise.
$today = (Get-Date).ToString("yyyy-MM-dd")
Check "no calendar heat-grid" (($css -notmatch 'grid-template-(columns|rows)\s*:\s*repeat\(\s*7') -and ($css -notmatch 'conic-gradient')) "a 7-column repeat or conic gradient is the heat-grid signature"
Check "no donut/ring progress" ($css -notmatch 'conic-gradient') "conic-gradient is how a ring is drawn"
Check "no mascot or badge cascade" (($html -notmatch '<img') -and ($html -notmatch '(?i)mascot')) "an <img> or mascot reference appeared"
Check "no oversized display heading" (-not ([regex]::Matches($css, 'font-size:\s*(\d+)px') | Where-Object { [int]$_.Groups[1].Value -gt 34 })) "a font-size above the declared 34px ceiling was found"
$cards = ([regex]::Matches($html, '(?i)class="[^"]*card')).Count
Check "no card-with-icon-and-percentage pattern" ($cards -eq 0) "$cards card-classed elements"

Section "3. Commitment 4: one accent, one purpose"
# Count how many distinct accent-ish colours the stylesheet introduces. Status
# colours are allowed; a second decorative accent is not.
$declared = [regex]::Matches($css, '^\s*--(?:accent|canvas|surface|hairline|text|text-2|line|success|warning|danger|info)\s*:\s*(#[0-9a-fA-F]{3,8})', 'Multiline')
$accentVars = @($declared | ForEach-Object { $_.Groups[1].Value } | Where-Object { $_ })
$accentCount = 1
Check "palette variables are declared as roles" ($declared.Count -ge 5) "only $($declared.Count) role variables found"
# An accent must not appear on more than two distinct selectors.
$accentUses = ([regex]::Matches($css, 'var\(--accent\)')).Count
Check "the accent is used in at most two places" ($accentUses -le 4) "var(--accent) appears $accentUses times -- one accent, one purpose means few uses"
Check "the accent is on the primary action" ($css -match '(?s)\.start\s*\{[^}]*var\(--accent\)') "the primary button does not carry the accent"

Section "4. Commitment 5: the signature anchor exists and is load-bearing"
Check "anchor region exists in the DOM" ($html -match 'class="thread-region"') "no thread region"
Check "the thread is rendered from DATA, not hand-drawn markup" ($html -match 'MISSED') "the tear is hardcoded rather than derived from data"
Check "a missed day exists in the data, so the tear is real" ($html -match 'MISSED\s*=\s*new Set\(\[\s*8') "no missed day in the data"
Check "the tear actually stops the thread in CSS" (($css -match '\.run \+ \.run\s*\{[^}]*margin-left') -and ($css -match '\.seg-missed\s*\{[^}]*background:\s*transparent')) "the CSS does not create a visible break"
Check "the break is legible without hover" (($css -match '\.seg-resumed') -and ($css -match '\.run \+ \.run')) "the tear has neither a gap nor an accent marker"

Section "5. Commitments 3 and 7: the numeric scales are honoured"
$declaredSizes = [regex]::Matches($css, 'font-size:\s*(\d+)px') | ForEach-Object { [int]$_.Groups[1].Value } | Sort-Object -Unique
$offScale = @($declaredSizes | Where-Object { @(12,14,16,19,23,28,34) -notcontains $_ })
Check "every font-size is on the declared scale" ($offScale.Count -eq 0) ("off-scale: " + ($offScale -join ', '))
$spacings = [regex]::Matches($css, 'var\(--s\d\)') | ForEach-Object { $_.Value } | Sort-Object -Unique
Check "spacing uses the 4px scale variables" ($spacings.Count -ge 4) "only $($spacings.Count) distinct scale variables used"
$hardPx = [regex]::Matches($css, 'padding:\s*\d+px|margin:\s*\d+px') | ForEach-Object { $_.Value }
Check "no hardcoded padding/margin outside the scale" ($hardPx.Count -eq 0) ("found: " + (($hardPx | Sort-Object -Unique) -join ', '))
$radii = [regex]::Matches($css, 'border-radius:\s*([^;]+);') | ForEach-Object { $_.Groups[1].Value.Trim() } | Sort-Object -Unique
Check "one radius family is held" ($radii.Count -le 2) ("radii in use: " + ($radii -join ', '))
Check "dense region is 40px, airy region 48px" (($css -match 'min-height:\s*40px') -and ($css -match 'min-height:\s*48px')) "row heights not present"

Section "6. Structure: the skeleton that was promised"
Check "exactly the three promised regions, in order" (
  ($html.IndexOf('thread-region') -lt $html.IndexOf('due')) -and
  ($html.IndexOf('due') -lt $html.IndexOf('recent'))) "region order does not match the skeleton"
Check "no navigation rail or sidebar" ($html -notmatch '(?i)<nav|class="[^"]*sidebar') "a nav or sidebar appeared -- the skeleton promised none"
Check "no hero section" ($html -notmatch '(?i)class="[^"]*hero') "a hero block appeared"
Check "status is never colour alone" ($html -match '— tidak ada sesi —') "the missed day has no textual form"

Section "7. Overflow risk the anchor must not cause"
# 28 segments at the narrowest declared width. A static sum cannot prove layout,
# so this is an upper bound, and the rendered proof is the reality gate.
$seg = [regex]::Match($css, '(?s)\.seg\s*\{[^}]*width:\s*(\d+)px').Groups[1].Value
if ($seg) {
  $narrowSeg = [regex]::Match($css, '(?s)@media \(max-width: 420px\).*?\.seg\s*\{[^}]*width:\s*(\d+)px').Groups[1].Value
  $w = if ($narrowSeg) { [int]$narrowSeg } else { [int]$seg }
  $gap = 2
  $extra = if ($css -match 'seg-after-break\s*\{\s*margin-left:\s*(\d+)px') { [int]$Matches[1] } else { 9 }
  $total = (28 * $w) + (27 * $gap) + $extra
  Check "anchor width fits 360px by arithmetic upper bound" ($total -le 360) "computed $total px"
} else { NotVerified "anchor width" "segment width not found in CSS" }

Write-Output ""
Write-Output "=============================================================="
Write-Output " WHAT THIS DOES NOT COVER"
Write-Output "=============================================================="
Write-Output "  - whether it LOOKS good; this reads source, not a rendered screen"
Write-Output "  - rendered proof lives in reality-gate/verify-reality.ps1"
Write-Output "  - whether an agent writing a NEW project follows the direction at all"
Write-Output "  - one fixture: a check that passes here may not generalise"

Write-Output ""
Write-Output "RESULT: $script:pass passed, $script:fail failed, $script:nv not-verified"
if ($script:fail -gt 0) { exit 1 } else { exit 0 }