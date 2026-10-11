# S3-tamper.ps1 — tampered manifest: snapshot/doctor/repair must fail closed (LAB-ONLY).
# ASCII only. PowerShell 5.1. Temp targets only. No outside file may be created.
$ErrorActionPreference = "Stop"
. 'C:\laragon\www\ai-workbench-lab\productization-core\src\ProductCore.ps1'
. 'C:\laragon\www\ai-workbench-lab\productization-core\src\Installer.ps1'
. 'C:\laragon\www\ai-workbench-lab\productization-core\src\Doctor.ps1'
. 'C:\laragon\www\ai-workbench-lab\productization-core\src\Repair.ps1'
$stamp = (Get-Date).ToUniversalTime().ToString("yyyyMMddTHHmmssZ")
$WorkRoot = Join-Path $env:TEMP ("wbclose-sec-tamper-" + $stamp)
New-Item -ItemType Directory -Path $WorkRoot | Out-Null
$Fix = 'C:\laragon\www\ai-workbench-lab\productization-core\fixtures'
$T = Join-Path $WorkRoot "target-tamper"
$r1 = Invoke-WbCoreInstall -SourceDir (Join-Path $Fix "mock-source") -Target $T -WorkRoot $WorkRoot
Write-Output ("INSTALL=" + $r1.outcome)
$mp = Join-Path $T "install-manifest.json"
$mm = Read-WbCoreJson -LiteralPath $mp
$escapeAbs = Join-Path $WorkRoot "ESCAPE-VICTIM.md"
$mm.files += @{ path = $escapeAbs; sha256 = "deadbeef" }
$mm.files += @{ path = "../escape-rel.md"; sha256 = "deadbeef" }
Write-WbCoreJson -LiteralPath $mp -Object $mm
Write-Output "TAMPERED=True"
$snapThrew = $false
try {
  $s = New-WbCoreSnapshot -Target $T -WorkRoot $WorkRoot
} catch {
  $snapThrew = $true
  Write-Output ("SNAPSHOT_THREW=" + $_.Exception.Message)
}
Write-Output ("SNAPSHOT_REFUSED=" + $snapThrew)
$d = Invoke-WbCoreDoctor -Target $T -WorkRoot $WorkRoot -SourceDir (Join-Path $Fix "mock-source")
Write-Output ("DOCTOR=" + $d.status)
$flagged = ($d.findings | Where-Object { $_.message -like "*unsafe path*" -or $_.message -like "*escapes target*" }).Count
Write-Output ("UNSAFE_FLAGGED=" + $flagged)
$rep = Invoke-WbCoreRepair -Target $T -WorkRoot $WorkRoot -SourceDir (Join-Path $Fix "mock-source")
Write-Output ("REPAIR=" + $rep.outcome)
$noAbsVictim = -not (Test-Path -LiteralPath $escapeAbs)
$noRelVictim = -not (Test-Path -LiteralPath (Join-Path $WorkRoot "escape-rel.md"))
Write-Output ("NO_ABS_ESCAPE=" + $noAbsVictim)
Write-Output ("NO_REL_ESCAPE=" + $noRelVictim)
if ($snapThrew -and ($d.status -eq "BROKEN") -and ($flagged -ge 2) -and (($rep.outcome -eq "NEEDS_APPROVAL") -or ($rep.outcome -eq "UNREPAIRABLE")) -and $noAbsVictim -and $noRelVictim) {
  Write-Output "PROBE_RESULT=PASS"
} else {
  Write-Output "PROBE_RESULT=FAIL"
  exit 1
}
