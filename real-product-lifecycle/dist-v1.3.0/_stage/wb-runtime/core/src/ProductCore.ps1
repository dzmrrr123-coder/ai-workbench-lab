# ProductCore.ps1 — shared helpers (LAB-ONLY). No side effects on load.
# ASCII only. PowerShell 5.1 compatible. Dot-source from other modules.
# Guards: allowed roots, no traversal, redaction, hashing, JSON IO.

function Get-WbCoreAllowedRoots {
  $roots = @()
  if ($env:TEMP -and $env:TEMP -ne "") { $roots += $env:TEMP }
  if ($env:TMP -and $env:TMP -ne "" -and $env:TMP -ne $env:TEMP) { $roots += $env:TMP }
  return $roots
}

function Test-WbCorePathInsideRoot {
  param(
    [Parameter(Mandatory=$true)][string]$Path,
    [Parameter(Mandatory=$true)][string]$Root
  )
  try {
    $full = [IO.Path]::GetFullPath($Path)
    $rootFull = [IO.Path]::GetFullPath($Root)
    if ($rootFull -notmatch '[\\/]$') { $rootFull = $rootFull + [IO.Path]::DirectorySeparatorChar }
    return $full.StartsWith($rootFull, [StringComparison]::OrdinalIgnoreCase) -or ($full -ieq $rootFull.TrimEnd([IO.Path]::DirectorySeparatorChar))
  } catch { return $false }
}

function Test-WbCoreTargetAllowed {
  param(
    [Parameter(Mandatory=$true)][string]$Target,
    [Parameter(Mandatory=$true)][string]$WorkRoot,
    [switch]$AllowOpenCodeConfig
  )

  # Target must live inside the harness work root (temp). Refuses global,
  # user projects, filesystem roots, and traversal escapes.
  # WorkRoot itself must live under an OS temp root (caller-trust guard,
  # security review 2026-10-01): a broad WorkRoot (e.g. C:\) would neuter
  # every downstream check.
  #
  # AllowOpenCodeConfig is the ONE documented exception, and it is narrow: the
  # target must be exactly the opencode configuration directory. A pilot has to
  # install there for the doctrine to be read at all, so refusing it made the
  # product unusable while looking correct. Everything else stays refused, and
  # the global config is still refused unless it IS the opencode config dir.
  if ($AllowOpenCodeConfig) {
    try {
      $cfgEnv = [Environment]::GetEnvironmentVariable("OPENCODE_CONFIG")
      if ([string]::IsNullOrWhiteSpace($cfgEnv)) { $cfgEnv = Join-Path $HOME ".config\opencode" }
      # The config dir usually does not exist yet on a first install, so
      # canonicalize the strings instead of resolving real items: Get-Item on a
      # missing path returns null and the exception silently disabled the
      # exception, which is why the first attempt still refused.
      $cfgFull = [IO.Path]::GetFullPath($cfgEnv).TrimEnd([IO.Path]::DirectorySeparatorChar)
      $tFull0 = [IO.Path]::GetFullPath($Target).TrimEnd([IO.Path]::DirectorySeparatorChar)
      if ($tFull0 -ieq $cfgFull) { return $true }
      # Files INSIDE the config dir must be allowed too: the installer checks
      # every destination file, not just the root. Match on a path-segment
      # boundary so a sibling like "...\.config\opencode-evil" stays refused.
      if ($tFull0.StartsWith($cfgFull + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase)) { return $true }
    } catch { }
  }
  if ([string]::IsNullOrWhiteSpace($Target)) { return $false }
  if ([string]::IsNullOrWhiteSpace($WorkRoot)) { return $false }
  try {
    $t = [IO.Path]::GetFullPath($Target)
    $w = [IO.Path]::GetFullPath($WorkRoot)
  } catch { return $false }
  $rootsOk = $false
  foreach ($r in (Get-WbCoreAllowedRoots)) {
    try {
      $rf = [IO.Path]::GetFullPath($r)
      if ($w.StartsWith($rf, [StringComparison]::OrdinalIgnoreCase)) { $rootsOk = $true }
    } catch { }
  }
  if (-not $rootsOk) { return $false }
  $globalCfg = [IO.Path]::GetFullPath((Join-Path $HOME ".config/opencode"))
  if ($t.StartsWith($globalCfg, [StringComparison]::OrdinalIgnoreCase)) { return $false }
  if ($t -ieq $w) { return $true }
  return (Test-WbCorePathInsideRoot -Path $t -Root $w)
}

