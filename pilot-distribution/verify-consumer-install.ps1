# verify-consumer-install.ps1 - install and smoke from the CLEAN CLONE, as a
# pilot would. The LAB runtime must not be used as a fallback anywhere.
param(
  [string]$Clone = 'C:\laragon\www\ai-workbench-lab\pilot-distribution\pilot-clean-clone',
  [string]$Ev = 'C:\laragon\www\ai-workbench-lab\pilot-distribution\consumer-install-evidence.txt'
)
$ErrorActionPreference = "Stop"
$Artifact = 'C:\laragon\www\ai-workbench-lab\pilot\dist\repo\wb-doctrine-pilot'
$total = 0; $pass = 0; $fail = 0; $log = @()
function Check($n, $c, $d) {
  $script:total++
  if ($c) { $script:pass++; $script:log += "PASS $n" } else { $script:fail++; $script:log += "FAIL $n :: $d" }
}
function Wb($a, $extra) {
  return (& powershell @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $WbScript, $a) + @($extra) 2>&1 | Out-String)
}
$WbScript = Join-Path $Clone 'wb-runtime\wb.ps1'
$Doc = Join-Path $Clone 'doctrine'
# S0. the clone must be byte-identical to the verified artifact BEFORE we treat
# anything it ships as trustworthy (a consumer clone is the real delivery path).
$mismatch = @()
foreach ($rel in @(Get-ChildItem -LiteralPath $Artifact -Recurse -File -Force | Where-Object { $_.Name -ne '.gitattributes' } | ForEach-Object { $_.FullName.Substring($Artifact.Length + 1) })) {
  $a = Join-Path $Artifact $rel; $c = Join-Path $Clone $rel
  if (-not (Test-Path -LiteralPath $c)) { $mismatch += ("missing " + $rel) }
  elseif ((Get-FileHash -Algorithm SHA256 -LiteralPath $a).Hash -ne (Get-FileHash -Algorithm SHA256 -LiteralPath $c).Hash) { $mismatch += ("differs " + $rel) }
}
Check "S0 clone is byte-identical to the verified artifact" ($mismatch.Count -eq 0) ($mismatch -join ', ')
$work = Join-Path $env:TEMP ("consumer-" + (Get-Date -Format "yyyyMMddHHmmss"))
New-Item -ItemType Directory -Path $work -Force | Out-Null
$tgt = Join-Path $work 'wb'
$log += ("clone    : " + $Clone)
$log += ("workroot : " + $work)

# S1. runtime refuses to run without its shipped core (no silent LAB fallback)
$isolate = Join-Path $work 'isolated'
New-Item -ItemType Directory -Path (Join-Path $isolate 'wb-runtime') -Force | Out-Null
Copy-Item -LiteralPath $WbScript -Destination (Join-Path $isolate 'wb-runtime\wb.ps1') -Force
$outIso = & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $isolate 'wb-runtime\wb.ps1') diagnose -Target $tgt -WorkRoot $work 2>&1 | Out-String
Check "S1 runtime refuses to run without its core (no LAB fallback)" (($outIso -match 'BLOCKED') -and ($outIso -notmatch 'ai-workbench-lab')) (($outIso.Trim() -replace '\s+', ' '))
$outIso2 = & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $isolate 'wb-runtime\wb.ps1') diagnose -Target $tgt -WorkRoot $work -Source $Doc 2>&1 | Out-String
Check "S1 refusal happens even with an explicit source" ($outIso2 -match 'BLOCKED') (($outIso2.Trim() -replace '\s+', ' '))

# S2. install from the cloned payload
$outIns = Wb 'install' @('-Source', $Doc, '-Target', $tgt, '-WorkRoot', $work)
Check "S2 install from the clone" ($outIns -match 'INSTALL: INSTALLED') (($outIns.Trim() -replace '\s+', ' '))
Check "S2 install wrote 24 files, verified" ($outIns -match 'installed 24 files') (($outIns.Trim() -replace '\s+', ' '))

