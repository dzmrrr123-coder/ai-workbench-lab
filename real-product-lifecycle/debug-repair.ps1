# debug-repair.ps1 - diagnose why nested missing file is not restored (LAB-ONLY).
$ErrorActionPreference = "Stop"
$Core = 'C:\laragon\www\ai-workbench-lab\productization-core'
. (Join-Path $Core 'src\ProductCore.ps1')
. (Join-Path $Core 'src\Installer.ps1')
. (Join-Path $Core 'src\Doctor.ps1')
. (Join-Path $Core 'src\Repair.ps1')
$P1 = 'C:\laragon\www\ai-workbench-lab\real-product-lifecycle\payload-v1.0.0'
$WR = Join-Path $env:TEMP ("dbgrep-" + (Get-Date -Format "yyyyMMddHHmmss"))
New-Item -ItemType Directory -Path $WR | Out-Null
$T = Join-Path $WR "wb"
Invoke-WbCoreInstall -SourceDir $P1 -Target $T -WorkRoot $WR | Out-Null
Remove-Item -LiteralPath (Join-Path $T "skills\testing\SKILL.md") -Force
Write-Output ("source exists: " + (Test-Path -LiteralPath (Join-Path $P1 "skills\testing\SKILL.md")))
Write-Output ("relSafe: " + (Test-WbCoreRelativeSafe -Relative "skills\testing\SKILL.md"))
$d = Invoke-WbCoreDoctor -Target $T -WorkRoot $WR -SourceDir $P1
$errs = @($d.findings | Where-Object { $_.severity -eq "error" })
Write-Output ("ERRORS: " + $errs.Count)
foreach ($e in $errs) { Write-Output ("  [" + $e.severity + "] rec=" + $e.recovery + " msg=" + $e.message) }
foreach ($e in $errs) {
  if ($e.message -like "missing:*") {
    $rel = $e.message.Substring(9).Trim()
    Write-Output ("PARSED REL: '" + $rel + "'")
    Write-Output ("  safe=" + (Test-WbCoreRelativeSafe -Relative $rel))
    $src = Join-Path $P1 $rel
    Write-Output ("  src=" + $src + " exists=" + (Test-Path -LiteralPath $src))
  }
}
$rep = Invoke-WbCoreRepair -Target $T -WorkRoot $WR -SourceDir $P1
Write-Output ("REPAIR OUTCOME: " + $rep.outcome + " | " + $rep.reason)
foreach ($s in $rep.steps) { Write-Output ("  step: " + $s.action + " => " + $s.result) }