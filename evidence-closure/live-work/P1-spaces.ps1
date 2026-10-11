# P1-spaces.ps1 — path-with-spaces portability drill (LAB-ONLY).
# ASCII only. PowerShell 5.1. Temp targets only.
$ErrorActionPreference = "Stop"
. 'C:\laragon\www\ai-workbench-lab\productization-core\src\ProductCore.ps1'
. 'C:\laragon\www\ai-workbench-lab\productization-core\src\Installer.ps1'
. 'C:\laragon\www\ai-workbench-lab\productization-core\src\Doctor.ps1'
. 'C:\laragon\www\ai-workbench-lab\productization-core\src\Repair.ps1'
$stamp = (Get-Date).ToUniversalTime().ToString("yyyyMMddTHHmmssZ")
$WorkRoot = Join-Path $env:TEMP ("wbclose port with spaces " + $stamp)
New-Item -ItemType Directory -Path $WorkRoot | Out-Null
$Fix = 'C:\laragon\www\ai-workbench-lab\productization-core\fixtures'
$T = Join-Path $WorkRoot "my target dir"
$r1 = Invoke-WbCoreInstall -SourceDir (Join-Path $Fix "mock-source") -Target $T -WorkRoot $WorkRoot
Write-Output ("INSTALL=" + $r1.outcome)
$d = Invoke-WbCoreDoctor -Target $T -WorkRoot $WorkRoot -SourceDir (Join-Path $Fix "mock-source")
Write-Output ("DOCTOR=" + $d.status)
[IO.File]::WriteAllText((Join-Path $T "config.sample.json"), "{ broken")
$rep = Invoke-WbCoreRepair -Target $T -WorkRoot $WorkRoot -SourceDir (Join-Path $Fix "mock-source")
Write-Output ("REPAIR=" + $rep.outcome)
$un = Invoke-WbCoreUninstall -Target $T -WorkRoot $WorkRoot
Write-Output ("UNINSTALL=" + $un.outcome)
if (($r1.outcome -eq "INSTALLED") -and ($d.status -eq "HEALTHY") -and ($rep.outcome -eq "REPAIRED") -and ($un.outcome -eq "UNINSTALLED")) {
  Write-Output "PROBE_RESULT=PASS"
} else {
  Write-Output "PROBE_RESULT=FAIL"
  exit 1
}
