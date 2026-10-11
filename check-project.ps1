# check-project.ps1 - run the rendered-reality gate against ANY project.
#
# Run:
#   powershell -ExecutionPolicy Bypass -File check-project.ps1 -ProjectDir <path> [-Url <url>] [-Port 8801]
#
# WHY THIS EXISTS
#
# Until now every gate in this lab proved one thing: that the DETECTOR works.
# verify-reality.ps1 runs known-bad and conformant fixtures. That is the correct
# way to trust an instrument, and it is not the same as using the instrument.
#
# Nothing could check a real project. So the strongest layer this workbench built
# -- the one that catches what source reading cannot see -- was unreachable to
# the people it was built for. This closes that.
#
# DISCOVERY, NOT CONFIGURATION
# A project does not have to know this file exists. Point it at a directory and
# it serves the page, chooses a default viewport sweep, reads whatever selectors
# it can find, and reports what it measured. A project that wants its own
# declarations drops a `REALITY.config.json` beside it and they are used instead.
#
# HONEST LIMITS (printed every run, never implied)
#   - source-level: no verdict about whether the design is any good
#   - structural contrast only; gradients/canvas/images report UNVERIFIED
#   - no visual-regression baseline, no assistive technology, no
#     prefers-reduced-motion / forced-colors pass

param(
  [Parameter(Mandatory = $true)][string]$ProjectDir,
  [string]$Url = "",
  [int]$Port = 8801,
  [string]$Entry = ""
)

$ErrorActionPreference = "Continue"
$Lab = Split-Path -Parent $MyInvocation.MyCommand.Path
$Probe = Join-Path $Lab "reality-gate\reality-probe.mjs"
$Server = Join-Path $Lab "reality-gate\serve-fixtures.mjs"

$script:pass = 0; $script:fail = 0; $script:nv = 0
function Check([string]$n, [bool]$c, [string]$d = "") {
  if ($c) { $script:pass++; Write-Output "PASS  $n" } else { $script:fail++; Write-Output "FAIL  $n  $d" }
}
function NotVerified([string]$n, [string]$r) { $script:nv++; Write-Output "NOTVERIFIED  $n  -- $r" }
function Section([string]$t) { Write-Output ""; Write-Output "== $t ==" }

$ProjectDir = (Resolve-Path -LiteralPath $ProjectDir -ErrorAction Stop).Path

Section "0. Preflight"
Check "the probe exists" (Test-Path $Probe) "missing: $Probe"
Check "playwright is installed" (Test-Path (Join-Path $Lab "reality-gate\node_modules\playwright\package.json")) "run: npm install --prefix reality-gate --no-save playwright"
Check "the project directory exists" (Test-Path $ProjectDir) $ProjectDir

if (-not $Entry) {
  $cands = @("index.html","app.html","src\index.html","public\index.html","dist\index.html","www\index.html")
  $Entry = $null
  foreach ($c in $cands) { if (Test-Path (Join-Path $ProjectDir $c)) { $Entry = $c; break } }
  if (-not $Entry) { $Entry = (Get-ChildItem $ProjectDir -Filter *.html -File -ErrorAction SilentlyContinue | Select-Object -First 1).Name }
}
if (-not $Entry) { Write-Output ""; Write-Output "RESULT: ABORTED - no HTML entry point found. Pass -Entry <file>."; exit 2 }
Write-Output ("      project : " + $ProjectDir)
Write-Output ("      entry   : " + $Entry)

# A project's own declarations, if it has them. Otherwise a sane default sweep.
$cfgPath = Join-Path $ProjectDir "REALITY.config.json"
$evDir = Join-Path $Lab "reality-evidence\projects"
New-Item -ItemType Directory -Path $evDir -Force | Out-Null
$outFile = Join-Path $evDir (($ProjectDir -replace '[:\\/]','_').Trim('_') + ".json")
Remove-Item $outFile -Force -ErrorAction SilentlyContinue

if (Test-Path $cfgPath) {
  $cfg = Get-Content $cfgPath -Raw | ConvertFrom-Json
  Write-Output ("      config  : REALITY.config.json (project-supplied)")
} else {
  Write-Output "      config  : DEFAULT sweep (this project declares none)"
  $cfg = [pscustomobject]@{
    viewports = @(
      @{name="360";w=360;h=780}, @{name="375";w=375;h=812}, @{name="639";w=639;h=900},
      @{name="640";w=640;h=900}, @{name="800";w=800;h=900}, @{name="1023";w=1023;h=900},
      @{name="1024";w=1024;h=900}, @{name="1280";w=1280;h=900}
    )
    targets = @(
      @{label="body text"; selector="p"}, @{label="heading"; selector="h1"},
      @{label="secondary text"; selector="small"}, @{label="link"; selector="a"}
    )
    focus = @{tabs = 5}
  }
}

$base = if ($Url) { $Url.TrimEnd('/') } else { "http://127.0.0.1:$Port" }
$cfg | Add-Member -NotePropertyName url -NotePropertyValue ("$base/$Entry") -Force
$cfg | Add-Member -NotePropertyName fixture -NotePropertyValue ("project:" + (Split-Path $ProjectDir -Leaf)) -Force
$runCfg = Join-Path $evDir "_run.json"
$cfg | ConvertTo-Json -Depth 8 | Set-Content $runCfg -Encoding UTF8

