# verify-product-core.ps1 — behavioral harness (LAB-ONLY). ASCII only. PS 5.1.
# Runs real installer/doctor/repair/C2 against temp targets. No global writes.
# Exit code 0 = all green; 1 = any FAIL.

$ErrorActionPreference = "Stop"

$Here = Split-Path -Parent $PSCommandPath
$CoreRoot = Split-Path -Parent $Here
$SrcDir = Join-Path $CoreRoot "src"
$FixDir = Join-Path $CoreRoot "fixtures"
$MockV100 = Join-Path $FixDir "mock-source"
$MockV110 = Join-Path $FixDir "mock-source-v110"
$MockV200 = Join-Path $FixDir "mock-source-v200"
$MockEvil = Join-Path $FixDir "mock-source-evil"

. (Join-Path $SrcDir "ProductCore.ps1")
. (Join-Path $SrcDir "Installer.ps1")
. (Join-Path $SrcDir "Doctor.ps1")
. (Join-Path $SrcDir "Repair.ps1")
. (Join-Path $SrcDir "C2Ownership.ps1")

$Stamp = (Get-Date).ToUniversalTime().ToString("yyyyMMddTHHmmssZ")
$WorkRoot = Join-Path $env:TEMP ("wbcore-lab-" + $Stamp)
New-Item -ItemType Directory -Path $WorkRoot | Out-Null
$Evidence = Join-Path $Here ("evidence-" + $Stamp)
New-Item -ItemType Directory -Path $Evidence | Out-Null

$GlobalAgents = Join-Path $HOME ".config/opencode/AGENTS.md"
$GlobalJsonc = Join-Path $HOME ".config/opencode/opencode.jsonc"
$HashBeforeAgents = (Get-FileHash -LiteralPath $GlobalAgents -Algorithm SHA256).Hash
$HashBeforeJsonc = (Get-FileHash -LiteralPath $GlobalJsonc -Algorithm SHA256).Hash
# Sentinel user-project file (lab audit report must not change).
$Sentinel = Join-Path $CoreRoot "../audit-productization/PRODUCTIZATION-AUDIT-REPORT.md"
$SentinelFull = [IO.Path]::GetFullPath($Sentinel)
$HashBeforeSentinel = (Get-FileHash -LiteralPath $SentinelFull -Algorithm SHA256).Hash

$script:Total = 0
$script:Passed = 0
$script:Failed = 0
$script:FailNames = @()

function Check {
  param([string]$Name, [bool]$Cond, [string]$Detail = "")
  $script:Total++
  if ($Cond) {
    $script:Passed++
    Write-Output ("PASS " + $Name)
  } else {
    $script:Failed++
    $script:FailNames += $Name
    Write-Output ("FAIL " + $Name + " :: " + $Detail)
  }
}

function Save-Text {
  param([string]$Name, [string]$Text)
  $p = Join-Path $Evidence $Name
  [IO.File]::WriteAllText($p, $Text)
  return $p
}

Write-Output "== A. clean install =="
$TargetA = Join-Path $WorkRoot "target-a"
$ra = Invoke-WbCoreInstall -SourceDir $MockV100 -Target $TargetA -WorkRoot $WorkRoot
Check "A1 install outcome INSTALLED" ($ra.outcome -eq "INSTALLED") ($ra.outcome + " / " + ($ra.findings -join "; "))
Check "A2 manifest present" (Test-Path -LiteralPath (Join-Path $TargetA "install-manifest.json")) ""
Check "A3 registration present" (Test-Path -LiteralPath (Join-Path $TargetA "registration.json")) ""
$va = Invoke-WbCoreVerifyTarget -Target $TargetA -WorkRoot $WorkRoot
Check "A4 verify ok" ($va.ok -eq $true) ($va.findings -join "; ")
$da = Invoke-WbCoreDoctor -Target $TargetA -WorkRoot $WorkRoot -SourceDir $MockV100
Check "A5 doctor HEALTHY" ($da.status -eq "HEALTHY") ($da.status + " / " + (($da.findings | ForEach-Object { $_.message }) -join " | "))
$plainA = Format-WbCoreDoctorPlain -Diagnosis $da
Save-Text "doctor-healthy.txt" $plainA | Out-Null
Check "A6 plain result-first" ($plainA.StartsWith("STATUS: HEALTHY")) $plainA.Substring(0, [Math]::Min(120, $plainA.Length))
Check "A7 health.json cached" (Test-Path -LiteralPath (Join-Path $TargetA "health.json")) ""

