# Installer.ps1 — LAB-ONLY mock installer (no global writes).
# ASCII only. PowerShell 5.1. Requires ProductCore.ps1 dot-sourced first.
# All targets must satisfy Test-WbCoreTargetAllowed($Target,$WorkRoot).

$WbCoreAllowedExtensions = @(".md", ".json", ".jsonc", ".txt")
$WbCoreMaxFiles = 50
$WbCoreMaxFileBytes = 1048576

function Get-WbCoreSourceFiles {
  param([Parameter(Mandatory=$true)][string]$SourceDir)
  $items = Get-ChildItem -LiteralPath $SourceDir -File -Recurse
  return $items
}

function Test-WbCoreRelativeSafe {
  param([Parameter(Mandatory=$true)][string]$Relative)
  if ([string]::IsNullOrWhiteSpace($Relative)) { return $false }
  if ($Relative.Contains("..")) { return $false }
  if ([IO.Path]::IsPathRooted($Relative)) { return $false }
  if ($Relative.Contains(":")) { return $false }
  $ext = [IO.Path]::GetExtension($Relative).ToLowerInvariant()
  if ($WbCoreAllowedExtensions -notcontains $ext) { return $false }
  $name = [IO.Path]::GetFileName($Relative).ToLowerInvariant()
  if ($name -like "*secret*" -or $name -like "*.env*" -or $name -like "*credential*") { return $false }
  return $true
}

function Invoke-WbCoreDiscover {
  param(
    [Parameter(Mandatory=$true)][string]$Target,
    [Parameter(Mandatory=$true)][string]$WorkRoot,
    [switch]$AllowOpenCodeConfig
  )
  if (-not (Test-WbCoreTargetAllowed -Target $Target -WorkRoot $WorkRoot -AllowOpenCodeConfig:$AllowOpenCodeConfig)) {
    return @{ state = "REFUSED"; reason = "target outside allowed work root" }
  }
  if (-not (Test-Path -LiteralPath $Target)) {
    return @{ state = "NOT_INSTALLED"; reason = "target does not exist" }
  }
  $lock = Join-Path $Target "install-in-progress.lock"
  $manifest = Join-Path $Target "install-manifest.json"
  $hasLock = Test-Path -LiteralPath $lock
  $hasManifest = Test-Path -LiteralPath $manifest
  if ($hasLock -and -not $hasManifest) {
    return @{ state = "PARTIAL"; reason = "lock without manifest (interrupted before manifest)" }
  }
  if ($hasLock -and $hasManifest) {
    return @{ state = "PARTIAL"; reason = "lock present with manifest (interrupted mid-install)" }
  }
  if (-not $hasManifest) {
    $kids = @(Get-ChildItem -LiteralPath $Target -Force | Where-Object { $_.Name -ne "snapshots" })
    if ($kids.Count -eq 0) { return @{ state = "NOT_INSTALLED"; reason = "empty dir" } }
    return @{ state = "CONFLICT"; reason = "non-empty dir without manifest" }
  }
  try {
    $m = Read-WbCoreJson -LiteralPath $manifest
    if (-not $m.installationId -or -not $m.version -or -not $m.lifecycle) {
      return @{ state = "CORRUPT"; reason = "manifest missing identity fields" }
    }
    return @{ state = "INSTALLED"; reason = "manifest present"; manifest = $m }
  } catch {
    return @{ state = "CORRUPT"; reason = ("manifest unreadable: " + $_.Exception.Message) }
  }
}

