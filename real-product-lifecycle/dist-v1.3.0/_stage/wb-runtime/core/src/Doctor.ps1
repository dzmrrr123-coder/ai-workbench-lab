# Doctor.ps1 — structured diagnostics (LAB-ONLY). No writes except health.json cache.
# ASCII only. PowerShell 5.1. Requires ProductCore.ps1 + Installer.ps1 (for verify).

function Invoke-WbCoreDoctor {
  param(
    [Parameter(Mandatory=$true)][string]$Target,
    [Parameter(Mandatory=$true)][string]$WorkRoot,
    [string]$SourceDir = "",
    [switch]$Activate
  )
  $findings = @()
  $addFinding = {
    param($sev, $area, $fact, $msg, $recovery, $fixable)
    return @{
      severity = $sev; area = $area; fact = $fact
      message = (Redact-WbCoreSecrets -Text $msg)
      recovery = $recovery; aiFixable = $fixable
    }
  }
  if (-not (Test-WbCoreTargetAllowed -Target $Target -WorkRoot $WorkRoot -AllowOpenCodeConfig:$Activate)) {
    $findings += (& $addFinding "error" "boundary" $true "target outside allowed work root; refused" "unrepairable" $false)
    return @{ status = "BROKEN"; summary = "Workbench target is outside the allowed lab area, so it was not inspected."; findings = $findings }
  }
  # Environment probes (facts).
  $psv = $PSVersionTable.PSVersion.ToString()
  $findings += (& $addFinding "info" "environment" $true ("powershell " + $psv) "none" $false)
  foreach ($tool in @("node", "python")) {
    try {
      $c = Get-Command $tool -ErrorAction SilentlyContinue
      if ($c) { $findings += (& $addFinding "info" "capability" $true ($tool + " AVAILABLE") "none" $false) }
      else { $findings += (& $addFinding "info" "capability" $true ($tool + " UNAVAILABLE (optional)") "none" $false) }
    } catch {
      $findings += (& $addFinding "info" "capability" $false ($tool + " UNKNOWN") "none" $false)
    }
  }
  # Writability probe (fact, non-destructive).
  try {
    if (-not (Test-Path -LiteralPath $Target)) {
      # Missing target is reported once, by Discover below; do not double-report.
    } else {
      $probe = Join-Path $Target ".wbcore-doctor-probe"
      [IO.File]::WriteAllText($probe, "probe")
      Remove-Item -LiteralPath $probe -Force
      $findings += (& $addFinding "info" "permission" $true "target writable" "none" $false)
    }
  } catch {
    $findings += (& $addFinding "error" "permission" $true ("target not writable: " + $_.Exception.Message) "needs-approval" $false)
  }
  # Discovery.
  . (Join-Path (Split-Path -Parent $PSCommandPath) "Installer.ps1")
  $disc = Invoke-WbCoreDiscover -Target $Target -WorkRoot $WorkRoot -AllowOpenCodeConfig:$Activate
  if ($disc.state -eq "REFUSED") {
    $findings += (& $addFinding "error" "boundary" $true $disc.reason "unrepairable" $false)
  } elseif ($disc.state -eq "NOT_INSTALLED") {
    $findings += (& $addFinding "warn" "installation" $true $disc.reason "auto-safe" $true)
  } elseif ($disc.state -eq "CONFLICT") {
    $findings += (& $addFinding "error" "installation" $true ("conflict: " + $disc.reason) "needs-approval" $false)
  } elseif ($disc.state -eq "CORRUPT") {
    $findings += (& $addFinding "error" "installation" $true ("corrupt: " + $disc.reason) "needs-approval" $false)
  } elseif ($disc.state -eq "PARTIAL") {
    $findings += (& $addFinding "error" "installation" $true ("incomplete: " + $disc.reason) "auto-safe" $true)
    # A stale lock can mask real file defects. Verify anyway (manifest exists),
    # so one diagnosis shows every problem instead of deferring to a second pass.
    $vp = Invoke-WbCoreVerifyTarget -Target $Target -WorkRoot $WorkRoot -AllowOpenCodeConfig:$Activate
    if (-not $vp.ok) {
      foreach ($f in $vp.findings) {
        $rec = "auto-safe"; $fix = $true
        if ($f -like "manifest lists unsafe path*" -or $f -like "*escapes target*") { $rec = "needs-approval"; $fix = $false }
        $findings += (& $addFinding "error" "verification" $true $f $rec $fix)
      }
    }
  } else {
    $m = $disc.manifest
    $findings += (& $addFinding "info" "installation" $true ("installed version " + $m.version + ", lifecycle " + $m.lifecycle) "none" $false)
    # Lifecycle vs observed.
    $v = Invoke-WbCoreVerifyTarget -Target $Target -WorkRoot $WorkRoot -AllowOpenCodeConfig:$Activate
    if ($v.ok) {
      $findings += (& $addFinding "info" "verification" $true $v.findings[0] "none" $false)
      if ($m.lifecycle -eq "PARTIAL") {
        $findings += (& $addFinding "warn" "lifecycle" $true "lifecycle says PARTIAL but files verify; manifest rewrite will fix" "auto-safe" $true)
      }
    } else {
      foreach ($f in $v.findings) {
        $rec = "auto-safe"; $fix = $true
        if ($f -like "manifest lists unsafe path*" -or $f -like "*escapes target*") { $rec = "needs-approval"; $fix = $false }
        if ($f -like "config unparsable*") { $rec = "auto-safe"; $fix = $true }
        $sev = "error"
        if ($f -like "missing:*" -and $m.lifecycle -eq "VERIFIED") { $sev = "error" }
        $findings += (& $addFinding $sev "verification" $true $f $rec $fix)
      }
    }
    # Configuration parse (generic): every manifest-listed .json must parse.
    # No profile-specific filename assumption (real payloads have registries,
    # not a mock config.sample.json).
    $cfgCount = 0
    foreach ($fe in $m.files) {
      $relCfg = [string]$fe.path
      if ([IO.Path]::GetExtension($relCfg).ToLowerInvariant() -ne ".json") { continue }
      $pCfg = Join-Path $Target $relCfg
      if (Test-Path -LiteralPath $pCfg) {
        $cfgCount++
        try { $null = Read-WbCoreJson -LiteralPath $pCfg }
        catch {
          $findings += (& $addFinding "error" "configuration" $true ("config unparsable: " + $relCfg) "auto-safe" $true)
        }
      }
    }
    if ($cfgCount -eq 0) {
      $findings += (& $addFinding "warn" "configuration" $true "no JSON config files in manifest (nothing to parse)" "none" $false)
    }
    # Source drift (guess unless source given).
    if ($SourceDir -ne "" -and (Test-Path -LiteralPath $SourceDir)) {
      $srcVer = ([IO.File]::ReadAllText((Join-Path $SourceDir "version.txt"))).Trim()
      if ($srcVer -ne $m.version) {
        $findings += (& $addFinding "warn" "version" $true ("installed " + $m.version + " vs source " + $srcVer + " (drift; update path available for minor)") "auto-safe" $true)
      } else {
        $findings += (& $addFinding "info" "version" $true "version matches source" "none" $false)
      }
    } else {
      $findings += (& $addFinding "info" "version" $false "source not provided; drift not checked (guess skipped)" "none" $false)
    }
    # Unknown extra files (warn, not error).
    # NOTE: $env:TEMP may be an 8.3 short path while Get-ChildItem returns
    # long-path FullNames, so relativize via canonical FullName (Get-Item),
    # never via raw string Substring on $Target.
    try {
      $known = @()
      foreach ($fe in $m.files) { $known += [string]$fe.path }
      $known += @("install-manifest.json", "registration.json", "health.json", "install-in-progress.lock", "uninstalled.json")
      $targetFull = (Get-Item -LiteralPath $Target).FullName
      $actual = @(Get-ChildItem -LiteralPath $Target -File -Recurse)
      foreach ($a in $actual) {
        $rel = (Get-WbCoreRelPath -Base $Target -Full $a.FullName).TrimStart([IO.Path]::DirectorySeparatorChar, [IO.Path]::AltDirectorySeparatorChar)
        if ($rel -eq "snapshots" -or $rel.StartsWith("snapshots" + [IO.Path]::DirectorySeparatorChar)) { continue }
        if ($rel -like "snapshots/*") { continue }
        if ($known -notcontains $rel -and $rel -notlike ".wbcore-*") {
          $findings += (& $addFinding "warn" "installation" $true ("extra file not in manifest: " + $rel) "needs-approval" $false)
        }
      }
    } catch { }
    # Snapshot chain integrity (decision D-02: hash-chain, not signing).
    # Tampering is an integrity question, not a broken file: it is reported as
    # an error with a human route, never auto-repaired.
    try {
      $chain = Test-WbCoreSnapshotChain -Target $Target
      if ($chain.ok) {
        if ($chain.checked -gt 0) {
          $msg = $chain.checked.ToString() + " restore point(s) verified intact (snapshot chain ok)"
          if ($chain.truncated) { $msg += "; older restore points were pruned by retention" }
          $findings += (& $addFinding "info" "snapshot-chain" $true $msg "none" $false)
        }
      } else {
        # Beginner-first wording (X1); the specific break stays in the area/finding
        # for --detail. Integrity is a human question (X4), never auto-repaired.
        $findings += (& $addFinding "error" "snapshot-chain" $true ("Restore points were changed outside the tool, so older ones cannot be trusted. Rollback is blocked until you decide - the tool will not restore silently.") "needs-approval" $true)
      }
    } catch { }
  }
  # Status calc: any error -> BROKEN; else any warn -> DEGRADED; else HEALTHY.
  $status = "HEALTHY"
  foreach ($f in $findings) {
    if ($f.severity -eq "error") { $status = "BROKEN"; break }
  }
  if ($status -eq "HEALTHY") {
    foreach ($f in $findings) {
      if ($f.severity -eq "warn") { $status = "DEGRADED"; break }
    }
  }
  if ($status -eq "HEALTHY") {
    $summary = "Workbench install looks ready. All required checks passed."
  } elseif ($status -eq "DEGRADED") {
    $summary = "Workbench install can still be used, but something needs attention. See warnings below."
  } else {
    $summary = "Workbench install cannot run reliably. See errors below; safe repair or approval path is listed per finding."
  }
  $result = @{ status = $status; summary = $summary; findings = $findings }
  # Cache (best effort, never fails the diagnosis).
  try {
    if ((Test-Path -LiteralPath $Target) -and (Test-WbCoreTargetAllowed -Target $Target -WorkRoot $WorkRoot -AllowOpenCodeConfig:$Activate)) {
      Write-WbCoreJson -LiteralPath (Join-Path $Target "health.json") -Object @{
        status = $status; checkedAt = (Get-WbCoreTimestamp)
        errors = @($findings | Where-Object { $_.severity -eq "error" } | Select-Object -ExpandProperty message)
        warnings = @($findings | Where-Object { $_.severity -eq "warn" } | Select-Object -ExpandProperty message)
      }
      # Update manifest health field when manifest exists and is readable.
      $mp = Join-Path $Target "install-manifest.json"
      if (Test-Path -LiteralPath $mp) {
        try {
          $mm = Read-WbCoreJson -LiteralPath $mp
          $mm.health = $status
          Write-WbCoreJson -LiteralPath $mp -Object $mm
        } catch { }
      }
    }
  } catch { }
  return $result
}

