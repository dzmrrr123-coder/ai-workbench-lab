# verify-evidence-ledger.ps1 - does this evidence survive the truth rules?
#
# Run: powershell -ExecutionPolicy Bypass -File verify-evidence-ledger.ps1 [-Ledger <file>]
#
# A schema is documentation. A schema nobody executes is decoration.
#
# This checks a real evidence ledger against the anti-fabrication rules in
# evidence-contract.json. Its whole job is to turn "don't fabricate" from a
# promise into a red line, because an invented survey result is the fastest way
# to lose a competition and the easiest mistake to make by accident.
#
# It does NOT decide whether evidence is TRUE. It decides whether the record is
# honest about what it is -- including, crucially, when it is NOT evidence.

$ErrorActionPreference = "Continue"
$Lab = Split-Path -Parent $MyInvocation.MyCommand.Path
$ContractPath = Join-Path $Lab "evidence-contract.json"

$LedgerPath = ""
foreach ($a in $args) { if ($a -like "--Ledger=*") { $LedgerPath = $a.Substring(9) } }
if (-not $LedgerPath) { $LedgerPath = Join-Path $Lab "ledger.honest.json" }

$script:pass = 0; $script:fail = 0; $script:nv = 0
function Check([string]$n, [bool]$c, [string]$d = "") {
  if ($c) { $script:pass++; Write-Output "PASS  $n" } else { $script:fail++; Write-Output "FAIL  $n  $d" }
}
function NotVerified([string]$n, [string]$r) { $script:nv++; Write-Output "NOTVERIFIED  $n  -- $r" }
function Block([string]$id, [string]$why, [string]$what) {
  $script:fail++
  Write-Output "BLOCK  $id  $what"
  Write-Output "       $why"
}
function Section([string]$t) { Write-Output ""; Write-Output "== $t ==" }

Section "0. Contract and ledger"
Check "the evidence contract exists" (Test-Path $ContractPath) "missing: $ContractPath"
if (-not (Test-Path $ContractPath)) { Write-Output "RESULT: ABORTED"; exit 2 }
$C = Get-Content $ContractPath -Raw | ConvertFrom-Json
Write-Output ("      contract: " + (Split-Path $ContractPath -Leaf) + "  v" + $C._version)

if (-not (Test-Path $LedgerPath)) {
  NotVerified "a ledger to check" "no ledger at $LedgerPath -- nothing can be validated yet"
  Write-Output ""
  Write-Output "RESULT: NOT VERIFIED (no ledger)"
  exit 3
}
$raw = Get-Content $LedgerPath -Raw
try { $L = $raw -replace '^\uFEFF', '' | ConvertFrom-Json } catch {
  Check "the ledger parses as JSON" $false $_.Exception.Message
  Write-Output "RESULT: NOT VERIFIED (unparsable ledger)"; exit 2
}
Check "the ledger parses as JSON" $true
$recs = @($L.records)
Write-Output ("      ledger  : " + (Split-Path $LedgerPath -Leaf) + "  " + $recs.Count + " record(s)")
Write-Output ("      problem : " + $(if ($L.problem) { $L.problem } else { "(not stated)" }))

Section "1. Shape: does every record declare what it is?"
$required = @($C.fields.PSObject.Properties | Where-Object { $_.Value.required -eq $true } | ForEach-Object { $_.Name })
foreach ($r in $recs) {
  $missing = @($required | Where-Object { $v = $r.$_; ($null -eq $v) -or ($v -eq '') })
  if ($missing.Count -gt 0) {
    $script:fail++; Write-Output ("FAIL  record " + $r.id + " is missing: " + ($missing -join ', '))
  } else {
    $script:pass++; Write-Output ("PASS  record " + $r.id + " declares " + $required.Count + " required fields")
  }
}
$badType    = @($recs | Where-Object { @($C.fields.type.values) -notcontains $_.type })
$badProv    = @($recs | Where-Object { @($C.fields.provenance.values) -notcontains $_.provenance })
$badStrength= @($recs | Where-Object { @($C.fields.strength.values) -notcontains $_.strength })
$badStatus  = @($recs | Where-Object { @($C.fields.status.values) -notcontains $_.status })
Check "every type is a recognised one"     ($badType.Count -eq 0)     (($badType.id) -join ', ')
Check "every provenance is declared"        ($badProv.Count -eq 0)     (($badProv.id) -join ', ')
Check "every strength is declared"          ($badStrength.Count -eq 0) (($badStrength.id) -join ', ')
Check "every status is declared"            ($badStatus.Count -eq 0)   (($badStatus.id) -join ', ')

Section "2. F1-F6: the anti-fabrication rules"
$surveys = @($recs | Where-Object { $_.type -eq 'survey' -or $_.type -eq 'interview' })
$noN = @($surveys | Where-Object { $null -eq $_.sample -or $null -eq $_.sample.n -or [int]$_.sample.n -le 0 })
if ($noN.Count -gt 0) {
  Block "F1" ($C.fabricationRules | Where-Object { $_.id -eq 'F1' }).why ("record(s) " + ($noN.id -join ', ') + " claim survey/interview evidence with no respondent count")
} else { Check "F1 every survey/interview states how many people" ($true) }

