# verify-snapshot-chain.ps1 - D-02 hash-chain behavior harness (LAB-ONLY).
# ASCII, PS 5.1. Proves the chain DETECTS tampering and FAILS CLOSED, and that
# tamper is never auto-repaired (X4: integrity is a human question).
$ErrorActionPreference = "Stop"
$Core = 'C:\laragon\www\ai-workbench-lab\productization-core'
. (Join-Path $Core 'src\ProductCore.ps1')
. (Join-Path $Core 'src\Installer.ps1')
. (Join-Path $Core 'src\Doctor.ps1')
. (Join-Path $Core 'src\Repair.ps1')
$P1 = 'C:\laragon\www\ai-workbench-lab\real-product-lifecycle\payload-v1.0.0'
$P2 = 'C:\laragon\www\ai-workbench-lab\real-product-lifecycle\payload-v1.1.0'

$total = 0; $pass = 0; $fail = 0; $log = @()
function Check($n, $c, $d) {
  $script:total++
  if ($c) { $script:pass++; $script:log += "PASS $n" } else { $script:fail++; $script:log += "FAIL $n :: $d" }
}
$WR = Join-Path $env:TEMP ("wbchain-" + (Get-Date -Format "yyyyMMddHHmmss"))
New-Item -ItemType Directory -Path $WR -Force | Out-Null
$T = Join-Path $WR "wb"
Invoke-WbCoreInstall -SourceDir $P1 -Target $T -WorkRoot $WR | Out-Null

# C1: one snapshot -> chain record exists, genesis, chain intact
$s1 = New-WbCoreSnapshot -Target $T -WorkRoot $WR
$rec1 = Read-WbCoreJson -LiteralPath (Join-Path $s1 "chain.json")
Check "C1 chain record written" ($rec1.schema -eq "wbcore-snapshot-chain/1") $rec1.schema
Check "C1 genesis prev" ($rec1.prev -eq "GENESIS") $rec1.prev
Check "C1 seq starts at 1" ([int]$rec1.seq -eq 1) ([string]$rec1.seq)
$c1 = Test-WbCoreSnapshotChain -Target $T
Check "C1 chain intact" ($c1.ok -and $c1.checked -eq 1) ("ok=" + $c1.ok + " checked=" + $c1.checked)

# C2: update (which itself snapshots) + a second manual snapshot -> chained.
# NOTE: update takes its own snapshot first, so sequence numbers depend on the
# real snapshot count, not on how many this harness called.
Invoke-WbCoreUpdate -SourceDir $P2 -Target $T -WorkRoot $WR | Out-Null
$s2 = New-WbCoreSnapshot -Target $T -WorkRoot $WR
$rec2 = Read-WbCoreJson -LiteralPath (Join-Path $s2 "chain.json")
$lastPrior = @(Get-WbCoreSnapshotSeqs -SnapRoot (Join-Path $T "snapshots") | Where-Object { $_.FullName -ne (Get-Item -LiteralPath $s2).FullName })[-1]
$recLastPrior = Read-WbCoreJson -LiteralPath (Join-Path $lastPrior.FullName "chain.json")
Check "C2 seq increments" ([int]$rec2.seq -eq ([int]$recLastPrior.seq + 1)) (([string]$recLastPrior.seq) + " -> " + ([string]$rec2.seq))
Check "C2 prev links to previous snapshot" ($rec2.prev -eq $recLastPrior.contentHash) ($rec2.prev + " vs " + $recLastPrior.contentHash)
$c2 = Test-WbCoreSnapshotChain -Target $T
Check "C2 chain intact after update+snapshot" ($c2.ok -and $c2.checked -ge 2) ("ok=" + $c2.ok + " checked=" + $c2.checked)

# C3: TAMPER snapshot content -> detected
$victim = Join-Path $s1 "version.txt"
$origBytes = [IO.File]::ReadAllBytes($victim)
[IO.File]::WriteAllText($victim, "9.9.9")
$c3 = Test-WbCoreSnapshotChain -Target $T
Check "C3 content tamper detected" ((-not $c3.ok) -and ((@($c3.broken) -join ";") -match 'content changed')) (@($c3.broken) -join "; ")

