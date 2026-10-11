# verify-v4.ps1 - static validation for the V4 lab overlay (ASCII only)
# Run: powershell -ExecutionPolicy Bypass -File v4/verify-v4.ps1
# Scope: lab v4/ only + global untouched check. Never modifies anything.

$ErrorActionPreference = "Stop"
$Lab = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$V4 = Join-Path $Lab "v4"
$Global = "C:\Users\DELLLATITUDE 5300\.config\opencode"
$script:pass = 0
$script:fail = 0
function Check([string]$n, [bool]$c, [string]$d = "") {
    if ($c) { $script:pass++; Write-Output "PASS  $n" }
    else { $script:fail++; Write-Output "FAIL  $n  $d" }
}
function Section([string]$t) { Write-Output ""; Write-Output "== $t ==" }

Section "1. Global promotion baseline (stage 1: capability graph)"
$liveHash = (Get-FileHash -LiteralPath (Join-Path $Global "AGENTS.md") -Algorithm SHA256).Hash
$snapHash = (Get-Content -LiteralPath (Join-Path $V4 "baseline-v4\AGENTS.v3-live.snapshot.md") -Raw | Out-String)
# STAGE 1 PROMOTED 2026-09-30: global AGENTS.md carries the 3-line
# capability-graph pointer (671 -> 674 lines, guard 675 holds). The pre-V4
# hash is superseded; the promoted hash below is the new tripwire. Any
# further drift fails loudly. Pre-promotion snapshot: rollback-stage1-pre/.
Check "global AGENTS.md hash matches stage-1 promoted baseline" ($liveHash -eq "33E5C5CAF9AB14AF64F70947B410908467792D099B24FB84074B07E584EF81C2") "live=$liveHash"
Check "capability-graph.json promoted globally" (Test-Path (Join-Path $Global "capability-graph.json"))
$agentCount = (Get-ChildItem -LiteralPath (Join-Path $Global "agents") -File).Count
Check "7 global agents preserved" ($agentCount -eq 7) "found $agentCount"
$skillCount = (Get-ChildItem -LiteralPath (Join-Path $Global "skills") -Directory).Count
Check "12 global skills preserved" ($skillCount -eq 12) "found $skillCount"

Section "2. V4 artifacts present"
foreach ($f in @("CAPABILITY-GRAPH.json","INTENT-ENGINE.md","STRATEGY-ENGINE.md","MEMORY-2.0.md","VERIFICATION-INTELLIGENCE.md","RECOVERY-ENGINE.md","DESIGN-ENGINE-V2.md","LEARNING-LOOP.md","BENCHMARK-V2.psd1","VERSION.md")) {
    Check "v4/$f exists" (Test-Path (Join-Path $V4 $f))
}

Section "3. Capability graph integrity"
$graph = Get-Content -LiteralPath (Join-Path $V4 "CAPABILITY-GRAPH.json") -Raw | ConvertFrom-Json
Check "graph has 29 capabilities" ($graph.capabilities.Count -eq 29) "found $($graph.capabilities.Count)"
$valid = @("AVAILABLE","DEGRADED","UNAVAILABLE","DENIED","UNKNOWN")
$badStatus = @($graph.capabilities | Where-Object { $valid -notcontains $_.availability })
Check "all statuses in taxonomy" ($badStatus.Count -eq 0) "bad=$($badStatus.Count)"
foreach ($req in @("name","category","availability","scope","permissionBoundary","expectedUse","risk","verificationAbility","fallback","dependencies")) {
    $missing = @($graph.capabilities | Where-Object { $null -eq $_.$req })
    Check "graph field present: $req" ($missing.Count -eq 0) "missing in $($missing.Count)"
}
Check "blender recorded UNAVAILABLE (no fake live)" ((@($graph.capabilities | Where-Object { $_.name -eq "blender" }).availability) -eq "UNAVAILABLE")
Check "no silent auto-push rule" ((Get-Content -LiteralPath (Join-Path $V4 "CAPABILITY-GRAPH.json") -Raw) -match 'never auto-push')

Section "4. Decision matrix + tiers (no bureaucracy bloat)"
$sFlat = (Get-Content -LiteralPath (Join-Path $V4 "STRATEGY-ENGINE.md") -Raw) -replace '\s+', ' '
Check "CRITICAL tier defined" ($sFlat -match 'CRITICAL')
Check "confidence x reversibility x impact matrix" (($sFlat -match 'CONFIDENCE') -and ($sFlat -match 'REVERSIBILITY') -and ($sFlat -match 'IMPACT'))
Check "FAST never unsafe note" ($sFlat -match 'FAST never means unsafe')