# S3. diagnose HEALTHY using the clone's runtime only
$outD = Wb 'diagnose' @('-Target', $tgt, '-WorkRoot', $work, '-Source', $Doc)
Check "S3 diagnose HEALTHY" ($outD -match 'STATUS: HEALTHY') (($outD.Trim() -replace '\s+', ' '))
Check "S3 diagnose plain-language, result-first" (($outD -match 'What you need to do') -and ($outD -notmatch 'chain\.json|sha256')) ""
$outDd = Wb 'diagnose' @('-Target', $tgt, '-WorkRoot', $work, '-Source', $Doc, '-Detail')
Check "S3 detail adds technical layer" ($outDd -match 'AUTHORITY MAP') ""

# S4. decision rules actually installed (AI_INFERRED / AI_RECOMMENDED / HUMAN_REQUIRED)
$agents = Get-Content -LiteralPath (Join-Path $tgt 'AGENTS.md') -Raw
$orc = Get-Content -LiteralPath (Join-Path $tgt 'agents\orchestrator.md') -Raw
Check "S4 AI_INFERRED decides without asking" (($agents -match 'AI INFERRED') -and ($agents -match 'Proceed without asking')) ""
Check "S4 AI_RECOMMENDED decides silently by default" (($orc -match 'AI_RECOMMENDED` decides and records the assumption') -and ($orc -match 'stay silent')) ""
Check "S4 HUMAN_REQUIRED must ask the human" (($agents -match 'Ask for the decision before crossing that boundary')) ""
Check "S4 bounded HUMAN_REQUIRED uses the selector, unbounded is text" (($orc -match 'with bounded options uses') -and ($orc -match 'without bounded options asks in plain')) ""
Check "S4 cancel is never approval" (($orc -match 'USER_CANCELLED') -and ($orc -match 'never treat cancel')) ""

# S5. safe repair
$v = Join-Path $tgt 'agents\general.md'
[IO.File]::WriteAllText($v, 'damaged by consumer install test')
$outR = Wb 'repair' @('-Target', $tgt, '-WorkRoot', $work, '-Source', $Doc)
Check "S5 safe repair restored the damaged file" ($outR -match 'REPAIR: REPAIRED') (($outR.Trim() -replace '\s+', ' '))
Check "S5 restored byte-identical to the clone payload" ((Get-FileHash -Algorithm SHA256 -LiteralPath $v).Hash -eq (Get-FileHash -Algorithm SHA256 -LiteralPath (Join-Path $Doc 'agents\general.md')).Hash) ""

# S6. risky class is refused, not silently fixed
$extra = Join-Path $tgt 'my-notes.md'
[IO.File]::WriteAllText($extra, 'user file, not in manifest')
$outX = Wb 'diagnose' @('-Target', $tgt, '-WorkRoot', $work, '-Source', $Doc)
Check "S6 unknown file needs a decision, not 'can wait'" ($outX -match 'Need your decision') (($outX.Trim() -replace '\s+', ' '))
$outX2 = Wb 'repair' @('-Target', $tgt, '-WorkRoot', $work, '-Source', $Doc)
Check "S6 repair refuses the risky class" (($outX2 -notmatch 'REPAIR: REPAIRED') -and ($outX2 -match 'extra file')) (($outX2.Trim() -replace '\s+', ' '))
Remove-Item -LiteralPath $extra -Force