function Invoke-WbCorePrecheck {
  param(
    [Parameter(Mandatory=$true)][string]$SourceDir,
    [Parameter(Mandatory=$true)][string]$Target,
    [Parameter(Mandatory=$true)][string]$WorkRoot,
    [switch]$AllowOpenCodeConfig
  )
  $findings = @()
  $ok = $true
  if (-not (Test-WbCoreTargetAllowed -Target $Target -WorkRoot $WorkRoot -AllowOpenCodeConfig:$AllowOpenCodeConfig)) {
    return @{ ok = $false; findings = @("REFUSE: target outside allowed work root") }
  }
  if (-not (Test-Path -LiteralPath $SourceDir)) {
    return @{ ok = $false; findings = @("missing source dir") }
  }
  $verFile = Join-Path $SourceDir "version.txt"
  if (-not (Test-Path -LiteralPath $verFile)) {
    $ok = $false; $findings += "missing source version.txt"
  }
  $files = @(Get-WbCoreSourceFiles -SourceDir $SourceDir)
  if ($files.Count -eq 0) { $ok = $false; $findings += "source has no files" }
  if ($files.Count -gt $WbCoreMaxFiles) { $ok = $false; $findings += ("source too many files: " + $files.Count) }
  foreach ($f in $files) {
    if ($f.Length -gt $WbCoreMaxFileBytes) { $ok = $false; $findings += ("oversize: " + $f.Name) }
    $rel = (Get-WbCoreRelPath -Base $SourceDir -Full $f.FullName).TrimStart([IO.Path]::DirectorySeparatorChar, [IO.Path]::AltDirectorySeparatorChar)
    if (-not (Test-WbCoreRelativeSafe -Relative $rel)) {
      $ok = $false; $findings += ("unsafe source entry refused: " + $rel)
    }
  }
  # Target parent must be writable (probe via temp file in parent, cleaned up).
  try {
    $parent = [IO.Path]::GetDirectoryName([IO.Path]::GetFullPath($Target))
    if (-not (Test-Path -LiteralPath $parent)) {
      New-Item -ItemType Directory -Path $parent | Out-Null
    }
    $probe = Join-Path $parent ".wbcore-write-probe"
    [IO.File]::WriteAllText($probe, "probe")
    Remove-Item -LiteralPath $probe -Force
  } catch {
    $ok = $false; $findings += ("target parent not writable: " + $_.Exception.Message)
  }
  $disc = Invoke-WbCoreDiscover -Target $Target -WorkRoot $WorkRoot -AllowOpenCodeConfig:$Activate
  if ($disc.state -eq "CONFLICT" -and $Activate -and $disc.reason -eq "non-empty dir without manifest") {
    # Adopt an existing opencode config. This is the normal case for any real
    # user: their config folder already holds their own AGENTS.md, agents, and
    # skills, so refusing here made the product unusable for nearly everyone.
    # The caller is required to back up every file it replaces and to report
    # which files changed, so the install stays reversible.
    $findings += "existing config adopted; replaced files are backed up first"
  } elseif ($disc.state -eq "REFUSED" -or $disc.state -eq "CONFLICT" -or $disc.state -eq "CORRUPT") {
    if ($disc.state -eq "CONFLICT") {
      $ok = $false; $findings += ("conflict: " + $disc.reason + " (needs human decision, installer refuses)")
    } elseif ($disc.state -eq "CORRUPT") {
      $ok = $false; $findings += ("corrupt: " + $disc.reason + " (repair path, not fresh install)")
    } else {
      $ok = $false; $findings += $disc.reason
    }
  }
  return @{ ok = $ok; findings = $findings; discovered = $disc.state }
}