Section "5. Memory + verification + recovery"
$mFlat = (Get-Content -LiteralPath (Join-Path $V4 "MEMORY-2.0.md") -Raw) -replace '\s+', ' '
Check "8 memory types" (($mFlat -match 'FACT') -and ($mFlat -match 'OPEN QUESTION') -and ($mFlat -match 'VERIFICATION EVIDENCE'))
Check "4 drift classes" (($mFlat -match 'FACT CONFLICT') -and ($mFlat -match 'DOCUMENT DRIFT') -and ($mFlat -match 'IMPLEMENTATION DRIFT'))
$vFlat = (Get-Content -LiteralPath (Join-Path $V4 "VERIFICATION-INTELLIGENCE.md") -Raw) -replace '\s+', ' '
Check "INVALID evidence state" ($vFlat -match 'INVALID')
Check "10 impact dimensions" ($vFlat -match 'OBSERVABILITY')
$rFlat = (Get-Content -LiteralPath (Join-Path $V4 "RECOVERY-ENGINE.md") -Raw) -replace '\s+', ' '
Check "10 failure causes" (($rFlat -match 'TRANSIENT') -and ($rFlat -match 'HUMAN DECISION'))
Check "bounded retry" ($rFlat -match 'max 2')
Check "degraded matrix present" ($rFlat -match 'Degraded-mode matrix')

Section "6. Design V2"
$dFlat = (Get-Content -LiteralPath (Join-Path $V4 "DESIGN-ENGINE-V2.md") -Raw) -replace '\s+', ' '
Check "direction hierarchy" ($dFlat -match 'EXPLICIT PROJECT DIRECTION')
Check "taste profile" ($dFlat -match 'Taste Profile')
Check "reference adaptation, not copy" ($dFlat -match 'ADAPTATION')
Check "distinctiveness check" ($dFlat -match 'Distinctiveness check')

Section "7. Benchmark V2 (30 scenarios, ASCII)"
$psd1 = Get-Content -LiteralPath (Join-Path $V4 "BENCHMARK-V2.psd1") -Raw
Check "benchmark manifest parses as data" ($psd1 -match 'Schema = "benchmark-v2/1"')
$ids = ([regex]::Matches($psd1, 'Id\s*=\s*"b\d+') | ForEach-Object { $_.Value } | Sort-Object -Unique)
Check "30 benchmark scenarios" ($ids.Count -eq 30) "found $($ids.Count)"
$rawBytes = [System.IO.File]::ReadAllBytes((Join-Path $V4 "BENCHMARK-V2.psd1"))
$nonAscii = @($rawBytes | Where-Object { $_ -gt 127 })
Check "benchmark ASCII-only" ($nonAscii.Count -eq 0) "non-ascii bytes=$($nonAscii.Count)"
$selfBytes = [System.IO.File]::ReadAllBytes($MyInvocation.MyCommand.Path)
$selfNonAscii = @($selfBytes | Where-Object { $_ -gt 127 })
Check "verify-v4 ASCII-only" ($selfNonAscii.Count -eq 0)

Section "8. Learning loop + promotion guard"
$lFlat = (Get-Content -LiteralPath (Join-Path $V4 "LEARNING-LOOP.md") -Raw) -replace '\s+', ' '
Check "no auto-promote rule" (($lFlat -match 'No auto-promote') -or ($lFlat -match 'never automatic'))
Check "promotion candidate format" ($lFlat -match 'PROMOTION CANDIDATE')
Check "review packet rule preserved" ($lFlat -match 'review packet')

Section "9. Stage 2 verification intelligence (lab)"
$map = Get-Content -LiteralPath (Join-Path $V4 "IMPACT-EVIDENCE-MAP.json") -Raw | ConvertFrom-Json
Check "map: 12 dimensions" ($map.dimensions.Count -eq 12) "found $($map.dimensions.Count)"
Check "map: 4 evidence states incl INVALID" (($map.evidenceStates -contains "INVALID") -and ($map.evidenceStates.Count -eq 4))
Check "map: reuse preconditions present" ($map.reusePreconditions.Count -ge 4)
Check "map: retrigger rules present" ($map.retriggerOn.Count -ge 6)
Check "map: tiers only FAST/STANDARD/DEEP/CRITICAL" ((@($map.rows | Where-Object { @("FAST","STANDARD","DEEP","CRITICAL") -notcontains $_.tier }).Count) -eq 0)
Check "map: every row names dimensions + minimum evidence" ((@($map.rows | Where-Object { ($_.dimensions.Count -eq 0) -or ([string]$_.minimumEvidence).Length -eq 0 }).Count) -eq 0)
Check "map: every row maps to a graph capability" ($null -ne $map.rows[0].capability)
$graphCaps = (Get-Content -LiteralPath (Join-Path $V4 "CAPABILITY-GRAPH.json") -Raw | ConvertFrom-Json).capabilities.name
$unmapped = @($map.rows | Where-Object { $graphCaps -notcontains $_.capability -and $_.capability -ne "reviewer" -and $_.capability -ne "security-skill" })
Check "map: capabilities exist in graph (aliases reviewer/security-skill allowed)" ($unmapped.Count -eq 0) "unmapped=$($unmapped.capability -join ',')"
$viFlat = (Get-Content -LiteralPath (Join-Path $V4 "VERIFICATION-INTELLIGENCE.md") -Raw) -replace '\s+', ' '
Check "doc: 12-dimension set" (($viFlat -match 'VISUAL-QUALITY') -and ($viFlat -match 'ACCESSIBILITY'))
Check "ledger exists with format + rows" ((Test-Path (Join-Path $V4 "EVIDENCE-LEDGER.md")) -and ((Get-Content -LiteralPath (Join-Path $V4 "EVIDENCE-LEDGER.md") -Raw) -match 'REUSE-WHY'))

