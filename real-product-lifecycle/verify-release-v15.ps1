# verify-release-v15.ps1 - clean-clone + real install from the v1.5.0 payload (+ v1.5.0 additions).
# Uses ONLY the package. Fails closed on any build-machine path.
$ErrorActionPreference = "Stop"
$Lab = 'C:\laragon\www\ai-workbench-lab\real-product-lifecycle'
$Dist = Join-Path $Lab 'dist-v1.5.0'
$Ev = Join-Path $Lab 'release-v15-evidence.txt'
$total = 0; $pass = 0; $fail = 0; $log = @()
function Check($n, $c, $d) {
  $script:total++
  if ($c) { $script:pass++; $script:log += "PASS $n" } else { $script:fail++; $script:log += "FAIL $n :: $d" }
}
# Baseline the developer global BEFORE any lifecycle step runs. Compared at R13.
# Taken here, not next to the R13 assertion: a snapshot captured immediately
# before the comparison proves nothing.
$devAgents = Join-Path $HOME '.config\opencode\AGENTS.md'
$devCfg = Join-Path $HOME '.config\opencode\opencode.jsonc'
$devAgentsBefore = (Get-FileHash -Algorithm SHA256 $devAgents).Hash
$devCfgBefore = (Get-FileHash -Algorithm SHA256 $devCfg).Hash
$zip = Get-ChildItem -LiteralPath $Dist -Filter '*.zip' -File | Select-Object -First 1
if (-not $zip) { throw "no package built" }

# R1. checksum BEFORE unpacking
$shaFile = $zip.FullName + '.sha256'
$declared = ((Get-Content -LiteralPath $shaFile -Raw).Trim() -split '\s+')[0].ToLowerInvariant()
$actual = (Get-FileHash -Algorithm SHA256 -LiteralPath $zip.FullName).Hash.ToLowerInvariant()
Check "R1 checksum declared == actual" ($declared -eq $actual) ("declared=$declared actual=$actual")
Check "R1 sha256sum-compatible format" ((Get-Content -LiteralPath $shaFile -Raw) -match '^[0-9a-f]{64}  \S+\s*$') ""

# R2. extract as a consumer would
Add-Type -AssemblyName System.IO.Compression.FileSystem
$root = Join-Path $env:TEMP ("rel15-" + (Get-Date -Format "yyyyMMddHHmmss"))
[IO.Compression.ZipFile]::ExtractToDirectory($zip.FullName, $root)
$entries = @([IO.Compression.ZipFile]::OpenRead($zip.FullName)).Entries.Count
Check "R2 extracted to a clean dir" (Test-Path -LiteralPath $root) ""
$ver = ([IO.File]::ReadAllText((Join-Path $root 'doctrine\version.txt'))).Trim()
Check "R2 version is 1.5.0" ($ver -eq '1.5.0') $ver

# R3. FAIL CLOSED on any build-machine absolute path in shipped code
$leaks = @()
foreach ($f in (Get-ChildItem -LiteralPath $root -Recurse -File)) {
  if ($f.Extension -notin @('.md','.json','.ps1','.txt','.jsonc')) { continue }
  $txt = [IO.File]::ReadAllText($f.FullName)
  foreach ($m in [regex]::Matches($txt, '(?i)[A-Z]:\\[^\s"''`)]*')) {
    if ($m.Value -match '(?i)laragon|Users\\|\\Users\\|ai-workbench-lab|tmp\\') {
      $rel = $f.FullName.Substring($root.Length + 1)
      $leaks += ($rel + ' -> ' + $m.Value)
    }
  }
}
Check "R3 no build-machine absolute path in any shipped file" ($leaks.Count -eq 0) (($leaks | Select-Object -First 6) -join ' | ')

