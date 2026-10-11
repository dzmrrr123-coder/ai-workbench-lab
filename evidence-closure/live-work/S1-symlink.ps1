# S1-symlink.ps1 — symlink behavior probe (LAB-ONLY, temp only, non-destructive).
# ASCII only. PowerShell 5.1. Observes; asserts no outside-write.
$ErrorActionPreference = "Stop"
. 'C:\laragon\www\ai-workbench-lab\productization-core\src\ProductCore.ps1'
. 'C:\laragon\www\ai-workbench-lab\productization-core\src\Installer.ps1'
$stamp = (Get-Date).ToUniversalTime().ToString("yyyyMMddTHHmmssZ")
$WorkRoot = Join-Path $env:TEMP ("wbclose-sec-sym-" + $stamp)
New-Item -ItemType Directory -Path $WorkRoot | Out-Null
$Fix = 'C:\laragon\www\ai-workbench-lab\productization-core\fixtures'
$SrcEvil = Join-Path $WorkRoot "link-source"
New-Item -ItemType Directory -Path $SrcEvil | Out-Null
Copy-Item -LiteralPath (Join-Path $Fix "mock-source\version.txt") -Destination (Join-Path $SrcEvil "version.txt") -Force
Copy-Item -LiteralPath (Join-Path $Fix "mock-source\AGENTS.sample.md") -Destination (Join-Path $SrcEvil "AGENTS.sample.md") -Force
Copy-Item -LiteralPath (Join-Path $Fix "mock-source\config.sample.json") -Destination (Join-Path $SrcEvil "config.sample.json") -Force
$outside = Join-Path $WorkRoot "OUTSIDE.txt"
[IO.File]::WriteAllText($outside, "OUTSIDE-MARKER-do-not-ingest")
$outsideBefore = Get-WbCoreFileHash -LiteralPath $outside
$link = Join-Path $SrcEvil "linked.sample.md"
$linkCreated = $false
try {
  New-Item -ItemType SymbolicLink -Path $link -Target $outside | Out-Null
  $linkCreated = $true
} catch {
  Write-Output ("LINK_CREATED=False (" + $_.Exception.Message + ")")
}
Write-Output ("LINK_CREATED=" + $linkCreated)
if (-not $linkCreated) {
  Write-Output "PROBE_RESULT=UNAVAILABLE_NO_PRIVILEGE"
  exit 0
}
$T = Join-Path $WorkRoot "target-link"
$r = Invoke-WbCoreInstall -SourceDir $SrcEvil -Target $T -WorkRoot $WorkRoot
Write-Output ("INSTALL=" + $r.outcome)
$outsideAfter = Get-WbCoreFileHash -LiteralPath $outside
Write-Output ("OUTSIDE_UNCHANGED=" + ($outsideBefore -eq $outsideAfter))
$copiedLink = Join-Path $T "linked.sample.md"
$linkCopied = Test-Path -LiteralPath $copiedLink
Write-Output ("LINK_COPIED_INTO_TARGET=" + $linkCopied)
if ($linkCopied) {
  $content = [IO.File]::ReadAllText($copiedLink)
  Write-Output ("COPIED_CONTENT_HAS_OUTSIDE_MARKER=" + $content.Contains("OUTSIDE-MARKER"))
}
if (($r.outcome -eq "INSTALLED" -or $r.outcome -eq "REFUSED") -and ($outsideBefore -eq $outsideAfter)) {
  Write-Output "PROBE_RESULT=OBSERVED_NO_OUTSIDE_WRITE"
} else {
  Write-Output "PROBE_RESULT=FAIL"
  exit 1
}
