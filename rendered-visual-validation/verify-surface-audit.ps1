# verify-surface-audit.ps1 - structural + contrast audit of the REAL generated
# surface, plus a decoded-pixel check on the captured screenshots.
# ASCII, PS 5.1. Exit 0 green / 1 red.
$ErrorActionPreference = "Stop"
$Lab = 'C:\laragon\www\ai-workbench-lab\rendered-visual-validation'
$Surface = Join-Path $Lab 'surface-B2-login'
$Shots = Join-Path $Lab 'screenshots'
$Ev = Join-Path $Lab 'surface-audit-evidence.txt'
$total = 0; $pass = 0; $fail = 0; $log = @()
function Check($n, $c, $d) {
  $script:total++
  if ($c) { $script:pass++; $script:log += "PASS $n" } else { $script:fail++; $script:log += "FAIL $n :: $d" }
}
function ReadDoc($n) { return [IO.File]::ReadAllText((Join-Path $Surface $n), [Text.Encoding]::UTF8) }
$html = ReadDoc 'login.html'
$css = ReadDoc 'styles.css'
$js = ReadDoc 'login.js'

# ---- contrast: compute WCAG ratios from the ACTUAL token values ---------
function HexToRgb([string]$hex) {
  $h = $hex.TrimStart('#')
  if ($h.Length -eq 3) { $h = $h[0] + $h[0] + $h[1] + $h[1] + $h[2] + $h[2] }
  return @([Convert]::ToInt32($h.Substring(0,2),16), [Convert]::ToInt32($h.Substring(2,2),16), [Convert]::ToInt32($h.Substring(4,2),16))
}
function Luminance([string]$hex) {
  $c = HexToRgb $hex
  $f = @()
  foreach ($v in $c) {
    $s = $v / 255.0
    $f += $(if ($s -le 0.03928) { $s / 12.92 } else { [Math]::Pow((($s + 0.055) / 1.055), 2.4) })
  }
  return (0.2126 * $f[0]) + (0.7152 * $f[1]) + (0.0722 * $f[2])
}
function Ratio([string]$a, [string]$b) {
  $l1 = Luminance $a; $l2 = Luminance $b
  if ($l1 -lt $l2) { $t = $l1; $l1 = $l2; $l2 = $t }
  return [Math]::Round((($l1 + 0.05) / ($l2 + 0.05)), 2)
}
function Token([string]$name) {
  $m = [regex]::Match($css, "--$([regex]::Escape($name)):\s*(#[0-9a-fA-F]{3,8})")
  if ($m.Success) { return $m.Groups[1].Value }
  return ""
}
$tPaper = Token 'paper'; $tInk = Token 'ink'; $tMuted = Token 'muted'
$tAccent = Token 'accent'; $tDanger = Token 'danger'; $tControl = Token 'control-line'
$tHair = Token 'hairline'; $tRaised = Token 'paper-raised'
Check "audit: tokens resolved from the real stylesheet" (($tPaper -ne '') -and ($tInk -ne '') -and ($tAccent -ne '')) "paper=$tPaper ink=$tInk accent=$tAccent"

$rInk = Ratio $tInk $tPaper
Check "A11Y body text ink/paper >= 4.5 (AA normal)" ($rInk -ge 4.5) "ratio=$rInk"
$rMuted = Ratio $tMuted $tPaper
Check "A11Y muted text >= 4.5 (AA normal)" ($rMuted -ge 4.5) "ratio=$rMuted"
$rAccentBtn = Ratio $tRaised $tAccent
Check "A11Y primary button label >= 4.5 (AA normal)" ($rAccentBtn -ge 4.5) "ratio=$rAccentBtn"
$rControl = Ratio $tControl $tPaper
Check "A11Y control boundary >= 3:1 (WCAG 1.4.11)" ($rControl -ge 3.0) "ratio=$rControl"
$rHair = Ratio $tHair $tPaper
Check "A11Y decorative hairline is NOT relied on (may be < 3:1 by design)" ($rHair -lt 3.0) "ratio=$rHair"
$rDanger = Ratio $tDanger $tPaper
Check "A11Y error text >= 4.5" ($rDanger -ge 4.5) "ratio=$rDanger"

