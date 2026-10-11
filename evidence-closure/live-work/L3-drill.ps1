# L3-drill.ps1 — C2 live run L3: uninstall with snapshots + extra file (LAB-ONLY).
# ASCII only. PowerShell 5.1. Temp targets only.
$ErrorActionPreference = "Stop"
. 'C:\laragon\www\ai-workbench-lab\productization-core\src\ProductCore.ps1'
. 'C:\laragon\www\ai-workbench-lab\productization-core\src\Installer.ps1'
$stamp = (Get-Date).ToUniversalTime().ToString("yyyyMMddTHHmmssZ")
$WorkRoot = Join-Path $env:TEMP ("wbclose-live-uninst-" + $stamp)
New-Item -ItemType Directory -Path $WorkRoot | Out-Null
$Fix = 'C:\laragon\www\ai-workbench-lab\productization-core\fixtures'
$T = Join-Path $WorkRoot "target-uninst"
Write-Output ("WORKROOT=" + $WorkRoot)
$r1 = Invoke-WbCoreInstall -SourceDir (Join-Path $Fix "mock-source") -Target $T -WorkRoot $WorkRoot
Write-Output ("INSTALL=" + $r1.outcome)
$s1 = New-WbCoreSnapshot -Target $T -WorkRoot $WorkRoot
Write-Output ("SNAPSHOT=ok")
$extra = Join-Path $T "user-note.sample.md"
[IO.File]::WriteAllText($extra, "user file, not in manifest - must survive uninstall")
$un = Invoke-WbCoreUninstall -Target $T -WorkRoot $WorkRoot
Write-Output ("UNINSTALL=" + $un.outcome)
$manifestGone = -not (Test-Path -LiteralPath (Join-Path $T "install-manifest.json"))
$markerHere = Test-Path -LiteralPath (Join-Path $T "uninstalled.json")
$extraKept = Test-Path -LiteralPath $extra
$installedGone = -not (Test-Path -LiteralPath (Join-Path $T "AGENTS.sample.md"))
$retiredAside = Test-Path -LiteralPath ($T + "-snapshots-retired")
Write-Output ("MANIFEST_GONE=" + $manifestGone)
Write-Output ("MARKER=" + $markerHere)
Write-Output ("EXTRA_PRESERVED=" + $extraKept)
Write-Output ("INSTALLED_GONE=" + $installedGone)
Write-Output ("SNAPSHOTS_ASIDE=" + $retiredAside)
if (($un.outcome -eq "UNINSTALLED") -and $manifestGone -and $markerHere -and $extraKept -and $installedGone -and $retiredAside) {
  Write-Output "DRILL_RESULT=PASS"
} else {
  Write-Output "DRILL_RESULT=FAIL"
  exit 1
}