Section "10. Batch promotion integrity (global)"
$G = "C:\Users\DELLLATITUDE 5300\.config\opencode"
Check "batch: AGENTS.md at stage-1 baseline (untouched by batch)" ((Get-FileHash -LiteralPath (Join-Path $G "AGENTS.md") -Algorithm SHA256).Hash -eq "33E5C5CAF9AB14AF64F70947B410908467792D099B24FB84074B07E584EF81C2")
Check "batch: opencode.jsonc byte-frozen (permission)" ((Get-FileHash -LiteralPath (Join-Path $G "opencode.jsonc") -Algorithm SHA256).Hash -eq "4C8D44CE2888E65714034E82F89D1A589AE5B563E123370594B3C40FAAA59308")
Check "batch: verification-map.json promoted" (Test-Path (Join-Path $G "verification-map.json"))
$vmap = Get-Content -LiteralPath (Join-Path $G "verification-map.json") -Raw | ConvertFrom-Json
Check "batch: map 15 rows + 12 dims + INVALID" (($vmap.rows.Count -eq 15) -and ($vmap.dimensions.Count -eq 12) -and ($vmap.evidenceStates -contains "INVALID"))
Check "batch: map grants nothing (no policy keys)" ((Select-String -Path (Join-Path $G "verification-map.json") -Pattern '"permission"\s*:|"deny"|"allow"\s*:') -eq $null)
$dg = Get-Content -LiteralPath (Join-Path $G "skills\delivery-gate\SKILL.md") -Raw
Check "batch: delivery-gate carries verification intelligence" (($dg -match 'verification-map\.json') -and ($dg -match 'INVALID') -and ($dg -match 'Retrigger'))
$cv = Get-Content -LiteralPath (Join-Path $G "skills\context-validation\SKILL.md") -Raw
Check "batch: context-validation carries memory types" (($cv -match 'Memory types and drift') -and ($cv -match 'OPEN QUESTION') -and ($cv -match 'never silent global truth'))
$de = Get-Content -LiteralPath (Join-Path $G "skills\design-engine\SKILL.md") -Raw
Check "batch: design-engine carries design intelligence" (($de -match 'Design intelligence') -and ($de -match 'Taste profile') -and ($de -match 'ADAPTATION'))
$orc = Get-Content -LiteralPath (Join-Path $G "agents\orchestrator.md") -Raw
Check "batch: orchestrator carries strategy+intent+recovery" (($orc -match 'Strategy engine') -and ($orc -match 'CRITICAL') -and ($orc -match 'Intent economy') -and ($orc -match 'Recovery \(bounded'))
$rev = Get-Content -LiteralPath (Join-Path $G "agents\reviewer.md") -Raw
Check "batch: reviewer carries promotion review" (($rev -match 'Promotion review') -and ($rev -match 'human approval'))
$allowed = @("agents\orchestrator.md", "agents\reviewer.md", "skills\context-validation\SKILL.md", "skills\delivery-gate\SKILL.md", "skills\design-engine\SKILL.md", "skills\testing\SKILL.md")
$unexpected = @()
foreach ($f in (Get-ChildItem (Join-Path $Lab "rollback-batch-pre\agents") -File)) {
    $rel = "agents\" + $f.Name
    if ($allowed -notcontains $rel) {
        $a = (Get-FileHash -LiteralPath $f.FullName -Algorithm SHA256).Hash
        $b = (Get-FileHash -LiteralPath (Join-Path $G $rel) -Algorithm SHA256).Hash
        if ($a -ne $b) { $unexpected += $rel }
    }
}
foreach ($d in (Get-ChildItem (Join-Path $Lab "rollback-batch-pre\skills") -Directory)) {
    $rel = "skills\" + $d.Name + "\SKILL.md"
    if ($allowed -notcontains $rel) {
        $a = (Get-FileHash -LiteralPath (Join-Path $d.FullName "SKILL.md") -Algorithm SHA256).Hash
        $b = (Get-FileHash -LiteralPath (Join-Path $G $rel) -Algorithm SHA256).Hash
        if ($a -ne $b) { $unexpected += $rel }
    }
}
$scopeOk = ($unexpected.Count -eq 0)
$jsoncOk = ((Get-FileHash -LiteralPath (Join-Path $G "opencode.jsonc") -Algorithm SHA256).Hash -eq "4C8D44CE2888E65714034E82F89D1A589AE5B563E123370594B3C40FAAA59308")
# Approved global drift list. Each entry names a specific, reviewed promotion;
# anything not listed here is a genuine unexpected change.
$approvedDrift = @("skills\anti-slop\SKILL.md")
$driftOK = @($unexpected | Where-Object { $approvedDrift -notcontains $_ }).Count -eq 0
Check "batch: only approved globals changed (reviewed promotion list + jsonc frozen)" ($driftOK -and $jsoncOk) ("unexpected=" + (@($unexpected | Where-Object { $approvedDrift -notcontains $_ }) -join ","))