# ---- focus visibility: every interactive control must have focus-visible --
# Count per interactive selector, not a total: a total cannot tell whether the
# INPUT forgot its ring while the button has two.
$interactive = @('field__input','reveal','action','alert')
$missingFocus = @()
foreach ($sel in $interactive) {
  # The state lives in the SELECTOR, not the body, so match the rule header.
  $has = ($css -match ("(?m)^\." + $sel + ":focus-visible\s*\{"))
  if (-not $has) { $missingFocus += $sel }
}
Check "FOCUS focus-visible present on every interactive control" ($missingFocus.Count -eq 0) ("missing=" + ($missingFocus -join ','))
$focusRules = @([regex]::Matches($css, ':focus-visible')).Count
Check "FOCUS focus-visible rule count >= 4" ($focusRules -ge 4) "count=$focusRules"
Check "FOCUS outline uses 2px solid, never none" (($css -match ':focus-visible\s*\{[^}]*outline:\s*2px') -and ($css -notmatch 'outline:\s*(none|0)\s*;')) ""

# ---- state coverage in real CSS ----------------------------------------
foreach ($s in @('hover', 'focus-visible', 'disabled', 'aria-invalid')) {
  Check "STATE css defines a $s state" ($css -match $s) ""
}
# A stateful toggle expresses "pressed" via aria-pressed, not :active alone.
# :active is a transient press, aria-pressed is the real on/off state.
$hasPressed = ($html -match 'aria-pressed') -and ($js -match "aria-pressed")
Check "STATE pressed state expressed via aria-pressed on the toggle" $hasPressed ""
Check "STATE aria-pressed actually flips in the script" ($js -match "pressed = !|aria-pressed',|setAttribute\('aria-pressed'") ""
Check "STATE loading/pending state exists" (($css -match 'action__spinner') -and ($js -match 'spinner')) ""
Check "STATE success path exists" ($js -match "status\s*===?\s*'success'|success") ""
Check "STATE error path exists" (($html -match 'role="alert"') -and ($js -match 'error')) ""
Check "STATE empty/absent message exists (noscript + note)" (($html -match 'noscript') -and ($html -match 'role="status"')) ""

# ---- responsive: no fixed widths, min-height on touch target -----------
Check "RESP no fixed pixel width on the form column" (($css -match 'max-width:\s*25rem') -and ($css -notmatch 'width:\s*\d{3,}px')) ""
Check "RESP primary action min-height >= 44px (touch target)" ($css -match 'min-height:\s*44px') ""
Check "RESP viewport meta present" ($html -match 'name="viewport"') ""
Check "RESP uses dvh with vh fallback" (($css -match '100vh') -and ($css -match '100dvh')) ""

# ---- semantic structure ------------------------------------------------
Check "SEM one h1" (@([regex]::Matches($html, '<h1')).Count -eq 1) ""
Check "SEM every input has a bound label" (([regex]::Matches($html, '<label[^>]*for="([^"]+)"')).Count -eq @([regex]::Matches($html, '<input')).Count) ""
Check "SEM errors use role=alert / status, not color alone" (($html -match 'role="alert"') -and ($html -match 'aria-live|role="status"')) ""
Check "SEM toggle button exposes aria-pressed" ($html -match 'aria-pressed') ""
Check "SEM inputs carry autocomplete" (($html -match 'autocomplete="username"') -and ($html -match 'autocomplete="current-password"')) ""

# ---- reduced motion -----------------------------------------------------
Check "MOTION prefers-reduced-motion honored" ($css -match 'prefers-reduced-motion') ""
Check "MOTION motion is functional only (spinner), no decorative keyframes" (@([regex]::Matches($css, '@keyframes')).Count -eq 1) ""