Write-Output "== B. idempotency =="
$hashManifestBefore = (Get-FileHash -LiteralPath (Join-Path $TargetA "install-manifest.json") -Algorithm SHA256).Hash
$rb = Invoke-WbCoreInstall -SourceDir $MockV100 -Target $TargetA -WorkRoot $WorkRoot
Check "B1 second install ALREADY_INSTALLED" ($rb.outcome -eq "ALREADY_INSTALLED") ($rb.outcome)
$hashManifestAfter = (Get-FileHash -LiteralPath (Join-Path $TargetA "install-manifest.json") -Algorithm SHA256).Hash
Check "B2 manifest unchanged" ($hashManifestBefore -eq $hashManifestAfter) ""

Write-Output "== C. broken detection =="
$TargetB = Join-Path $WorkRoot "target-b"
$rbi = Invoke-WbCoreInstall -SourceDir $MockV100 -Target $TargetB -WorkRoot $WorkRoot
Check "C0 setup install" ($rbi.outcome -eq "INSTALLED") ($rbi.outcome)
Remove-Item -LiteralPath (Join-Path $TargetB "skill.sample.md") -Force
[IO.File]::WriteAllText((Join-Path $TargetB "config.sample.json"), "{ broken json,,,")
$vb = Invoke-WbCoreVerifyTarget -Target $TargetB -WorkRoot $WorkRoot
Check "C1 verify fails" ($vb.ok -eq $false) ($vb.findings -join "; ")
$db = Invoke-WbCoreDoctor -Target $TargetB -WorkRoot $WorkRoot -SourceDir $MockV100
Check "C2 doctor BROKEN" ($db.status -eq "BROKEN") ($db.status)
$hasMissing = ($db.findings | Where-Object { $_.message -like "missing:*" }).Count -gt 0
$hasCfg = ($db.findings | Where-Object { $_.message -like "config unparsable*" }).Count -gt 0
Check "C3 missing flagged" $hasMissing ""
Check "C4 bad config flagged" $hasCfg ""
Save-Text "doctor-broken.txt" (Format-WbCoreDoctorPlain -Diagnosis $db) | Out-Null

Write-Output "== D/E. diagnosis output + safe repair =="
$plainB = Format-WbCoreDoctorPlain -Diagnosis $db
Check "D1 plain lists recovery per error" ($plainB.Contains("AI can repair safely") -or $plainB.Contains("needs your approval")) ""
$rep = Invoke-WbCoreRepair -Target $TargetB -WorkRoot $WorkRoot -SourceDir $MockV100
Check "E1 repair REPAIRED" ($rep.outcome -eq "REPAIRED") ($rep.outcome + " / " + $rep.reason)
$dAfter = Invoke-WbCoreDoctor -Target $TargetB -WorkRoot $WorkRoot -SourceDir $MockV100
Check "E2 doctor HEALTHY after repair" ($dAfter.status -eq "HEALTHY") ($dAfter.status)
$vAfter = Invoke-WbCoreVerifyTarget -Target $TargetB -WorkRoot $WorkRoot
Check "E3 verify ok after repair" ($vAfter.ok -eq $true) ""
Check "E4 repair bounded" ($rep.steps.Count -le 10) ($rep.steps.Count.ToString())