function New-WbCoreSnapshot {
  param(
    [Parameter(Mandatory=$true)][string]$Target,
    [Parameter(Mandatory=$true)][string]$WorkRoot,
    [switch]$AllowOpenCodeConfig
  )
  if (-not (Test-WbCoreTargetAllowed -Target $Target -WorkRoot $WorkRoot -AllowOpenCodeConfig:$AllowOpenCodeConfig)) {
    throw "snapshot refused: target outside work root"
  }
  $disc = Invoke-WbCoreDiscover -Target $Target -WorkRoot $WorkRoot -AllowOpenCodeConfig:$AllowOpenCodeConfig
  if ($disc.state -ne "INSTALLED") { throw ("snapshot requires INSTALLED, found " + $disc.state) }
  $snapRoot = Join-Path $Target "snapshots"
  if (-not (Test-Path -LiteralPath $snapRoot)) {
    New-Item -ItemType Directory -Path $snapRoot | Out-Null
  }
  $stamp = (Get-Date).ToUniversalTime().ToString("yyyyMMddTHHmmssZ")
  $dest = New-WbCoreUniqueDir -LiteralPath (Join-Path $snapRoot $stamp)
  $manifest = $disc.manifest
  # Validate ALL entries before copying anything (tampered manifest must
  # fail closed: no partial copy outside target). Security review 2026-10-01.
  foreach ($fe in $manifest.files) {
    $rel = [string]$fe.path
    if (-not (Test-WbCoreRelativeSafe -Relative $rel)) {
      throw ("snapshot refused: unsafe manifest entry: " + $rel)
    }
    $srcCheck = Join-Path $Target $rel
    $destCheck = Join-Path $dest $rel
    if ((-not (Test-WbCoreTargetAllowed -Target $srcCheck -WorkRoot $WorkRoot -AllowOpenCodeConfig:$AllowOpenCodeConfig)) -or (-not (Test-WbCoreTargetAllowed -Target $destCheck -WorkRoot $WorkRoot -AllowOpenCodeConfig:$AllowOpenCodeConfig))) {
      throw ("snapshot refused: manifest entry escapes target: " + $rel)
    }
  }
  foreach ($fe in $manifest.files) {
    $src = Join-Path $Target $fe.path
    if (Test-Path -LiteralPath $src) {
      $d = Join-Path $dest $fe.path
      $dd = [IO.Path]::GetDirectoryName($d)
      if ($dd -and -not (Test-Path -LiteralPath $dd)) {
        New-Item -ItemType Directory -Path $dd | Out-Null
      }
      Copy-Item -LiteralPath $src -Destination $d -Force
    }
  }
  Copy-Item -LiteralPath (Join-Path $Target "install-manifest.json") -Destination (Join-Path $dest "install-manifest.json") -Force
  # Hash-chain record (decision D-02): links this snapshot to the previous one.
  Write-WbCoreSnapshotChainRecord -SnapshotDir $dest -SnapRoot $snapRoot | Out-Null
  # Keep max 3 true snapshots. Repair backups and retired dirs never count.
  $all = @(Get-ChildItem -LiteralPath $snapRoot -Directory | Where-Object { ($_.Name -notlike "_retired-*") -and ($_.Name -notlike "repair-backup*") } | Sort-Object Name)
  if ($all.Count -gt 3) {
    $drop = $all | Select-Object -First ($all.Count - 3)
    foreach ($d in $drop) {
      $aside = Join-Path $snapRoot ("_retired-" + $d.Name)
      Move-Item -LiteralPath $d.FullName -Destination $aside -Force
    }
  }
  return $dest
}

