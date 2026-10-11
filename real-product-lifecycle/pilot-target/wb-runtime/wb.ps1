# wb.ps1 - product-track diagnostic surface (X1) + repair authority (X4).
# LAB-ONLY. Thin wrapper over proven product-core modules. ASCII, PS 5.1.
# Usage:
#   powershell -ExecutionPolicy Bypass -File wb.ps1 diagnose [-Target <dir>]
#              [-WorkRoot <dir>] [-Source <dir>] [-Detail] [-Repair]
param(
  [ValidateSet("diagnose", "install", "repair", "rollback", "uninstall", "snapshot")][string]$Action = "diagnose",
  [string]$Target = "",
  [string]$WorkRoot = "",
  [string]$Source = "",
  [string]$Snapshot = "",
  [string]$Core = "",
  [switch]$Detail,
  [switch]$Repair,
  [switch]$Confirm
)
$ErrorActionPreference = "Stop"
$Track = Split-Path -Parent $PSCommandPath
# Core resolves RELATIVE to this script by default, so the shipped file carries
# no build-machine path. -Core exists for the LAB harness, which runs this same
# file from a directory where the modules live elsewhere. If neither is present
# the tool refuses loudly: a silent fallback to a developer's absolute path would
# make the pilot look healthy while running code they never received.
if ($Core -eq "") { $Core = Join-Path $Track "core" }
if (-not (Test-Path -LiteralPath (Join-Path $Core "src\ProductCore.ps1"))) {
  Write-Output "WB: BLOCKED - the Workbench core modules were not found."
  Write-Output ("WB: looked for: " + (Join-Path $Core "src\ProductCore.ps1"))
  Write-Output "WB: Re-download the pilot package and check it against PACKAGE-MANIFEST.txt."
  exit 3
}
. (Join-Path $Core 'src\ProductCore.ps1')
. (Join-Path $Core 'src\Installer.ps1')
. (Join-Path $Core 'src\Doctor.ps1')
. (Join-Path $Core 'src\Repair.ps1')

# ---- X4 authority map: class -> AUTO | HUMAN --------------------------
function Get-WbAuthority {
  param([Parameter(Mandatory=$true)][string]$FindingOrClass)
  $h = $FindingOrClass
  # AUTO classes (proven safe, reversible, bounded)
  if ($h -like "missing:*") { return "AUTO" }
  if ($h -like "hash mismatch:*") { return "AUTO" }
  if ($h -like "config unparsable*") { return "AUTO" }
  if ($h -like "incomplete:*") { return "AUTO" }
  if ($h -like "lifecycle says PARTIAL*") { return "AUTO" }
  # HUMAN classes
  if ($h -like "manifest lists unsafe path*") { return "HUMAN" }
  if ($h -like "*escapes target*") { return "HUMAN" }
  if ($h -like "extra file not in manifest*") { return "HUMAN" }
  if ($h -like "target not writable*") { return "HUMAN" }
  if ($h -like "conflict:*") { return "HUMAN" }
  if ($h -like "corrupt:*") { return "HUMAN" }
  if ($h -like "manifest unreadable*") { return "HUMAN" }
  if ($h -like "missing install-manifest.json*") { return "HUMAN" }
  if ($h -like "target does not exist*") { return "HUMAN" }
  if ($h -like "target outside work root*") { return "HUMAN" }
  if ($h -like "empty dir*") { return "HUMAN" }
  return "HUMAN"   # default fail-closed
}

function Get-WbDefaultWorkRoot {
  $d = Join-Path $env:TEMP ("wb-product-track-" + (Get-Date -Format "yyyyMMddHHmmss"))
  New-Item -ItemType Directory -Path $d -Force | Out-Null
  return $d
}

if ($WorkRoot -eq "") { $WorkRoot = Get-WbDefaultWorkRoot }
if ($Target -eq "") { $Target = $WorkRoot }
if ($Source -eq "") {
  # Drift checking compares against the payload this runtime shipped with. When
  # -Core is given (LAB harness), its sample is used; otherwise the one next to
  # this script. No build-machine path is ever assumed.
  $Source = Join-Path $Core "fixtures\mock-source"
  if (-not (Test-Path -LiteralPath $Source)) {
    Write-Output "WB: BLOCKED - the reference sample for drift checking was not found."
    Write-Output "WB: pass -Source <path-to-doctrine-folder> instead."
    exit 3
  }
}