# S7. snapshot + rollback integrity, fail closed on a broken chain
$outS = Wb 'snapshot' @('-Target', $tgt, '-WorkRoot', $work)
Check "S7 pilot can create a restore point" ($outS -match 'SNAPSHOT: created') (($outS.Trim() -replace '\s+', ' '))
$outNoC = Wb 'rollback' @('-Target', $tgt, '-WorkRoot', $work)
Check "S7 rollback refuses without -Confirm" ($outNoC -match 'BLOCKED') (($outNoC.Trim() -replace '\s+', ' '))
$snaps = @(Get-ChildItem -LiteralPath (Join-Path $tgt 'snapshots') -Directory | Where-Object { $_.Name -notlike '_retired-*' -and $_.Name -notlike 'repair-backup*' -and $_.Name -notlike 'rolled-back-*' } | Sort-Object Name)
Check "S7 at least one restore point exists" ($snaps.Count -ge 1) ("count=" + $snaps.Count)
$orig = [IO.File]::ReadAllBytes((Join-Path $snaps[0].FullName 'version.txt'))
[IO.File]::WriteAllText((Join-Path $snaps[0].FullName 'version.txt'), '9.9.9')
$outBr = Wb 'rollback' @('-Target', $tgt, '-WorkRoot', $work, '-Confirm')
Check "S7 rollback fails closed on a broken chain" (($outBr -match 'ROLLBACK: REFUSED') -and ($outBr -match 'chain broken')) (($outBr.Trim() -replace '\s+', ' '))
$outBrD = Wb 'diagnose' @('-Target', $tgt, '-WorkRoot', $work, '-Source', $Doc)
# An integrity break is an ERROR, so it is reported under "Problems:" with the
# route "(needs your decision)" rather than the warning heading. Both wordings
# must stay plain-language and must route to a human.
Check "S7 chain break surfaced to a human in plain language" (($outBrD -match 'changed outside the tool') -and ($outBrD -match 'needs your decision') -and ($outBrD -notmatch 'chain\.json|sha256')) (($outBrD.Trim() -replace '\s+', ' '))
Check "S7 chain break status is BROKEN, not a passing install" ($outBrD -match 'STATUS: BROKEN') (($outBrD -split "`r?`n") | Where-Object { $_ -match 'STATUS:' } | Select-Object -First 1)
[IO.File]::WriteAllBytes((Join-Path $snaps[0].FullName 'version.txt'), $orig)
$outOk = Wb 'rollback' @('-Target', $tgt, '-WorkRoot', $work, '-Confirm')
Check "S7 rollback allowed again after an honest restore" ($outOk -match 'ROLLBACK: ROLLED_BACK') (($outOk.Trim() -replace '\s+', ' '))

# S8. uninstall
$sentinel = Join-Path $work 'my-project-file.md'
[IO.File]::WriteAllText($sentinel, 'must survive')
$outU0 = Wb 'uninstall' @('-Target', $tgt, '-WorkRoot', $work)
Check "S8 uninstall refuses without -Confirm" ($outU0 -match 'BLOCKED') (($outU0.Trim() -replace '\s+', ' '))
$outU = Wb 'uninstall' @('-Target', $tgt, '-WorkRoot', $work, '-Confirm')
Check "S8 uninstall completes" ($outU -match 'UNINSTALL: UNINSTALLED') (($outU.Trim() -replace '\s+', ' '))
Check "S8 user file survived" (Test-Path -LiteralPath $sentinel) ""
Check "S8 pilot files gone" (-not (Test-Path -LiteralPath (Join-Path $tgt 'agents\orchestrator.md'))) ""

# S9. the developer machine's global Workbench is untouched
Check "S9 global AGENTS.md untouched" ((Get-FileHash -Algorithm SHA256 -LiteralPath (Join-Path $HOME '.config\opencode\AGENTS.md')).Hash -eq '33E5C5CAF9AB14AF64F70947B410908467792D099B24FB84074B07E584EF81C2') ""
Check "S9 global opencode.jsonc untouched" ((Get-FileHash -Algorithm SHA256 -LiteralPath (Join-Path $HOME '.config\opencode\opencode.jsonc')).Hash -eq '4C8D44CE2888E65714034E82F89D1A589AE5B563E123370594B3C40FAAA59308') ""
Check "S9 global orchestrator untouched" ((Get-FileHash -Algorithm SHA256 -LiteralPath (Join-Path $HOME '.config\opencode\agents\orchestrator.md')).Hash -eq '0BFA9C884E506C59D6E8EFCF5291A09081BAEFED71EFBC01362C59DA75B1BA28') ""
Check "S9 no global install/registration artifact" (-not (Test-Path -LiteralPath (Join-Path $HOME '.config\opencode\install-manifest.json'))) ""

$log += ""
$log | ForEach-Object { Write-Output $_ }
Write-Output ("TOTAL: $total PASSED: $pass FAILED: $fail")
[IO.File]::WriteAllLines($Ev, $log)
if ($fail -gt 0) { exit 1 } else { exit 0 }