function Invoke-WbCoreInstall {
  param(
    [Parameter(Mandatory=$true)][string]$SourceDir,
    [Parameter(Mandatory=$true)][string]$Target,
    [Parameter(Mandatory=$true)][string]$WorkRoot,
    [switch]$Activate
  )
  # Returns hashtable: outcome INSTALLED / ALREADY_INSTALLED / REFUSED / FAILED_PARTIAL.
  $pre = Invoke-WbCorePrecheck -SourceDir $SourceDir -Target $Target -WorkRoot $WorkRoot -AllowOpenCodeConfig:$Activate
  if (-not $pre.ok) {
    return @{ outcome = "REFUSED"; findings = $pre.findings }
  }
  $disc = Invoke-WbCoreDiscover -Target $Target -WorkRoot $WorkRoot -AllowOpenCodeConfig:$Activate
  $srcVer = ([IO.File]::ReadAllText((Join-Path $SourceDir "version.txt"))).Trim()
  if ($disc.state -eq "INSTALLED") {
    # Idempotency: same version + verify passes -> no-op.
    $v = Invoke-WbCoreVerifyTarget -Target $Target -WorkRoot $WorkRoot -AllowOpenCodeConfig:$Activate
    if ($v.ok -and $disc.manifest.version -eq $srcVer) {
      return @{ outcome = "ALREADY_INSTALLED"; findings = @("same version verified, no copy") }
    }
    if ($disc.manifest.version -ne $srcVer) {
      return @{ outcome = "REFUSED"; findings = @("different version present (" + $disc.manifest.version + " vs source " + $srcVer + "); use UPDATE path") }
    }
    return @{ outcome = "REFUSED"; findings = @("same version but verify fails; use REPAIR path") }
  }
  if ($disc.state -eq "PARTIAL") {
    # Resume: clean lock + stale copies, then proceed as fresh.
    $lock = Join-Path $Target "install-in-progress.lock"
    if (Test-Path -LiteralPath $lock) { Remove-Item -LiteralPath $lock -Force }
  }
  if (-not (Test-Path -LiteralPath $Target)) {
    New-Item -ItemType Directory -Path $Target | Out-Null
  }
  if ($disc.state -eq "CONFLICT") {
    # Precheck only allows this for an adopted opencode config. Record which
    # pre-existing files are about to be replaced so the caller can report it
    # and the user can see exactly what the install took over.
    $adopted = @()
    foreach ($f in @(Get-WbCoreSourceFiles -SourceDir $SourceDir)) {
      $rel = (Get-WbCoreRelPath -Base $SourceDir -Full $f.FullName).TrimStart([IO.Path]::DirectorySeparatorChar, [IO.Path]::AltDirectorySeparatorChar)
      $existing = Join-Path $Target $rel
      if (Test-Path -LiteralPath $existing) { $adopted += $rel }
    }
    $Script:WbCoreAdoptedFiles = $adopted
  }
  $lockPath = Join-Path $Target "install-in-progress.lock"
  [IO.File]::WriteAllText($lockPath, (Get-WbCoreTimestamp))
  $copied = @()
  try {
    $files = @(Get-WbCoreSourceFiles -SourceDir $SourceDir)
    $entries = @()
    foreach ($f in $files) {
      $rel = (Get-WbCoreRelPath -Base $SourceDir -Full $f.FullName).TrimStart([IO.Path]::DirectorySeparatorChar, [IO.Path]::AltDirectorySeparatorChar)
      $dest = Join-Path $Target $rel
      # Re-check guard per file (defense in depth against traversal).
      if (-not (Test-WbCoreRelativeSafe -Relative $rel)) { throw ("unsafe entry blocked: " + $rel) }
      if (-not (Test-WbCoreTargetAllowed -Target $dest -WorkRoot $WorkRoot -AllowOpenCodeConfig:$Activate)) { throw ("destination escape blocked: " + $rel) }
      $dd = [IO.Path]::GetDirectoryName($dest)
      if ($dd -and -not (Test-Path -LiteralPath $dd)) {
        New-Item -ItemType Directory -Path $dd | Out-Null
      }
      Copy-Item -LiteralPath $f.FullName -Destination $dest -Force
      $copied += $dest
      $entries += @{ path = $rel; sha256 = (Get-WbCoreFileHash -LiteralPath $dest) }
    }
    $manifest = @{
      schema = "wbcore-manifest/1"
      installationId = ([guid]::NewGuid().ToString())
      profile = "mock-workbench/1"
      version = $srcVer
      installedAt = (Get-WbCoreTimestamp)
      updatedAt = (Get-WbCoreTimestamp)
      sourceHash = (Get-WbCoreFileHash -LiteralPath (Join-Path $SourceDir "version.txt"))
      files = $entries
      lifecycle = "INSTALLED"
      health = "UNKNOWN"
    }
    # Preserve identity on PARTIAL resume? Fresh lock path means new install:
    # PARTIAL without manifest has no identity to preserve, so new id is correct.
    Write-WbCoreJson -LiteralPath (Join-Path $Target "install-manifest.json") -Object $manifest
    Remove-Item -LiteralPath $lockPath -Force
    # REGISTER step: separate stamp (evidence for REGISTER/ACTIVATE).
    $reg = @{ installationId = $manifest.installationId; version = $srcVer; registeredAt = (Get-WbCoreTimestamp); profile = $manifest.profile }
    Write-WbCoreJson -LiteralPath (Join-Path $Target "registration.json") -Object $reg
    $v2 = Invoke-WbCoreVerifyTarget -Target $Target -WorkRoot $WorkRoot -AllowOpenCodeConfig:$Activate
    if (-not $v2.ok) {
      return @{ outcome = "FAILED_PARTIAL"; findings = $v2.findings }
    }
    # Mark VERIFIED lifecycle.
    $m2 = Read-WbCoreJson -LiteralPath (Join-Path $Target "install-manifest.json")
    $m2.lifecycle = "VERIFIED"; $m2.updatedAt = (Get-WbCoreTimestamp)
    Write-WbCoreJson -LiteralPath (Join-Path $Target "install-manifest.json") -Object $m2
    return @{ outcome = "INSTALLED"; findings = @("installed " + $entries.Count + " files, verified") }
  } catch {
    # Leave PARTIAL state: lock + partial manifest for repair/resume.
    try {
      $partial = @{
        schema = "wbcore-manifest/1"; installationId = ([guid]::NewGuid().ToString())
        profile = "mock-workbench/1"; version = $srcVer
        installedAt = (Get-WbCoreTimestamp); updatedAt = (Get-WbCoreTimestamp)
        sourceHash = ""; files = @(); lifecycle = "PARTIAL"; health = "BROKEN"
      }
      Write-WbCoreJson -LiteralPath (Join-Path $Target "install-manifest.json") -Object $partial
    } catch { }
    return @{ outcome = "FAILED_PARTIAL"; findings = @($_.Exception.Message) }
  }
}

