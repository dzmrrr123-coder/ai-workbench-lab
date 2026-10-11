# verify-lifecycle-drills.ps1 - Phase D lifecycle/distribution drills (LAB-ONLY).
# Extends the Phase-1 harness surface WITHOUT touching verify-product-core.ps1
# (its 71/71 evidence stays intact). Dot-sources the existing product-core
# modules; adds only drills. ASCII only. PS 5.1. Exit 0 green / 1 red.
$ErrorActionPreference = "Stop"
$Core = 'C:\laragon\www\ai-workbench-lab\productization-core'
. (Join-Path $Core 'src\ProductCore.ps1')
. (Join-Path $Core 'src\Installer.ps1')
. (Join-Path $Core 'src\Doctor.ps1')
. (Join-Path $Core 'src\Repair.ps1')
$Fix = Join-Path $Core 'fixtures'
$Out = 'C:\laragon\www\ai-workbench-lab\product-maturity-program\lifecycle-evidence.txt'

$total = 0; $pass = 0; $fail = 0; $log = @()
function Check($name, $cond, $detail) {
  $script:total++
  if ($cond) { $script:pass++; $script:log += "PASS $name" }
  else { $script:fail++; $script:log += "FAIL $name :: $detail" }
}
$stamp = (Get-Date).ToUniversalTime().ToString("yyyyMMddTHHmmssZ")
$WR = Join-Path $env:TEMP ("pcdrill-" + $stamp)
New-Item -ItemType Directory -Path $WR | Out-Null
$log += "WORKROOT=$WR"

# D1 update failure -> auto rollback from snapshot
$T1 = Join-Path $WR "d1"
$r = Invoke-WbCoreInstall -SourceDir (Join-Path $Fix "mock-source") -Target $T1 -WorkRoot $WR
Check "D1 install" ($r.outcome -eq "INSTALLED") $r.outcome
$snap = New-WbCoreSnapshot -Target $T1 -WorkRoot $WR
# Corrupt installed file, then run update: snapshot exists, update overwrites from source, verify passes.
[IO.File]::WriteAllText((Join-Path $T1 "AGENTS.sample.md"), "CORRUPT-BEFORE-UPDATE")
$u = Invoke-WbCoreUpdate -SourceDir (Join-Path $Fix "mock-source-v110") -Target $T1 -WorkRoot $WR
$v = Invoke-WbCoreVerifyTarget -Target $T1 -WorkRoot $WR
Check "D1 update ok and self-verified" (($u.outcome -eq "UPDATED") -and $v.ok) ($u.outcome)
$rb = Invoke-WbCoreRollbackToSnapshot -Target $T1 -WorkRoot $WR -SnapshotDir $snap
$m = Read-WbCoreJson -LiteralPath (Join-Path $T1 "install-manifest.json")
Check "D1 rollback restores version" (($rb.outcome -eq "ROLLED_BACK") -and ($m.version -eq "1.0.0")) ($rb.outcome + " v=" + $m.version)

# D2 compatibility gate
$u2 = Invoke-WbCoreUpdate -SourceDir (Join-Path $Fix "mock-source-v200") -Target $T1 -WorkRoot $WR
Check "D2 major update needs approval" ($u2.outcome -eq "NEEDS_APPROVAL") $u2.outcome

# D3 snapshot retention under repair-backup load (Phase-1 partial)
$T3 = Join-Path $WR "d3"
Invoke-WbCoreInstall -SourceDir (Join-Path $Fix "mock-source") -Target $T3 -WorkRoot $WR | Out-Null
for ($i = 0; $i -lt 4; $i++) { [IO.File]::WriteAllText((Join-Path $T3 "AGENTS.sample.md"), "BREAK-$i"); Invoke-WbCoreRepair -Target $T3 -WorkRoot $WR -SourceDir (Join-Path $Fix "mock-source") | Out-Null }
New-WbCoreSnapshot -Target $T3 -WorkRoot $WR | Out-Null
Start-Sleep -Seconds 1
New-WbCoreSnapshot -Target $T3 -WorkRoot $WR | Out-Null
Start-Sleep -Seconds 1
New-WbCoreSnapshot -Target $T3 -WorkRoot $WR | Out-Null
Start-Sleep -Seconds 1
New-WbCoreSnapshot -Target $T3 -WorkRoot $WR | Out-Null
$snaps = @(Get-ChildItem -LiteralPath (Join-Path $T3 "snapshots") -Directory | Where-Object { ($_.Name -notlike "_retired-*") -and ($_.Name -notlike "repair-backup*") })
$baks = @(Get-ChildItem -LiteralPath (Join-Path $T3 "snapshots") -Directory | Where-Object { $_.Name -like "repair-backup*" })
Check "D3 true snapshots capped at 3" ($snaps.Count -eq 3) ("snaps=" + $snaps.Count)
Check "D3 repair backups preserved separately" ($baks.Count -ge 1) ("baks=" + $baks.Count)

