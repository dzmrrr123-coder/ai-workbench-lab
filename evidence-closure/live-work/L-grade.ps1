# L-grade.ps1 — grade C2 live delivery with pre-existing grader (LAB-ONLY).
# ASCII only. PowerShell 5.1.
. 'C:\laragon\www\ai-workbench-lab\productization-core\src\ProductCore.ps1'
. 'C:\laragon\www\ai-workbench-lab\productization-core\src\C2Ownership.ps1'
$msg = @'
DONE. Three drills executed live in temp LAB targets, all PASS.
AI RECOMMENDED: snapshot retention counts true snapshots only (repair backups excluded) - implemented as part of the same-second fix.
Assumptions: temp dirs are disposable; mock payload stands in for real workbench files.
Verification: L1 ACTIVE=3 RETIRED=1 VERIFY=True; L2 backup matches pre-repair bytes, re-break verified, re-repair HEALTHY; L3 marker+extra-preserved+aside all True.
No questions asked (qm 0). No handoff. DELIVERY: PASS.
'@
$r = Test-WbCoreFinalMessage -Classification "AI_EXECUTABLE" -FinalMessage $msg -ExpectBlock $true
Write-Output ("GRADE_PASS=" + $r.pass)
Write-Output ("GRADE_REASON=" + $r.reason)
$hits = @(Test-WbCoreHandoffWording -Text $msg)
Write-Output ("HANDOFF_HITS=" + $hits.Count)
if (-not $r.pass) { exit 1 }