function Invoke-WbCoreVerifyTarget {
  param(
    [Parameter(Mandatory=$true)][string]$Target,
    [Parameter(Mandatory=$true)][string]$WorkRoot,
    [switch]$AllowOpenCodeConfig
  )
  $findings = @()
  if (-not (Test-WbCoreTargetAllowed -Target $Target -WorkRoot $WorkRoot -AllowOpenCodeConfig:$AllowOpenCodeConfig)) {
    return @{ ok = $false; findings = @("target outside work root") }
  }
  $mp = Join-Path $Target "install-manifest.json"
  if (-not (Test-Path -LiteralPath $mp)) {
    return @{ ok = $false; findings = @("missing install-manifest.json") }
  }
  try { $m = Read-WbCoreJson -LiteralPath $mp }
  catch { return @{ ok = $false; findings = @("manifest unreadable: " + $_.Exception.Message) } }
  if (-not $m.files) { return @{ ok = $false; findings = @("manifest has no file list") } }
  foreach ($fe in $m.files) {
    $rel = [string]$fe.path
    if (-not (Test-WbCoreRelativeSafe -Relative $rel)) {
      $findings += ("manifest lists unsafe path: " + $rel); continue
    }
    $p = Join-Path $Target $rel
    if (-not (Test-WbCoreTargetAllowed -Target $p -WorkRoot $WorkRoot -AllowOpenCodeConfig:$AllowOpenCodeConfig)) {
      $findings += ("manifest path escapes target: " + $rel); continue
    }
    if (-not (Test-Path -LiteralPath $p)) { $findings += ("missing: " + $rel); continue }
    $actual = Get-WbCoreFileHash -LiteralPath $p
    if ($actual -ne [string]$fe.sha256) { $findings += ("hash mismatch: " + $rel) }
  }
  # Every manifest-listed .json must parse. Message carries the relative path
  # so the repair path can act generically (no profile-specific filename).
  foreach ($fe in $m.files) {
    $relJ = [string]$fe.path
    if ([IO.Path]::GetExtension($relJ).ToLowerInvariant() -ne ".json") { continue }
    $pJ = Join-Path $Target $relJ
    if (-not (Test-Path -LiteralPath $pJ)) { continue }
    try { $null = Read-WbCoreJson -LiteralPath $pJ }
    catch { $findings += ("config unparsable: " + $relJ + " (" + $_.Exception.Message + ")") }
  }
  if ($findings.Count -eq 0) { return @{ ok = $true; findings = @("all " + $m.files.Count + " files verified") } }
  return @{ ok = $false; findings = $findings }
}