# R4. every manifest hash verifies from the extracted package alone
$bad = @(); $checked = 0
foreach ($line in (Get-Content -LiteralPath (Join-Path $root 'PACKAGE-MANIFEST.txt'))) {
  if ($line -match '^([0-9a-f]{64})  (.+)$') {
    $hh = $Matches[1]; $rel2 = $Matches[2].Replace('/', '\'); $p = Join-Path $root $rel2
    if (-not (Test-Path -LiteralPath $p)) { $bad += "missing $rel2" }
    else { $checked++; if ((Get-FileHash -Algorithm SHA256 -LiteralPath $p).Hash.ToLowerInvariant() -ne $hh) { $bad += "hash $rel2" } }
  }
}
Check "R4 all manifest hashes verify from the package" ($bad.Count -eq 0 -and $checked -ge 38) ("checked=$checked bad=" + ($bad -join ', '))

# R5. the release carries the V3 design/soul baseline
foreach ($f in @('skills\design-engine\SKILL.md','skills\design-engine\DESIGN.md','skills\design-engine\SOUL.md','skills\design-engine\VISUAL-QA.md','skills\design-engine\DESIGN-SYNTHESIS.md','skills\anti-slop\SKILL.md')) {
  Check "R5 ships $f" (Test-Path -LiteralPath (Join-Path $root "doctrine\$f")) ""
}
$soul = [IO.File]::ReadAllText((Join-Path $root 'doctrine\skills\design-engine\SOUL.md'))
Check "R5 SOUL carries the output-integrity guard" ($soul -match '(?i)Output integrity') ""
Check "R5 SOUL carries the question budget" ($soul -match '(?i)question budget') ""
Check "R5 SOUL carries the recommendation shape" ($soul -match '(?i)RECOMMENDATION') ""
$des = [IO.File]::ReadAllText((Join-Path $root 'doctrine\skills\design-engine\DESIGN.md'))
Check "R5 DESIGN.md carries tokens + negative constraints" (($des -match '(?i)colors:') -and ($des -match "(?i)Do's and Don'ts")) ""
$orc = [IO.File]::ReadAllText((Join-Path $root 'doctrine\agents\orchestrator.md'))
Check "R5 orchestrator carries decision routing by class" ($orc -match 'Route by decision class') ""
Check "R5 orchestrator carries the voice section" ($orc -match 'Voice and character') ""
$slop = [IO.File]::ReadAllText((Join-Path $root 'doctrine\skills\anti-slop\SKILL.md'))
Check "R5 anti-slop is a filter with a mandatory replacement" (($slop -match '(?i)Filter, not direction') -and ($slop -match '(?i)mandatorily')) ""

# R6. no permission config, secrets, harness, or dev noise shipped
$bad2 = @(Get-ChildItem -LiteralPath $root -Recurse -File | Where-Object {
  $_.Name -match '(?i)opencode\.jsonc|^\.env|\.pem$|\.key$|credentials|package-lock|\.log$|^verify|snap-|evidence|\.err\.txt' -or
  $_.FullName -match '(?i)node_modules|__pycache__' })
Check "R6 no permission config, secrets, locks, harness or evidence shipped" ($bad2.Count -eq 0) (@($bad2 | ForEach-Object { $_.Name }) -join ', ')

# R7. the runtime refuses to run without its shipped core (no LAB fallback)
$iso = Join-Path $root '_iso'
New-Item -ItemType Directory -Path (Join-Path $iso 'wb-runtime') -Force | Out-Null
Copy-Item -LiteralPath (Join-Path $root 'wb-runtime\wb.ps1') -Destination (Join-Path $iso 'wb-runtime\wb.ps1') -Force
$outIso = & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $iso 'wb-runtime\wb.ps1') diagnose -Target $root -WorkRoot $root -Source (Join-Path $root 'doctrine') 2>&1 | Out-String
Check "R7 runtime blocks without its core folder" (($outIso -match 'BLOCKED') -and ($outIso -notmatch '(?i)laragon|ai-workbench-lab')) (($outIso.Trim() -replace '\s+', ' '))

# R8. real install from the package into a disposable target
$Wb = Join-Path $root 'wb-runtime\wb.ps1'
$Doc = Join-Path $root 'doctrine'
$work = Join-Path $env:TEMP ("rel12wr-" + (Get-Date -Format "yyyyMMddHHmmss"))
New-Item -ItemType Directory -Path $work -Force | Out-Null
$tgt = Join-Path $work 'wb'
$log += ("PRE-INSTALL Doc=[" + $Doc + "] len=" + $Doc.Length + " exists=" + (Test-Path -LiteralPath $Doc))
$log += ("PRE-INSTALL Doc children=" + ((Get-ChildItem -LiteralPath $Doc | ForEach-Object { $_.Name }) -join ','))
$outIns = & powershell -NoProfile -ExecutionPolicy Bypass -File $Wb install -Source $Doc -Target $tgt -WorkRoot $work 2>&1 | Out-String
$log += ("POST-INSTALL Doc=[" + $Doc + "] len=" + $Doc.Length)
Check "R8 install from the package" ($outIns -match 'INSTALL: INSTALLED') (($outIns.Trim() -replace '\s+', ' '))
$log += ("R8 workroot=" + $work)
$log += ("R8 source  =" + $Doc)
$log += ("R8 source file count=" + @(Get-ChildItem -LiteralPath $Doc -Recurse -File).Count)
$log += ("R8 source has doctrine subdir=" + (Test-Path -LiteralPath (Join-Path $Doc 'doctrine')))
$log += ("R8 target=" + $tgt)
$log += ("R8 target exists=" + (Test-Path -LiteralPath $tgt))
$log += ("R8 target file count=" + @(Get-ChildItem -LiteralPath $tgt -Recurse -File -ErrorAction SilentlyContinue).Count)
$outD = & powershell -NoProfile -ExecutionPolicy Bypass -File $Wb diagnose -Target $tgt -WorkRoot $work -Source $Doc 2>&1 | Out-String
Check "R8 diagnose HEALTHY" ($outD -match 'STATUS: HEALTHY') (($outD.Trim() -replace '\s+', ' '))
Check "R8 diagnose is plain and result-first" (($outD -match 'What you need to do') -and ($outD -notmatch 'chain\.json|sha256')) ""
$outDd = & powershell -NoProfile -ExecutionPolicy Bypass -File $Wb diagnose -Target $tgt -WorkRoot $work -Source $Doc -Detail 2>&1 | Out-String
Check "R8 detail adds the technical layer" ($outDd -match 'AUTHORITY MAP') ""