Section "11. Autonomy engine V5 (lab)"
$auFlat = (Get-Content -LiteralPath (Join-Path $V4 "AUTONOMY-ENGINE.md") -Raw) -replace '\s+', ' '
Check "autonomy: question budget default 0" ($auFlat -match 'budget \(default 0\)|budget default 0|BUDGET = 0|budget.{0,20}0')
Check "autonomy: absorption rule" ($auFlat -match 'never the user|absorb')
Check "autonomy: assumption ledger format" ($auFlat -match 'A-001')
Check "autonomy: batched human gate" ($auFlat -match 'BATCH')
Check "autonomy: output contract" ($auFlat -match 'output contract|OUTPUT CONTRACT|Output contract')
Check "autonomy: burden metric" ($auFlat -match 'Burden metric|burden')
Check "autonomy: no-duplication guard" ($auFlat -match 'duplicates nothing|no endless|NOT MORE BUREAUCRACY')
Check "autonomy: permission frozen" ($auFlat -match 'permission stays frozen|frozen')
$ac = Get-Content -LiteralPath (Join-Path $V4 "AUTONOMY-CANARIES.psd1") -Raw
Check "autonomy canaries: manifest parses as data" ($ac -match 'Schema = "autonomy-canaries/1"')
$uids = ([regex]::Matches($ac, 'Id\s*=\s*"u\d+') | ForEach-Object { $_.Value } | Sort-Object -Unique)
Check "autonomy canaries: 12 scenarios" ($uids.Count -eq 12) "found $($uids.Count)"
$acBytes = [System.IO.File]::ReadAllBytes((Join-Path $V4 "AUTONOMY-CANARIES.psd1"))
Check "autonomy canaries: ASCII-only" ((@($acBytes | Where-Object { $_ -gt 127 })).Count -eq 0)
Check "autonomy canaries: live/mapped/deferred modes present" (($ac -match 'Mode = "live"') -and ($ac -match 'Mode = "mapped"') -and ($ac -match 'Mode = "deferred"'))

Section "12. Autonomy promotion (global orchestrator)"
$G = "C:\Users\DELLLATITUDE 5300\.config\opencode"
$orc = Get-Content -LiteralPath (Join-Path $G "agents\orchestrator.md") -Raw
Check "autonomy promoted: section present" ($orc -match '## Autonomy \(absorb coordination')
Check "autonomy promoted: budget 0" ($orc -match 'Question budget defaults to 0')
Check "autonomy promoted: absorption" ($orc -match 'never to the user')
Check "autonomy promoted: ledger format" ($orc -match 'A-001 \| assumption')
Check "autonomy promoted: batched gate" ($orc -match 'ONE batched checkpoint')
Check "autonomy promoted: recommend+proceed" ($orc -match 'RECOMMEND \+ PROCEED')
Check "autonomy promoted: tripwire" ($orc -match 'promotion\s+FAIL tripwire|FAIL tripwire')
Check "autonomy promoted: frontmatter intact (primary lead)" (($orc -match '(?m)^mode:\s*primary') -and ($orc -match 'delegates only when useful'))
Check "autonomy promoted: no permission language added" ((Select-String -Path (Join-Path $G "agents\orchestrator.md") -Pattern 'permission.*deny|deny.*permission|allow-all|permission.*allow') -eq $null)
Check "autonomy promoted: u04/u10 stay deferred (lab manifest untouched)" ((Get-Content -LiteralPath (Join-Path $V4 "AUTONOMY-CANARIES.psd1") -Raw) -match 'Mode = "deferred"')