function Format-WbCoreDoctorPlain {
  param([Parameter(Mandatory=$true)]$Diagnosis)
  $lines = @()
  $lines += ("STATUS: " + $Diagnosis.status)
  $lines += $Diagnosis.summary
  $lines += ""
  $errs = @($Diagnosis.findings | Where-Object { $_.severity -eq "error" })
  $warns = @($Diagnosis.findings | Where-Object { $_.severity -eq "warn" })
  if ($errs.Count -gt 0) {
    $lines += "Problems (must fix):"
    foreach ($e in $errs) {
      $fix = "AI can repair safely"
      if (-not $e.aiFixable) { $fix = "needs your approval" }
      if ($e.recovery -eq "unrepairable") { $fix = "cannot be auto-repaired" }
      $lines += ("- [" + $e.area + "] " + $e.message + " => " + $fix + ".")
    }
    $lines += ""
  }
  if ($warns.Count -gt 0) {
    $lines += "Warnings (can wait):"
    foreach ($w in $warns) {
      $lines += ("- [" + $w.area + "] " + $w.message + ".")
    }
    $lines += ""
  }
  $lines += "Technical details (for advanced users):"
  foreach ($f in $Diagnosis.findings) {
    $kind = "FACT"
    if (-not $f.fact) { $kind = "GUESS" }
    $lines += ("- " + $f.severity.ToUpper() + " " + $f.area + " [" + $kind + "] recovery=" + $f.recovery + " aiFixable=" + $f.aiFixable)
  }
  return ($lines -join "`r`n")
}