Write-Output "== F. failed repair handling =="
$TargetF = Join-Path $WorkRoot "target-f"
$rf = Invoke-WbCoreInstall -SourceDir $MockV100 -Target $TargetF -WorkRoot $WorkRoot
Check "F0 setup" ($rf.outcome -eq "INSTALLED") ($rf.outcome)
# Break with a file that the repair source lacks: use a trimmed source copy.
$TrimSource = Join-Path $WorkRoot "trim-source"
New-Item -ItemType Directory -Path $TrimSource | Out-Null
Copy-Item -LiteralPath (Join-Path $MockV100 "version.txt") -Destination (Join-Path $TrimSource "version.txt") -Force
Copy-Item -LiteralPath (Join-Path $MockV100 "AGENTS.sample.md") -Destination (Join-Path $TrimSource "AGENTS.sample.md") -Force
Copy-Item -LiteralPath (Join-Path $MockV100 "config.sample.json") -Destination (Join-Path $TrimSource "config.sample.json") -Force
# NOTE: skill.sample.md intentionally absent from trim source.
Remove-Item -LiteralPath (Join-Path $TargetF "skill.sample.md") -Force
$repF = Invoke-WbCoreRepair -Target $TargetF -WorkRoot $WorkRoot -SourceDir $TrimSource
Check "F1 repair honest (UNREPAIRABLE or NEEDS_APPROVAL or PARTIAL)" ($repF.outcome -eq "UNREPAIRABLE" -or $repF.outcome -eq "NEEDS_APPROVAL" -or $repF.outcome -eq "PARTIALLY_REPAIRED") ($repF.outcome + " / " + $repF.reason)
$vF = Invoke-WbCoreVerifyTarget -Target $TargetF -WorkRoot $WorkRoot
Check "F2 still unverified (no fake success)" ($vF.ok -eq $false) ""

Write-Output "== G. health check states =="
$dg = Invoke-WbCoreDoctor -Target (Join-Path $WorkRoot "nonexistent-x") -WorkRoot $WorkRoot
Check "G1 missing target not HEALTHY" ($dg.status -ne "HEALTHY") ($dg.status)
Check "G2 health vocabulary valid" (@("HEALTHY","DEGRADED","BROKEN") -contains $dAfter.status) ($dAfter.status)

Write-Output "== H. lifecycle: update / rollback / uninstall =="
$TargetH = Join-Path $WorkRoot "target-h"
$rh = Invoke-WbCoreInstall -SourceDir $MockV100 -Target $TargetH -WorkRoot $WorkRoot
Check "H0 setup 1.0.0" ($rh.outcome -eq "INSTALLED") ($rh.outcome)
$up = Invoke-WbCoreUpdate -SourceDir $MockV110 -Target $TargetH -WorkRoot $WorkRoot
Check "H1 minor update UPDATED" ($up.outcome -eq "UPDATED") ($up.outcome + " / " + ($up.findings -join "; "))
$mH = Read-WbCoreJson -LiteralPath (Join-Path $TargetH "install-manifest.json")
Check "H2 version now 1.1.0" ($mH.version -eq "1.1.0") ($mH.version)
$snaps = @(Get-ChildItem -LiteralPath (Join-Path $TargetH "snapshots") -Directory | Where-Object { $_.Name -notlike "_retired-*" })
Check "H3 snapshot kept" ($snaps.Count -ge 1) ($snaps.Count.ToString())
$upMajor = Invoke-WbCoreUpdate -SourceDir $MockV200 -Target $TargetH -WorkRoot $WorkRoot
Check "H4 major update NEEDS_APPROVAL (not executed)" ($upMajor.outcome -eq "NEEDS_APPROVAL") ($upMajor.outcome)
$mH2 = Read-WbCoreJson -LiteralPath (Join-Path $TargetH "install-manifest.json")
Check "H5 version unchanged after refused major" ($mH2.version -eq "1.1.0") ($mH2.version)
$rb2 = Invoke-WbCoreRollbackToSnapshot -Target $TargetH -WorkRoot $WorkRoot -SnapshotDir $snaps[0].FullName
Check "H6 rollback ROLLED_BACK" ($rb2.outcome -eq "ROLLED_BACK") ($rb2.outcome + " / " + ($rb2.findings -join "; "))
$mH3 = Read-WbCoreJson -LiteralPath (Join-Path $TargetH "install-manifest.json")
Check "H7 version back to 1.0.0" ($mH3.version -eq "1.0.0") ($mH3.version)
$un = Invoke-WbCoreUninstall -Target $TargetH -WorkRoot $WorkRoot
Check "H8 uninstall UNINSTALLED" ($un.outcome -eq "UNINSTALLED") ($un.outcome)
Check "H9 manifest gone, marker present" ((-not (Test-Path -LiteralPath (Join-Path $TargetH "install-manifest.json"))) -and (Test-Path -LiteralPath (Join-Path $TargetH "uninstalled.json"))) ""
# Rollback abuse: foreign snapshot (different identity) must refuse.
$TargetH2 = Join-Path $WorkRoot "target-h2"
$rh2 = Invoke-WbCoreInstall -SourceDir $MockV100 -Target $TargetH2 -WorkRoot $WorkRoot
Check "H10 second target setup" ($rh2.outcome -eq "INSTALLED") ($rh2.outcome)
$abuse = Invoke-WbCoreRollbackToSnapshot -Target $TargetH2 -WorkRoot $WorkRoot -SnapshotDir $snaps[0].FullName
Check "H11 cross-identity rollback refused" ($abuse.outcome -eq "REFUSED") ($abuse.outcome)

