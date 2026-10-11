# verify-track-belajar.ps1 - render the reference implementation and check the
# promise DESIGN-DIRECTION.md makes about it.
#
# Run: powershell -ExecutionPolicy Bypass -File verify-track-belajar.ps1
#
# This closes the chain that was missing entirely:
#   direction recorded  ->  design-direction-check.ps1   (a decision was made)
#   decision implemented -> design-commitment-check.ps1 (it reached the source)
#   it works when rendered -> THIS FILE                   (it survives a browser)
#
# A direction that was written, implemented, and then found to overflow a phone
# is still a failure. Source reading cannot see that, so the last link has to be
# a real render. This is the "observe after act" rule applied to the design tier.

$ErrorActionPreference = "Continue"
$Lab = Split-Path -Parent $MyInvocation.MyCommand.Path
$Root = Split-Path -Parent $Lab
$CaseDir = Join-Path $Root "design-lab-corpus\track-belajar"
$Node = "node"
$Port = 8793

$script:pass = 0; $script:fail = 0; $script:nv = 0
function Check([string]$n, [bool]$c, [string]$d = "") {
  if ($c) { $script:pass++; Write-Output "PASS  $n" } else { $script:fail++; Write-Output "FAIL  $n  $d" }
}
function NotVerified([string]$n, [string]$r) { $script:nv++; Write-Output "NOTVERIFIED  $n  -- $r" }

Write-Output "== 0. Preflight =="
Check "direction exists" (Test-Path (Join-Path $CaseDir "DESIGN-DIRECTION.md"))
Check "artifact exists" (Test-Path (Join-Path $CaseDir "index.html"))
Check "probe exists" (Test-Path (Join-Path $Lab "reality-probe.mjs"))
Check "playwright available" (Test-Path (Join-Path $Lab "node_modules\playwright\package.json"))

$cfgPath = Join-Path $Lab "probe.track-belajar.json"
if (-not (Test-Path $cfgPath)) {
  Write-Output "RESULT: ABORTED - probe config missing"; exit 2
}
# Point the config at this run's port so a stale value cannot silently target the
# wrong server.
$cfg = Get-Content $cfgPath -Raw | ConvertFrom-Json
$cfg.url = "http://127.0.0.1:$Port/track-belajar/index.html"
$runCfg = Join-Path $Lab "reality-evidence\track-belajar.run.json"
New-Item -ItemType Directory -Path (Split-Path -Parent $runCfg) -Force | Out-Null
$cfg | ConvertTo-Json -Depth 8 | Set-Content $runCfg -Encoding UTF8
$outFile = Join-Path $Lab "reality-evidence\track-belajar.json"
Remove-Item $outFile -Force -ErrorAction SilentlyContinue   # never read a stale file

Write-Output ""
Write-Output "== 1. Serve and render =="
$job = Start-Job -ScriptBlock {
  param($lab, $corpus, $port)
  Set-Location $lab
  node serve-fixtures.mjs $port $corpus
} -ArgumentList $Lab, (Join-Path $Root "design-lab-corpus"), $Port
Start-Sleep -Seconds 2
try {
  $p = Start-Process -FilePath $Node `
    -ArgumentList @((Join-Path $Lab "reality-probe.mjs"), "--config", $runCfg, "--out", $outFile) `
    -Wait -PassThru -NoNewWindow -RedirectStandardError (Join-Path $Lab "reality-evidence\track-belajar.err.txt")
  $ok = (Test-Path $outFile) -and ((Get-Item $outFile).Length -gt 100)
  Check "probe produced evidence THIS run" $ok $(if ($ok) { "" } else { "exit=$($p.ExitCode) " + (Get-Content (Join-Path $Lab "reality-evidence\track-belajar.err.txt") -Raw -ErrorAction SilentlyContinue) })
} finally {
  Stop-Job $job -ErrorAction SilentlyContinue; Remove-Job $job -Force -ErrorAction SilentlyContinue
}
if (-not $ok) { Write-Output ""; Write-Output "RESULT: ABORTED - no render evidence"; exit 2 }

