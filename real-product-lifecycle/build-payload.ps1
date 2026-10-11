# build-payload.ps1 - build a REAL workbench payload in LAB (LAB-ONLY).
# Copies the live global workbench artifacts (read-only source) into a
# distributable payload directory. Excludes node_modules, package locks, and
# opencode.jsonc (permission model is developer-owned per N1).
$ErrorActionPreference = "Stop"
$G = 'C:\Users\DELLLATITUDE 5300\.config\opencode'
$Out = 'C:\laragon\www\ai-workbench-lab\real-product-lifecycle'
function New-Payload([string]$name, [string]$version, [bool]$rebuild = $true) {
  $d = Join-Path $Out $name
  if ((Test-Path -LiteralPath $d) -and -not $rebuild) {
    Write-Host ("$name version=$version FROZEN (fixture, not rebuilt)")
    return $d
  }
  if (Test-Path -LiteralPath $d) { Remove-Item -LiteralPath $d -Recurse -Force }
  New-Item -ItemType Directory -Path $d -Force | Out-Null
  foreach ($sub in @("agents", "skills")) {
    $sd = Join-Path $G $sub
    $dd = Join-Path $d $sub
    New-Item -ItemType Directory -Path $dd -Force | Out-Null
    if ($sub -eq "agents") {
      foreach ($f in (Get-ChildItem -LiteralPath $sd -File -Filter "*.md")) {
        Copy-Item -LiteralPath $f.FullName -Destination $dd -Force
      }
    } else {
      foreach ($sk in (Get-ChildItem -LiteralPath $sd -Directory)) {
        $kd = Join-Path $dd $sk.Name
        New-Item -ItemType Directory -Path $kd -Force | Out-Null
        # Ship every file a skill needs, not just SKILL.md. design-engine gained
        # companions (DESIGN.md, SOUL.md, VISUAL-QA.md, DESIGN-SYNTHESIS.md) and
        # SKILL.md points at them, so copying only SKILL.md ships a broken
        # reference (found 2026-10-01 during the v1.2.0 release audit).
        foreach ($f in (Get-ChildItem -LiteralPath $sk.FullName -File)) {
          Copy-Item -LiteralPath $f.FullName -Destination (Join-Path $kd $f.Name) -Force
        }
        # Preserve any nested skill structure rather than flattening it.
        foreach ($sub in (Get-ChildItem -LiteralPath $sk.FullName -Directory)) {
          $dstSub = Join-Path $kd $sub.Name
          New-Item -ItemType Directory -Path $dstSub -Force | Out-Null
          foreach ($f in (Get-ChildItem -LiteralPath $sub.FullName -Recurse -File)) {
            $rel = $f.FullName.Substring($sub.FullName.Length + 1)
            $dstFile = Join-Path $dstSub $rel
            # $dstDir, not $dd: $dd is the OUTER skills destination and was being
            # overwritten here, so after the first skill with a subdirectory every
            # remaining skill was created nested inside that subdirectory. Found
            # 2026-10-04 building v1.6.0 -- antislop/references was the first
            # subdirectory in the tree, and it swallowed 15 of the 18 skills.
            $dstDir = [IO.Path]::GetDirectoryName($dstFile)
            if ($dstDir -and -not (Test-Path -LiteralPath $dstDir)) { New-Item -ItemType Directory -Path $dstDir -Force | Out-Null }
            Copy-Item -LiteralPath $f.FullName -Destination $dstFile -Force
          }
        }
      }
    }
  }
  Copy-Item -LiteralPath (Join-Path $G "AGENTS.md") -Destination $d -Force
  Copy-Item -LiteralPath (Join-Path $G "capability-graph.json") -Destination $d -Force
  Copy-Item -LiteralPath (Join-Path $G "verification-map.json") -Destination $d -Force
  [IO.File]::WriteAllText((Join-Path $d "version.txt"), ($version + "`r`n"))
  $n = @(Get-ChildItem -LiteralPath $d -Recurse -File).Count
  Write-Host ("$name version=$version files=$n")
  return $d
}
function Export-ProductRuntime([string]$DestRoot) {
  # The product entry point (wb) ships as a SEPARATE component, never inside
  # the installed doctrine payload: the installer's extension allowlist
  # (.md/.json/.txt) deliberately refuses executable content, and widening it
  # would be a security-posture change. N1 keeps product mode separate anyway.
  $prod = Join-Path $DestRoot "wb-runtime"
  if (Test-Path -LiteralPath $prod) { Remove-Item -LiteralPath $prod -Recurse -Force }
  New-Item -ItemType Directory -Path $prod -Force | Out-Null
  Copy-Item -LiteralPath 'C:\laragon\www\ai-workbench-lab\human-product-decisions\product-track\wb.ps1' -Destination (Join-Path $prod "wb.ps1") -Force
  $core = Join-Path $prod "core"
  New-Item -ItemType Directory -Path (Join-Path $core "src") -Force | Out-Null
  New-Item -ItemType Directory -Path (Join-Path $core "fixtures\mock-source") -Force | Out-Null
  foreach ($f in (Get-ChildItem -LiteralPath 'C:\laragon\www\ai-workbench-lab\productization-core\src' -File -Filter '*.ps1')) {
    Copy-Item -LiteralPath $f.FullName -Destination (Join-Path $core "src") -Force
  }
  $mockRoot = 'C:\laragon\www\ai-workbench-lab\productization-core\fixtures\mock-source'
  foreach ($f in (Get-ChildItem -LiteralPath $mockRoot -Recurse -File)) {
    $rel = $f.FullName.Substring($mockRoot.Length + 1)
    $dst = Join-Path (Join-Path $core "fixtures\mock-source") $rel
    $dd = [IO.Path]::GetDirectoryName($dst)
    if ($dd -and -not (Test-Path -LiteralPath $dd)) { New-Item -ItemType Directory -Path $dd -Force | Out-Null }
    Copy-Item -LiteralPath $f.FullName -Destination $dst -Force
  }
  $n = @(Get-ChildItem -LiteralPath $prod -Recurse -File).Count
  Write-Host ("product runtime exported (separate component): $n files")
  return $prod
}
# v1.0.0 stays a FROZEN fixture: it must keep pre-promotion content so the
# update/rollback proof is a real content change, not a rebuilt no-op.
$p1 = New-Payload "payload-v1.0.0" "1.0.0" $false
# v1.1.0 is the SHIPPED IMMUTABLE pilot payload. It is NEVER rebuilt from the
# current global: v1.1.0 was published from a pre-V3 baseline (orchestrator
# 0BFA9C88, no design-engine companions), so rebuilding it would silently mix
# doctrine and break release immutability. It is frozen on disk and only
# verified. Its tag is never repointed.
$publishedV11 = 'C:\laragon\www\ai-workbench-lab\pilot-distribution\staging\wb-doctrine-pilot\doctrine'
if (Test-Path -LiteralPath $publishedV11) {
  $p2 = Join-Path $Out 'payload-v1.1.0'
  if (Test-Path -LiteralPath $p2) { Remove-Item -LiteralPath $p2 -Recurse -Force }
  New-Item -ItemType Directory -Path $p2 -Force | Out-Null
  Copy-Item -Path (Join-Path $publishedV11 '*') -Destination $p2 -Recurse -Force
  Write-Host ("payload-v1.1.0 RESTORED from the published immutable source")
} else {
  Write-Host "payload-v1.1.0 kept as the frozen on-disk immutable artifact"
  $p2 = Join-Path $Out 'payload-v1.1.0'
  if (-not (Test-Path -LiteralPath $p2)) { throw "payload-v1.1.0 is missing and cannot be restored" }
}
Export-ProductRuntime -DestRoot $Out | Out-Null

