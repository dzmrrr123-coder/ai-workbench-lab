# verify-relpath.ps1 - regression for the short-path (8.3) install corruption.
# Defect found 2026-10-01 during the v1.2.0 release: installing from a payload
# path whose length differs from Get-ChildItem's long FullName sliced the path
# mid-string and nested the whole payload one level down, while still reporting
# INSTALLED and HEALTHY.
$ErrorActionPreference = "Stop"
$Core = 'C:\laragon\www\ai-workbench-lab\productization-core'
. (Join-Path $Core 'src\ProductCore.ps1')
. (Join-Path $Core 'src\C2Ownership.ps1')
. (Join-Path $Core 'src\Installer.ps1')
. (Join-Path $Core 'src\Doctor.ps1')
. (Join-Path $Core 'src\Repair.ps1')
$Out = 'C:\laragon\www\ai-workbench-lab\productization-core\tests\relpath-evidence.txt'
$total = 0; $pass = 0; $fail = 0; $log = @()
function Check($n, $c, $d) {
  $script:total++
  if ($c) { $script:pass++; $script:log += "PASS $n" } else { $script:fail++; $script:log += "FAIL $n :: $d" }
}

$work = Join-Path $env:TEMP ("relpath-" + (Get-Date -Format "HHmmss"))
New-Item -ItemType Directory -Path $work -Force | Out-Null

# Build a minimal but real payload: nested dirs prove the rel logic, not a flat file.
$src = Join-Path $work 'doctrine'
New-Item -ItemType Directory -Path (Join-Path $src 'agents') -Force | Out-Null
New-Item -ItemType Directory -Path (Join-Path $src 'skills\design-engine') -Force | Out-Null
[IO.File]::WriteAllText((Join-Path $src 'version.txt'), "1.2.0`r`n")
[IO.File]::WriteAllText((Join-Path $src 'AGENTS.md'), "# agents")
# A JSON registry keeps the fixture representative: without one the doctor
# legitimately warns "nothing to parse", which is not what this test is about.
[IO.File]::WriteAllText((Join-Path $src 'capability-graph.json'), '{ "capabilities": [] }')
[IO.File]::WriteAllText((Join-Path $src 'agents\orchestrator.md'), "# orchestrator")
[IO.File]::WriteAllText((Join-Path $src 'skills\design-engine\SOUL.md'), "# soul")

# T1. the helper is exact for long paths
$long = (Get-Item -LiteralPath $src).FullName
$rel = Get-WbCoreRelPath -Base $src -Full (Join-Path $src 'agents\orchestrator.md')
Check "T1 long base gives the exact relative path" ($rel -eq 'agents\orchestrator.md') "got=$rel"

# T2. an 8.3 short base must give the SAME relative path
$short = (& cmd.exe /c ('for %I in ("' + $src + '") do @echo %~sI') 2>$null | Select-Object -First 1).Trim()
$shortDiffers = ($short -ne $long)
$log += ("short=$short")
$log += ("long =$long")
$log += ("lengths differ=" + $shortDiffers)
if ($shortDiffers) {
  $relShort = Get-WbCoreRelPath -Base $short -Full (Join-Path $long 'agents\orchestrator.md')
  Check "T2 short(8.3) base gives the SAME relative path" ($relShort -eq 'agents\orchestrator.md') "got=$relShort"
  # The old buggy expression, for contrast: it must be wrong, proving the test bites.
  $naive = (Join-Path $long 'agents\orchestrator.md').Substring($short.Length)
  Check "T2 the old naive expression is genuinely wrong here" ($naive -ne 'agents\orchestrator.md') "naive=$naive"
} else {
  Check "T2 short/long path test available on this machine" $false "TEMP is not an 8.3 path; test cannot bite here"
}

# T3. end-to-end install from the SHORT base must produce a FLAT layout
$tgt = Join-Path $work 'wb'
$srcArg = if ($shortDiffers) { $short } else { $src }
$r = Invoke-WbCoreInstall -SourceDir $srcArg -Target $tgt -WorkRoot $work
Check "T3 install succeeds" ($r.outcome -eq 'INSTALLED') ("outcome=" + $r.outcome + " " + (@($r.findings) -join '; '))
Check "T3 installed tree is FLAT (no doctrine/ nesting)" (-not (Test-Path -LiteralPath (Join-Path $tgt 'doctrine'))) "nested detected"
Check "T3 orchestrator landed at the root" (Test-Path -LiteralPath (Join-Path $tgt 'agents\orchestrator.md')) ""
Check "T3 nested skill layout preserved" (Test-Path -LiteralPath (Join-Path $tgt 'skills\design-engine\SOUL.md')) ""
$m = Read-WbCoreJson -LiteralPath (Join-Path $tgt 'install-manifest.json')
$paths = @($m.files | ForEach-Object { $_.path })
Check "T3 manifest lists flat relative paths" ((@($paths | Where-Object { $_ -like 'doctrine/*' -or $_ -like 'doctrine\*' })).Count -eq 0) (($paths | Select-Object -First 5) -join ', ')

# T4. the doctor must not report phantom extra files for that layout
$d = Invoke-WbCoreDoctor -Target $tgt -WorkRoot $work -SourceDir $src
$log += ("T4 status=" + $d.status)
foreach ($f in @($d.findings)) { $log += ("T4 finding: " + $f.severity + " | " + $f.message) }
Check "T4 doctor reports HEALTHY on the flat layout" ($d.status -eq 'HEALTHY') ("status=" + $d.status + " " + (@($d.findings | ForEach-Object { $_.message }) -join '; '))

$log | ForEach-Object { Write-Output $_ }
Write-Output ("TOTAL: $total PASSED: $pass FAILED: $fail")
[IO.File]::WriteAllLines($Out, $log)
if ($fail -gt 0) { exit 1 } else { exit 0 }