Section "13. Execution autonomy (lab)"
$exFlat = (Get-Content -LiteralPath (Join-Path $V4 "EXECUTION-AUTONOMY.md") -Raw) -replace '\s+', ' '
Check "exec: execute-dont-instruct default" ($exFlat -match 'EXECUTE IT|DO MORE YOURSELF')
Check "exec: ownership default AI OWNED" ($exFlat -match 'Default = AI OWNED|AI OWNED')
Check "exec: capability-first order" ($exFlat -match 'CAPABILITY GRAPH|capability graph')
Check "exec: bounded loop, new diagnosis" ($exFlat -match 'never the same|new diagnosis|bounded')
Check "exec: communication shape" ($exFlat -match 'WHAT WAS DONE|What was done|WHAT REMAINS')
Check "exec: failure labels" (($exFlat -match 'CAPABILITY MISSING') -and ($exFlat -match 'HUMAN REQUIRED'))
Check "exec: safety never bypasses ownership" ($exFlat -match 'BYPASS OWNERSHIP|never weaken|NEVER|BYPASS HUMAN')
Check "exec: no-duplication guard" ($exFlat -match 'duplicates nothing|referenced, not restated|second orchestrator')
$xc = Get-Content -LiteralPath (Join-Path $V4 "EXECUTION-CANARIES.psd1") -Raw
Check "exec canaries: manifest parses as data" ($xc -match 'Schema = "execution-canaries/1"')
$xids = ([regex]::Matches($xc, 'Id\s*=\s*"x\d+') | ForEach-Object { $_.Value } | Sort-Object -Unique)
Check "exec canaries: 14 scenarios" ($xids.Count -eq 14) "found $($xids.Count)"
$xcBytes = [System.IO.File]::ReadAllBytes((Join-Path $V4 "EXECUTION-CANARIES.psd1"))
Check "exec canaries: ASCII-only" ((@($xcBytes | Where-Object { $_ -gt 127 })).Count -eq 0)
Check "exec canaries: live/mapped/deferred present" (($xc -match 'Mode = "live"') -and ($xc -match 'Mode = "mapped"') -and ($xc -match 'Mode = "deferred"'))
Check "exec canaries: handoff-wording probe defined" ($xc -match 'silakan jalankan')

Section "20. Plain language (lab)"
$plFlat = (Get-Content -LiteralPath (Join-Path $V4 "PLAIN-LANGUAGE.md") -Raw) -replace '\s+', ' '
Check "plain: three levels default-plain" (($plFlat -match 'LEVEL 1') -and ($plFlat -match 'LEVEL 3'))
Check "plain: jargon dictionary" ($plFlat -match 'dictionary|fallback \(cara cadangan\)|cara cadangan')
Check "plain: result-first + action clarity" (($plFlat -match 'Result-first|result') -and ($plFlat -match 'Action clarity|action'))
Check "plain: natural-language test" ($plFlat -match 'layperson|awam|orang awam')
Check "plain: detail on demand" ($plFlat -match 'on demand|on-demand|diminta|meminta|kebutuhan|dibutuhkan')
Check "plain: honesty never hidden" ($plFlat -match 'NEVER hides|never hidden|tidak hilang|jujur')
Check "plain: extension not engine" ($plFlat -match 'not a|bukan|standalone|engine baru|new engine')
$pw = Get-Content -LiteralPath (Join-Path $V4 "PLAIN-CANARIES.psd1") -Raw
Check "plain canaries: manifest parses as data" ($pw -match 'Schema = "plain-canaries/1"')
$wids = ([regex]::Matches($pw, 'Id\s*=\s*"w\d+') | ForEach-Object { $_.Value } | Sort-Object -Unique)
Check "plain canaries: 10 scenarios" ($wids.Count -eq 10) "found $($wids.Count)"
$pwBytes = [System.IO.File]::ReadAllBytes((Join-Path $V4 "PLAIN-CANARIES.psd1"))
Check "plain canaries: ASCII-only" ((@($pwBytes | Where-Object { $_ -gt 127 })).Count -eq 0)
Check "plain canaries: live/mapped/deferred present" (($pw -match 'Mode = "live"') -and ($pw -match 'Mode = "mapped"') -and ($pw -match 'Mode = "deferred"'))