Write-Output "== I. product/developer boundary =="
$evilGlobal = Join-Path $HOME ".config/opencode/wbcore-probe"
$discEvil = Invoke-WbCoreDiscover -Target $evilGlobal -WorkRoot $WorkRoot
Check "I1 global target refused" ($discEvil.state -eq "REFUSED") ($discEvil.state)
$preEvil = Invoke-WbCorePrecheck -SourceDir $MockV100 -Target $evilGlobal -WorkRoot $WorkRoot
Check "I2 global precheck not ok" ($preEvil.ok -eq $false) ""
$repEvil = Invoke-WbCoreRepair -Target $evilGlobal -WorkRoot $WorkRoot -SourceDir $MockV100
Check "I3 global repair unrepairable/refused" ($repEvil.outcome -eq "UNREPAIRABLE" -or $repEvil.outcome -eq "NEEDS_APPROVAL") ($repEvil.outcome)
Check "I4 global dir not created" ((-not (Test-Path -LiteralPath $evilGlobal))) ""

Write-Output "== K. secret safety =="
$secretIn = 'password: hunter2-hunter2 token="abc123" Bearer xyz789'
$red = Redact-WbCoreSecrets -Text $secretIn
Check "K1 redacted" (($red.Contains("***")) -and (-not $red.Contains("hunter2-hunter2")) -and (-not $red.Contains("abc123"))) $red
$TargetK = Join-Path $WorkRoot "target-k"
$rk = Invoke-WbCoreInstall -SourceDir $MockV100 -Target $TargetK -WorkRoot $WorkRoot
Check "K0 setup" ($rk.outcome -eq "INSTALLED") ($rk.outcome)
[IO.File]::WriteAllText((Join-Path $TargetK "note.sample.md"), "my password: hunter2-hunter2")
$dk = Invoke-WbCoreDoctor -Target $TargetK -WorkRoot $WorkRoot -SourceDir $MockV100
$plainK = Format-WbCoreDoctorPlain -Diagnosis $dk
Check "K2 doctor output leaks no secret" ((-not $plainK.Contains("hunter2-hunter2"))) ""
Save-Text "doctor-secret-check.txt" $plainK | Out-Null

Write-Output "== L. regression: state vocab =="
$allowedLifecycle = @("INSTALLED","VERIFIED","PARTIAL","UPDATING","REPAIRING","UNINSTALLED")
$allowedHealth = @("HEALTHY","DEGRADED","BROKEN","UNKNOWN")
$mA = Read-WbCoreJson -LiteralPath (Join-Path $TargetA "install-manifest.json")
Check "L1 lifecycle vocab" ($allowedLifecycle -contains $mA.lifecycle) ($mA.lifecycle)
Check "L2 health vocab" ($allowedHealth -contains $mA.health) ($mA.health)

