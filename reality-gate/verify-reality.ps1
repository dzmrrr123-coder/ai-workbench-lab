# verify-reality.ps1 - self-test of the RENDERED-REALITY layer.
#
# Run: powershell -ExecutionPolicy Bypass -File verify-reality.ps1
#
# WHY THIS FILE EXISTS (human decision D1, 2026-10-02)
# The deterministic design layers read source text. EXPERIENCE-REALITY.md recorded
# that 3 of 6 findings existed ONLY when the page was actually rendered:
#   - a composited contrast failure on the accent-carrying badge (4.24:1, 12px)
#   - the primary signal entirely off-screen at phone width
#   - a content-stress result masked by a structural overflow
# Those were measured once, by hand, and never became a repeatable check.
# capture.ps1 said why: "--screenshot cannot give computed styles".
#
# So this suite drives the installed Edge through Playwright and takes real
# measurements. What it validates is the DETECTOR, not a product:
#   - the checks must go RED on the known-bad fixture
#   - the checks must go GREEN on the conformant fixture
#   - the same check id must not pass on both, or it measures nothing
#
# A gate that can only pass is decoration. That is the whole point of this file.

$ErrorActionPreference = "Stop"
$Lab = Split-Path -Parent $MyInvocation.MyCommand.Path
$Node = "node"
$Port = 8791
$Server = Join-Path $Lab "serve-fixtures.mjs"

$script:pass = 0
$script:fail = 0
$script:unverified = 0
function Check([string]$name, [bool]$cond, [string]$detail = "") {
  if ($cond) { $script:pass++; Write-Output "PASS  $name" }
  else { $script:fail++; Write-Output "FAIL  $name  $detail" }
}
function Section([string]$t) { Write-Output ""; Write-Output "== $t ==" }

# ---------------------------------------------------------------- 0. preflight
Section "0. Preflight"
Check "probe script exists" (Test-Path (Join-Path $Lab "reality-probe.mjs"))
Check "playwright library is installed locally" (Test-Path (Join-Path $Lab "node_modules\playwright\package.json"))
Check "known-bad fixture exists" (Test-Path (Join-Path $Lab "fixtures\known-bad\index.html"))
Check "conformant fixture exists" (Test-Path (Join-Path $Lab "fixtures\conformant\index.html"))
foreach ($n in @("probe.known-bad.json","probe.conformant.json")) {
  Check "config $n exists" (Test-Path (Join-Path $Lab $n))
}
Check "static server script exists" (Test-Path $Server)

if (-not (Test-Path (Join-Path $Lab "node_modules\playwright\package.json"))) {
  Write-Output ""
  Write-Output "RESULT: ABORTED - playwright is not installed, so every measurement below would be fiction."
  Write-Output "Fix: PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD=1 npm install --prefix <lab> --no-save playwright@1.56.0"
  exit 2
}

# ---------------------------------------------------------------- 1. serve
Section "1. Serve fixtures over real HTTP"
# file:// would not reproduce module/asset behaviour a real user gets.
$job = Start-Job -ScriptBlock {
  param($dir, $port)
  Set-Location $dir
  node serve-fixtures.mjs $port
} -ArgumentList $Lab, $Port
Start-Sleep -Seconds 2

$probeOut = @{}
try {
  $probe = Invoke-WebRequest -Uri "http://127.0.0.1:$Port/known-bad/index.html" -UseBasicParsing -TimeoutSec 10
  Check "fixtures served over http" ($probe.StatusCode -eq 200) "status $($probe.StatusCode)"
} catch {
  Check "fixtures served over http" $false $_.Exception.Message
}