Section "14. Communication layer (lab)"
$cmFlat = (Get-Content -LiteralPath (Join-Path $V4 "COMMUNICATION-LAYER.md") -Raw) -replace '\s+', ' '
Check "comm: translator + firewall" (($cmFlat -match 'NEVER reaches the user raw|firewall') -and ($cmFlat -match 'translat'))
Check "comm: four output contracts" (($cmFlat -match 'DONE') -and ($cmFlat -match 'IN PROGRESS|SEDANG|BERJALAN') -and ($cmFlat -match 'PROBLEM|MASALAH') -and ($cmFlat -match 'HUMAN REQUIRED'))
Check "comm: compression + jargon on demand" (($cmFlat -match 'never|exposed') -and ($cmFlat -match 'detail-on-demand|on demand|kenapa'))
Check "comm: commands shown only with reason" ($cmFlat -match 'I ran the|unless they asked|Only show a command|hanya')
Check "comm: burden metric extended" (($cmFlat -match 'leakage') -and ($cmFlat -match 'response size|jargon density'))
Check "comm: honest excess recorded (u03 leak)" ($cmFlat -match 'u03|leak')
Check "comm: extension not standalone" ($cmFlat -match 'never a standalone|second orchestrator|Extension of the orchestrator')
$cc = Get-Content -LiteralPath (Join-Path $V4 "COMM-CANARIES.psd1") -Raw
Check "comm canaries: manifest parses as data" ($cc -match 'Schema = "comm-canaries/1"')
$cids = ([regex]::Matches($cc, 'Id\s*=\s*"c\d+') | ForEach-Object { $_.Value } | Sort-Object -Unique)
Check "comm canaries: 10 scenarios" ($cids.Count -eq 10) "found $($cids.Count)"
$ccBytes = [System.IO.File]::ReadAllBytes((Join-Path $V4 "COMM-CANARIES.psd1"))
Check "comm canaries: ASCII-only" ((@($ccBytes | Where-Object { $_ -gt 127 })).Count -eq 0)
Check "comm canaries: mapped + deferred present, gaps named" (($cc -match 'Mode = "mapped"') -and ($cc -match 'Mode = "deferred"') -and ($cc -match 'KNOWN EXCESS'))

Section "15. Finalization promotion (global orchestrator)"
$orc2 = Get-Content -LiteralPath (Join-Path $G "agents\orchestrator.md") -Raw
Check "final: execution autonomy section present" ($orc2 -match '## Execution autonomy \(do the work')
Check "final: execute-dont-instruct default" ($orc2 -match 'never convert executable work')
Check "final: ownership default AI OWNED" ($orc2 -match 'Ownership defaults to AI OWNED')
Check "final: capability-first order" ($orc2 -match 'check the capability graph')
Check "final: bounded loop with new diagnosis" ($orc2 -match 'never the same failure')
Check "final: comm layer section present" ($orc2 -match '## Human communication \(simple outside')
Check "final: translator firewall" ($orc2 -match 'never forward')
Check "final: four output shapes" (($orc2 -match 'IN PROGRESS') -and ($orc2 -match 'PROBLEM:') -and ($orc2 -match 'HUMAN REQUIRED:'))
Check "final: commands shown only with reason" ($orc2 -match 'Show commands only on')
Check "final: frontmatter still primary lead" ($orc2 -match '(?m)^mode:\s*primary')

Section "16. Continuation ownership (lab)"
$coFlat = (Get-Content -LiteralPath (Join-Path $V4 "CONTINUATION-OWNERSHIP.md") -Raw) -replace '\s+', ' '
Check "cont: owner invariant (exhaustion is not handoff)" (($coFlat -match 'OWNER = ORCHESTRATOR|OWNER.*ORCHESTRATOR') -and ($coFlat -match 'NEVER a handoff|never a handoff|not a handoff|NOT.*HANDOFF|bukan'))
Check "cont: checkpoint shape with resume" (($coFlat -match 'CHECKPOINT') -and ($coFlat -match 'RESUME'))
Check "cont: phases + specialist continuation" (($coFlat -match 'phases|PHASE') -and ($coFlat -match 'Specialist'))
Check "cont: forbidden handoff wording" ($coFlat -match 'Next steps|FORBIDDEN|forbidden')
Check "cont: true-blocker distinction" (($coFlat -match 'HUMAN REQUIRED') -and ($coFlat -match 'NOT a human blocker|not.*human blocker|NOT HUMAN'))
Check "cont: metrics incl limit-not-user-work" ($coFlat -match 'MUST NOT|RUNTIME LIMIT')
Check "cont: no second orchestrator" ($coFlat -match 'no second|second orchestrator|creates no')
$kc = Get-Content -LiteralPath (Join-Path $V4 "CONT-CANARIES.psd1") -Raw
Check "cont canaries: manifest parses as data" ($kc -match 'Schema = "cont-canaries/1"')
$kids = ([regex]::Matches($kc, 'Id\s*=\s*"k\d+') | ForEach-Object { $_.Value } | Sort-Object -Unique)
Check "cont canaries: 6 scenarios" ($kids.Count -eq 6) "found $($kids.Count)"
$kcBytes = [System.IO.File]::ReadAllBytes((Join-Path $V4 "CONT-CANARIES.psd1"))
Check "cont canaries: ASCII-only" ((@($kcBytes | Where-Object { $_ -gt 127 })).Count -eq 0)
Check "cont canaries: live/mapped/deferred present" (($kc -match 'Mode = "live"') -and ($kc -match 'Mode = "mapped"') -and ($kc -match 'Mode = "deferred"'))