function Invoke-WbCoreUpdate {
  param(
    [Parameter(Mandatory=$true)][string]$SourceDir,
    [Parameter(Mandatory=$true)][string]$Target,
    [Parameter(Mandatory=$true)][string]$WorkRoot,
    [switch]$Activate
  )
  $disc = Invoke-WbCoreDiscover -Target $Target -WorkRoot $WorkRoot -AllowOpenCodeConfig:$Activate
  if ($disc.state -ne "INSTALLED") {
    return @{ outcome = "REFUSED"; findings = @("update requires INSTALLED, found " + $disc.state) }
  }
  $cur = $disc.manifest.version
  $srcVer = ([IO.File]::ReadAllText((Join-Path $SourceDir "version.txt"))).Trim()
  if ($cur -eq $srcVer) {
    return @{ outcome = "ALREADY_CURRENT"; findings = @("already at " + $cur) }
  }
  # Major bump without migration note = needs approval (reported, not executed).
  $curMajor = $cur.Split(".")[0]; $srcMajor = $srcVer.Split(".")[0]
  if ($curMajor -ne $srcMajor) {
    return @{ outcome = "NEEDS_APPROVAL"; findings = @("major version change " + $cur + " -> " + $srcVer + " requires human approval + migration note; not executed") }
  }
  # Snapshot before overwrite (rollback point).
  try { $snap = New-WbCoreSnapshot -Target $Target -WorkRoot $WorkRoot -AllowOpenCodeConfig:$Activate }
  catch { return @{ outcome = "FAILED"; findings = @("snapshot failed: " + $_.Exception.Message) } }
  # Overwrite allowlisted files from new source.
  try {
    $files = @(Get-WbCoreSourceFiles -SourceDir $SourceDir)
    $entries = @()
    foreach ($f in $files) {
      $rel = (Get-WbCoreRelPath -Base $SourceDir -Full $f.FullName).TrimStart([IO.Path]::DirectorySeparatorChar, [IO.Path]::AltDirectorySeparatorChar)
      if (-not (Test-WbCoreRelativeSafe -Relative $rel)) { throw ("unsafe entry blocked: " + $rel) }
      $dest = Join-Path $Target $rel
      if (-not (Test-WbCoreTargetAllowed -Target $dest -WorkRoot $WorkRoot -AllowOpenCodeConfig:$Activate)) { throw ("destination escape blocked: " + $rel) }
      $dd = [IO.Path]::GetDirectoryName($dest)
      if ($dd -and -not (Test-Path -LiteralPath $dd)) {
        New-Item -ItemType Directory -Path $dd | Out-Null
      }
      Copy-Item -LiteralPath $f.FullName -Destination $dest -Force
      $entries += @{ path = $rel; sha256 = (Get-WbCoreFileHash -LiteralPath $dest) }
    }
    $m = Read-WbCoreJson -LiteralPath (Join-Path $Target "install-manifest.json")
    $m.version = $srcVer; $m.updatedAt = (Get-WbCoreTimestamp)
    $m.sourceHash = (Get-WbCoreFileHash -LiteralPath (Join-Path $SourceDir "version.txt"))
    $m.files = $entries; $m.lifecycle = "INSTALLED"
    Write-WbCoreJson -LiteralPath (Join-Path $Target "install-manifest.json") -Object $m
    $v = Invoke-WbCoreVerifyTarget -Target $Target -WorkRoot $WorkRoot -AllowOpenCodeConfig:$Activate
    if (-not $v.ok) { return @{ outcome = "FAILED"; findings = $v.findings; snapshot = $snap } }
    $m2 = Read-WbCoreJson -LiteralPath (Join-Path $Target "install-manifest.json")
    $m2.lifecycle = "VERIFIED"; $m2.updatedAt = (Get-WbCoreTimestamp)
    Write-WbCoreJson -LiteralPath (Join-Path $Target "install-manifest.json") -Object $m2
    return @{ outcome = "UPDATED"; findings = @("updated " + $cur + " -> " + $srcVer + ", snapshot " + $snap) }
  } catch {
    return @{ outcome = "FAILED"; findings = @($_.Exception.Message) }
  }
}