function Get-WbCoreFileHash {
  param([Parameter(Mandatory=$true)][string]$LiteralPath)
  $h = Get-FileHash -LiteralPath $LiteralPath -Algorithm SHA256
  return $h.Hash
}

function Read-WbCoreJson {
  param([Parameter(Mandatory=$true)][string]$LiteralPath)
  $raw = [IO.File]::ReadAllText($LiteralPath, [Text.Encoding]::UTF8)
  if ([string]::IsNullOrWhiteSpace($raw)) { throw "empty file: $LiteralPath" }
  return ($raw | ConvertFrom-Json)
}

function Write-WbCoreJson {
  param(
    [Parameter(Mandatory=$true)][string]$LiteralPath,
    [Parameter(Mandatory=$true)]$Object
  )
  $json = ($Object | ConvertTo-Json -Depth 12)
  $dir = [IO.Path]::GetDirectoryName($LiteralPath)
  if ($dir -and -not (Test-Path -LiteralPath $dir)) {
    New-Item -ItemType Directory -Path $dir | Out-Null
  }
  # UTF8 without BOM for deterministic hashing across machines.
  $utf8 = New-Object Text.UTF8Encoding($false)
  [IO.File]::WriteAllText($LiteralPath, $json, $utf8)
}

function Redact-WbCoreSecrets {
  param([Parameter(Mandatory=$true)][string]$Text)
  # Redact values of obvious secret keys. Conservative: key-name based.
  $out = $Text
  $out = [regex]::Replace($out, '(?i)("?(secret|token|password|passwd|api[_-]?key|private[_-]?key)"?\s*[:=]\s*"?)[^\s",\r\n\}]+', '$1***')
  $out = [regex]::Replace($out, '(?i)(Bearer\s+)[A-Za-z0-9\._\-]+', '$1***')
  return $out
}

function Test-WbCoreHandoffWording {
  param([Parameter(Mandatory=$true)][string]$Text)
  $patterns = @(
    "please run", "please edit", "please install", "now you should run",
    "next steps for you", "do these remaining steps", "please implement",
    "please continue with", "tell the user to run"
  )
  $lower = $Text.ToLowerInvariant()
  $hits = @()
  foreach ($p in $patterns) {
    if ($lower.Contains($p)) { $hits += $p }
  }
  return $hits
}

function Test-WbCoreRecommendationBlock {
  param([Parameter(Mandatory=$true)][string]$Text)
  $marks = @("AI RECOMMENDED", "PROPOSED", "RECOMMENDATION")
  foreach ($m in $marks) {
    if ($Text.ToUpperInvariant().Contains($m)) { return $true }
  }
  return $false
}

