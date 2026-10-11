# package-pilot.ps1 - build a distributable pilot archive with a checksum.
# LAB-ONLY. Produces a single zip the pilot can verify BEFORE unpacking:
#   wb-doctrine-pilot-<version>.zip
#   wb-doctrine-pilot-<version>.zip.sha256   (checksum in sha256sum format)
#   PACKAGE-MANIFEST.txt                    (what is inside + per-file hashes)
# Security posture: no opencode.jsonc (developer-owned permission model, N1),
# no secrets, no node_modules. Verification is local and offline.
$ErrorActionPreference = "Stop"
$Lab = 'C:\laragon\www\ai-workbench-lab\real-product-lifecycle'
$Src = Join-Path $Lab 'payload-v1.1.0'
$Dist = Join-Path $Lab 'dist'
if (-not (Test-Path -LiteralPath $Src)) { throw "payload-v1.1.0 missing; run build-payload.ps1 first" }
if (Test-Path -LiteralPath $Dist) { Remove-Item -LiteralPath $Dist -Recurse -Force }
New-Item -ItemType Directory -Path $Dist -Force | Out-Null

$ver = (Get-Content -LiteralPath (Join-Path $Src 'version.txt') -First 1).Trim()
$zip = Join-Path $Dist ("wb-doctrine-pilot-" + $ver + ".zip")

# Deterministic file order in the manifest.
$files = @(Get-ChildItem -LiteralPath $Src -Recurse -File | Sort-Object FullName)
if ($files.Count -eq 0) { throw "empty payload" }

$man = @()
$man += "wb-doctrine pilot package manifest"
$man += "version   : " + $ver
$man += "files     : " + $files.Count + " (installed doctrine)"
$man += "runtime   : wb-runtime\ (separate component, NOT installed)"
$man += "packaged  : " + (Get-Date -Format "yyyy-MM-dd")
$man += "scope     : doctrine payload (AGENTS.md, agents, skills, registries)"
$man += "excluded  : opencode.jsonc (permission model is developer-owned, N1)"
$man += "platform  : Windows (pilot decision D-01: Windows-first)"
$man += ""
$man += "SHA256                                                            PATH"
foreach ($f in $files) {
  $h = (Get-FileHash -Algorithm SHA256 -LiteralPath $f.FullName).Hash.ToLowerInvariant()
  $rel = $f.FullName.Substring($Src.Length + 1).Replace('\', '/')
  $man += ("$h  doctrine/" + $rel)
}
# The shipped runtime is hashed too, so the pilot can verify what they will run.
$runtimeSrc = Join-Path $Lab 'wb-runtime'
foreach ($f in (Get-ChildItem -LiteralPath $runtimeSrc -Recurse -File | Sort-Object FullName)) {
  $h = (Get-FileHash -Algorithm SHA256 -LiteralPath $f.FullName).Hash.ToLowerInvariant()
  $rel = $f.FullName.Substring($runtimeSrc.Length + 1).Replace('\', '/')
  $man += ("$h  wb-runtime/" + $rel)
}
$manPath = Join-Path $Dist 'PACKAGE-MANIFEST.txt'
[IO.File]::WriteAllLines($manPath, $man, (New-Object System.Text.UTF8Encoding($false)))

# Zip a two-part package: doctrine/ is what gets installed, wb-runtime/ is the
# separate product component the pilot runs. They must not share one folder:
# the installer refuses executable content by design, so installing "everything"
# would be refused.
$stage = Join-Path $Dist '_stage'
New-Item -ItemType Directory -Path $stage -Force | Out-Null
$docStage = Join-Path $stage 'doctrine'
New-Item -ItemType Directory -Path $docStage -Force | Out-Null
# NOTE: -Path (not -LiteralPath) so the wildcard expands; -LiteralPath treats
# '*' as a literal filename and copies nothing.
Copy-Item -Path (Join-Path $Src '*') -Destination $docStage -Recurse -Force
$staged = @(Get-ChildItem -LiteralPath $docStage -Recurse -File).Count
if ($staged -ne $files.Count) { throw "stage incomplete: $staged of $($files.Count) payload files" }
$runtime = Join-Path $Lab 'wb-runtime'
if (-not (Test-Path -LiteralPath $runtime)) { throw "wb-runtime missing; run build-payload.ps1 first" }
# NOTE: copy the DIRECTORY, not its contents. `-Path "$runtime\*" -Recurse`
# flattens the `core\` level, so the shipped wb falls back to its LAB path and
# silently runs against the build machine (caught by verifier P11, 2026-10-01).
Copy-Item -LiteralPath $runtime -Destination (Join-Path $stage 'wb-runtime') -Recurse -Force
$runtimeCount = @(Get-ChildItem -LiteralPath (Join-Path $stage 'wb-runtime') -Recurse -File).Count
Write-Host ("  runtime      : " + $runtimeCount + " files (separate component)")
Copy-Item -LiteralPath $manPath -Destination (Join-Path $stage 'PACKAGE-MANIFEST.txt') -Force
Add-Type -AssemblyName System.IO.Compression.FileSystem
[IO.Compression.ZipFile]::CreateFromDirectory($stage, $zip, [IO.Compression.CompressionLevel]::Optimal, $false)
Remove-Item -LiteralPath $stage -Recurse -Force

$zh = (Get-FileHash -Algorithm SHA256 -LiteralPath $zip).Hash.ToLowerInvariant()
$shaPath = $zip + '.sha256'
# sha256sum-compatible: "<hash>  <filename>"
[IO.File]::WriteAllText($shaPath, ($zh + "  " + (Split-Path -Leaf $zip) + "`r`n"), (New-Object System.Text.UTF8Encoding($false)))
$zs = (Get-Item -LiteralPath $zip).Length
Write-Host ("PACKAGED: " + (Split-Path -Leaf $zip))
Write-Host ("  files        : " + $files.Count)
Write-Host ("  bytes        : " + $zs)
Write-Host ("  zip sha256   : " + $zh)
Write-Host ("  checksum file: " + (Split-Path -Leaf $shaPath))
Write-Output ("  manifest     : PACKAGE-MANIFEST.txt")