# v1.2.0 shipped to the pilot with a checksum they already hold. Its install
# verb required -Source and -Target and wrote to a scratch folder, so it is
# kept as a FROZEN published artifact, exactly like v1.1.0.
$publishedV12 = 'C:\laragon\www\ai-workbench-lab\pilot-distribution\frozen-payload-v1.2.0'
if (Test-Path -LiteralPath $publishedV12) {
  $p12 = Join-Path $Out 'payload-v1.2.0'
  if (Test-Path -LiteralPath $p12) { Remove-Item -LiteralPath $p12 -Recurse -Force }
  New-Item -ItemType Directory -Path $p12 -Force | Out-Null
  Copy-Item -Path (Join-Path $publishedV12 '*') -Destination $p12 -Recurse -Force
  Write-Host "payload-v1.2.0 RESTORED from the frozen published snapshot"
} else {
  Write-Host "payload-v1.2.0 kept as the frozen on-disk published artifact"
  $p12 = Join-Path $Out 'payload-v1.2.0'
  if (-not (Test-Path -LiteralPath $p12)) { throw "payload-v1.2.0 is missing and cannot be restored" }
}

# v1.3.0 is the NEW release built from the CURRENT global baseline plus the
# one-command install. It changes install behaviour materially: the default
# target is now the opencode config folder (with per-file backup and an
# explicit list of what was replaced) instead of a scratch directory.
$publishedV13 = 'C:\laragon\www\ai-workbench-lab\pilot-distribution\frozen-payload-v1.3.0'
if (Test-Path -LiteralPath $publishedV13) {
  $p13 = Join-Path $Out 'payload-v1.3.0'
  if (Test-Path -LiteralPath $p13) { Remove-Item -LiteralPath $p13 -Recurse -Force }
  New-Item -ItemType Directory -Path $p13 -Force | Out-Null
  Copy-Item -Path (Join-Path $publishedV13 '*') -Destination $p13 -Recurse -Force
  Write-Host "payload-v1.3.0 RESTORED from the frozen published snapshot"
} else {
  Write-Host "payload-v1.3.0 kept as the frozen on-disk published artifact"
  $p13 = Join-Path $Out 'payload-v1.3.0'
  if (-not (Test-Path -LiteralPath $p13)) { throw "payload-v1.3.0 is missing and cannot be restored" }
}