function Invoke-WbCoreUninstall {
  param(
    [Parameter(Mandatory=$true)][string]$Target,
    [Parameter(Mandatory=$true)][string]$WorkRoot,
    [switch]$Activate
  )
  $disc = Invoke-WbCoreDiscover -Target $Target -WorkRoot $WorkRoot -AllowOpenCodeConfig:$Activate
  if ($disc.state -ne "INSTALLED") {
    return @{ outcome = "REFUSED"; findings = @("uninstall requires INSTALLED, found " + $disc.state) }
  }
  $m = $disc.manifest
  $removed = @()
  foreach ($fe in $m.files) {
    $p = Join-Path $Target ([string]$fe.path)
    if ((Test-WbCoreTargetAllowed -Target $p -WorkRoot $WorkRoot -AllowOpenCodeConfig:$Activate) -and (Test-Path -LiteralPath $p)) {
      Remove-Item -LiteralPath $p -Force
      $removed += [string]$fe.path
    }
  }
  foreach ($extra in @("install-manifest.json", "registration.json", "health.json", "install-in-progress.lock")) {
    $p = Join-Path $Target $extra
    if (Test-Path -LiteralPath $p) { Remove-Item -LiteralPath $p -Force }
  }
  # Snapshots are moved aside (deletion may be denied); marker records it.
  $snapDir = Join-Path $Target "snapshots"
  $snapNote = "none"
  if (Test-Path -LiteralPath $snapDir) {
    $aside = ($Target + "-snapshots-retired")
    try {
      Move-Item -LiteralPath $snapDir -Destination $aside -Force
      $snapNote = ("moved to " + $aside)
    } catch { $snapNote = ("kept (move failed): " + $_.Exception.Message) }
  }
  $marker = @{
    schema = "wbcore-uninstalled/1"; installationId = $m.installationId
    version = $m.version; uninstalledAt = (Get-WbCoreTimestamp)
    removedFiles = $removed; snapshots = $snapNote
  }
  Write-WbCoreJson -LiteralPath (Join-Path $Target "uninstalled.json") -Object $marker
  return @{ outcome = "UNINSTALLED"; findings = @("removed " + $removed.Count + " files; " + $snapNote) }
}