# Quoted speech does not always arrive in quotation marks -- Indonesian field
# notes usually contain plain sentences in a student's voice. So the rule is
# not "did it use quotes" but "is there a long attributed-to-a-person passage
# and is its origin named". An earlier version only looked for quotation marks
# and let a fabricated quote through; an adversarial ledger proved it.
$spoken = @($recs | Where-Object { $_.notes -and $_.notes.Length -gt 90 -and ($_.notes -match '(?i)\b(bilang|kata|mengatakan|menurut|claims?|says?|told me)\b') })
$untraceable = @($spoken | Where-Object { $_.notes -notmatch 'ILLUSTRATIVE' -and $_.notes -notmatch '(?i)\bsource\s*:' })
if ($untraceable.Count -gt 0) {
  Block "F2" ($C.fabricationRules | Where-Object { $_.id -eq 'F2' }).why ("record(s) " + ($untraceable.id -join ', ') + " contain attributed speech whose origin is neither named nor marked ILLUSTRATIVE")
} else { Check "F2 any attributed speech names its source or is marked ILLUSTRATIVE" ($true) }

$aiDirect = @($recs | Where-Object { $_.provenance -eq 'AI-INFERRED' -and $_.strength -eq 'DIRECT' })
if ($aiDirect.Count -gt 0) {
  Block "F3" ($C.fabricationRules | Where-Object { $_.id -eq 'F3' }).why ("record(s) " + ($aiDirect.id -join ', ') + " claim DIRECT evidence while being AI reasoning")
} else { Check "F3 no AI-inferred record claims DIRECT evidence" ($true) }

$highConf = @($recs | Where-Object { $_.confidence -eq 'high' -and $_.strength -ne 'DIRECT' })
if ($highConf.Count -gt 0) {
  Block "F4" ($C.fabricationRules | Where-Object { $_.id -eq 'F4' }).why ("record(s) " + ($highConf.id -join ', ') + " self-declare high confidence without DIRECT first-hand evidence")
} else { Check "F4 high confidence requires DIRECT evidence" ($true) }

$assumptions = @($recs | Where-Object { $_.strength -eq 'ASSUMPTION' })
$assumptions | ForEach-Object { Write-Output ("      note: " + $_.id + " is an ASSUMPTION and must not be counted toward validation") }
$contradictions = @($recs | Where-Object { $_.status -eq 'CONTRADICTED' })
if ($contradictions.Count -gt 0) {
  Write-Output ("      WARNING F7: " + ($contradictions.id -join ', ') + " is CONTRADICTED and must be shown, not omitted")
  $script:nv++
}

Section "3. V1-V4: what may now be said about the problem"
$direct = @($recs | Where-Object { $_.strength -eq 'DIRECT' -and $_.provenance -ne 'AI-INFERRED' })
$confl  = @($recs | Where-Object { $_.status -eq 'CONTRADICTED' }).Count
$totalN = @($surveys | Where-Object { $_.sample -and $_.sample.n } | ForEach-Object { [int]$_.sample.n } | Measure-Object -Sum).Sum
if ($null -eq $totalN) { $totalN = 0 }

if ($direct.Count -eq 0) {
  Check "V1 no DIRECT evidence, so the problem may only be called HYPOTHESISED" ($L.validationClaim -in @('HYPOTHESISED','')) ("ledger claims: '" + $L.validationClaim + "'")
} elseif ($surveys.Count -eq 0) {
  Check "V2 observed first-hand but not surveyed, so 'validated' is not available" ($L.validationClaim -ne 'VALIDATED') ("ledger claims: '" + $L.validationClaim + "'")
} else {
  Check "V4 validation is earned: DIRECT present, surveyed, nothing contradicted, nothing fabricated" (($confl -eq 0) -and ($noN.Count -eq 0) -and ($aiDirect.Count -eq 0) -and ($highConf.Count -eq 0)) "contradictions=$confl  missing-n=$($noN.Count)  AI-as-DIRECT=$($aiDirect.Count)  unjustified-high=$($highConf.Count)"
}
Write-Output ("      DIRECT records: " + $direct.Count + " / " + $recs.Count + "   |   respondent count: " + $totalN + "   |   contradictions: " + $confl)
Write-Output ("      ledger validation claim: '" + $(if ($L.validationClaim) { $L.validationClaim } else { "(none)" }) + "'")

Section "4. Gaps the team still owes evidence for"
$hypotheses = @($recs | Where-Object { $_.status -eq 'HYPOTHESIS' })
if ($hypotheses.Count -gt 0) {
  Write-Output ("      " + $hypotheses.Count + " record(s) are HYPOTHESIS: " + ($hypotheses.id -join ', '))
  Write-Output "      These are NOT validation. They are what the team still has to test."
}
NotVerified "whether the evidence is TRUE" "no check here can confirm that. It only confirms the record is honest about what it is."

Write-Output ""
Write-Output "=============================================================="
Write-Output " WHAT THIS DOES NOT DO"
Write-Output "=============================================================="
Write-Output "  - verify that an interview actually happened"
Write-Output "  - judge whether a conclusion follows from the evidence"
Write-Output "  - stop a team deciding something the ledger never asked about"
Write-Output "  - replace the team's judgement about their own problem"
Write-Output ""
if ($script:fail -gt 0) {
  Write-Output "RESULT: $script:pass passed, $script:fail BLOCKED, $script:nv noted"
  Write-Output "This ledger may not be used to support a claim until the blocks above are resolved."
  exit 1
} else {
  Write-Output "RESULT: $script:pass passed, 0 blocked, $script:nv noted"
  exit 0
}