# v1.4.0 shipped to the pilot on 2026-10-01 with the truthfulness layer. It is now
# FROZEN like v1.1.0/v1.2.0/v1.3.0: rebuilding it from the current global would
# silently rewrite what the pilot already holds, because the global moved on
# (floor compressed 812->803, then G1-G3 promoted, 803->826) after v1.4.0 was
# packaged. Frozen 2026-10-02 and proven byte-identical to the published zip
# (28 doctrine entries, 0 differences) before being used as the restore source.
$frozenV14 = 'C:\laragon\www\ai-workbench-lab\pilot-distribution\frozen-payload-v1.4.0'
if (Test-Path -LiteralPath $frozenV14) {
  $p14 = Join-Path $Out 'payload-v1.4.0'
  if (Test-Path -LiteralPath $p14) { Remove-Item -LiteralPath $p14 -Recurse -Force }
  New-Item -ItemType Directory -Path $p14 -Force | Out-Null
  Copy-Item -Path (Join-Path $frozenV14 '*') -Destination $p14 -Recurse -Force
  Write-Host "payload-v1.4.0 RESTORED from the frozen published snapshot"
} else {
  Write-Host "payload-v1.4.0 kept as the frozen on-disk published artifact"
  $p14 = Join-Path $Out 'payload-v1.4.0'
  if (-not (Test-Path -LiteralPath $p14)) { throw "payload-v1.4.0 is missing and cannot be restored" }
}

# v1.5.0 is FROZEN: it shipped to the pilot, so it is no longer rebuilt from
# the current global. Rebuilding it was the default until 2026-10-04, when the
# capability registry gained the six antislop* skill entries and per-entry
# lastObserved dates -- a silent rebuild would have rewritten what the pilot
# already holds, and this lab is not a git repo, so that would be unrecoverable.
# Frozen in place rather than snapshotted: the payload directory is the artifact.
$p15 = Join-Path $Out 'payload-v1.5.0'
if (-not (Test-Path -LiteralPath $p15)) { throw "payload-v1.5.0 is missing and cannot be rebuilt (frozen artifact)" }
Write-Host "payload-v1.5.0 kept as the frozen on-disk artifact (not rebuilt)"

# v1.6.0 is the NEW release: the current global baseline including the six
# antislop* skill directories that were missing from the shipped payload, and
# the capability registry with a real lastObserved on every AVAILABLE entry.
$p16 = New-Payload "payload-v1.6.0" "1.6.0" $true

# Release notes are GENERATED, never hand-placed: a rebuild wipes the payload
# directory, so a hand-written note would silently vanish from the release.
$note16Path = 'C:\laragon\www\ai-workbench-lab\release-next\RELEASE-NOTES-source-v1.6.0.md'
if (-not (Test-Path -LiteralPath $note16Path)) { throw "release notes source missing: $note16Path" }
Copy-Item -LiteralPath $note16Path -Destination (Join-Path $p16 "RELEASE-NOTES.md") -Force

Write-Host ("v1.1.0 files=" + @(Get-ChildItem $p2 -Recurse -File).Count + "  v1.2.0 files=" + @(Get-ChildItem $p12 -Recurse -File).Count + "  v1.3.0 files=" + @(Get-ChildItem $p13 -Recurse -File).Count + "  v1.4.0 files=" + @(Get-ChildItem $p14 -Recurse -File).Count + "  v1.5.0 files=" + @(Get-ChildItem $p15 -Recurse -File).Count + "  v1.6.0 files=" + @(Get-ChildItem $p16 -Recurse -File).Count)