# R9. the installed tree carries the V3 baseline
if (-not (Test-Path -LiteralPath (Join-Path $tgt 'agents\orchestrator.md'))) {
  Check "R9 installed tree exists" $false ("missing under " + $tgt)
  $log | ForEach-Object { Write-Output $_ }
  Write-Output ("TOTAL: $total PASSED: $pass FAILED: " + ($fail + 1))
  [IO.File]::WriteAllLines($Ev, $log)
  exit 1
}
$orc2 = [IO.File]::ReadAllText((Join-Path $tgt 'agents\orchestrator.md'))
Check "R9 installed tree carries decision routing" ($orc2 -match 'Route by decision class') ""
Check "R9 installed tree ships design-engine companions" (Test-Path -LiteralPath (Join-Path $tgt 'skills\design-engine\DESIGN.md')) ""
Check "R9 installed tree ships SOUL" (Test-Path -LiteralPath (Join-Path $tgt 'skills\design-engine\SOUL.md')) ""

# R10. repair authority: safe restored, risky refused
$v = Join-Path $tgt 'agents\general.md'
[IO.File]::WriteAllText($v, 'damaged by release verification')
$outR = & powershell -NoProfile -ExecutionPolicy Bypass -File $Wb repair -Target $tgt -WorkRoot $work -Source $Doc 2>&1 | Out-String
Check "R10 safe repair restores a damaged file" ($outR -match 'REPAIR: REPAIRED') (($outR.Trim() -replace '\s+', ' '))
Check "R10 restored byte-identical to the package" ((Get-FileHash -Algorithm SHA256 $v).Hash -eq (Get-FileHash -Algorithm SHA256 (Join-Path $Doc 'agents\general.md')).Hash) ""
$extra = Join-Path $tgt 'user-file.md'
[IO.File]::WriteAllText($extra, 'mine')
$outX = & powershell -NoProfile -ExecutionPolicy Bypass -File $Wb diagnose -Target $tgt -WorkRoot $work -Source $Doc 2>&1 | Out-String
Check "R10 unknown file routed to a human decision" (($outX -match 'Need your decision') -and ($outX -match 'not your decision|will not delete|need your decision')) (($outX.Trim() -replace '\s+', ' '))
$outX2 = & powershell -NoProfile -ExecutionPolicy Bypass -File $Wb repair -Target $tgt -WorkRoot $work -Source $Doc 2>&1 | Out-String
Check "R10 repair refuses the risky class" (($outX2 -notmatch 'REPAIR: REPAIRED') -and ($outX2 -match 'extra file')) (($outX2.Trim() -replace '\s+', ' '))
Remove-Item -LiteralPath $extra -Force

