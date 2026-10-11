# verify-real-lifecycle.ps1 - REAL payload lifecycle harness (LAB-ONLY).
# ASCII, PS 5.1. Exit 0 green / 1 red. Evidence -> real-lifecycle-evidence.txt
$ErrorActionPreference = "Stop"
$Lab = 'C:\laragon\www\ai-workbench-lab\real-product-lifecycle'
$Core = 'C:\laragon\www\ai-workbench-lab\productization-core'
$Wb = 'C:\laragon\www\ai-workbench-lab\human-product-decisions\product-track\wb.ps1'
. (Join-Path $Core 'src\ProductCore.ps1')
. (Join-Path $Core 'src\Installer.ps1')
. (Join-Path $Core 'src\Doctor.ps1')
. (Join-Path $Core 'src\Repair.ps1')
$P1 = Join-Path $Lab 'payload-v1.0.0'
$P2 = Join-Path $Lab 'payload-v1.1.0'
$EV = Join-Path $Lab 'payload-evil'

$total = 0; $pass = 0; $fail = 0; $log = @()
function Check($n, $c, $d) {
  $script:total++
  if ($c) { $script:pass++; $script:log += "PASS $n" } else { $script:fail++; $script:log += "FAIL $n :: $d" }
}
function Try-Read($p) {
  try { return (Read-WbCoreJson -LiteralPath $p) } catch { return $null }
}
$stamp = (Get-Date).ToUniversalTime().ToString("yyyyMMddTHHmmssZ")
$WR = Join-Path $env:TEMP ("wbreal-" + $stamp)
New-Item -ItemType Directory -Path $WR | Out-Null
$log += "WORKROOT=$WR"
function WbDiag([string]$t, [string]$wr, [string]$src, [switch]$detail, [switch]$repair) {
  $a = @("diagnose", "-Target", $t, "-WorkRoot", $wr, "-Source", $src)
  if ($detail) { $a += "-Detail" }
  if ($repair) { $a += "-Repair" }
  # -Core points the shipped CLI at the LAB modules. The released file resolves
  # its core relative to itself and refuses to guess; this harness runs the same
  # file from a directory where the modules live elsewhere.
  $a += @("-Core", $Core)
  $o = & powershell -NoProfile -ExecutionPolicy Bypass -File $Wb @a 2>&1 | Out-String
  return $o
}

# ---- 1. DISCOVER / PRECHECK / INSTALL (real payload) ----
$T = Join-Path $WR "wb"
$d0 = Invoke-WbCoreDiscover -Target $T -WorkRoot $WR
Check "L1 discover NOT_INSTALLED" ($d0.state -eq "NOT_INSTALLED") $d0.state
$pre = Invoke-WbCorePrecheck -SourceDir $P1 -Target $T -WorkRoot $WR
Check "L1 precheck ok" ($pre.ok -eq $true) ($pre.findings -join "; ")
$ins = Invoke-WbCoreInstall -SourceDir $P1 -Target $T -WorkRoot $WR
Check "L1 install INSTALLED" ($ins.outcome -eq "INSTALLED") ($ins.outcome + " " + ($ins.findings -join "; "))
$m = Read-WbCoreJson -LiteralPath (Join-Path $T "install-manifest.json")
Check "L1 real payload file count >= 20" ($m.files.Count -ge 20) ("files=" + $m.files.Count)
Check "L1 agents installed" (Test-Path -LiteralPath (Join-Path $T "agents\orchestrator.md")) ""
Check "L1 skills installed" (Test-Path -LiteralPath (Join-Path $T "skills\testing\SKILL.md")) ""
Check "L1 registries installed" ((Test-Path -LiteralPath (Join-Path $T "capability-graph.json")) -and (Test-Path -LiteralPath (Join-Path $T "verification-map.json"))) ""
Check "L1 opencode.jsonc NOT shipped (developer-owned per N1)" (-not (Test-Path -LiteralPath (Join-Path $T "opencode.jsonc"))) ""
Check "L1 no node_modules shipped" (-not (Test-Path -LiteralPath (Join-Path $T "node_modules"))) ""
Check "L1 registration written" (Test-Path -LiteralPath (Join-Path $T "registration.json")) ""

# ---- 2. VERIFY + idempotency ----
$v = Invoke-WbCoreVerifyTarget -Target $T -WorkRoot $WR
Check "L2 verify ok (real payload)" ($v.ok -eq $true) ($v.findings -join "; ")
$ins2 = Invoke-WbCoreInstall -SourceDir $P1 -Target $T -WorkRoot $WR
Check "L2 idempotent re-install" ($ins2.outcome -eq "ALREADY_INSTALLED") $ins2.outcome