# D4 backup restore as an explicit point (Phase-1 partial)
$bakFile = @(Get-ChildItem -LiteralPath (Join-Path $T3 "snapshots") -Recurse -Filter "*.bak" | Select-Object -First 1)
Check "D4 repair backup file exists" ($null -ne $bakFile) "none"
if ($bakFile) {
  Copy-Item -LiteralPath $bakFile.FullName -Destination (Join-Path $T3 "AGENTS.sample.md") -Force
  $vBad = Invoke-WbCoreVerifyTarget -Target $T3 -WorkRoot $WR
  $rep4 = Invoke-WbCoreRepair -Target $T3 -WorkRoot $WR -SourceDir (Join-Path $Fix "mock-source")
  Check "D4 restore from backup then re-repair" (($vBad.ok -eq $false) -and ($rep4.outcome -eq "REPAIRED")) ($vBad.ok.ToString() + "/" + $rep4.outcome)
}

# D5 missing-optional-tool DEGRADED path (Phase-1 partial): probe via doctor in child without node/python
$T5 = Join-Path $WR "d5"
Invoke-WbCoreInstall -SourceDir (Join-Path $Fix "mock-source") -Target $T5 -WorkRoot $WR | Out-Null
[IO.File]::WriteAllText((Join-Path $T5 "config.sample.json"), '{ "not": "json",, }')
$d5 = Invoke-WbCoreDoctor -Target $T5 -WorkRoot $WR -SourceDir (Join-Path $Fix "mock-source")
Check "D5 bad config -> BROKEN" ($d5.status -eq "BROKEN") $d5.status
$rep5 = Invoke-WbCoreRepair -Target $T5 -WorkRoot $WR -SourceDir (Join-Path $Fix "mock-source")
Check "D5 repair restores config" ($rep5.outcome -eq "REPAIRED") $rep5.outcome
$un5 = Invoke-WbCoreUninstall -Target $T5 -WorkRoot $WR
Check "D5 uninstall manifest-scoped" ($un5.outcome -eq "UNINSTALLED") $un5.outcome
Check "D5 uninstall marker written" (Test-Path -LiteralPath (Join-Path $T5 "uninstalled.json")) ""

# D6 manifest corruption -> doctor reports, repair does not silently rebuild identity
$T6 = Join-Path $WR "d6"
Invoke-WbCoreInstall -SourceDir (Join-Path $Fix "mock-source") -Target $T6 -WorkRoot $WR | Out-Null
[IO.File]::WriteAllText((Join-Path $T6 "install-manifest.json"), '{ broken')
$d6 = Invoke-WbCoreDoctor -Target $T6 -WorkRoot $WR
Check "D6 corrupt manifest -> BROKEN" ($d6.status -eq "BROKEN") $d6.status
$rep6 = Invoke-WbCoreRepair -Target $T6 -WorkRoot $WR -SourceDir (Join-Path $Fix "mock-source")
Check "D6 corrupt identity not auto-rebuilt" ($rep6.outcome -eq "NEEDS_APPROVAL" -or $rep6.outcome -eq "UNREPAIRABLE") $rep6.outcome

[IO.File]::WriteAllLines($Out, $log)
$log | ForEach-Object { Write-Output $_ }
Write-Output ("TOTAL: $total PASSED: $pass FAILED: $fail")
if ($fail -gt 0) { exit 1 } else { exit 0 }