# ---------------------------------------------------------------- 2. measure
Section "2. Measure both fixtures in a real browser"
try {
  foreach ($fx in @("known-bad","conformant")) {
    $outFile = Join-Path $Lab "reality-evidence\$fx.json"
    $cfg = Join-Path $Lab "probe.$fx.json"
    $errFile = Join-Path $Lab "reality-evidence\$fx.err.txt"
    New-Item -ItemType Directory -Path (Split-Path -Parent $outFile) -Force | Out-Null
    # Delete the previous run's evidence FIRST. Without this, a probe that
    # crashes leaves the last run's file in place and this suite reports it as
    # fresh evidence -- a green check resting on a stale file. That is precisely
    # the failure this workbench exists to prevent, so it is not optional here.
    Remove-Item $outFile -Force -ErrorAction SilentlyContinue
    $p = Start-Process -FilePath $Node `
      -ArgumentList @((Join-Path $Lab "reality-probe.mjs"), "--config", $cfg, "--out", $outFile) `
      -Wait -PassThru -NoNewWindow -RedirectStandardError $errFile
    $ok = (Test-Path $outFile) -and ((Get-Item $outFile).Length -gt 100)
    Check "$fx : probe produced evidence THIS run" $ok $(if ($ok) { "" } else { "exit=$($p.ExitCode) " + (Get-Content $errFile -Raw -ErrorAction SilentlyContinue) })
    if ($ok) {
      $fresh = Get-Content $outFile -Raw | ConvertFrom-Json
      Check "$fx : evidence is not older than this run" ($fresh.probedAt -ne $null) "no probedAt stamp"
      $probeOut[$fx] = $fresh
    }
  }
} finally {
  Stop-Job $job -ErrorAction SilentlyContinue
  Remove-Job $job -Force -ErrorAction SilentlyContinue
}

if (-not ($probeOut.ContainsKey("known-bad") -and $probeOut.ContainsKey("conformant"))) {
  Write-Output ""
  Write-Output "RESULT: ABORTED - no measurements. Nothing below could be read."
  exit 2
}

$bad  = $probeOut["known-bad"]
$good = $probeOut["conformant"]

# ---------------------------------------------------------------- 3. detection
Section "3. DETECTION: the known-bad fixture must go red"
# 3a. the composited contrast failure -- impossible to see in source text
$badBadge = $bad.viewports | ForEach-Object { $_.contrast } | Where-Object { $_.selector -eq ".badge-progress" -and $_.verdict -eq "FAIL" }
Check "known-bad: accent badge fails composited AA" (@($badBadge).Count -gt 0) "no FAIL measured at any viewport"
if (@($badBadge).Count -gt 0) {
  $b0 = @($badBadge)[0]
  Write-Output ("        measured ratio " + $b0.ratio + ":1 required " + $b0.required + ":1 at " + $b0.fontPx + "px on " + $b0.fg + " over " + $b0.bg)
}
# 3b. structural overflow on a phone
$badNarrow = $bad.viewports | Where-Object { $_.name -eq "375" }
Check "known-bad: horizontal overflow at 375px" ($badNarrow.hasHorizontalOverflow -eq $true) "scrollWidth $($badNarrow.scrollWidth) vs innerWidth $($badNarrow.innerWidth)"
if ($badNarrow.hasHorizontalOverflow) { Write-Output ("        overflow " + $badNarrow.overflowPx + "px at 375px") }
# 3c. the overflow must NOT be universal, or the check is not measuring anything
$badWide = $bad.viewports | Where-Object { $_.name -eq "1280" }
Check "known-bad: no overflow at 1280px (so the flag is width-specific)" ($badWide.hasHorizontalOverflow -eq $false) "scrollWidth $($badWide.scrollWidth)"
# 3d. declared-but-absent breakpoint behaviour
$badBp = $bad.viewports | ForEach-Object { $v = $_.name; $_.breakpoint | Where-Object { $_.verdict -eq "FAIL" } | ForEach-Object { [pscustomobject]@{ vp = $v; label = $_.label; expected = $_.expected; actual = $_.actual } } }
Check "known-bad: a declared breakpoint is not implemented" (@($badBp).Count -gt 0) "declared behaviour matched everywhere"
if (@($badBp).Count -gt 0) {
  $badBp | Select-Object -First 3 | ForEach-Object { Write-Output ("        at " + $_.vp + "px: " + $_.label + " expected " + $_.expected + ", was " + $_.actual) }
}
# 3e. the table head is declared hidden on narrow and is not
$badHead375 = $bad.viewports | Where-Object { $_.name -eq "375" } | ForEach-Object { $_.breakpoint } | Where-Object { $_.selector -eq ".complaints thead" }
Check "known-bad: table head declared hidden at 375px but is visible" (@($badHead375 | Where-Object { $_.verdict -eq "FAIL" }).Count -gt 0) "declared narrow rule unexpectedly honoured"