function Format-WbProductDefault {
  param([Parameter(Mandatory=$true)]$Diagnosis)
  # X1: result-first, beginner-readable. No internal jargon, no technical dump.
  $l = @()
  $l += ("STATUS: " + $Diagnosis.status)
  $l += $Diagnosis.summary
  $l += ""
  $errs = @($Diagnosis.findings | Where-Object { $_.severity -eq "error" })
  $warns = @($Diagnosis.findings | Where-Object { $_.severity -eq "warn" })
  if ($errs.Count -gt 0) {
    $l += "Problems:"
    foreach ($e in $errs) {
      $route = "Workbench can fix this safely"
      if ($e.recovery -eq "needs-approval") { $route = "needs your decision" }
      if ($e.recovery -eq "unrepairable") { $route = "cannot be fixed automatically" }
      $l += ("- " + $e.message + " (" + $route + ")")
    }
    $l += ""
  }
  if ($warns.Count -gt 0) {
    # A warning that needs a decision must NOT be filed under "can wait" (X4:
    # an unknown extra file is a human question, not a background note).
    $warnNeedsYou = @($warns | Where-Object { $_.recovery -eq "needs-approval" -or $_.recovery -eq "unrepairable" })
    $warnLater = @($warns | Where-Object { $_.recovery -ne "needs-approval" -and $_.recovery -ne "unrepairable" })
    if ($warnNeedsYou.Count -gt 0) {
      $l += "Need your decision:"
      foreach ($w in $warnNeedsYou) {
        $route = "needs your decision"
        if ($w.recovery -eq "unrepairable") { $route = "cannot be fixed automatically" }
        $l += ("- " + $w.message + " (" + $route + ")")
      }
      $l += ""
    }
    if ($warnLater.Count -gt 0) {
      $l += "Warnings (can wait):"
      foreach ($w in $warnLater) { $l += ("- " + $w.message) }
      $l += ""
    }
  }
  $l += ("What you need to do: " + $(if ($errs.Count -eq 0) { "nothing." } else { "see the items above." }))
  return ($l -join "`r`n")
}

$lines = @()