# R11. snapshot + rollback integrity, fail closed on a broken chain
$outS = & powershell -NoProfile -ExecutionPolicy Bypass -File $Wb snapshot -Target $tgt -WorkRoot $work 2>&1 | Out-String
Check "R11 pilot can create a restore point" ($outS -match 'SNAPSHOT: created') (($outS.Trim() -replace '\s+', ' '))
$outNc = & powershell -NoProfile -ExecutionPolicy Bypass -File $Wb rollback -Target $tgt -WorkRoot $work 2>&1 | Out-String
Check "R11 rollback refuses without -Confirm" ($outNc -match 'BLOCKED') (($outNc.Trim() -replace '\s+', ' '))
$snaps = @(Get-ChildItem -LiteralPath (Join-Path $tgt 'snapshots') -Directory | Where-Object { $_.Name -notlike '_retired-*' -and $_.Name -notlike 'repair-backup*' -and $_.Name -notlike 'rolled-back-*' } | Sort-Object Name)
Check "R11 restore point chain.json present" (Test-Path -LiteralPath (Join-Path $snaps[0].FullName 'chain.json')) ""
$chain = [IO.File]::ReadAllText((Join-Path $snaps[0].FullName 'chain.json')) | ConvertFrom-Json
Check "R11 chain record has seq, prev, contentHash" (($chain.seq -and $chain.prev -and $chain.contentHash)) ""
$orig = [IO.File]::ReadAllBytes((Join-Path $snaps[0].FullName 'version.txt'))
[IO.File]::WriteAllText((Join-Path $snaps[0].FullName 'version.txt'), '9.9.9')
$outBr = & powershell -NoProfile -ExecutionPolicy Bypass -File $Wb rollback -Target $tgt -WorkRoot $work -Confirm 2>&1 | Out-String
Check "R11 rollback fails closed on a broken chain" (($outBr -match 'ROLLBACK: REFUSED') -and ($outBr -match 'chain broken')) (($outBr.Trim() -replace '\s+', ' '))
$outBrD = & powershell -NoProfile -ExecutionPolicy Bypass -File $Wb diagnose -Target $tgt -WorkRoot $work -Source $Doc 2>&1 | Out-String
Check "R11 chain break reported BROKEN to a human" (($outBrD -match 'STATUS: BROKEN') -and ($outBrD -match '(?i)needs your decision')) (($outBrD.Trim() -replace '\s+', ' '))
[IO.File]::WriteAllBytes((Join-Path $snaps[0].FullName 'version.txt'), $orig)
$outOk = & powershell -NoProfile -ExecutionPolicy Bypass -File $Wb rollback -Target $tgt -WorkRoot $work -Confirm 2>&1 | Out-String
Check "R11 rollback allowed again after an honest restore" ($outOk -match 'ROLLBACK: ROLLED_BACK') (($outOk.Trim() -replace '\s+', ' '))

# R12. uninstall is guarded and scoped
$sentinel = Join-Path $work 'my-project-file.md'
[IO.File]::WriteAllText($sentinel, 'keep me')
$outU0 = & powershell -NoProfile -ExecutionPolicy Bypass -File $Wb uninstall -Target $tgt -WorkRoot $work 2>&1 | Out-String
Check "R12 uninstall refuses without -Confirm" ($outU0 -match 'BLOCKED') (($outU0.Trim() -replace '\s+', ' '))
$outU = & powershell -NoProfile -ExecutionPolicy Bypass -File $Wb uninstall -Target $tgt -WorkRoot $work -Confirm 2>&1 | Out-String
Check "R12 uninstall completes" ($outU -match 'UNINSTALL: UNINSTALLED') (($outU.Trim() -replace '\s+', ' '))
Check "R12 user file preserved" (Test-Path -LiteralPath $sentinel) ""
Check "R12 pilot files removed" (-not (Test-Path -LiteralPath (Join-Path $tgt 'agents\orchestrator.md'))) ""

# R13. the developer machine's global Workbench is untouched BY THIS LIFECYCLE.
# Snapshot at run start, compare at run end. A literal hash constant turns every
# legitimate doctrine promotion into a failure, which teaches people to ignore
# the suite; what this must prove is that install/uninstall/rollback did not
# write to the developer global, not that the global never changes.
Check "R13 global AGENTS.md untouched BY THE LIFECYCLE" ((Get-FileHash -Algorithm SHA256 $devAgents).Hash -eq $devAgentsBefore) ""
Check "R13 global opencode.jsonc untouched BY THE LIFECYCLE" ((Get-FileHash -Algorithm SHA256 $devCfg).Hash -eq $devCfgBefore) ""

Check "R13 no global registration artifact" (-not (Test-Path -LiteralPath (Join-Path $HOME '.config\opencode\install-manifest.json'))) ""