# ---- 3. DIAGNOSE (real surface) ----
$dg = WbDiag $T $WR $P1
Check "L3 diagnose HEALTHY" ($dg -match "STATUS: HEALTHY") ($dg -split "`r?`n" | Select-Object -First 1)
Check "L3 result-first, no tech dump" ((-not ($dg -match "recovery=")) -and $dg.TrimStart().StartsWith("STATUS:")) ""
$dgd = WbDiag $T $WR $P1 -detail
Check "L3 --detail adds FACT" ($dgd -match "\[FACT\]") ""
Check "L3 --detail adds authority map" ($dgd -match "AUTHORITY MAP") ""

# ---- 4. REPAIR (X4 AUTO classes) ----
Remove-Item -LiteralPath (Join-Path $T "skills\testing\SKILL.md") -Force
[IO.File]::WriteAllText((Join-Path $T "capability-graph.json"), '{ broken')
[IO.File]::WriteAllText((Join-Path $T "install-in-progress.lock"), "stale")
$dr = WbDiag $T $WR $P1 -detail -repair
$log += ("L4 repair transcript:`r`n" + $dr)
Check "L4 repair REPAIRED" ($dr -match "REPAIR: REPAIRED") ($dr -split "`r?`n" | Select-Object -First 1)
Check "L4 missing skill restored" (Test-Path -LiteralPath (Join-Path $T "skills\testing\SKILL.md")) ""
$reg = Try-Read (Join-Path $T "capability-graph.json")
Check "L4 registry restored + valid json" (($null -ne $reg) -and ($reg.capabilities.Count -eq 29)) ("parsed=" + ($null -ne $reg))
Check "L4 stale lock cleared" (-not (Test-Path -LiteralPath (Join-Path $T "install-in-progress.lock"))) ""
Check "L4 ends HEALTHY" ($dr -match "STATUS: HEALTHY") ""

# ---- 5. X4 HUMAN blocks ----
$mf = Join-Path $T "install-manifest.json"
$mm = Read-WbCoreJson -LiteralPath $mf
$mm.files += @{ path = "../escape.md"; sha256 = "x" }
Write-WbCoreJson -LiteralPath $mf -Object $mm
$bh = WbDiag $T $WR $P1 -detail -repair
Check "L5 tampered manifest blocked" (($bh -match "REPAIR: (NEEDS_APPROVAL|UNREPAIRABLE)") -and ($bh -match "\[HUMAN\]")) ($bh -split "`r?`n" | Select-Object -First 1)
Check "L5 no escape file" (-not (Test-Path -LiteralPath (Join-Path $WR "escape.md"))) ""
# restore manifest by reinstall path: use rollback of a fresh snapshot instead
$ins3 = Invoke-WbCoreInstall -SourceDir $P1 -Target (Join-Path $WR "wb2") -WorkRoot $WR
Check "L5 control install works" ($ins3.outcome -eq "INSTALLED") $ins3.outcome

# ---- 6. UPDATE + ROLLBACK ----
$T2 = Join-Path $WR "wb2"
$snap = New-WbCoreSnapshot -Target $T2 -WorkRoot $WR
$up = Invoke-WbCoreUpdate -SourceDir $P2 -Target $T2 -WorkRoot $WR
Check "L6 update to 1.1.0" ($up.outcome -eq "UPDATED") ($up.outcome + " " + ($up.findings -join "; "))
$m2 = Read-WbCoreJson -LiteralPath (Join-Path $T2 "install-manifest.json")
Check "L6 version 1.1.0 + new file" (($m2.version -eq "1.1.0") -and (Test-Path -LiteralPath (Join-Path $T2 "RELEASE-NOTES.md"))) $m2.version
$rb = Invoke-WbCoreRollbackToSnapshot -Target $T2 -WorkRoot $WR -SnapshotDir $snap
$m3 = Read-WbCoreJson -LiteralPath (Join-Path $T2 "install-manifest.json")
Check "L6 rollback to 1.0.0 identity" (($rb.outcome -eq "ROLLED_BACK") -and ($m3.version -eq "1.0.0")) ($rb.outcome + " v=" + $m3.version)
Check "L6 rollback removed 1.1.0-only file" (-not (Test-Path -LiteralPath (Join-Path $T2 "RELEASE-NOTES.md"))) ""
# cross-target rollback refused
$rbx = Invoke-WbCoreRollbackToSnapshot -Target $T -WorkRoot $WR -SnapshotDir $snap
Check "L6 cross-target rollback refused" ($rbx.outcome -eq "REFUSED") $rbx.outcome