# ---- lifecycle verbs (thin CLI over the already-proven product-core) ------
# Destructive verbs require an explicit -Confirm, so a pilot user cannot lose
# work by typing a command wrong. No new capability, no widened allowlist.
switch ($Action) {
  "install" {
    if ($Source -eq "") { Write-Output "INSTALL: BLOCKED - tell me which folder holds the payload (-Source <dir>)."; exit 2 }
    $r = Invoke-WbCoreInstall -SourceDir $Source -Target $Target -WorkRoot $WorkRoot
    $lines += ("INSTALL: " + $r.outcome)
    foreach ($f in @($r.findings)) { $lines += ("  - " + $f) }
    if ($r.outcome -ne "INSTALLED") {
      $lines += "Next: run diagnose to see what is blocking the install."
      ($lines -join "`r`n") | Write-Output
      exit 1
    }
    $lines += ("  installed at: " + $Target)
    ($lines -join "`r`n") | Write-Output
    exit 0
  }
  "repair" {
    # X4: only AUTO classes run; HUMAN classes are refused internally.
    $rep = Invoke-WbCoreRepair -Target $Target -WorkRoot $WorkRoot -SourceDir $Source
    $lines += ("REPAIR: " + $rep.outcome)
    foreach ($st in $rep.steps) { $lines += ("  - " + $st.action + " => " + $st.result) }
    if ($rep.reason) { $lines += ("  reason: " + $rep.reason) }
    $lines += ""
    $d = Invoke-WbCoreDoctor -Target $Target -WorkRoot $WorkRoot -SourceDir $Source
    $lines += (Format-WbProductDefault -Diagnosis $d)
    ($lines -join "`r`n") | Write-Output
    exit 0
  }
  "snapshot" {
    # A pilot user should be able to save a restore point before experimenting.
    try {
      $snap = New-WbCoreSnapshot -Target $Target -WorkRoot $WorkRoot
      $lines += ("SNAPSHOT: created " + $snap)
      $lines += "If something goes wrong, run: wb rollback -Target <folder> -Confirm"
    } catch {
      $lines += ("SNAPSHOT: FAILED - " + $_.Exception.Message)
      ($lines -join "`r`n") | Write-Output
      exit 1
    }
    ($lines -join "`r`n") | Write-Output
    exit 0
  }
  "rollback" {
    if (-not $Confirm) { Write-Output "ROLLBACK: BLOCKED - rollback replaces current files. Re-run with -Confirm if you really want it."; exit 2 }
    $snaps = @(Get-WbCoreSnapshotSeqs -SnapRoot (Join-Path $Target "snapshots"))
    if ($snaps.Count -eq 0) { Write-Output "ROLLBACK: BLOCKED - there are no restore points to go back to."; exit 2 }
    $pick = $null
    if ($Snapshot -ne "") {
      $pick = @(Get-ChildItem -LiteralPath (Join-Path $Target "snapshots") -Directory | Where-Object { $_.Name -eq $Snapshot })
      if ($pick.Count -ne 1) { Write-Output ("ROLLBACK: BLOCKED - no restore point named '" + $Snapshot + "'."); exit 2 }
      $pick = $pick[0]
    } else { $pick = $snaps[-1] }
    $rb = Invoke-WbCoreRollbackToSnapshot -Target $Target -WorkRoot $WorkRoot -SnapshotDir $pick.FullName
    $lines += ("ROLLBACK: " + $rb.outcome)
    foreach ($f in @($rb.findings)) { $lines += ("  - " + $f) }
    if ($rb.outcome -eq "ROLLED_BACK") {
      $lines += "Your install was restored to an earlier verified state."
    } else {
      $lines += "Nothing was changed. If this says the chain is broken, do not force it - send the message to support."
    }
    ($lines -join "`r`n") | Write-Output
    exit $(if ($rb.outcome -eq "ROLLED_BACK") { 0 } else { 1 })
  }
  "uninstall" {
    if (-not $Confirm) { Write-Output "UNINSTALL: BLOCKED - uninstall removes the pilot files. Re-run with -Confirm if you really want it."; exit 2 }
    $un = Invoke-WbCoreUninstall -Target $Target -WorkRoot $WorkRoot
    $lines += ("UNINSTALL: " + $un.outcome)
    foreach ($f in @($un.findings)) { $lines += ("  - " + $f) }
    $lines += "Your own project files were not touched."
    ($lines -join "`r`n") | Write-Output
    exit $(if ($un.outcome -eq "UNINSTALLED") { 0 } else { 1 })
  }
}

if ($Repair) {
  # X4: only AUTO classes may run; repair already refuses HUMAN classes internally.
  $rep = Invoke-WbCoreRepair -Target $Target -WorkRoot $WorkRoot -SourceDir $Source
  $lines += ("REPAIR: " + $rep.outcome)
  foreach ($st in $rep.steps) { $lines += ("  - " + $st.action + " => " + $st.result) }
  if ($rep.reason) { $lines += ("  reason: " + $rep.reason) }
  $lines += ""
}
$d = Invoke-WbCoreDoctor -Target $Target -WorkRoot $WorkRoot -SourceDir $Source
$lines += (Format-WbProductDefault -Diagnosis $d)
if ($Detail) {
  $lines += ""
  $lines += (Format-WbCoreDoctorPlain -Diagnosis $d)
  $lines += ""
  $lines += "== AUTHORITY MAP (X4) =="
  foreach ($f in $d.findings) {
    $auth = Get-WbAuthority -FindingOrClass $f.message
    $lines += ("- [" + $auth + "] " + $f.message)
  }
}
$lines -join "`r`n" | Write-Output
exit 0