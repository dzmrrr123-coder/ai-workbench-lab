# verify-anti-fabrication.ps1 - do the anti-fabrication checkers actually catch lies?
#
# Run: powershell -ExecutionPolicy Bypass -File verify-anti-fabrication.ps1
#
# A checker that has only ever been invoked against honest input proves nothing
# about its ability to block a fabricated one. All three checkers in this
# directory passed every run they were given, while the fixtures built to defeat
# them -- ledger.fabricated.json, problem-brief.weak.json, solution.bloated.json
# -- were referenced by no script and no suite anywhere in the lab. The
# capability existed; the assertion that it exists did not.
#
# This suite fires each checker at its adversarial fixture and requires a block.
# Without it, emptying a lookup or relaxing a rule would leave the gate green,
# because the honest fixtures never exercise the rule that caught the lie.

$ErrorActionPreference = "Continue"
$Lab = Split-Path -Parent $MyInvocation.MyCommand.Path

$script:pass = 0; $script:fail = 0
function Check([string]$n, [bool]$c, [string]$d = "") {
  if ($c) { $script:pass++; Write-Output "PASS  $n" } else { $script:fail++; Write-Output "FAIL  $n  $d" }
}
function Section([string]$t) { Write-Output ""; Write-Output "== $t ==" }

# Run a checker as a child process on purpose: the exit code is the contract
# wb-check and the gate rely on, so asserting against the process boundary is
# what proves that contract rather than an in-process function call.
function Invoke-Checker([string]$Script, [string[]]$CheckerArgs) {
  $p = Join-Path $Lab $Script
  if (-not (Test-Path -LiteralPath $p)) {
    return [pscustomobject]@{ exitCode = -1; blocks = 0; summary = "checker missing: $Script" }
  }
  $o = & powershell -NoProfile -ExecutionPolicy Bypass -File $p @CheckerArgs 2>&1
  $code = $LASTEXITCODE
  $s = ($o | Out-String)
  [pscustomobject]@{
    exitCode = $code
    blocks   = ([regex]::Matches($s, '(?m)^BLOCK ')).Count
    summary  = ([regex]::Match($s, '(?m)^(TOTAL|RESULT):.*$')).Value.Trim()
  }
}

Section "1. each checker blocks the fixture built to defeat it"
$shots = @(
  @{ name = "evidence ledger blocks ledger.fabricated.json"
     script = "verify-evidence-ledger.ps1"
     args = @("--Ledger=" + (Join-Path $Lab "ledger.fabricated.json")) },
  @{ name = "problem brief blocks problem-brief.weak.json"
     script = "verify-problem-brief.ps1"
     args = @("--Brief=" + (Join-Path $Lab "problem-brief.weak.json")) },
  @{ name = "solution MVP blocks solution.bloated.json"
     script = "verify-solution-mvp.ps1"
     args = @("--Solution=" + (Join-Path $Lab "solution.bloated.json")) }
)
foreach ($sh in $shots) {
  $r = Invoke-Checker $sh.script $sh.args
  Write-Output ("      {0}: exit={1} BLOCK={2}  {3}" -f $sh.script, $r.exitCode, $r.blocks, $r.summary)
  # Blocked, not merely non-zero: a missing fixture or a crash would also exit
  # non-zero, and neither would mean the rule fired.
  Check $sh.name (($r.exitCode -ne 0) -and ($r.blocks -ge 1)) ("expected a block; got exit=$($r.exitCode) BLOCK=$($r.blocks)")
}

Write-Output ""
Write-Output ("RESULT: {0} passed, {1} failed" -f $script:pass, $script:fail)
if ($script:fail -gt 0) { exit 1 } else { exit 0 }