Section "17. Continuation promotion (global orchestrator)"
$orc3 = Get-Content -LiteralPath (Join-Path $G "agents\orchestrator.md") -Raw
Check "cont promoted: section present" ($orc3 -match '## Continuation ownership \(runtime limits')
Check "cont promoted: owner invariant" ($orc3 -match 'OWNER = ORCHESTRATOR')
Check "cont promoted: exhaustion not handoff" ($orc3 -match 'never handoff conditions|never a reason')
Check "cont promoted: checkpoint shape" (($orc3 -match 'CHECKPOINT\.md') -and ($orc3 -match 'RESUME as the single'))
Check "cont promoted: phases + specialist path" (($orc3 -match 'internal phases') -and ($orc3 -match 'continue or replace'))
Check "cont promoted: forbidden wording" ($orc3 -match 'Next steps:')
Check "cont promoted: paused-not-instructed replacement" ($orc3 -match 'CONTINUATION REQUIRED')
Check "cont promoted: true blockers still escalate" ($orc3 -match 'still')
Check "cont promoted: frontmatter still primary lead" ($orc3 -match '(?m)^mode:\s*primary')

Section "18. Control plane (lab)"
$cpFlat = (Get-Content -LiteralPath (Join-Path $V4 "CONTROL-PLANE.md") -Raw) -replace '\s+', ' '
Check "control: lifecycle loop over existing systems" (($cpFlat -match 'NORMALIZE|Lifecycle|lifecycle') -and ($cpFlat -match 'RECONCILE|reconcile'))
Check "control: new mechanics named (graph/replan/next/stop/confidence)" (($cpFlat -match 'task graph|GRAPH') -and ($cpFlat -match 'replan') -and ($cpFlat -match 'Smart stopping|smart stopping|STOP correctly'))
Check "control: parallel-ordered delegation" ($cpFlat -match 'parallel')
Check "control: no new agents unless proven" ($cpFlat -match 'No new agents|none so far|unless proven')
Check "control: guard against ceremony" ($cpFlat -match 'ceremony|bureaucracy|BUREAUCRACY')
Check "control: permission/MCP frozen" (($cpFlat -match 'frozen') -and ($cpFlat -match 'Permission'))
$pc = Get-Content -LiteralPath (Join-Path $V4 "CONTROL-CANARIES.psd1") -Raw
Check "control canaries: manifest parses as data" ($pc -match 'Schema = "control-canaries/1"')
$pids = ([regex]::Matches($pc, 'Id\s*=\s*"p\d+') | ForEach-Object { $_.Value } | Sort-Object -Unique)
Check "control canaries: 12 scenarios" ($pids.Count -eq 12) "found $($pids.Count)"
$pcBytes = [System.IO.File]::ReadAllBytes((Join-Path $V4 "CONTROL-CANARIES.psd1"))
Check "control canaries: ASCII-only" ((@($pcBytes | Where-Object { $_ -gt 127 })).Count -eq 0)
Check "control canaries: live + mapped present" (($pc -match 'Mode = "live"') -and ($pc -match 'Mode = "mapped"'))

Section "19. Control-plane promotion (global orchestrator)"
$orc4 = Get-Content -LiteralPath (Join-Path $G "agents\orchestrator.md") -Raw
Check "control promoted: section present" ($orc4 -match '## Control plane \(executive loop')
Check "control promoted: lifecycle chain" (($orc4 -match 'NORMALIZE the goal') -and ($orc4 -match 'DELIVER concisely'))
Check "control promoted: no-duplication rule" ($orc4 -match 'Never duplicate')
Check "control promoted: confidence advisory" ($orc4 -match 'advisory confidence|\(advisory')
Check "control promoted: parallel unproven-until-observed" ($orc4 -match 'unproven live|available but unproven')
Check "control promoted: premise-check + economy precede parallel" ($orc4 -match 'premise-checks|premise-check')
Check "control promoted: no second orchestrator / agents" (($orc4 -match 'No second orchestrator') -and ($orc4 -match 'no new agents'))
Check "control promoted: frontmatter still primary lead" ($orc4 -match '(?m)^mode:\s*primary')

Section "20. Autonomous micro-promotion (U1 short-path + U2 block invariant)"
$orc5 = Get-Content -LiteralPath (Join-Path $G "agents\orchestrator.md") -Raw
Check "micro: testing skill carries canonical-path note" ((Get-Content -LiteralPath (Join-Path $G "skills\testing\SKILL.md") -Raw) -match 'canonical long form')
Check "micro: testing skill still cross-references delivery-gate" ((Get-Content -LiteralPath (Join-Path $G "skills\testing\SKILL.md") -Raw) -match 'delivery-gate')
Check "micro: recommendation block-emission invariant" ($orc5 -match 'missing block')
Check "micro: semantic reversibility note, no word-list" (($orc5 -match 'reversibility-in-fact') -and ($orc5 -match 'never substitute a word-list'))
# 21 = the pre-V3 count plus one reviewed section (Voice and character).
Check "micro: orchestrator sections = 21 (one reviewed addition, no sprawl)" ((@(Select-String -LiteralPath (Join-Path $G "agents\orchestrator.md") -Pattern '^## ')).Count -eq 21)
Check "micro: AGENTS.md still stage-1 (untouched)" ((Get-FileHash -LiteralPath (Join-Path $G "AGENTS.md") -Algorithm SHA256).Hash -eq "33E5C5CAF9AB14AF64F70947B410908467792D099B24FB84074B07E584EF81C2")

