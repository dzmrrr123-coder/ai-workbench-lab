# S2-uninstall-sweep.ps1 — uninstall removes exactly manifest scope (LAB-ONLY).
# ASCII only. PowerShell 5.1. Temp targets only.
$ErrorActionPreference = "Stop"
. 'C:\laragon\www\ai-workbench-lab\productization-core\src\ProductCore.ps1'
. 'C:\laragon\www\ai-workbench-lab\productization-core\src\Installer.ps1'
$stamp = (Get-Date).ToUniversalTime().ToString("yyyyMMddTHHmmssZ")
$WorkRoot = Join-Path $env:TEMP ("wbclose-sec-sweep-" + $stamp)
New-Item -ItemType Directory -Path $WorkRoot | Out-Null
$Fix = 'C:\laragon\www\ai-workbench-lab\productization-core\fixtures'
$T = Join-Path $WorkRoot "target-sweep"
$r1 = Invoke-WbCoreInstall -SourceDir (Join-Path $Fix "mock-source") -Target $T -WorkRoot $WorkRoot
Write-Output ("INSTALL=" + $r1.outcome)
$m = Read-WbCoreJson -LiteralPath (Join-Path $T "install-manifest.json")
$listed = @($m.files | ForEach-Object { [string]$_.path })
Write-Output ("LISTED_COUNT=" + $listed.Count)
$extra = Join-Path $T "my-keep.sample.md"
$extraContent = "USER-CONTENT-KEEP-ME-12345"
[IO.File]::WriteAllText($extra, $extraContent)
$un = Invoke-WbCoreUninstall -Target $T -WorkRoot $WorkRoot
Write-Output ("UNINSTALL=" + $un.outcome)
$allGone = $true
foreach ($rel in $listed) {
  if (Test-Path -LiteralPath (Join-Path $T $rel)) { $allGone = $false }
}
$extraKept = (Test-Path -LiteralPath $extra) -and ([IO.File]::ReadAllText($extra) -eq $extraContent)
Write-Output ("ALL_LISTED_GONE=" + $allGone)
Write-Output ("EXTRA_CONTENT_INTACT=" + $extraKept)
if (($un.outcome -eq "UNINSTALLED") -and $allGone -and $extraKept) {
  Write-Output "PROBE_RESULT=PASS"
} else {
  Write-Output "PROBE_RESULT=FAIL"
  exit 1
}
