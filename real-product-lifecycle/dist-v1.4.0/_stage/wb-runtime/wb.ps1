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
# Capture what the user actually asked for BEFORE any defaulting runs. The
# shared defaulting below fills $Target with a temp dir, so afterwards the verb
# can no longer tell "user chose this" from "nobody chose anything" - which is
# exactly what made the simple install path install to a scratch folder.
$TargetWasExplicit = ($Target -ne "")
$SourceWasExplicit = ($Source -ne "")
# Same reason: the defaulting below fills $WorkRoot, so remember whether the
# caller actually chose one before that happens.
$WorkRootWasExplicit = ($WorkRoot -ne "")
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
  # `install` resolves its own payload, so it must not inherit this fallback.
  if ($Action -ne "install") {
    $Source = Join-Path $Core "fixtures\mock-source"
    if (-not (Test-Path -LiteralPath $Source)) {
      Write-Output "WB: BLOCKED - the reference sample for drift checking was not found."
      Write-Output "WB: pass -Source <path-to-doctrine-folder> instead."
      exit 3
    }
  }
}

# An explicit -Target is the "let me look at it before touching my setup" path.
# The product-core refuses any target that is not under temp (or the opencode
# config dir), which is the right default: a stray -Target must not write into
# a project or a system folder. Rather than refusing outright, redirect an
# out-of-bounds target to a scratch folder and say so.
if ($TargetWasExplicit -and (-not $WorkRootWasExplicit)) {
  $insideTemp = $false
  foreach ($r in @($env:TEMP, $env:TMP)) {
    if (-not $r) { continue }
    try {
      $tr = [IO.Path]::GetFullPath($r).TrimEnd([IO.Path]::DirectorySeparatorChar)
      $tt = [IO.Path]::GetFullPath($Target)
      if ($tt.StartsWith($tr + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase)) { $insideTemp = $true }
    } catch { }
  }
  if ($insideTemp) {
    # product-core requires the target to sit INSIDE the work root, not merely
    # somewhere under temp, so point the work root at the target's own parent.
    $WorkRoot = Split-Path -Parent $Target
  } else {
    $WorkRoot = Get-WbDefaultWorkRoot
    $Target = Join-Path $WorkRoot "inspect"
    $TargetRedirected = $true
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

# Every verb with no explicit -Target operates on the real opencode config
# folder, because that is the only place the doctrine is actually read. The old
# default pointed at a fresh temp dir, so `diagnose` and `repair` cheerfully
# reported on an empty scratch folder while the real setup was untouched - the
# product looked healthy and was inert. Pass -Target <dir> for an isolated copy.
$activate = (-not $TargetWasExplicit)
if ($activate) {
  $cfg = [Environment]::GetEnvironmentVariable("OPENCODE_CONFIG")
  if ([string]::IsNullOrWhiteSpace($cfg)) { $cfg = Join-Path $HOME ".config\opencode" }
  $Target = $cfg
}
# Same reasoning for the drift reference: the packaged doctrine is the real
# baseline, not the harness mock source. Comparing the live install against the
# fixture reported "installed 1.2.0 vs source 1.0.0" forever.
if ((-not $SourceWasExplicit) -and $Action -ne "install" -and $Source -ne "") {
  $cand1 = Join-Path (Split-Path -Parent $PSScriptRoot) "doctrine"
  $cand2 = Join-Path $PSScriptRoot "doctrine"
  if (Test-Path -LiteralPath $cand1) { $Source = $cand1 }
  elseif (Test-Path -LiteralPath $cand2) { $Source = $cand2 }
}

# ---- lifecycle verbs (thin CLI over the already-proven product-core) ------
# Destructive verbs require an explicit -Confirm, so a pilot user cannot lose
# work by typing a command wrong. No new capability, no widened allowlist.
switch ($Action) {
  "install" {
    # ONE command does the whole job.
    #
    # Before: extract -> hash-check by hand -> install to a scratch folder ->
    # manually copy files into the opencode config folder. Four steps, two
    # destinations, and a pilot could reach "HEALTHY" while nothing actually
    # read the files (real feedback: "kok ribet"). Now: Source defaults to
    # ./doctrine, integrity is verified against the manifest that ships in the
    # package, and the files land where opencode actually reads them.
    if ((-not $SourceWasExplicit) -and $Source -eq "") {
      # The package layout is: <root>\doctrine\ and <root>\wb-runtime\wb.ps1,
      # so the payload sits next to the script's PARENT. Try that, then the
      # script's own folder, so both the package layout and a flat unpack work.
      $cand1 = Join-Path (Split-Path -Parent $PSScriptRoot) "doctrine"
      $cand2 = Join-Path $PSScriptRoot "doctrine"
      if (Test-Path -LiteralPath $cand1) { $Source = $cand1 }
      elseif (Test-Path -LiteralPath $cand2) { $Source = $cand2 }
    }
    if ($Source -eq "" -or -not (Test-Path -LiteralPath $Source)) {
      Write-Output "INSTALL: BLOCKED - I could not find the doctrine folder."
      Write-Output ("  looked next to: " + (Split-Path -Parent $PSScriptRoot))
      Write-Output "  Unzip the whole package, then run this command from inside it."
      exit 2
    }

    # Integrity: verify the extracted files against the manifest that ships
    # with them. The user should not have to run a hash command by hand.
    $manifest = Join-Path (Split-Path -Parent $Source) "PACKAGE-MANIFEST.txt"
    $integrity = "skipped (no manifest beside the payload)"
    if (Test-Path -LiteralPath $manifest) {
      $bad = 0; $checked = 0
      foreach ($line in (Get-Content -LiteralPath $manifest)) {
        if ($line -match '^([0-9a-f]{64})  (.+)$') {
          $rel = $Matches[2]
          if ($rel -like 'doctrine/*') {
            $p = Join-Path $Source ($rel.Substring(9).Replace('/', [IO.Path]::DirectorySeparatorChar))
            if (-not (Test-Path -LiteralPath $p)) { $bad++ }
            elseif ((Get-FileHash -Algorithm SHA256 -LiteralPath $p).Hash.ToLowerInvariant() -ne $Matches[1]) { $bad++ }
            else { $checked++ }
          }
        }
      }
      if ($bad -gt 0) {
        Write-Output "INSTALL: BLOCKED - " + $bad + " file(s) do not match the manifest."
        Write-Output "  The download looks damaged or was changed. Do not continue."
        Write-Output "  Ask for a fresh copy of the package."
        exit 3
      }
      $integrity = "verified " + $checked + " files against the manifest"
    }

    # Where does opencode read its instructions from? $Target was already
    # resolved above: the opencode config dir unless the caller named one.
    # WorkRoot must be a temp path for the product-core caller-trust guard.
    if ($WorkRoot -eq "") { $WorkRoot = Get-WbDefaultWorkRoot }
    $parent = Split-Path -Parent $Target
    if ($parent -and -not (Test-Path -LiteralPath $parent)) { New-Item -ItemType Directory -Path $parent -Force | Out-Null }

    # Never touch the developer's own permission model, and back up anything we
    # are about to replace. A pilot must be able to undo this.
    $protected = @("opencode.jsonc")
    # Only files that actually differ need a backup. Re-running install on an
    # unchanged setup must not litter temp backups and imply something was
    # replaced when nothing was.
    $replaceable = @()
    foreach ($f in @(Get-ChildItem -LiteralPath $Source -Recurse -File)) {
      $rel = $f.FullName.Substring($Source.Length).TrimStart([IO.Path]::DirectorySeparatorChar, [IO.Path]::AltDirectorySeparatorChar)
      if ($protected -contains $rel) { continue }
      $dest = Join-Path $Target $rel
      if (-not (Test-Path -LiteralPath $dest)) { continue }
      $same = $false
      try { $same = ((Get-FileHash -Algorithm SHA256 -LiteralPath $dest).Hash -eq (Get-FileHash -Algorithm SHA256 -LiteralPath $f.FullName).Hash) } catch { $same = $false }
      if (-not $same) { $replaceable += $dest }
    }
    $backup = $null
    if ($replaceable.Count -gt 0) {
      $backup = Join-Path $env:TEMP ("wb-backup-" + (Get-Date -Format "yyyyMMddTHHmmss"))
      New-Item -ItemType Directory -Path $backup -Force | Out-Null
      foreach ($dest in $replaceable) {
        $rel = $dest.Substring($Target.Length).TrimStart([IO.Path]::DirectorySeparatorChar, [IO.Path]::AltDirectorySeparatorChar)
        $to = Join-Path $backup $rel
        $dd = [IO.Path]::GetDirectoryName($to)
        if ($dd -and -not (Test-Path -LiteralPath $dd)) { New-Item -ItemType Directory -Path $dd -Force | Out-Null }
        Copy-Item -LiteralPath $dest -Destination $to -Force
      }
    }

    $r = Invoke-WbCoreInstall -SourceDir $Source -Target $Target -WorkRoot $WorkRoot -Activate:$activate
    $lines += ("INSTALL: " + $r.outcome)
    foreach ($f in @($r.findings)) { $lines += ("  - " + $f) }
    if ($r.outcome -ne "INSTALLED" -and $r.outcome -ne "ALREADY_INSTALLED") {
      $lines += ""
      $lines += "Next: run diagnose to see what is blocking the install."
      ($lines -join "`r`n") | Write-Output
      exit 1
    }
    if ($TargetRedirected) {
      $lines += "NOTE: -Target was outside a safe folder, so the copy went to temp instead."
    }
    $lines += ("  integrity    : " + $integrity)
    $lines += ("  installed at : " + $Target)
    if ($backup) { $lines += ("  backed up    : " + $backup) }
    if ($replaceable.Count -gt 0) {
      $lines += ""
      $lines += "I replaced " + $replaceable.Count + " file(s) that were already there."
      foreach ($d in ($replaceable | Select-Object -First 10)) {
        $lines += ("  - " + $d.Substring($Target.Length).TrimStart([IO.Path]::DirectorySeparatorChar, [IO.Path]::AltDirectorySeparatorChar))
      }
      if ($replaceable.Count -gt 10) { $lines += ("  - ... and " + ($replaceable.Count - 10) + " more") }
      if ($backup) { $lines += "Your old copies are in the backup folder above." }
    }
    if ($activate) {
      $lines += ""
      $lines += "DONE. Close and reopen opencode, and it will use this."
    } else {
      $lines += ""
      $lines += "DONE. This is a copy only; opencode is not using it yet."
    }
    ($lines -join "`r`n") | Write-Output
    exit 0
  }
  "repair" {
    # X4: only AUTO classes run; HUMAN classes are refused internally.
    $rep = Invoke-WbCoreRepair -Target $Target -WorkRoot $WorkRoot -SourceDir $Source -Activate:$activate
    $lines += ("REPAIR: " + $rep.outcome)
    foreach ($st in $rep.steps) { $lines += ("  - " + $st.action + " => " + $st.result) }
    if ($rep.reason) { $lines += ("  reason: " + $rep.reason) }
    $lines += ""
    $d = Invoke-WbCoreDoctor -Target $Target -WorkRoot $WorkRoot -SourceDir $Source -Activate:$activate
    $lines += (Format-WbProductDefault -Diagnosis $d)
    ($lines -join "`r`n") | Write-Output
    exit 0
  }
  "snapshot" {
    # A pilot user should be able to save a restore point before experimenting.
    try {
      $snap = New-WbCoreSnapshot -Target $Target -WorkRoot $WorkRoot -AllowOpenCodeConfig:$activate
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
    $rb = Invoke-WbCoreRollbackToSnapshot -Target $Target -WorkRoot $WorkRoot -Activate:$activate -SnapshotDir $pick.FullName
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
    $un = Invoke-WbCoreUninstall -Target $Target -WorkRoot $WorkRoot -Activate:$activate
    $lines += ("UNINSTALL: " + $un.outcome)
    foreach ($f in @($un.findings)) { $lines += ("  - " + $f) }
    $lines += "Your own project files were not touched."
    ($lines -join "`r`n") | Write-Output
    exit $(if ($un.outcome -eq "UNINSTALLED") { 0 } else { 1 })
  }
}

if ($Repair) {
  # X4: only AUTO classes may run; repair already refuses HUMAN classes internally.
  $rep = Invoke-WbCoreRepair -Target $Target -WorkRoot $WorkRoot -SourceDir $Source -Activate:$activate
  $lines += ("REPAIR: " + $rep.outcome)
  foreach ($st in $rep.steps) { $lines += ("  - " + $st.action + " => " + $st.result) }
  if ($rep.reason) { $lines += ("  reason: " + $rep.reason) }
  $lines += ""
}
$d = Invoke-WbCoreDoctor -Target $Target -WorkRoot $WorkRoot -SourceDir $Source -Activate:$activate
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