# ---- 7. INTEGRITY probes ----
$T3 = Join-Path $WR "wb3"
Invoke-WbCoreInstall -SourceDir $P1 -Target $T3 -WorkRoot $WR | Out-Null
[IO.File]::WriteAllText((Join-Path $T3 "agents\qa.md"), "tampered")   # modified installed file
$vi = Invoke-WbCoreVerifyTarget -Target $T3 -WorkRoot $WR
$di0 = Invoke-WbCoreDoctor -Target $T3 -WorkRoot $WR -SourceDir $P1
Check "L7 modified file detected + BROKEN" (($vi.ok -eq $false) -and (($vi.findings -join ";") -match "hash mismatch") -and ($di0.status -eq "BROKEN")) ($di0.status)
# restore the tampered file, then an UNEXPECTED (user) file alone -> DEGRADED + HUMAN
$rp = Invoke-WbCoreRepair -Target $T3 -WorkRoot $WR -SourceDir $P1
Check "L7 tamper auto-repaired" ($rp.outcome -eq "REPAIRED") $rp.outcome
[IO.File]::WriteAllText((Join-Path $T3 "extra-user.md"), "user file")  # unexpected file
$di = Invoke-WbCoreDoctor -Target $T3 -WorkRoot $WR -SourceDir $P1
Check "L7 unexpected file -> DEGRADED + HUMAN" (($di.status -eq "DEGRADED") -and (($di.findings | Where-Object { $_.message -like "extra file*" -and $_.recovery -eq "needs-approval" }).Count -ge 1)) ($di.status + " :: " + (($di.findings | ForEach-Object { $_.message }) -join " | "))

# ---- 8. UNINSTALL (manifest-scoped) ----
$userFile = Join-Path $T3 "user-keeps.txt"
[IO.File]::WriteAllText($userFile, "USER CONTENT")
$snap3 = New-WbCoreSnapshot -Target $T3 -WorkRoot $WR
$un = Invoke-WbCoreUninstall -Target $T3 -WorkRoot $WR
Check "L8 uninstall UNINSTALLED" ($un.outcome -eq "UNINSTALLED") $un.outcome
Check "L8 installed files gone" (-not (Test-Path -LiteralPath (Join-Path $T3 "agents\qa.md"))) ""
Check "L8 manifest metadata cleaned" (-not (Test-Path -LiteralPath (Join-Path $T3 "install-manifest.json"))) ""
Check "L8 user file preserved" (Test-Path -LiteralPath $userFile) ""
Check "L8 snapshots moved aside" (Test-Path -LiteralPath ($T3 + "-snapshots-retired")) ""
$du = Invoke-WbCoreDoctor -Target $T3 -WorkRoot $WR -SourceDir $P1
Check "L8 diagnose no longer installed" ($du.status -ne "HEALTHY") $du.status

# ---- 9. FAILURE RECOVERY ----
$T4 = Join-Path $WR "wb4"
Invoke-WbCoreInstall -SourceDir $P1 -Target $T4 -WorkRoot $WR | Out-Null
[IO.File]::WriteAllText((Join-Path $T4 "install-manifest.json"), '{ broken')
$df = Invoke-WbCoreDoctor -Target $T4 -WorkRoot $WR -SourceDir $P1
$rf = Invoke-WbCoreRepair -Target $T4 -WorkRoot $WR -SourceDir $P1
Check "L9 corrupt identity BROKEN + not auto-rebuilt" (($df.status -eq "BROKEN") -and ($rf.outcome -eq "NEEDS_APPROVAL" -or $rf.outcome -eq "UNREPAIRABLE")) ($df.status + "/" + $rf.outcome)
# interrupted install simulation: lock without manifest
$T5 = Join-Path $WR "wb5"
New-Item -ItemType Directory -Path $T5 -Force | Out-Null
[IO.File]::WriteAllText((Join-Path $T5 "install-in-progress.lock"), "interrupted")
$di2 = Invoke-WbCoreDiscover -Target $T5 -WorkRoot $WR
Check "L9 interrupted install detected PARTIAL" ($di2.state -eq "PARTIAL") $di2.state
$ri2 = Invoke-WbCoreRepair -Target $T5 -WorkRoot $WR -SourceDir $P1
Check "L9 repair of partial -> NEEDS_APPROVAL (identity lost)" ($ri2.outcome -ne "REPAIRED") $ri2.outcome
$ins5 = Invoke-WbCoreInstall -SourceDir $P1 -Target (Join-Path $WR "wb6") -WorkRoot $WR
Check "L9 fresh install after failure works" ($ins5.outcome -eq "INSTALLED") $ins5.outcome

# ---- 10. SECURITY probes on real payload ----
$preEvil = Invoke-WbCorePrecheck -SourceDir $EV -Target (Join-Path $WR "evil") -WorkRoot $WR
Check "L10 exe refused from payload" ($preEvil.ok -eq $false) ($preEvil.findings -join "; ")
$preGlobal = Invoke-WbCorePrecheck -SourceDir $P1 -Target (Join-Path $HOME ".config/opencode/wbtest") -WorkRoot $WR
Check "L10 global target refused" ($preGlobal.ok -eq $false) ""
Check "L10 global dir not created" (-not (Test-Path -LiteralPath (Join-Path $HOME ".config/opencode/wbtest"))) ""

[IO.File]::WriteAllLines((Join-Path $Lab "real-lifecycle-evidence.txt"), $log)
$log | ForEach-Object { Write-Output $_ }
Write-Output ("TOTAL: $total PASSED: $pass FAILED: $fail")
if ($fail -gt 0) { exit 1 } else { exit 0 }