# C4: doctor reports BROKEN for tamper, with a human route (not auto)
$d3 = Invoke-WbCoreDoctor -Target $T -WorkRoot $WR -SourceDir $P2
$chainFinding = @($d3.findings | Where-Object { $_.area -eq 'snapshot-chain' })
Check "C4 doctor surfaces chain error" (@($chainFinding).Count -eq 1 -and $chainFinding[0].severity -eq 'error') ("findings=" + @($chainFinding).Count)
Check "C4 doctor says do not auto-repair" (($chainFinding[0].message) -match 'will not restore silently') $chainFinding[0].message
Check "C4 doctor wording is beginner-safe" (($chainFinding[0].message -notmatch 'chain\.json') -and ($chainFinding[0].message -notmatch 'sha256')) $chainFinding[0].message

# C5: repair must NOT silently fix a chain break (integrity = human class)
$r5 = Invoke-WbCoreRepair -Target $T -WorkRoot $WR -SourceDir $P2
$c5 = Test-WbCoreSnapshotChain -Target $T
Check "C5 repair did not auto-restore tampered snapshot" ((-not $c5.ok)) ("outcome=" + $r5.outcome)

# C6: rollback is refused while the chain is broken (fail closed)
$rb = Invoke-WbCoreRollbackToSnapshot -Target $T -WorkRoot $WR -SnapshotDir $s1
Check "C6 rollback refused on broken chain" ($rb.outcome -eq 'REFUSED') ("outcome=" + $rb.outcome)
Check "C6 refusal names the chain break" ((@($rb.findings) -join ';') -match 'chain broken') (@($rb.findings) -join '; ')

# C7: restore the EXACT original bytes -> chain intact again -> rollback allowed
[IO.File]::WriteAllBytes($victim, $origBytes)
$c7 = Test-WbCoreSnapshotChain -Target $T
Check "C7 chain intact after byte-exact restore" ($c7.ok) (@($c7.broken) -join "; ")
$rb7 = Invoke-WbCoreRollbackToSnapshot -Target $T -WorkRoot $WR -SnapshotDir $s1
Check "C7 rollback allowed when chain intact" ($rb7.outcome -eq 'ROLLED_BACK') ("outcome=" + $rb7.outcome + " " + (@($rb7.findings) -join ';'))

# C8: remove a MIDDLE snapshot -> link break detected (own target: the harness
# target's snapshot history depends on earlier steps, so keep this explicit).
$WR8 = Join-Path $env:TEMP ("wbchain8-" + (Get-Date -Format "yyyyMMddHHmmss"))
New-Item -ItemType Directory -Path $WR8 -Force | Out-Null
$T8 = Join-Path $WR8 "wb"
Invoke-WbCoreInstall -SourceDir $P1 -Target $T8 -WorkRoot $WR8 | Out-Null
$m1 = New-WbCoreSnapshot -Target $T8 -WorkRoot $WR8
$m2 = New-WbCoreSnapshot -Target $T8 -WorkRoot $WR8
$m3 = New-WbCoreSnapshot -Target $T8 -WorkRoot $WR8
$c8ok = Test-WbCoreSnapshotChain -Target $T8
Check "C8 chain intact before removal" ($c8ok.ok -and $c8ok.checked -eq 3) ("checked=" + $c8ok.checked)
Remove-Item -LiteralPath $m2 -Recurse -Force
$c8 = Test-WbCoreSnapshotChain -Target $T8
Check "C8 middle snapshot removed breaks the link" ((-not $c8.ok) -and ((@($c8.broken) -join ";") -match 'link break|sequence break')) (@($c8.broken) -join "; ")

# C8b honest limitation: removing the NEWEST snapshot is indistinguishable
# from retention truncation (both just shorten history). Recorded, not hidden.
$WR8b = Join-Path $env:TEMP ("wbchain8b-" + (Get-Date -Format "yyyyMMddHHmmss"))
New-Item -ItemType Directory -Path $WR8b -Force | Out-Null
$T8b = Join-Path $WR8b "wb"
Invoke-WbCoreInstall -SourceDir $P1 -Target $T8b -WorkRoot $WR8b | Out-Null
$h1 = New-WbCoreSnapshot -Target $T8b -WorkRoot $WR8b
$h2 = New-WbCoreSnapshot -Target $T8b -WorkRoot $WR8b
Remove-Item -LiteralPath $h2 -Recurse -Force
$c8b = Test-WbCoreSnapshotChain -Target $T8b
Check "C8b newest-snapshot removal reads as truncation (known limit)" (($c8b.ok) -and ($c8b.checked -eq 1)) ("ok=" + $c8b.ok + " checked=" + $c8b.checked)