Section "4. CLEANLINESS: the conformant fixture must stay green"
$goodContrastFails = $good.viewports | ForEach-Object { $_.contrast } | Where-Object { $_.verdict -eq "FAIL" }
Check "conformant: every composited colour pair clears AA" (@($goodContrastFails).Count -eq 0) "$(@($goodContrastFails).Count) failing pair(s)"
$goodOverflow = $good.viewports | Where-Object { $_.hasHorizontalOverflow -eq $true }
Check "conformant: no horizontal overflow at any viewport" (@($goodOverflow).Count -eq 0) "$(($goodOverflow | ForEach-Object { $_.name }) -join ', ')"
$goodBpFails = $good.viewports | ForEach-Object { $_.breakpoint } | Where-Object { $_.verdict -eq "FAIL" }
Check "conformant: every declared breakpoint is implemented" (@($goodBpFails).Count -eq 0) "$(@($goodBpFails).Count) unmet declaration(s)"
$goodBp = $good.viewports | Where-Object { $_.name -eq "800" } | ForEach-Object { $_.breakpoint } | Where-Object { $_.selector -eq ".assignee" }
Check "conformant: assignee column really hides at 800px" (@($goodBp | Where-Object { $_.verdict -eq "PASS" }).Count -gt 0) "declared tablet rule not observed"

Section "5. DISCRIMINATION: one detector, two opposite verdicts"
# This is the check that makes the section-3 reds meaningful.
$badHasContrastFail = @($badBadge).Count -gt 0
$goodHasContrastFail = @($goodContrastFails).Count -gt 0
Check "contrast: red on bad AND green on good" ($badHasContrastFail -and -not $goodHasContrastFail) "bad=$badHasContrastFail good=$goodHasContrastFail"
$badHasOverflow = ($bad.viewports | Where-Object { $_.hasHorizontalOverflow }).Count -gt 0
$goodHasOverflow = ($good.viewports | Where-Object { $_.hasHorizontalOverflow }).Count -gt 0
Check "overflow: red on bad AND green on good" ($badHasOverflow -and -not $goodHasOverflow) "bad=$badHasOverflow good=$goodHasOverflow"
$badHasBpFail = @($badBp).Count -gt 0
$goodHasBpFail = @($goodBpFails).Count -gt 0
Check "breakpoint reality: red on bad AND green on good" ($badHasBpFail -and -not $goodHasBpFail) "bad=$badHasBpFail good=$goodHasBpFail"

Section "6. SPECIFICITY: the bad fixture is not bad at everything"
# A fixture that fails everything proves the detectors are hostile, not accurate.
$badFocus = $bad.focus | Where-Object { $_.target -match 'search' }
Check "known-bad: keyboard still reaches the search input" (@($badFocus).Count -gt 0) "focus never reached #search in $($bad.focus.Count) tabs"
Check "known-bad: focused element has a visible indicator" (@($bad.focus | Where-Object { $_.visible -eq $true }).Count -gt 0) "no visible focus indicator measured"
Check "known-bad: no console errors" (@($bad.consoleErrors).Count -eq 0) ($bad.consoleErrors -join '; ')
Check "known-bad: no page errors" (@($bad.pageErrors).Count -eq 0) ($bad.pageErrors -join '; ')
Check "conformant: no console errors" (@($good.consoleErrors).Count -eq 0) ($good.consoleErrors -join '; ')

Section "7. HONEST LIMITS: the probe must declare what it cannot see"
Check "probe declares its own limits" (@($bad.notMeasured).Count -ge 2) "expected the not-measured list to be populated"
Check "probe records the engine it actually used" ($bad.engine -match 'msedge') "engine='$($bad.engine)'"
Check "known-bad reports some verdicts as UNVERIFIED rather than silently passing" (@($bad.viewports | ForEach-Object { $_.contrast } | Where-Object { $_.verdict -in @('UNVERIFIED','NOT_APPLICABLE') }).Count -gt 0) "nothing was reported as unverified"

Write-Output ""
Write-Output "NOT VERIFIED by this suite (named, not skipped silently):"
Write-Output "  - visual regression against a stored screenshot baseline"
Write-Output "  - images, canvas, background-image gradients and shadow stacking as pixels"
Write-Output "  - whether a focus indicator is actually perceivable to a human"
Write-Output "  - screen-reader announcement order (no AT was driven)"
Write-Output "  - behaviour under prefers-reduced-motion / forced-colors"

Write-Output ""
Write-Output "RESULT: $script:pass passed, $script:fail failed"
if ($script:fail -gt 0) { exit 1 }