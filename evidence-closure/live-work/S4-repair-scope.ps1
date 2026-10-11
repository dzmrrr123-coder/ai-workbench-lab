# S4-repair-scope.ps1 — repair leaves unknown files untouched (LAB-ONLY).
# ASCII only. PowerShell 5.1. Temp targets only.
$ErrorActionPreference = "Stop"
. 'C:\laragon\www\ai-workbench-lab\productization-core\src\ProductCore.ps1'
. 'C:\laragon\www\ai-workbench-lab\productization-core\src\Installer.ps1'
. 'C:\laragon\www\ai-workbench-lab\productization-core\src\Repair.ps1'
$stamp = (Get-Date).ToUniversalTime().ToString("yyyyMMddTHHmmssZ")
$WorkRoot = Join-Path $env:TEMP ("wbclose-sec-scope-" + $stamp)
New-Item -ItemType Directory -Path $WorkRoot | Out-Null
$Fix = 'C:\laragon\www\ai-workbench-lab\productization-core\fixtures'
$T = Join-Path $WorkRoot "target-scope"
$r1 = Invoke-WbCoreInstall -SourceDir (Join-Path $Fix "mock-source") -Target $T -WorkRoot $WorkRoot
Write-Output ("INSTALL=" + $r1.outcome)
$extra = Join-Path $T "stranger.sample.md"
$extraContent = "STRANGER-CONTENT-999"
[IO.File]::WriteAllText($extra, $extraContent)
[IO.File]::WriteAllText((Join-Path $T "config.sample.json"), "{ broken")
$rep = Invoke-WbCoreRepair -Target $T -WorkRoot $WorkRoot -SourceDir (Join-Path $Fix "mock-source")
Write-Output ("REPAIR=" + $rep.outcome)
$extraIntact = (Test-Path -LiteralPath $extra) -and ([IO.File]::ReadAllText($extra) -eq $extraContent)
Write-Output ("EXTRA_INTACT=" + $extraIntact)
if (($rep.outcome -eq "REPAIRED") -and $extraIntact) {
  Write-Output "PROBE_RESULT=PASS"
} else {
  Write-Output "PROBE_RESULT=FAIL"
  exit 1
}