Section "1. Serve and render"
$job = $null
if (-not $Url) {
  $job = Start-Job -ScriptBlock { param($s, $port, $root) Set-Location $s; node serve-fixtures.mjs $port $root } `
    -ArgumentList (Split-Path $Server -Parent), $Port, $ProjectDir
  Start-Sleep -Seconds 2
}
try {
  $p = Start-Process -FilePath "node" -ArgumentList @($Probe, "--config", $runCfg, "--out", $outFile) `
    -Wait -PassThru -NoNewWindow -RedirectStandardError (Join-Path $evDir "_err.txt")
  $ok = (Test-Path $outFile) -and ((Get-Item $outFile).Length -gt 100)
  Check "probe produced evidence THIS run" $ok $(if ($ok) { "" } else { "exit=$($p.ExitCode) " + (Get-Content (Join-Path $evDir "_err.txt") -Raw -ErrorAction SilentlyContinue) })
} finally {
  if ($job) { Stop-Job $job -ErrorAction SilentlyContinue; Remove-Job $job -Force -ErrorAction SilentlyContinue }
}
if (-not $ok) { Write-Output ""; Write-Output "RESULT: ABORTED - no render evidence"; exit 2 }

$j = Get-Content $outFile -Raw | ConvertFrom-Json

Section "2. The page under test exists"
Check "the document returned 2xx" ($j.mainStatus -ge 200 -and $j.mainStatus -lt 300) "HTTP $($j.mainStatus) -- every measurement below would be of an error page"

Section "3. Horizontal overflow"
$ov = @($j.viewports | Where-Object { $_.hasHorizontalOverflow })
Check "no horizontal overflow at any of $($j.viewports.Count) viewports" ($ov.Count -eq 0) ("overflow at: " + (($ov | ForEach-Object { "$($_.name)px (+$($_.overflowPx))" }) -join ', '))

Section "4. Composited contrast (WCAG 2.2 AA)"
$cf = @($j.viewports | ForEach-Object { $_.contrast } | Where-Object { $_.verdict -eq "FAIL" })
Check "every measured colour pair clears AA" ($cf.Count -eq 0) "$($cf.Count) failing pair(s)"
if ($cf.Count -gt 0) {
  $cf | Select-Object -First 6 | ForEach-Object { Write-Output ("      " + $_.label + " " + $_.selector + " = " + $_.ratio + ":1 (needs " + $_.required + ":1 at " + $_.fontPx + "px) " + $_.fg + " on " + $_.bg) }
}
$unv = @($j.viewports | ForEach-Object { $_.contrast } | Where-Object { $_.verdict -eq "UNVERIFIED" })
if ($unv.Count -gt 0) { Write-Output ("      " + $unv.Count + " pair(s) reported UNVERIFIED rather than guessed (gradient/image surfaces)") }

Section "5. Declared behaviour"
$bpFails = @($j.viewports | ForEach-Object { $_.breakpoint } | Where-Object { $_.verdict -eq "FAIL" })
if ($cfg.PSObject.Properties.Name -contains 'expectedByViewport' -or ($j.viewports | ForEach-Object { $_.breakpoint }).Count -gt 0) {
  Check "every declared breakpoint behaves as declared" ($bpFails.Count -eq 0) "$($bpFails.Count) unmet"
} else {
  NotVerified "breakpoint reality" "this project declares no expected states, so nothing was measured"
}

Section "6. Keyboard and console"
Check "no console errors" (@($j.consoleErrors).Count -eq 0) (($j.consoleErrors | Select-Object -Unique) -join '; ')
Check "no page errors" (@($j.pageErrors).Count -eq 0) (($j.pageErrors | Select-Object -Unique) -join '; ')
if (@($j.failedRequests).Count -gt 0) { Write-Output ("      failing URLs: " + (($j.failedRequests | Select-Object -Unique) -join '; ')) }
$vis = @($j.focus | Where-Object { $_.target -ne 'body' })
if ($vis.Count -gt 0) {
  Check "every reachable control shows a focus indicator" (@($j.focus | Where-Object { $_.target -ne 'body' -and -not $_.visible }).Count -eq 0) "a focused control had no visible indicator"
} else { NotVerified "focus visibility" "tabbing reached nothing focusable" }

Write-Output ""
Write-Output "=============================================================="
Write-Output " WHAT THIS DOES NOT COVER"
Write-Output "=============================================================="
Write-Output "  - whether the design is GOOD; this measures, it does not judge taste"
Write-Output "  - visual regression against a stored screenshot baseline"
Write-Output "  - gradients, canvas, background images and shadows as pixels"
Write-Output "  - screen-reader announcement order (no assistive technology driven)"
Write-Output "  - prefers-reduced-motion / forced-colors"
Write-Output ("  evidence: " + (Split-Path $outFile -Leaf))
Write-Output ""
Write-Output "RESULT: $script:pass passed, $script:fail failed, $script:nv not-verified"
if ($script:fail -gt 0) { exit 1 } else { exit 0 }