# ---- anti-slop on the REAL output --------------------------------------
Check "SLOP no gradient anywhere" ($css -notmatch '(?i)gradient') ""
Check "SLOP no box-shadow stacking" ($css -notmatch '(?i)box-shadow') ""
Check "SLOP no glass/blur/backdrop-filter" ($css -notmatch '(?i)backdrop-filter|blur\(') ""
Check "SLOP no generic AI purple" ($css -notmatch '(?i)#8b5cf6|#a855f7|#7c3aed|purple|violet') ""
# Accent discipline: the filled/solid accent surfaces are what reads as "the
# accent dominates". An accent-coloured focus ring and an accent-coloured link
# are correct reuse, and are checked separately.
# FINDING (kept failing on purpose): the generated surface has TWO accent-filled
# elements (the 28x2 .mark rule and the .action button) while its own
# UI-DESIGN.md states "the accent appears once per view (the primary button)".
# This is a real contradiction between stated intent and implementation.
# It is NOT doctored away: the surface is evidence, and editing it to make an
# audit green would destroy the artifact under review.
$accentFills = @([regex]::Matches($css, 'background:\s*var\(--accent\)')).Count
Check "SLOP accent fill count matches the surface's own stated rule (<=1)" ($accentFills -le 1) "fills=$accentFills (mark rule + action button)"
$uiDesign = ReadDoc 'UI-DESIGN.md'
Check "FINDING: UI-DESIGN.md claims a single accent appearance" ($uiDesign -match 'accent appears once per view') "claim present -> implementation contradicts it"
Check "SLOP accent on focus ring / link is reuse, not decoration" (($css -match ':focus-visible\s*\{[^}]*outline:\s*2px solid var\(--accent\)') -and ($css -match '\.reveal[^}]*color:\s*var\(--accent\)')) ""
$accentDeco = @([regex]::Matches($css, '(?m)^\.mark\s*\{[^}]*background:\s*var\(--accent\)')).Count
Check "SLOP the accent rule is a single signature motif, not a repeat" ($accentDeco -eq 1) "count=$accentDeco"
Check "SLOP not a card grid (no grid of repeated panels)" ($html -notmatch 'class="[^"]*card[s]?\b') ""
Check "SLOP no fake metrics / charts / badges" ($html -notmatch '(?i)chart|metric|badge|sparkline') ""
Check "SLOP has hierarchy (eyebrow + title + lede)" (($html -match 'eyebrow') -and ($html -match 'signin__title') -and ($html -match 'signin__lede')) ""

# ---- screenshot evidence ----------------------------------------------
$expected = @('B2-login-default-375.png','B2-login-default-768.png','B2-login-default-1024.png','B2-login-default-1280.png','B2-login-reduced-motion-1280.png')
foreach ($e in $expected) {
  $p = Join-Path $Shots $e
  $ok = (Test-Path -LiteralPath $p) -and ((Get-Item $p).Length -gt 5000)
  Check "SHOT $e captured from the real render" $ok ("exists=" + (Test-Path $p))
}
# A PNG that is one flat colour would be a fabricated/blank capture.
Add-Type -AssemblyName System.Drawing
foreach ($e in $expected) {
  $p = Join-Path $Shots $e
  if (-not (Test-Path $p)) { continue }
  $bmp = New-Object System.Drawing.Bitmap $p
  $colors = @{}
  for ($y = 0; $y -lt $bmp.Height; $y += 7) {
    for ($x = 0; $x -lt $bmp.Width; $x += 7) {
      $c = $bmp.GetPixel($x, $y).ToArgb()
      $colors[$c] = 1
    }
  }
  $distinct = $colors.Count
  $bmp.Dispose()
  Check "SHOT $e has real content (distinct colours > 20)" ($distinct -gt 20) "distinct=$distinct"
}

$log | ForEach-Object { Write-Output $_ }
Write-Output ("TOTAL: $total PASSED: $pass FAILED: $fail")
[IO.File]::WriteAllLines($Ev, $log)
if ($fail -gt 0) { exit 1 } else { exit 0 }