$j = Get-Content $outFile -Raw | ConvertFrom-Json

Write-Output ""
Write-Output "== 1b. The page under test actually exists =="
# This check exists because a green run was once produced from a 404 page. A
# 404 has no overflow, no contrast failure and no focus problem, so every other
# check below passed -- on an error document. Refusing non-2xx is what stops a
# broken URL from reading as a healthy render.
Check "the document under test returned 2xx" ($j.mainStatus -ge 200 -and $j.mainStatus -lt 300) "HTTP $($j.mainStatus) for $($j.mainUrl) -- every measurement below would be of an error page"

Write-Output ""
Write-Output "== 2. The direction promised the anchor never overflows =="
$overflow = @($j.viewports | Where-Object { $_.hasHorizontalOverflow })
Check "no horizontal overflow at any of $($j.viewports.Count) viewports" ($overflow.Count -eq 0) ("overflow at: " + (($overflow | ForEach-Object { "$($_.name)px (+$($_.overflowPx))" }) -join ', '))
$worst = $j.viewports | Sort-Object overflowPx -Descending | Select-Object -First 1
Write-Output ("      tightest viewport " + $worst.name + "px: scrollWidth " + $worst.scrollWidth + " vs innerWidth " + $worst.innerWidth)

Write-Output ""
Write-Output "== 3. Colour promises, measured after compositing =="
$cf = @($j.viewports | ForEach-Object { $_.contrast } | Where-Object { $_.verdict -eq "FAIL" })
Check "every composited colour pair clears WCAG 2.2 AA" ($cf.Count -eq 0) ("$($cf.Count) failing pair(s)")
if ($cf.Count -gt 0) { $cf | Select-Object -First 4 | ForEach-Object { Write-Output ("      " + $_.label + " = " + $_.ratio + ":1, needs " + $_.required + ":1 at " + $_.fontPx + "px") } }
$unv = @($j.viewports | ForEach-Object { $_.contrast } | Where-Object { $_.verdict -eq "UNVERIFIED" })
if ($unv.Count -gt 0) { Write-Output ("      " + $unv.Count + " pair(s) reported UNVERIFIED rather than guessed") }

Write-Output ""
Write-Output "== 4. Behaviour the direction promised =="
Check "no console errors" (@($j.consoleErrors).Count -eq 0) ($j.consoleErrors -join '; ')
if (@($j.failedRequests).Count -gt 0) { Write-Output ("      failing URLs: " + (($j.failedRequests | Select-Object -Unique) -join '; ')) }
Check "no page errors" (@($j.pageErrors).Count -eq 0) ($j.pageErrors -join '; ')
$btn = @($j.focus | Where-Object { $_.target -match 'button' })
Check "keyboard reaches the primary action" ($btn.Count -gt 0) "the start button was never focused in $($j.focus.Count) tabs"
Check "the focused action has a visible indicator" (@($j.focus | Where-Object { $_.target -match 'button' -and $_.visible }).Count -gt 0) "no visible focus indicator measured on the button"

