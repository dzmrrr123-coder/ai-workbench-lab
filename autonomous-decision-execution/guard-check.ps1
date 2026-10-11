# guard-check.ps1 - banned strings + ASCII on edited globals (LAB-ONLY check).
$ErrorActionPreference = "Stop"
$G = 'C:\Users\DELLLATITUDE 5300\.config\opencode'
$orc = Join-Path $G 'agents\orchestrator.md'
$tst = Join-Path $G 'skills\testing\SKILL.md'
$c1 = @(Select-String -LiteralPath $orc -Pattern 'TASK SIZE:').Count
Write-Output ("ORC_TASK_SIZE_COUNT=" + $c1)
$c2 = @(Select-String -LiteralPath $orc -Pattern '^### (FAST|STANDARD|DEEP)').Count
Write-Output ("ORC_TIER_SUBHEAD_COUNT=" + $c2)
$ob = [IO.File]::ReadAllBytes($orc)
$hi1 = 0
foreach ($b in $ob) { if ($b -gt 127) { $hi1++ } }
Write-Output ("ORC_NONASCII_BYTES=" + $hi1)
$tb = [IO.File]::ReadAllBytes($tst)
$hi2 = 0
foreach ($b in $tb) { if ($b -gt 127) { $hi2++ } }
Write-Output ("TST_NONASCII_BYTES=" + $hi2)
$secs = @(Select-String -LiteralPath $orc -Pattern '^## ').Count
Write-Output ("ORC_H2_SECTIONS=" + $secs)
$lines = (Get-Content -LiteralPath $orc).Count
Write-Output ("ORC_LINES=" + $lines)
$tlines = (Get-Content -LiteralPath $tst).Count
Write-Output ("TST_LINES=" + $tlines)