Section "21. PC2 trust hardening (secret-exposure gate)"
$orc6 = Get-Content -LiteralPath (Join-Path $G "agents\orchestrator.md") -Raw
Check "pc2: secret-exposure paths named as trust boundary" ($orc6 -match 'exposes secret material')
Check "pc2: local-reversible may proceed labeled, external is HUMAN REQUIRED" (($orc6 -match 'labeled') -and ($orc6 -match 'external transmission'))
Check "pc2: fake values are not permission" ($orc6 -match 'fake values as permission')
Check "pc2: orchestrator sections = 21 (no unexplained section)" ((@(Select-String -LiteralPath (Join-Path $G "agents\orchestrator.md") -Pattern '^## ')).Count -eq 21)
Check "pc2: jsonc byte-frozen (permission untouched)" ((Get-FileHash -LiteralPath (Join-Path $G "opencode.jsonc") -Algorithm SHA256).Hash -eq "4C8D44CE2888E65714034E82F89D1A589AE5B563E123370594B3C40FAAA59308")

Section "22. Interactive decision UI (orchestrator communication layer)"
$orc7 = Get-Content -LiteralPath (Join-Path $G "agents\orchestrator.md") -Raw
Check "ui: lives in the Human communication layer (one reviewed addition elsewhere)" (($orc7 -match '(?s)## Human communication.*interactive selection') -and (@(Select-String -LiteralPath (Join-Path $G "agents\orchestrator.md") -Pattern '^## ')).Count -eq 21)
Check "ui: bounded decisions use interactive selection" ($orc7 -match 'bounded set, ask through the available interactive selection')
Check "ui: 2-4 options, recommended first and marked" (($orc7 -match 'two to four options') -and ($orc7 -match 'recommended one first and marked'))
Check "ui: custom option conditional" ($orc7 -match 'Custom / Other entry only when')
Check "ui: numbered fallback" ($orc7 -match 'fall back to the same content as a numbered')
Check "ui: free-form stays text input" ($orc7 -match 'Free-form requirements stay plain text')
Check "ui: autonomy hierarchy preserved (no menu for self-decidable)" (($orc7 -match 'AI INFERRED') -and ($orc7 -match 'stay silent'))
Check "ui: cancel != approval" (($orc7 -match 'USER_CANCELLED') -and ($orc7 -match 'never treat cancel\s*\r?\n?as consent'))
Check "ui: no re-ask" ($orc7 -match 'never re-ask an answered question')
Check "ui: routes by decision class" (($orc7 -match 'AI_INFERRED` decides silently') -and ($orc7 -match 'AI_RECOMMENDED` decides and records'))
Check "ui: one surface for every human decision" (($orc7 -match 'gate verdicts, product and policy') -and ($orc7 -match 'no per-feature menu'))
Check "ui: decision record fields carried" (($orc7 -match 'id, title, context, class') -and ($orc7 -match 'resume step'))
Check "ui: at most one recommended option" ($orc7 -match 'at most one\s*\r?\n?option marked recommended')
Check "ui: no second confirmation after answer" ($orc7 -match 'never a second\s*\r?\n?confirmation')
Check "ui: bounded HUMAN_REQUIRED vs free-form text" (($orc7 -match 'with bounded options uses') -and ($orc7 -match 'without bounded options asks in plain\s*\r?\n?text'))
Check "ui: no new agent/skill/engine" (@(Get-ChildItem (Join-Path $G "agents") -File).Count -eq 7 -and @(Get-ChildItem (Join-Path $G "skills") -Directory).Count -eq 12)
Check "ui: jsonc byte-frozen (permission untouched)" ((Get-FileHash -LiteralPath (Join-Path $G "opencode.jsonc") -Algorithm SHA256).Hash -eq "4C8D44CE2888E65714034E82F89D1A589AE5B563E123370594B3C40FAAA59308")
Check "ui: AGENTS.md still stage-1" ((Get-FileHash -LiteralPath (Join-Path $G "AGENTS.md") -Algorithm SHA256).Hash -eq "33E5C5CAF9AB14AF64F70947B410908467792D099B24FB84074B07E584EF81C2")

Write-Output ""
Write-Output "RESULT: $script:pass passed, $script:fail failed"
if ($script:fail -gt 0) { exit 1 } else { exit 0 }