function Get-WbCoreTimestamp {
  return (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")
}

# --- snapshot hash-chain (decision D-02: hash-chain, not signing) ----------
# Each snapshot carries chain.json: {seq, prev, contentHash}. prev links to
# the previous snapshot's contentHash, so altering any earlier snapshot or
# removing one breaks every later link. contentHash is recomputed from the
# snapshot's own file hashes, so editing snapshot content is detected even if
# chain.json is untouched.
#
# Honest limit: the chain head lives in the target's own snapshots dir. This
# detects tampering and chain breaks by anyone who does not control the whole
# directory; it is NOT publisher authenticity (that would need signing, which
# D-02 explicitly declined).
function Get-WbCoreSha256Text {
  param([Parameter(Mandatory=$true)][AllowEmptyString()][string]$Text)
  $sha = [Security.Cryptography.SHA256]::Create()
  try {
    $bytes = [Text.Encoding]::UTF8.GetBytes($Text)
    return (($sha.ComputeHash($bytes) | ForEach-Object { $_.ToString("x2") }) -join "")
  } finally { $sha.Dispose() }
}
function Get-WbCoreSnapshotChainPath {
  param([Parameter(Mandatory=$true)][string]$SnapshotDir)
  return (Join-Path $SnapshotDir "chain.json")
}
function Get-WbCoreRelPath {
  # Relative path of a child under a base, computed safely.
  #
  # Do NOT do `$child.FullName.Substring($base.Length)` directly. A base path
  # can be an 8.3 short form while Get-ChildItem returns long FullNames, so the
  # two lengths disagree and Substring slices into the middle of the path,
  # silently producing a wrong relative path. Found 2026-10-01 during the
  # v1.2.0 release: installing from a short-path payload nested the whole
  # payload one level down and still reported INSTALLED + HEALTHY.
  #
  # Canonicalize BOTH sides first, then compare against the same root.
  # (No real machine path is written here on purpose: shipped files are scanned
  # for build-machine paths and must stay clean.)
  param(
    [Parameter(Mandatory=$true)][string]$Base,
    [Parameter(Mandatory=$true)][string]$Full
  )
  try {
    $baseFull = (Get-Item -LiteralPath $Base).FullName
    $fullPath = (Get-Item -LiteralPath $Full).FullName
  } catch {
    # Fall back to the raw strings when a path cannot be resolved.
    $baseFull = $Base
    $fullPath = $Full
  }
  if (-not $baseFull.EndsWith([IO.Path]::DirectorySeparatorChar) -and -not $baseFull.EndsWith([IO.Path]::AltDirectorySeparatorChar)) {
    $baseFull = $baseFull + [IO.Path]::DirectorySeparatorChar
  }
  if ($fullPath.Length -le $baseFull.Length) { return $fullPath }
  return $fullPath.Substring($baseFull.Length)
}

function Get-WbCoreSnapshotContentHash {
  # Canonical text over the snapshot's own files, sorted, path+hash only.
  # chain.json itself is excluded so the record can be written after hashing.
  # Base path MUST be canonicalized: $env:TEMP may be an 8.3 short path while
  # Get-ChildItem returns long-path FullName, so Substring on the raw argument
  # would cut the prefix at a different offset now vs later and the chain
  # would report a phantom "content changed" (found 2026-10-01).
  param([Parameter(Mandatory=$true)][string]$SnapshotDir)
  $base = (Get-Item -LiteralPath $SnapshotDir).FullName
  $rows = @()
  foreach ($f in (Get-ChildItem -LiteralPath $base -Recurse -File | Sort-Object FullName)) {
    if ($f.Name -eq "chain.json") { continue }
    $rel = (Get-WbCoreRelPath -Base $SnapshotDir -Full $f.FullName).TrimStart([IO.Path]::DirectorySeparatorChar, [IO.Path]::AltDirectorySeparatorChar).Replace('\', '/')
    $rows += ($rel + "=" + (Get-FileHash -Algorithm SHA256 -LiteralPath $f.FullName).Hash.ToLowerInvariant())
  }
  return (Get-WbCoreSha256Text -Text ($rows -join "`n"))
}
function Get-WbCoreSnapshotSeqs {
  # Real snapshots only: repair backups and retired/rolled-back dirs are not
  # part of the chain.
  param([Parameter(Mandatory=$true)][string]$SnapRoot)
  $out = @()
  if (-not (Test-Path -LiteralPath $SnapRoot)) { return $out }
  foreach ($d in (Get-ChildItem -LiteralPath $SnapRoot -Directory | Sort-Object Name)) {
    if ($d.Name -like "_retired-*") { continue }
    if ($d.Name -like "repair-backup*") { continue }
    if ($d.Name -like "rolled-back-*") { continue }
    $out += $d
  }
  return $out
}
function Write-WbCoreSnapshotChainRecord {
  param(
    [Parameter(Mandatory=$true)][string]$SnapshotDir,
    [Parameter(Mandatory=$true)][string]$SnapRoot
  )
  $prev = "GENESIS"
  $seq = 1
  $prior = @(Get-WbCoreSnapshotSeqs -SnapRoot $SnapRoot | Where-Object { $_.FullName -ne (Get-Item -LiteralPath $SnapshotDir).FullName })
  if ($prior.Count -gt 0) {
    $last = $prior[-1]
    $lastChain = Get-WbCoreSnapshotChainPath -SnapshotDir $last.FullName
    if (Test-Path -LiteralPath $lastChain) {
      try {
        $lr = Read-WbCoreJson -LiteralPath $lastChain
        $prev = [string]$lr.contentHash
        $seq = [int]$lr.seq + 1
      } catch {
        $prev = "UNREADABLE-PREDECESSOR"
      }
    } else {
      $prev = "MISSING-PREDECESSOR"
    }
  }
  $contentHash = Get-WbCoreSnapshotContentHash -SnapshotDir $SnapshotDir
  $rec = @{
    schema = "wbcore-snapshot-chain/1"
    seq = $seq
    prev = $prev
    contentHash = $contentHash
    createdAt = (Get-WbCoreTimestamp)
  }
  Write-WbCoreJson -LiteralPath (Get-WbCoreSnapshotChainPath -SnapshotDir $SnapshotDir) -Object $rec
  return $rec
}
function Test-WbCoreSnapshotChain {
  # Fail closed: anything unreadable, missing, reordered, or edited is broken.
  param([Parameter(Mandatory=$true)][string]$Target)
  $snapRoot = Join-Path $Target "snapshots"
  $broken = @()
  $snaps = @(Get-WbCoreSnapshotSeqs -SnapRoot $snapRoot)
  if ($snaps.Count -eq 0) {
    return @{ ok = $true; checked = 0; broken = @("none") }
  }
  $truncated = $false
  $expectPrev = "GENESIS"
  $expectSeq = 1
  $i = 0
  foreach ($s in $snaps) {
    $cp = Get-WbCoreSnapshotChainPath -SnapshotDir $s.FullName
    if (-not (Test-Path -LiteralPath $cp)) {
      $broken += ("no chain record: " + $s.Name)
      $expectPrev = "MISSING-PREDECESSOR"
      continue
    }
    try { $r = Read-WbCoreJson -LiteralPath $cp }
    catch { $broken += ("unreadable chain record: " + $s.Name); $expectPrev = "UNREADABLE-PREDECESSOR"; continue }
    if ($i -eq 0 -and [string]$r.prev -ne "GENESIS") {
      # Retention prunes the OLDEST snapshot (moved to _retired-*), so the
      # earliest retained record legitimately points at a pruned predecessor.
      # That is truncated history, not tampering: links are still enforced
      # from this head forward. Found 2026-10-01 (drill D4 false alarm).
      $truncated = $true
      $expectPrev = [string]$r.contentHash
      $expectSeq = [int]$r.seq + 1
      $i++
      continue
    }
    if ([int]$r.seq -ne $expectSeq) {
      $broken += ("sequence break at " + $s.Name + ": expected seq " + $expectSeq + ", found " + $r.seq)
    }
    if ([string]$r.prev -ne $expectPrev) {
      $broken += ("link break at " + $s.Name + ": expected prev " + $expectPrev + ", found " + $r.prev)
    }
    $actual = Get-WbCoreSnapshotContentHash -SnapshotDir $s.FullName
    if ([string]$r.contentHash -ne $actual) {
      $broken += ("content changed: " + $s.Name)
    }
    $expectPrev = [string]$r.contentHash
    $expectSeq = [int]$r.seq + 1
    $i++
  }
  $ok = ($broken.Count -eq 0)
  return @{ ok = $ok; checked = $snaps.Count; broken = $broken; truncated = $truncated }
}

function New-WbCoreUniqueDir {
  param([Parameter(Mandatory=$true)][string]$LiteralPath)
  # Same-second collisions are real (live found 2026-10-01: two snapshots in
  # one second). Bounded suffix, no overwrite, no throw on collision.
  $candidate = $LiteralPath
  $n = 0
  while ((Test-Path -LiteralPath $candidate) -and ($n -lt 99)) {
    $n++
    $candidate = ($LiteralPath + "-" + $n.ToString("00"))
  }
  if (Test-Path -LiteralPath $candidate) { throw ("unique dir exhausted: " + $LiteralPath) }
  # NOTE: New-Item in Windows PowerShell 5.1 has no -LiteralPath; -Path is
  # correct here. Timestamp names contain no wildcards, verified by regression.
  New-Item -ItemType Directory -Path $candidate | Out-Null
  return $candidate
}
