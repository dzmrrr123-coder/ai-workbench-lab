# package-release.ps1 - build a pilot package from a payload directory.
# Two-part layout (doctrine/ installable, wb-runtime/ runnable) because the
# installer refuses executable content by design.
#
# 2026-10-02: parameterised. It used to hardcode v1.4.0, which meant building
# the new release required editing this script and silently re-pointing an
# immutable release's tooling. -Version now selects the payload/dist pair, with
# v1.4.0 kept as the default so the existing behaviour is unchanged.
param(
  [string]$Version = '1.4.0'
)
$ErrorActionPreference = "Stop"
$Lab = 'C:\laragon\www\ai-workbench-lab\real-product-lifecycle'
$Src = Join-Path $Lab ("payload-v" + $Version)
$Dist = Join-Path $Lab ("dist-v" + $Version)
if (-not (Test-Path -LiteralPath $Src)) { throw "payload-v$Version missing; run build-payload.ps1 first" }
if (Test-Path -LiteralPath $Dist) { Remove-Item -LiteralPath $Dist -Recurse -Force }
New-Item -ItemType Directory -Path $Dist -Force | Out-Null

$ver = ([IO.File]::ReadAllText((Join-Path $Src 'version.txt'))).Trim()
$zip = Join-Path $Dist ("wb-workbench-pilot-" + $ver + ".zip")
$files = @(Get-ChildItem -LiteralPath $Src -Recurse -File | Sort-Object FullName)

# --- manifest (sha256sum-style, deterministic order) ----------------------
$man = @()
$man += "Global AI Workbench - pilot package manifest"
$man += "version   : " + $ver
$man += "doctrine  : " + $files.Count + " installed files"
$man += "runtime   : wb-runtime\ (separate component, NOT installed)"
# Get-Date here stamped wall-clock time into a file that ships inside the zip, so
# two builds on different days could never match and R17 ("rebuild is
# byte-identical") failed on the first run of every day: the check was right and
# the build was wrong. The zip entries already carry a fixed timestamp for the
# same reason (see $fixedTime below). The payload's own release notes record the
# date this release shipped, so use that and omit the line when it is absent --
# never guess, and never re-introduce the clock. Nothing parses this row: every
# manifest reader (wb.ps1, verify-pilot-repo, verify-release-v15) matches only
# sha256 lines, so an absent row costs no consumer anything.
$notesPath = Join-Path $Src 'RELEASE-NOTES.md'
$shipped = ''
if (Test-Path -LiteralPath $notesPath) {
  $shipped = [regex]::Match([IO.File]::ReadAllText($notesPath), 'Shipped\s+(\d{4}-\d{2}-\d{2})').Groups[1].Value
}
if ($shipped) { $man += "packaged  : " + $shipped }
$man += "platform  : Windows (pilot decision D-01: Windows-first)"
$man += "signed    : no. The checksum proves the file is unchanged, not that it"
$man += "            is authentically from the publisher."
$man += ""
$man += "SHA256                                                            PATH"
foreach ($f in $files) {
  $h = (Get-FileHash -Algorithm SHA256 -LiteralPath $f.FullName).Hash.ToLowerInvariant()
  $rel = $f.FullName.Substring($Src.Length + 1).Replace('\', '/')
  $man += ("$h  doctrine/" + $rel)
}
$runtimeSrc = Join-Path $Lab 'wb-runtime'
foreach ($f in (Get-ChildItem -LiteralPath $runtimeSrc -Recurse -File | Sort-Object FullName)) {
  $h = (Get-FileHash -Algorithm SHA256 -LiteralPath $f.FullName).Hash.ToLowerInvariant()
  $rel = $f.FullName.Substring($runtimeSrc.Length + 1).Replace('\', '/')
  $man += ("$h  wb-runtime/" + $rel)
}
$manPath = Join-Path $Dist 'PACKAGE-MANIFEST.txt'
[IO.File]::WriteAllLines($manPath, $man, (New-Object System.Text.UTF8Encoding($false)))

# --- stage: doctrine/ + wb-runtime/ + manifest ---------------------------
$stage = Join-Path $Dist '_stage'
New-Item -ItemType Directory -Path (Join-Path $stage 'doctrine') -Force | Out-Null
Copy-Item -Path (Join-Path $Src '*') -Destination (Join-Path $stage 'doctrine') -Recurse -Force
$staged = @(Get-ChildItem -LiteralPath (Join-Path $stage 'doctrine') -Recurse -File).Count
if ($staged -ne $files.Count) { throw "stage incomplete: $staged of $($files.Count)" }
Copy-Item -LiteralPath $runtimeSrc -Destination (Join-Path $stage 'wb-runtime') -Recurse -Force
$runtimeCount = @(Get-ChildItem -LiteralPath (Join-Path $stage 'wb-runtime') -Recurse -File).Count
Copy-Item -LiteralPath $manPath -Destination (Join-Path $stage 'PACKAGE-MANIFEST.txt') -Force

# Deterministic archive: entries are written in sorted order with a FIXED
# timestamp. ZipFile.CreateFromDirectory embeds each file's mtime, so two
# builds of identical content produced different checksums - the release was
# not reproducible (found 2026-10-01 while proving the release rule).
Add-Type -AssemblyName System.IO.Compression.FileSystem | Out-Null
Add-Type -AssemblyName System.IO.Compression | Out-Null
$fixedTime = New-Object System.DateTimeOffset 2026, 1, 1, 0, 0, 0, ([TimeSpan]::Zero)
$fs = [IO.File]::Open($zip, [IO.FileMode]::Create)
try {
  $za = New-Object System.IO.Compression.ZipArchive($fs, [System.IO.Compression.ZipArchiveMode]::Create)
  try {
    foreach ($f in (Get-ChildItem -LiteralPath $stage -Recurse -File | Sort-Object FullName)) {
      $rel = $f.FullName.Substring($stage.Length + 1).Replace('\', '/')
      $entry = $za.CreateEntry($rel, [System.IO.Compression.CompressionLevel]::Optimal)
      $entry.LastWriteTime = $fixedTime
      $es = $entry.Open()
      try {
        $bytes = [IO.File]::ReadAllBytes($f.FullName)
        $es.Write($bytes, 0, $bytes.Length)
      } finally { $es.Dispose() }
    }
  } finally { $za.Dispose() }
} finally { $fs.Dispose() }

$zh = (Get-FileHash -Algorithm SHA256 -LiteralPath $zip).Hash.ToLowerInvariant()
$shaPath = $zip + '.sha256'
[IO.File]::WriteAllText($shaPath, ($zh + "  " + (Split-Path -Leaf $zip) + "`r`n"), (New-Object System.Text.UTF8Encoding($false)))
Write-Host ("PACKAGED: " + (Split-Path -Leaf $zip))
Write-Host ("  doctrine files : " + $files.Count)
Write-Host ("  runtime files  : " + $runtimeCount)
Write-Host ("  total entries  : " + ($files.Count + $runtimeCount + 1))
Write-Host ("  bytes          : " + (Get-Item $zip).Length)
Write-Host ("  zip sha256     : " + $zh)