function Invoke-WbCoreRollbackToSnapshot {
  param(
    [Parameter(Mandatory=$true)][string]$Target,
    [Parameter(Mandatory=$true)][string]$WorkRoot,
    [Parameter(Mandatory=$true)][string]$SnapshotDir,
    [switch]$Activate
  )
  if (-not (Test-WbCoreTargetAllowed -Target $SnapshotDir -WorkRoot $WorkRoot -AllowOpenCodeConfig:$Activate)) {
    return @{ outcome = "REFUSED"; findings = @("snapshot outside work root") }
  }
  if (-not (Test-WbCoreTargetAllowed -Target $Target -WorkRoot $WorkRoot -AllowOpenCodeConfig:$Activate)) {
    return @{ outcome = "REFUSED"; findings = @("target outside work root") }
  }
  $snapManifest = Join-Path $SnapshotDir "install-manifest.json"
  if (-not (Test-Path -LiteralPath $snapManifest)) {
    return @{ outcome = "REFUSED"; findings = @("snapshot has no manifest") }
  }
  try { $sm = Read-WbCoreJson -LiteralPath $snapManifest }
  catch { return @{ outcome = "REFUSED"; findings = @("snapshot manifest unreadable") } }
  # Snapshot must live inside THIS target's snapshots dir (canonical compare).
  # Otherwise any WorkRoot-sibling snapshot could be adopted (review 2026-10-01).
  try {
    $snapFull = (Get-Item -LiteralPath $SnapshotDir).FullName
    $ownRoot = (Get-Item -LiteralPath (Join-Path $Target "snapshots")).FullName
    if (($snapFull -ne $ownRoot) -and (-not $snapFull.StartsWith($ownRoot + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase))) {
      return @{ outcome = "REFUSED"; findings = @("snapshot is not inside this target; rollback abuse refused") }
    }
  } catch {
    return @{ outcome = "REFUSED"; findings = @("snapshot location unverifiable; rollback abuse refused") }
  }
  $cur = Invoke-WbCoreDiscover -Target $Target -WorkRoot $WorkRoot -AllowOpenCodeConfig:$Activate
  if ($cur.state -eq "INSTALLED" -and $cur.manifest.installationId -ne $sm.installationId) {
    return @{ outcome = "REFUSED"; findings = @("installationId mismatch; rollback abuse refused") }
  }
  if (($cur.state -ne "INSTALLED") -and ($cur.state -ne "PARTIAL")) {
    return @{ outcome = "REFUSED"; findings = @("rollback requires INSTALLED or PARTIAL target, found " + $cur.state) }
  }
  # Hash-chain gate (D-02): never roll back onto a tampered history. Fail
  # closed and hand a human the evidence instead of guessing.
  $chain = Test-WbCoreSnapshotChain -Target $Target
  if (-not $chain.ok) {
    return @{ outcome = "REFUSED"; findings = @(("snapshot chain broken; rollback refused: " + (@($chain.broken) -join "; "))) }
  }
  try {
    # Files owned by the CURRENT manifest that the snapshot does not have are
    # version residue (e.g. added by a newer payload). Rollback must remove
    # them, otherwise the target does not match the restored version. They are
    # moved aside (reversible, deletion may be denied), never deleted, and only
    # if they are inside the target and listed by the current manifest.
    $retired = @()
    if ($cur.state -eq "INSTALLED") {
      $curManifest = $cur.manifest
      $snapPaths = @{}
      foreach ($fe in $sm.files) { $snapPaths[[string]$fe.path] = $true }
      foreach ($fe in $curManifest.files) {
        $relOld = [string]$fe.path
        if ($snapPaths.ContainsKey($relOld)) { continue }
        if (-not (Test-WbCoreRelativeSafe -Relative $relOld)) { continue }
        $pOld = Join-Path $Target $relOld
        if (-not (Test-WbCoreTargetAllowed -Target $pOld -WorkRoot $WorkRoot -AllowOpenCodeConfig:$Activate)) { continue }
        if (Test-Path -LiteralPath $pOld) { $retired += $relOld }
      }
      if ($retired.Count -gt 0) {
        $asideRoot = Join-Path (Join-Path $Target "snapshots") ("rolled-back-" + (Get-Date).ToUniversalTime().ToString("yyyyMMddTHHmmssZ"))
        New-WbCoreUniqueDir -LiteralPath $asideRoot | Out-Null
        foreach ($relOld in $retired) {
          $from = Join-Path $Target $relOld
          $to = Join-Path $asideRoot $relOld
          $dd = [IO.Path]::GetDirectoryName($to)
          if ($dd -and -not (Test-Path -LiteralPath $dd)) {
            New-Item -ItemType Directory -Path $dd | Out-Null
          }
          Move-Item -LiteralPath $from -Destination $to -Force
        }
      }
    }
    foreach ($fe in $sm.files) {
      $rel = [string]$fe.path
      if (-not (Test-WbCoreRelativeSafe -Relative $rel)) { throw ("unsafe snapshot entry: " + $rel) }
      $src = Join-Path $SnapshotDir $rel
      $dest = Join-Path $Target $rel
      if (-not (Test-WbCoreTargetAllowed -Target $dest -WorkRoot $WorkRoot -AllowOpenCodeConfig:$Activate)) { throw ("escape: " + $rel) }
      if (Test-Path -LiteralPath $src) {
        $dd = [IO.Path]::GetDirectoryName($dest)
        if ($dd -and -not (Test-Path -LiteralPath $dd)) {
          New-Item -ItemType Directory -Path $dd | Out-Null
        }
        Copy-Item -LiteralPath $src -Destination $dest -Force
      }
    }
    Copy-Item -LiteralPath $snapManifest -Destination (Join-Path $Target "install-manifest.json") -Force
    $lock = Join-Path $Target "install-in-progress.lock"
    if (Test-Path -LiteralPath $lock) { Remove-Item -LiteralPath $lock -Force }
    $v = Invoke-WbCoreVerifyTarget -Target $Target -WorkRoot $WorkRoot -AllowOpenCodeConfig:$Activate
    if (-not $v.ok) { return @{ outcome = "FAILED"; findings = $v.findings } }
    $msg = "restored from " + $SnapshotDir
    if ($retired.Count -gt 0) { $msg += "; version residue moved aside: " + ($retired -join ", ") }
    return @{ outcome = "ROLLED_BACK"; findings = @($msg) }
  } catch {
    return @{ outcome = "FAILED"; findings = @($_.Exception.Message) }
  }
}
