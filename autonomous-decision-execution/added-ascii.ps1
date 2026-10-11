# added-ascii.ps1 - confirm added lines are pure ASCII (LAB-ONLY check).
$ErrorActionPreference = "Stop"
$G = 'C:\Users\DELLLATITUDE 5300\.config\opencode'
$orcLines = Get-Content -LiteralPath (Join-Path $G 'agents\orchestrator.md')
$addedOrc = $orcLines[73..79]
$bad = 0
foreach ($ln in $addedOrc) {
  foreach ($ch in $ln.ToCharArray()) {
    if ([int]$ch -gt 127) { $bad++; Write-Output ("NONASCII ORC: " + $ln) }
  }
}
Write-Output ("ORC_ADDED_NONASCII=" + $bad)
$tstLines = Get-Content -LiteralPath (Join-Path $G 'skills\testing\SKILL.md')
$addedTst = $tstLines[35..37]
$bad2 = 0
foreach ($ln in $addedTst) {
  foreach ($ch in $ln.ToCharArray()) {
    if ([int]$ch -gt 127) { $bad2++; Write-Output ("NONASCII TST: " + $ln) }
  }
}
Write-Output ("TST_ADDED_NONASCII=" + $bad2)
Write-Output "--- added orchestrator text ---"
foreach ($ln in $addedOrc) { Write-Output $ln }
