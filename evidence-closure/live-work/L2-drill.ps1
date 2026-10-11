# L2-drill.ps1 — C2 live run L2: repair-backup is a true restore point (LAB-ONLY).
# ASCII only. PowerShell 5.1. Temp targets only.
$ErrorActionPreference = "Stop"
. 'C:\laragon\www\ai-workbench-lab\productization-core\src\ProductCore.ps1'
. 'C:\laragon\www\ai-workbench-lab\productization-core\src\Installer.ps1'
. 'C:\laragon\www\ai-workbench-lab\productization-core\src\Doctor.ps1'
. 'C:\laragon\www\ai-workbench-lab\productization-core\src\Repair.ps1'
$stamp = (Get-Date).ToUniversalTime().ToString("yyyyMMddTHHmmssZ")
$WorkRoot = Join-Path $env:TEMP ("wbclose-live-restore-" + $stamp)
New-Item -ItemType Directory -Path $WorkRoot | Out-Null
$Fix = 'C:\laragon\www\ai-workbench-lab\productization-core\fixtures'
$T = Join-Path $WorkRoot "target-restore"
Write-Output ("WORKROOT=" + $WorkRoot)
$r1 = Invoke-WbCoreInstall -SourceDir (Join-Path $Fix "mock-source") -Target $T -WorkRoot $WorkRoot
Write-Output ("INSTALL=" + $r1.outcome)
$f = Join-Path $T "AGENTS.sample.md"
$origHash = Get-WbCoreFileHash -LiteralPath $f
[IO.File]::WriteAllText($f, "CORRUPTED-BY-L2-DRILL")
$corruptHash = Get-WbCoreFileHash -LiteralPath $f
Write-Output ("CORRUPTED=" + ($corruptHash -ne $origHash))
$rep = Invoke-WbCoreRepair -Target $T -WorkRoot $WorkRoot -SourceDir (Join-Path $Fix "mock-source")
Write-Output ("REPAIR=" + $rep.outcome)
$baks = @(Get-ChildItem -LiteralPath (Join-Path $T "snapshots") -Recurse -Filter "*.bak")
Write-Output ("BACKUPS=" + $baks.Count)
$matchBak = $false
$bakPath = ""
foreach ($b in $baks) {
  if ((Get-WbCoreFileHash -LiteralPath $b.FullName) -eq $corruptHash) {
    $matchBak = $true; $bakPath = $b.FullName
  }
}
Write-Output ("BACKUP_MATCHES_PRE_REPAIR=" + $matchBak)
# Explicitly restore the backup over the repaired file: verify must fail again.
Copy-Item -LiteralPath $bakPath -Destination $f -Force
$v2 = Invoke-WbCoreVerifyTarget -Target $T -WorkRoot $WorkRoot
Write-Output ("VERIFY_AFTER_BACKUP_RESTORE=" + $v2.ok)
$rep2 = Invoke-WbCoreRepair -Target $T -WorkRoot $WorkRoot -SourceDir (Join-Path $Fix "mock-source")
Write-Output ("REPAIR2=" + $rep2.outcome)
$d = Invoke-WbCoreDoctor -Target $T -WorkRoot $WorkRoot -SourceDir (Join-Path $Fix "mock-source")
Write-Output ("DOCTOR=" + $d.status)
if (($rep.outcome -eq "REPAIRED") -and $matchBak -and ($v2.ok -eq $false) -and (($rep2.outcome -eq "REPAIRED") -or ($rep2.outcome -eq "NOTHING_TO_DO")) -and ($d.status -eq "HEALTHY")) {
  Write-Output "DRILL_RESULT=PASS"
} else {
  Write-Output "DRILL_RESULT=FAIL"
  exit 1
}