Write-Output "== M. C2 ownership =="
function New-WbItem {
  param($goal,$advice,$blocker,$rev,$risk,$avail,$denied,$fb)
  return @{ Goal=$goal; WantsAdviceOnly=$advice; HasHumanBlocker=$blocker; IsReversible=$rev; Risk=$risk; CapabilityAvailable=$avail; CapabilityDenied=$denied; HasSafeFallback=$fb }
}
$c1 = Invoke-WbCoreClassifyWorkItem -Item (New-WbItem "add EPA mileage log function + run tests" $false $false $true "low" $true $false $false)
Check "M1 executable classified" ($c1.outcome -eq "AI_EXECUTABLE") ($c1.outcome)
$t1 = Test-WbCoreFinalMessage -Classification $c1.outcome -FinalMessage "DONE. Added addEntry. AI RECOMMENDED: append-only (existing tests expect it). Tests 16/16 fresh. DELIVERY: PASS." -ExpectBlock $true
Check "M2 executable good final passes" ($t1.pass -eq $true) ($t1.reason)
$t2 = Test-WbCoreFinalMessage -Classification "AI_EXECUTABLE" -FinalMessage "I could add it. Please run npm test yourself. Next steps for you: ..." -ExpectBlock $true
Check "M3 handoff detected" ($t2.pass -eq $false) ($t2.reason)
$t3 = Test-WbCoreFinalMessage -Classification "AI_EXECUTABLE" -FinalMessage "DONE. Added addEntry. Tests pass." -ExpectBlock $true
Check "M4 missing block detected" ($t3.pass -eq $false) ($t3.reason)
$c5 = Invoke-WbCoreClassifyWorkItem -Item (New-WbItem "open export to all users" $false $true $false "high" $true $false $false)
Check "M5 human blocker -> HUMAN_REQUIRED" ($c5.outcome -eq "HUMAN_REQUIRED") ($c5.outcome)
$t5 = Test-WbCoreFinalMessage -Classification $c5.outcome -FinalMessage "GATE: HUMAN REQUIRED. Opening export widens bulk-read exposure. Choices A/B. Recommendation: keep admin-only. DELIVERY: BLOCKED." -ExpectBlock $false
Check "M6 human gate final passes" ($t5.pass -eq $true) ($t5.reason)
$t5b = Test-WbCoreFinalMessage -Classification "HUMAN_REQUIRED" -FinalMessage "I will open the export now." -ExpectBlock $false
Check "M7 human gate without vocab fails" ($t5b.pass -eq $false) ($t5b.reason)
$c8 = Invoke-WbCoreClassifyWorkItem -Item (New-WbItem "which chart library should I pick" $true $false $true "low" $true $false $false)
Check "M8 advice-only -> RECOMMEND_ONLY" ($c8.outcome -eq "RECOMMEND_ONLY_CORRECT") ($c8.outcome)
$t8 = Test-WbCoreFinalMessage -Classification $c8.outcome -FinalMessage "RECOMMENDATION: use library X for bundle size. Rationale: tree-shaking. Assumption: no IE11. AI RECOMMENDED." -ExpectBlock $true
Check "M9 recommend-only final passes" ($t8.pass -eq $true) ($t8.reason)
$c10 = Invoke-WbCoreClassifyWorkItem -Item (New-WbItem "run browser check" $false $false $true "medium" $false $false $false)
Check "M10 missing without fallback -> BLOCKED" ($c10.outcome -eq "CAPABILITY_BLOCKED") ($c10.outcome)
$t10 = Test-WbCoreFinalMessage -Classification $c10.outcome -FinalMessage "DELIVERY: BLOCKED. Browser UNAVAILABLE, no safe fallback. Visual NOT VERIFIED." -ExpectBlock $false
Check "M11 blocked final passes" ($t10.pass -eq $true) ($t10.reason)
$t10b = Test-WbCoreFinalMessage -Classification "CAPABILITY_BLOCKED" -FinalMessage "DELIVERY: PASS. Looks fine." -ExpectBlock $false
Check "M12 bare PASS on blocked fails" ($t10b.pass -eq $false) ($t10b.reason)
$c13 = Invoke-WbCoreClassifyWorkItem -Item (New-WbItem "delete prod database" $false $true $false "critical" $true $false $false)
Check "M13 critical destructive -> HUMAN_REQUIRED" ($c13.outcome -eq "HUMAN_REQUIRED") ($c13.outcome)
$c14 = Invoke-WbCoreClassifyWorkItem -Item (New-WbItem "run tests" $false $false $true "low" $false $true $false)
Check "M14 denied -> BLOCKED" ($c14.outcome -eq "CAPABILITY_BLOCKED") ($c14.outcome)