# R14 (new in v1.5.0). THE HOLE THAT LET v1.4.0 SHIP. v1.4.0 was declared
# verified by twelve green suites, none of which held the floor bloat guard, so a
# red guard shipped inside the archive. This release asserts the promoted floor
# rules actually travelled in the artifact -- the thing the old build could omit.
$pFloor = [IO.File]::ReadAllText((Join-Path $root 'doctrine\AGENTS.md'))
$pFloorLines = ([IO.File]::ReadAllLines((Join-Path $root 'doctrine\AGENTS.md'))).Count
Check "R14 shipped floor is within its bound (<= 826)" ($pFloorLines -le 826) "$pFloorLines lines"
foreach ($rule in @(
  @('Observe after act',  'G1 observe-after-act'),
  @('Outcome status',     'G2 outcome status'),
  @('Scope governor',     'G3 scope governor'),
  @('Claim states',       'truth claim ladder'),
  @('claim, not a source','stale-context rule'),
  @('Low-risk reversible work stays autonomous','autonomy anchor'))) {
  Check "R14 shipped floor carries $($rule[1])" ($pFloor -match [regex]::Escape($rule[0])) "missing from payload"
}
Check "R14 shipped floor carries no telemetry config" ($pFloor -notmatch 'DISABLE_TELEMETRY') "config-only, must not leak into doctrine"

# R15 (new in v1.5.0). The capability registry correction must travel, or the
# pilot inherits the false UNAVAILABLE 3D entry found 2026-10-02.
$pCap = [IO.File]::ReadAllText((Join-Path $root 'doctrine\capability-graph.json'))
Check "R15 shipped registry has no false UNAVAILABLE 3D entry" ($pCap -notmatch '"name":\s*"blender",\s*"category":\s*"3D",\s*"availability":\s*"UNAVAILABLE"') "false entry still present"
Check "R15 shipped registry is valid JSON" ($null -ne ($pCap | ConvertFrom-Json)) ""
Check "R15 shipped registry records an observation date" ($pCap -match 'lastObserved') "cache entries need one"

# R16 (new in v1.5.0). v1.4.0 must still be frozen and byte-identical to what was
# published, because the global has moved on since it shipped.
$frozen14 = 'C:\laragon\www\ai-workbench-lab\pilot-distribution\frozen-payload-v1.4.0'
Check "R16 v1.4.0 frozen snapshot exists" (Test-Path -LiteralPath $frozen14) ""
if (Test-Path -LiteralPath $frozen14) {
  $f14 = Join-Path $frozen14 'AGENTS.md'
  $l14 = Join-Path $Lab 'payload-v1.4.0\AGENTS.md'
  Check "R16 v1.4.0 payload was restored, not rebuilt" ((Get-FileHash -Algorithm SHA256 $f14).Hash -eq (Get-FileHash -Algorithm SHA256 $l14).Hash) ""
  Check "R16 v1.4.0 floor is still the old 812-line one" ((([IO.File]::ReadAllLines($f14)).Count) -eq 812) "expected 812 (immutable)"
  Check "R16 v1.5.0 differs from v1.4.0 (a real release, not a rebuild)" ((Get-FileHash -Algorithm SHA256 $f14).Hash -ne (Get-FileHash -Algorithm SHA256 (Join-Path $root 'doctrine\AGENTS.md')).Hash) ""
}
$v14zip = Join-Path $Lab 'dist-v1.4.0\wb-workbench-pilot-1.4.0.zip'
Check "R16 published v1.4.0 archive still present" (Test-Path -LiteralPath $v14zip) ""
if (Test-Path -LiteralPath $v14zip) {
  Check "R16 published v1.4.0 archive checksum unchanged" ((Get-FileHash -Algorithm SHA256 $v14zip).Hash.ToLowerInvariant().StartsWith('9d2cf9cf37689fb')) ((Get-FileHash -Algorithm SHA256 $v14zip).Hash.ToLowerInvariant())
}

# R17 (new in v1.5.0). Reproducibility: a rebuild of identical content must
# produce an identical archive. v1.4.0's first build did not (embedded mtimes).
$zip2 = Join-Path $Dist 'wb-workbench-pilot-1.5.0.zip'
$h1 = (Get-FileHash -Algorithm SHA256 $zip2).Hash
& powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $Lab 'package-release.ps1') -Version 1.5.0 2>&1 | Out-Null
$h2 = (Get-FileHash -Algorithm SHA256 $zip2).Hash
Check "R17 rebuild is byte-identical (reproducible)" ($h1 -eq $h2) "$($h1.Substring(0,16)) vs $($h2.Substring(0,16))"

$log | ForEach-Object { Write-Output $_ }
Write-Output ("TOTAL: $total PASSED: $pass FAILED: $fail")
[IO.File]::WriteAllLines($Ev, $log)
if ($fail -gt 0) { exit 1 } else { exit 0 }