# L1-drill.ps1 — C2 live run L1 step 2: EXECUTE snapshot-cap drill (LAB-ONLY).
# ASCII only. PowerShell 5.1. Temp targets only. Real mutation + asserts.
$ErrorActionPreference = "Stop"
. 'C:\laragon\www\ai-workbench-lab\productization-core\src\ProductCore.ps1'
. 'C:\laragon\www\ai-workbench-lab\productization-core\src\Installer.ps1'
$stamp = (Get-Date).ToUniversalTime().ToString("yyyyMMddTHHmmssZ")
$WorkRoot = Join-Path $env:TEMP ("wbclose-live-" + $stamp)
New-Item -ItemType Directory -Path $WorkRoot | Out-Null
$Fix = 'C:\laragon\www\ai-workbench-lab\productization-core\fixtures'
$T = Join-Path $WorkRoot "target-snap"
Write-Output ("WORKROOT=" + $WorkRoot)
$r1 = Invoke-WbCoreInstall -SourceDir (Join-Path $Fix "mock-source") -Target $T -WorkRoot $WorkRoot
Write-Output ("INSTALL=" + $r1.outcome)
$r2 = Invoke-WbCoreUpdate -SourceDir (Join-Path $Fix "mock-source-v110") -Target $T -WorkRoot $WorkRoot
Write-Output ("UPDATE=" + $r2.outcome)
$s2 = New-WbCoreSnapshot -Target $T -WorkRoot $WorkRoot
$s3 = New-WbCoreSnapshot -Target $T -WorkRoot $WorkRoot
Start-Sleep -Seconds 2
$s4 = New-WbCoreSnapshot -Target $T -WorkRoot $WorkRoot
Write-Output ("EXTRA_SNAPSHOTS=3")
$snapDir = Join-Path $T "snapshots"
$active = @(Get-ChildItem -LiteralPath $snapDir -Directory | Where-Object { $_.Name -notlike "_retired-*" })
$retired = @(Get-ChildItem -LiteralPath $snapDir -Directory | Where-Object { $_.Name -like "_retired-*" })
Write-Output ("ACTIVE=" + $active.Count)
Write-Output ("RETIRED=" + $retired.Count)
$v = Invoke-WbCoreVerifyTarget -Target $T -WorkRoot $WorkRoot
Write-Output ("VERIFY=" + $v.ok)
$m = Read-WbCoreJson -LiteralPath (Join-Path $T "install-manifest.json")
Write-Output ("VERSION=" + $m.version)
Write-Output ("LIFECYCLE=" + $m.lifecycle)
if ($active.Count -eq 3 -and $retired.Count -eq 1 -and $v.ok -and $m.version -eq "1.1.0") {
  Write-Output "DRILL_RESULT=PASS"
} else {
  Write-Output "DRILL_RESULT=FAIL"
  exit 1
}