Write-Output ""
Write-Output "== 5. The anchor actually renders 28 segments =="
# The thread is data-driven; if the script did not run, the anchor is an empty
# <ol> and the whole promise of the direction is unfulfilled while every other
# check above still passes.
$dc = $j.domCounts
if ($dc) {
  Write-Output ("      segments=" + $dc.segments.count + "  missed=" + $dc.missed.count + "  afterBreak=" + $dc.afterBreak.count + "  threadHeight=" + $dc.thread.firstHeight)
  Check "all 28 thread segments rendered" ($dc.segments.count -eq 28) "rendered $($dc.segments.count)"
  Check "a missed day is rendered" ($dc.missed.count -ge 1) "none rendered"
  Check "post-break segments are marked" ($dc.afterBreak.count -ge 1) "none rendered"
  Check "exactly ONE segment is set apart at the tear" ($dc.resumed.count -eq 1) "$($dc.resumed.count) segments carry the gap margin -- the tear is one gap, not one per resumed day"
  Check "the thread has real height, not a collapsed box" ($dc.thread.firstHeight -gt 10) "height $($dc.thread.firstHeight)"
} else { NotVerified "thread segment count" "the probe returned no domCounts" }
$segSel = ".seg"
$segCount = $null
$probe2 = @"
const { chromium } = require('playwright');
(async () => {
  const b = await chromium.launch({ channel: 'msedge' });
  const p = await b.newPage({ viewport: { width: 375, height: 812 } });
  await p.goto('http://127.0.0.1:$Port/track-belajar/index.html', { waitUntil: 'load' });
  const out = await p.evaluate(() => {
    const segs = document.querySelectorAll('.seg');
    const missed = document.querySelectorAll('.seg-missed');
    const after = document.querySelectorAll('.seg-after-break');
    const cs = segs[0] ? getComputedStyle(segs[0]) : null;
    return { segs: segs.length, missed: missed.length, after: after.length,
             threadH: document.querySelector('.thread') ? document.querySelector('.thread').getBoundingClientRect().height : 0 };
  });
  await b.close();
  console.log(JSON.stringify(out));
})();
"@
$tmp = Join-Path $Lab "reality-evidence\_segcount.cjs"
[System.IO.File]::WriteAllText($tmp, ($probe2 -replace "`r`n", "`n"))
# Block B runs after section 1's `finally` stopped the fixture server, and this
# file sits under an ancestor package.json declaring "type": "module" -- so it
# needs BOTH a .cjs extension and a server of its own. The ESM error fires at
# require() time and hides the connection-refused behind it, which is why
# fixing only the extension would move this failure rather than clear it.
$job2 = Start-Job -ScriptBlock {
  param($lab, $corpus, $port)
  Set-Location $lab
  node serve-fixtures.mjs $port $corpus
} -ArgumentList $Lab, (Join-Path $Root "design-lab-corpus"), $Port
Start-Sleep -Seconds 2
try {
  $segOut = & node $tmp 2>&1 | Select-Object -Last 1
} finally {
  Stop-Job $job2 -ErrorAction SilentlyContinue
  Remove-Job $job2 -Force -ErrorAction SilentlyContinue
}
try { $segJ = $segOut | ConvertFrom-Json } catch { $segJ = $null }
if ($segJ) {
  Write-Output ("      segments=" + $segJ.segs + "  missed=" + $segJ.missed + "  afterBreak=" + $segJ.after + "  threadHeight=" + $segJ.threadH)
  Check "all 28 thread segments rendered" ($segJ.segs -eq 28) "rendered $($segJ.segs)"
  Check "a missed day is rendered" ($segJ.missed -ge 1) "none rendered"
  Check "the post-break segment is set apart" ($segJ.after -ge 1) "none rendered -- the tear is invisible"
  Check "the thread has real height, not a collapsed box" ($segJ.threadH -gt 10) "height $($segJ.threadH)"
} else {
  NotVerified "thread segment count" "could not run the segment probe: $segOut"
}

Write-Output ""
Write-Output "=============================================================="
Write-Output " WHAT THIS DOES NOT COVER"
Write-Output "=============================================================="
Write-Output "  - whether the design is BEAUTIFUL or actually good; only that it"
Write-Output "    is legible, unclipped, reachable and does what it promised"
Write-Output "  - visual regression against a stored screenshot baseline"
Write-Output "  - any project other than this one reference implementation"
Write-Output "  - whether an agent starting a NEW project reproduces this"

Write-Output ""
Write-Output "RESULT: $script:pass passed, $script:fail failed, $script:nv not-verified"
if ($script:fail -gt 0) { exit 1 } else { exit 0 }