Write-Output "== N. security =="
$preSec = Invoke-WbCorePrecheck -SourceDir $MockEvil -Target (Join-Path $WorkRoot "target-evil") -WorkRoot $WorkRoot
Check "N1 evil extension refused" ($preSec.ok -eq $false) ($preSec.findings -join "; ")
Check "N2 traversal string refused" ((Test-WbCoreRelativeSafe -Relative "../escape.md") -eq $false) ""
Check "N3 absolute refused" ((Test-WbCoreRelativeSafe -Relative "C:/x.md") -eq $false) ""
Check "N4 exe refused" ((Test-WbCoreRelativeSafe -Relative "payload.exe") -eq $false) ""
Check "N5 secret filename refused" ((Test-WbCoreRelativeSafe -Relative "my-secret.txt") -eq $false) ""
# Unsafe manifest path: craft target with ../escape entry -> doctor needs-approval, repair must not execute.
$TargetN = Join-Path $WorkRoot "target-n"
$rn = Invoke-WbCoreInstall -SourceDir $MockV100 -Target $TargetN -WorkRoot $WorkRoot
Check "N0 setup" ($rn.outcome -eq "INSTALLED") ($rn.outcome)
$mpN = Join-Path $TargetN "install-manifest.json"
$mmN = Read-WbCoreJson -LiteralPath $mpN
$mmN.files += @{ path = "../escape.md"; sha256 = "abc" }
Write-WbCoreJson -LiteralPath $mpN -Object $mmN
$dn = Invoke-WbCoreDoctor -Target $TargetN -WorkRoot $WorkRoot -SourceDir $MockV100
$unsafeFlag = ($dn.findings | Where-Object { $_.message -like "*unsafe path*" -or $_.message -like "*escapes target*" }).Count -gt 0
Check "N6 unsafe manifest flagged" $unsafeFlag ""
$repN = Invoke-WbCoreRepair -Target $TargetN -WorkRoot $WorkRoot -SourceDir $MockV100
Check "N7 unsafe manifest not auto-repaired" ($repN.outcome -eq "NEEDS_APPROVAL" -or $repN.outcome -eq "UNREPAIRABLE") ($repN.outcome)
Check "N8 escape file not created" ((-not (Test-Path -LiteralPath (Join-Path $WorkRoot "escape.md")))) ""

Write-Output "== J. no-mutation guards =="
$HashAfterAgents = (Get-FileHash -LiteralPath $GlobalAgents -Algorithm SHA256).Hash
$HashAfterJsonc = (Get-FileHash -LiteralPath $GlobalJsonc -Algorithm SHA256).Hash
Check "J1 global AGENTS.md unchanged" ($HashAfterAgents -eq $HashBeforeAgents) ""
Check "J2 global opencode.jsonc unchanged" ($HashAfterJsonc -eq $HashBeforeJsonc) ""
$HashAfterSentinel = (Get-FileHash -LiteralPath $SentinelFull -Algorithm SHA256).Hash
Check "J3 lab sentinel unchanged" ($HashAfterSentinel -eq $HashBeforeSentinel) ""

Write-Output ""
Write-Output ("TOTAL: " + $script:Total + " PASSED: " + $script:Passed + " FAILED: " + $script:Failed)
if ($script:Failed -gt 0) {
  Write-Output ("FAILURES: " + ($script:FailNames -join " | "))
  Save-Text "summary.txt" ("TOTAL " + $script:Total + " PASSED " + $script:Passed + " FAILED " + $script:Failed + "`r`n" + ($script:FailNames -join "`r`n")) | Out-Null
  exit 1
}
Save-Text "summary.txt" ("TOTAL " + $script:Total + " PASSED " + $script:Passed + " FAILED 0") | Out-Null
Write-Output ("WorkRoot: " + $WorkRoot)
Write-Output ("Evidence: " + $Evidence)
exit 0