# Guard A: the new release must carry the CURRENT promoted orchestrator, and
# the floor rules it promotes.
$gOrch = (Get-FileHash -Algorithm SHA256 -LiteralPath (Join-Path $G "agents\orchestrator.md")).Hash
$p16Orch = (Get-FileHash -Algorithm SHA256 -LiteralPath (Join-Path $p16 "agents\orchestrator.md")).Hash
Write-Host ("orchestrator global  =$gOrch")
Write-Host ("orchestrator v1.6.0 =$p16Orch")
if ($gOrch -ne $p16Orch) { throw "v1.6.0 does not carry the current promoted orchestrator" }

# Guard A2 (new in v1.5.0): the release must actually carry the promoted floor
# rules. v1.4.0 shipped a red bloat guard and nothing in the build checked the
# floor's CONTENT, only its orchestrator hash -- the release-gate hole R1.
$gFloor = Get-Content -LiteralPath (Join-Path $G "AGENTS.md") -Raw
$p16Floor = Get-Content -LiteralPath (Join-Path $p16 "AGENTS.md") -Raw
foreach ($rule in @(
  @('Observe after act', 'G1 observe-after-act'),
  @('Outcome status',    'G2 outcome status'),
  @('Scope governor',    'G3 scope governor'),
  @('Claim states',      'truth claim ladder'),
  @('claim, not a source','stale-context rule'))) {
  if ($p16Floor -notmatch [regex]::Escape($rule[0])) { throw "v1.6.0 payload is missing $($rule[1])" }
  if ($gFloor     -notmatch [regex]::Escape($rule[0])) { throw "global is missing $($rule[1])" }
}
Write-Output "FLOOR-CONTENT-GUARD OK: G1/G2/G3 + truth ladder shipped in v1.6.0"

# Guard A3 (new in v1.5.0): the corrected capability registry must ship, or the
# pilot would inherit the false UNAVAILABLE entry for blender.
$gCap = Get-Content -LiteralPath (Join-Path $G "capability-graph.json") -Raw
$p16Cap = Get-Content -LiteralPath (Join-Path $p16 "capability-graph.json") -Raw
if ($gCap -ne $p16Cap) { throw "v1.6.0 capability-graph.json differs from the current global" }
if ($p16Cap -match '"name":\s*"blender",\s*"category":\s*"3D",\s*"availability":\s*"UNAVAILABLE"') {
  throw "v1.6.0 would ship the false UNAVAILABLE blender entry"
}
Write-Output "CAPABILITY-GUARD OK: corrected registry shipped"

# Guard B: the new release must carry every design-engine companion. SKILL.md
# points at these, so shipping without them ships a broken reference.
foreach ($comp in @('DESIGN.md','SOUL.md','VISUAL-QA.md','DESIGN-SYNTHESIS.md')) {
  $srcComp = Join-Path $G "skills\design-engine\$comp"
  $dstComp = Join-Path $p16 "skills\design-engine\$comp"
  if (-not (Test-Path -LiteralPath $srcComp)) { throw "global is missing design-engine/$comp" }
  if (-not (Test-Path -LiteralPath $dstComp)) { throw "v1.6.0 payload is missing design-engine/$comp" }
  $a = (Get-FileHash -Algorithm SHA256 -LiteralPath $srcComp).Hash
  $b = (Get-FileHash -Algorithm SHA256 -LiteralPath $dstComp).Hash
  if ($a -ne $b) { throw "v1.6.0 design-engine/$comp differs from the current global" }
}
Write-Output "COMPANION-GUARD OK: design-engine companions shipped and byte-identical"

# Guard C: v1.0.0 must stay frozen so the update/rollback proof stays a real
# content change rather than a rebuilt no-op.
$p10Orch = (Get-FileHash -Algorithm SHA256 -LiteralPath (Join-Path $p1 "agents\orchestrator.md")).Hash
Write-Host ("orchestrator v1.0.0 =$p10Orch")
if ($gOrch -eq $p10Orch) { throw "v1.0.0 must stay frozen/pre-promotion so update is a real change" }

Write-Output "PAYLOAD-GUARD OK: new release current, historical fixture frozen"

# hostile payload for security probes (kept out of the good payloads)
$evil = Join-Path $Out "payload-evil"
New-Item -ItemType Directory -Path $evil -Force | Out-Null
[IO.File]::WriteAllText((Join-Path $evil "version.txt"), "1.0.0")
[IO.File]::WriteAllText((Join-Path $evil "ok.md"), "fine")
[IO.File]::WriteAllText((Join-Path $evil "payload.exe"), "should be refused by allowlist")
$sub = Join-Path $evil "nested"
New-Item -ItemType Directory -Path $sub -Force | Out-Null
[IO.File]::WriteAllText((Join-Path $sub "note.md"), "nested is allowed")
Write-Output "payload-evil ready"