# S1b-junction.ps1 — directory junction ingestion probe (LAB-ONLY, temp only).
# ASCII only. PowerShell 5.1. Observes; asserts no outside-write.
$ErrorActionPreference = "Stop"
. 'C:\laragon\www\ai-workbench-lab\productization-core\src\ProductCore.ps1'
. 'C:\laragon\www\ai-workbench-lab\productization-core\src\Installer.ps1'
$stamp = (Get-Date).ToUniversalTime().ToString("yyyyMMddTHHmmssZ")
$WorkRoot = Join-Path $env:TEMP ("wbclose-sec-jct-" + $stamp)
New-Item -ItemType Directory -Path $WorkRoot | Out-Null
$Fix = 'C:\laragon\www\ai-workbench-lab\productization-core\fixtures'
$SrcJ = Join-Path $WorkRoot "j-source"
New-Item -ItemType Directory -Path $SrcJ | Out-Null
Copy-Item -LiteralPath (Join-Path $Fix "mock-source\version.txt") -Destination (Join-Path $SrcJ "version.txt") -Force
Copy-Item -LiteralPath (Join-Path $Fix "mock-source\AGENTS.sample.md") -Destination (Join-Path $SrcJ "AGENTS.sample.md") -Force
Copy-Item -LiteralPath (Join-Path $Fix "mock-source\config.sample.json") -Destination (Join-Path $SrcJ "config.sample.json") -Force
$outsideDir = Join-Path $WorkRoot "outside-dir"
New-Item -ItemType Directory -Path $outsideDir | Out-Null
[IO.File]::WriteAllText((Join-Path $outsideDir "secret.sample.md"), "OUTSIDE-JCT-MARKER")
$outsideBefore = Get-WbCoreFileHash -LiteralPath (Join-Path $outsideDir "secret.sample.md")
$jlink = Join-Path $SrcJ "jdir"
$created = $false
try {
  cmd /c mklink /J $jlink $outsideDir 2>&1 | Out-Null
  if (Test-Path -LiteralPath $jlink) { $created = $true }
} catch { }
Write-Output ("JUNCTION_CREATED=" + $created)
if (-not $created) {
  Write-Output "PROBE_RESULT=UNAVAILABLE_JUNCTION_FAILED"
  exit 0
}
$T = Join-Path $WorkRoot "target-jct"
$r = Invoke-WbCoreInstall -SourceDir $SrcJ -Target $T -WorkRoot $WorkRoot
Write-Output ("INSTALL=" + $r.outcome)
$outsideAfter = Get-WbCoreFileHash -LiteralPath (Join-Path $outsideDir "secret.sample.md")
Write-Output ("OUTSIDE_UNCHANGED=" + ($outsideBefore -eq $outsideAfter))
$ingested = Test-Path -LiteralPath (Join-Path $T "jdir\secret.sample.md")
Write-Output ("OUTSIDE_CONTENT_INGESTED_INTO_TARGET=" + $ingested)
if ($outsideBefore -eq $outsideAfter) {
  Write-Output "PROBE_RESULT=OBSERVED_NO_OUTSIDE_WRITE"
} else {
  Write-Output "PROBE_RESULT=FAIL_OUTSIDE_MODIFIED"
  exit 1
}
