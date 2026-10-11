# Repair.ps1 — DETECT -> CLASSIFY -> REPAIR SAFELY -> VERIFY -> REPORT.
# ASCII only. PowerShell 5.1. Requires ProductCore + Installer + Doctor.
# Never touches global or user projects. Bounded (max 10 steps). Reversible.

$WbCoreRepairMaxSteps = 10

function Invoke-WbCoreRepair {
  param(
    [Parameter(Mandatory=$true)][string]$Target,
    [Parameter(Mandatory=$true)][string]$WorkRoot,
    [Parameter(Mandatory=$true)][string]$SourceDir,
    [switch]$Activate
  )
  $steps = @()
  $addStep = {
    param($action, $result)
    return @{ action = $action; result = $result; at = (Get-WbCoreTimestamp) }
  }
  if (-not (Test-WbCoreTargetAllowed -Target $Target -WorkRoot $WorkRoot -AllowOpenCodeConfig:$Activate)) {
    return @{ outcome = "UNREPAIRABLE"; steps = $steps; reason = "target outside work root"; verify = $null }
  }
  if (-not (Test-Path -LiteralPath $SourceDir)) {
    return @{ outcome = "UNREPAIRABLE"; steps = $steps; reason = "source missing; cannot restore safely"; verify = $null }
  }
  . (Join-Path (Split-Path -Parent $PSCommandPath) "Doctor.ps1")
  $diag = Invoke-WbCoreDoctor -Target $Target -WorkRoot $WorkRoot -SourceDir $SourceDir
  $errs = @($diag.findings | Where-Object { $_.severity -eq "error" })
  if ($errs.Count -eq 0) {
    $warns = @($diag.findings | Where-Object { $_.severity -eq "warn" })
    if ($warns.Count -eq 0) {
      return @{ outcome = "NOTHING_TO_DO"; steps = $steps; reason = "already healthy"; verify = @{ ok = $true } }
    }
    # Warnings only: lifecycle PARTIAL-but-verifies is auto-fixable; rest reported.
    $fixed = 0
    foreach ($w in $warns) {
      if ($steps.Count -ge $WbCoreRepairMaxSteps) { break }
      if ($w.message -like "*lifecycle says PARTIAL*") {
        try {
          $mp = Join-Path $Target "install-manifest.json"
          $mm = Read-WbCoreJson -LiteralPath $mp
          $mm.lifecycle = "VERIFIED"; $mm.updatedAt = (Get-WbCoreTimestamp)
          Write-WbCoreJson -LiteralPath $mp -Object $mm
          $steps += (& $addStep "manifest lifecycle PARTIAL->VERIFIED" "ok")
          $fixed++
        } catch { $steps += (& $addStep "manifest lifecycle fix" ("failed: " + $_.Exception.Message)) }
      }
    }
    $v = Invoke-WbCoreVerifyTarget -Target $Target -WorkRoot $WorkRoot
    if ($fixed -gt 0 -and $v.ok) {
      return @{ outcome = "REPAIRED"; steps = $steps; reason = "warnings reduced"; verify = $v }
    }
    return @{ outcome = "NOTHING_TO_DO"; steps = $steps; reason = "warnings only, no safe auto-fix applied"; verify = $v }
  }
  # Classify: any needs-approval/unrepairable error stops auto-repair (reported, not executed).
  $blocking = @()
  foreach ($e in $errs) {
    if ($e.recovery -eq "needs-approval" -or $e.recovery -eq "unrepairable") {
      $blocking += $e
    }
  }
  if ($blocking.Count -gt 0) {
    $first = $blocking[0]
    $out = "NEEDS_APPROVAL"
    if ($first.recovery -eq "unrepairable") { $out = "UNREPAIRABLE" }
    return @{ outcome = $out; steps = $steps; reason = ($first.area + ": " + $first.message); verify = $null }
  }
  # One backup dir per repair run (same-second safe via unique suffix).
  $runBk = $null
  try {
    $bkRoot0 = Join-Path $Target "snapshots"
    if (-not (Test-Path -LiteralPath $bkRoot0)) {
      New-Item -ItemType Directory -Path $bkRoot0 | Out-Null
    }
    $runBk = New-WbCoreUniqueDir -LiteralPath (Join-Path $bkRoot0 ("repair-backup-" + (Get-Date).ToUniversalTime().ToString("yyyyMMddTHHmmssZ")))
  } catch { $runBk = $null }
  # Auto-safe loop (bounded, multi-pass): clearing a stale lock can reveal
  # further defects, so re-detect and continue until no progress or budget out.
  $did = 0
  $maxPasses = 3
  for ($pass = 1; $pass -le $maxPasses; $pass++) {
    $errsPass = $errs
    if ($pass -gt 1) {
      $diagPass = Invoke-WbCoreDoctor -Target $Target -WorkRoot $WorkRoot -SourceDir $SourceDir
      $errsPass = @($diagPass.findings | Where-Object { $_.severity -eq "error" })
      if ($errsPass.Count -eq 0) { break }
    }
    $progressThisPass = 0
    foreach ($e in $errsPass) {
    if ($steps.Count -ge $WbCoreRepairMaxSteps) { break }
    if ($e.message -like "incomplete:*") {
      $lock = Join-Path $Target "install-in-progress.lock"
      if (Test-Path -LiteralPath $lock) {
        try { Remove-Item -LiteralPath $lock -Force; $steps += (& $addStep "remove stale lock" "ok"); $did++; $progressThisPass++ }
        catch { $steps += (& $addStep "remove stale lock" ("failed: " + $_.Exception.Message)) }
      } else { $steps += (& $addStep "incomplete marker review" "no lock file; manifest state kept") }
    } elseif ($e.message -like "missing:*") {
      $rel = $e.message.Substring(9).Trim()
      $src = Join-Path $SourceDir $rel
      $dest = Join-Path $Target $rel
      if ((-not (Test-WbCoreRelativeSafe -Relative $rel)) -or (-not (Test-WbCoreTargetAllowed -Target $dest -WorkRoot $WorkRoot -AllowOpenCodeConfig:$Activate))) {
        return @{ outcome = "NEEDS_APPROVAL"; steps = $steps; reason = ("unsafe restore refused: " + $rel); verify = $null }
      }
      if (-not (Test-Path -LiteralPath $src)) {
        return @{ outcome = "UNREPAIRABLE"; steps = $steps; reason = ("source lacks file for restore: " + $rel); verify = $null }
      }
      try {
        $dd = [IO.Path]::GetDirectoryName($dest)
        if ($dd -and -not (Test-Path -LiteralPath $dd)) {
          New-Item -ItemType Directory -Path $dd | Out-Null
        }
        Copy-Item -LiteralPath $src -Destination $dest -Force
        $steps += (& $addStep ("restore missing " + $rel) "ok"); $did++; $progressThisPass++ } catch { $steps += (& $addStep ("restore missing " + $rel) ("failed: " + $_.Exception.Message)) }
    } elseif ($e.message -like "hash mismatch:*") {
      $rel = $e.message.Substring(15).Trim()
      $src = Join-Path $SourceDir $rel
      $dest = Join-Path $Target $rel
      if ((-not (Test-WbCoreRelativeSafe -Relative $rel)) -or (-not (Test-WbCoreTargetAllowed -Target $dest -WorkRoot $WorkRoot -AllowOpenCodeConfig:$Activate))) {
        return @{ outcome = "NEEDS_APPROVAL"; steps = $steps; reason = ("unsafe restore refused: " + $rel); verify = $null }
      }
      if (-not (Test-Path -LiteralPath $src)) {
        return @{ outcome = "UNREPAIRABLE"; steps = $steps; reason = ("source lacks file for restore: " + $rel); verify = $null }
      }
      try {
        if ($runBk -eq $null) { throw "backup dir unavailable" }
        $bk = $runBk
        if (Test-Path -LiteralPath $dest) {
          Copy-Item -LiteralPath $dest -Destination (Join-Path $bk ([IO.Path]::GetFileName($rel) + ".bak")) -Force
        }
        Copy-Item -LiteralPath $src -Destination $dest -Force
        $steps += (& $addStep ("restore mismatched " + $rel + " (backup kept)") "ok"); $did++; $progressThisPass++ } catch { $steps += (& $addStep ("restore mismatched " + $rel) ("failed: " + $_.Exception.Message)) }
    } elseif ($e.message -like "config unparsable*") {
      # Generic: the message carries the actual relative path
      # ("config unparsable: <rel>"); never assume a profile-specific name.
      $rel = "config.sample.json"
      if ($e.message -match "^config unparsable:\s*([^(:]+)") { $rel = $Matches[1].Trim() }
      $src = Join-Path $SourceDir $rel
      $dest = Join-Path $Target $rel
      if ((-not (Test-WbCoreRelativeSafe -Relative $rel)) -or (-not (Test-WbCoreTargetAllowed -Target $dest -WorkRoot $WorkRoot -AllowOpenCodeConfig:$Activate))) {
        return @{ outcome = "NEEDS_APPROVAL"; steps = $steps; reason = ("unsafe restore refused: " + $rel); verify = $null }
      }
      if (-not (Test-Path -LiteralPath $src)) {
        return @{ outcome = "UNREPAIRABLE"; steps = $steps; reason = ("source lacks config template: " + $rel); verify = $null }
      }
      try {
        if (Test-Path -LiteralPath $dest) {
          if ($runBk -eq $null) { throw "backup dir unavailable" }
          $bk = $runBk
          $bkName = ([IO.Path]::GetFileName($rel) + ".bak")
          $bkFile = Join-Path $bk $bkName
          $n = 0
          while (Test-Path -LiteralPath $bkFile) { $n++; $bkFile = Join-Path $bk ($bkName + "-" + $n) }
          Copy-Item -LiteralPath $dest -Destination $bkFile -Force
        }
        Copy-Item -LiteralPath $src -Destination $dest -Force
        $steps += (& $addStep ("restore config " + $rel + " (backup kept)") "ok"); $did++; $progressThisPass++
      } catch { $steps += (& $addStep ("restore config " + $rel) ("failed: " + $_.Exception.Message)) }
    } else {
      return @{ outcome = "NEEDS_APPROVAL"; steps = $steps; reason = ("no safe repair for: " + $e.message); verify = $null }
    }
  }
  if ($progressThisPass -eq 0) { break }
  }
  if ($did -eq 0) {
    return @{ outcome = "NEEDS_APPROVAL"; steps = $steps; reason = "no auto-safe step applied"; verify = $null }
  }
  # Rebuild manifest hashes after restores (reversible: manifest rewrite only).
  try {
    $mp = Join-Path $Target "install-manifest.json"
    if (Test-Path -LiteralPath $mp) {
      $mm = Read-WbCoreJson -LiteralPath $mp
      $newEntries = @()
      foreach ($fe in $mm.files) {
        $rel = [string]$fe.path
        $p = Join-Path $Target $rel
        if (Test-Path -LiteralPath $p) {
          $newEntries += @{ path = $rel; sha256 = (Get-WbCoreFileHash -LiteralPath $p) }
        } else {
          $newEntries += $fe
        }
      }
      $mm.files = $newEntries; $mm.updatedAt = (Get-WbCoreTimestamp)
      if ($mm.lifecycle -eq "PARTIAL") { $mm.lifecycle = "INSTALLED" }
      Write-WbCoreJson -LiteralPath $mp -Object $mm
      $steps += (& $addStep "manifest hashes rebuilt" "ok")
    }
  } catch { $steps += (& $addStep "manifest rebuild" ("failed: " + $_.Exception.Message)) }
  # VERIFY.
  $v = Invoke-WbCoreVerifyTarget -Target $Target -WorkRoot $WorkRoot
  if ($v.ok) {
    try {
      $mp = Join-Path $Target "install-manifest.json"
      $mm = Read-WbCoreJson -LiteralPath $mp
      $mm.lifecycle = "VERIFIED"; $mm.updatedAt = (Get-WbCoreTimestamp)
      Write-WbCoreJson -LiteralPath $mp -Object $mm
    } catch { }
    return @{ outcome = "REPAIRED"; steps = $steps; reason = "all errors resolved, verified"; verify = $v }
  }
  # Partial: some fixed, some remain -> report honestly.
  $diag2 = Invoke-WbCoreDoctor -Target $Target -WorkRoot $WorkRoot -SourceDir $SourceDir
  $errs2 = @($diag2.findings | Where-Object { $_.severity -eq "error" })
  if ($errs2.Count -eq 0) {
    return @{ outcome = "REPAIRED"; steps = $steps; reason = "doctor clean after repair"; verify = $v }
  }
  return @{ outcome = "PARTIALLY_REPAIRED"; steps = $steps; reason = ($errs2.Count.ToString() + " error(s) remain; first: " + $errs2[0].message); verify = $v }
}