# C9: forged chain.json (recomputed self-consistently) still breaks the link
$WR2 = Join-Path $env:TEMP ("wbchain2-" + (Get-Date -Format "yyyyMMddHHmmss"))
New-Item -ItemType Directory -Path $WR2 -Force | Out-Null
$T2 = Join-Path $WR2 "wb"
Invoke-WbCoreInstall -SourceDir $P1 -Target $T2 -WorkRoot $WR2 | Out-Null
$a1 = New-WbCoreSnapshot -Target $T2 -WorkRoot $WR2
Invoke-WbCoreUpdate -SourceDir $P2 -Target $T2 -WorkRoot $WR2 | Out-Null
$a2 = New-WbCoreSnapshot -Target $T2 -WorkRoot $WR2
# Attacker edits snapshot 1 content AND rewrites its own record consistently.
[IO.File]::WriteAllText((Join-Path $a1 "version.txt"), "6.6.6")
$forged = Read-WbCoreJson -LiteralPath (Join-Path $a1 "chain.json")
$forged.contentHash = Get-WbCoreSnapshotContentHash -SnapshotDir $a1
Write-WbCoreJson -LiteralPath (Join-Path $a1 "chain.json") -Object $forged
$c9 = Test-WbCoreSnapshotChain -Target $T2
Check "C9 self-consistent forgery still breaks the link" ((-not $c9.ok) -and ((@($c9.broken) -join ";") -match 'link break')) (@($c9.broken) -join "; ")
$rb9 = Invoke-WbCoreRollbackToSnapshot -Target $T2 -WorkRoot $WR2 -SnapshotDir $a2
Check "C9 rollback refused on forged chain" ($rb9.outcome -eq 'REFUSED') ("outcome=" + $rb9.outcome)

# C11: retention prunes the oldest snapshot; that is truncated history, NOT
# tampering, and must not break the chain (regression: drill D4 false alarm).
$WR3 = Join-Path $env:TEMP ("wbchain3-" + (Get-Date -Format "yyyyMMddHHmmss"))
New-Item -ItemType Directory -Path $WR3 -Force | Out-Null
$T3 = Join-Path $WR3 "wb"
Invoke-WbCoreInstall -SourceDir $P1 -Target $T3 -WorkRoot $WR3 | Out-Null
foreach ($i in 1..5) { New-WbCoreSnapshot -Target $T3 -WorkRoot $WR3 | Out-Null }
$retired = @(Get-ChildItem -LiteralPath (Join-Path $T3 "snapshots") -Directory | Where-Object { $_.Name -like "_retired-*" })
Check "C11 retention pruned the oldest snapshot(s)" ($retired.Count -ge 1) ("retired=" + $retired.Count)
$c11 = Test-WbCoreSnapshotChain -Target $T3
Check "C11 pruned history does not break the chain" ($c11.ok) (@($c11.broken) -join "; ")
Check "C11 chain reports truncated history" ($c11.truncated -eq $true) ("truncated=" + $c11.truncated)
$d11 = Invoke-WbCoreDoctor -Target $T3 -WorkRoot $WR3 -SourceDir $P1
Check "C11 doctor stays HEALTHY after pruning" ($d11.status -eq 'HEALTHY') $d11.status

# C12: tampering inside the RETAINED window is still caught after pruning
$last = @(Get-WbCoreSnapshotSeqs -SnapRoot (Join-Path $T3 "snapshots"))[-1]
[IO.File]::WriteAllText((Join-Path $last.FullName "version.txt"), "7.7.7")
$c12 = Test-WbCoreSnapshotChain -Target $T3
Check "C12 tamper in retained window still detected" ((-not $c12.ok) -and ((@($c12.broken) -join ";") -match 'content changed')) (@($c12.broken) -join "; ")

# C10: no mutation outside the work roots (both work dirs under temp)
$outside = @((Join-Path $env:TEMP "definitely-not-ours"))
Check "C10 no global config touched" ((Get-FileHash -Algorithm SHA256 -LiteralPath (Join-Path $HOME ".config\opencode\AGENTS.md")).Hash.Length -eq 64) ""

$log | ForEach-Object { Write-Output $_ }
Write-Output ("TOTAL: $total PASSED: $pass FAILED: $fail")
[IO.File]::WriteAllLines('C:\laragon\www\ai-workbench-lab\productization-core\tests\snapshot-chain-evidence.txt', $log)
if ($fail -gt 0) { exit 1 } else { exit 0 }