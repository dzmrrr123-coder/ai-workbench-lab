# wb-check.ps1 - ONE command for every gate suite, plus the workbench's first
# latency measurement.
#
# Run:  powershell -ExecutionPolicy Bypass -File wb-check.ps1
#       powershell -ExecutionPolicy Bypass -File wb-check.ps1 -Full   (adds slow packaging/lifecycle suites)
#
# WHY THIS EXISTS (2026-10-02)
#
# RELEASE-GATE.md rule 1 says a suite that was not run is NOT VERIFIED, never
# omitted -- and it exists because a guard that no release runs is decoration.
# The failure it prevented is real, but the fix was documentation. Documentation
# is exactly what gets skipped when five suites have to be invoked by hand from
# five different directories, so the same omission can still happen silently.
#
# It already nearly happened during the D2 change in this very session: editing
# AGENTS.md invalidated every suite that reads it, and which suites those were had
# to be worked out by hand. Getting that wrong produces a report whose evidence
# set is incomplete -- the exact failure the Truth Engine exists to prevent.
#
# So this file does three things:
#   1. runs every gate suite, in order, and fails if any of them fails
#   2. detects WHICH suites read the floor, by inspecting the scripts themselves
#      rather than trusting a hand-maintained list that will rot
#   3. measures each suite's wall-clock duration, which is the first latency
#      figure this workbench has ever recorded
#
# HONEST SCOPE
# This measures how long the CHECKS take. That is not how long the workbench
# makes the worker's life faster, and it is not a productivity metric. It is the
# only one of those that can be measured honestly without watching a person.
# Nothing here is transmitted anywhere; timings and hashes stay on this machine.

$ErrorActionPreference = "Continue"
$Lab = Split-Path -Parent $MyInvocation.MyCommand.Path
$Global_ = Join-Path $env:USERPROFILE ".config\opencode"
$StateFile = Join-Path $Lab "wb-check-state.json"

# Gate suites. `core` always runs; `full` are the slow packaging/lifecycle ones
# that build archives and are not needed to answer "is it green right now".
$coreSuites = @(
  # The workbench audits ITSELF here. This suite was missing until 2026-10-11,
  # which is why wb-audit.ps1 could sit at 7 FAIL in the global config without
  # anyone noticing: it existed, it worked, nothing ran it.
  @{ name = "wb-audit"; path = (Join-Path $Global_ "scripts\wb-audit.ps1"); why = "the global workbench audits itself: frontmatter, dangling refs, tripwires" },
  @{ name = "verify";              path = "verify.ps1";                                  why = "floor bloat guard, agent anchors, headings, canary manifest" },
  @{ name = "truthfulness";        path = "truthfulness-hardening\verify-truthfulness.ps1"; why = "87 claim-ladder / autonomy / dangling-reference checks" },
  @{ name = "outcome";             path = "outcome-engineering\verify-outcome.ps1";       why = "overlay checks, headroom, autonomy counterweight" },
  @{ name = "reality";             path = "reality-gate\verify-reality.ps1";              why = "rendered-reality detectors (instrument self-test)" },
  @{ name = "design-v3";           path = "adaptive-human-experience-v3\verify-design-v3.ps1"; why = "beginner/advanced response shapes" },
  @{ name = "decision-ui";         path = "interactive-decision-ui\verify-decision-ui.ps1"; why = "decision surface routing and cancel semantics" },
  @{ name = "design-direction";    path = "design-judgment-lab\design-direction-check.ps1"; why = "a design decision was recorded before markup" },
  @{ name = "design-commitment";   path = "design-judgment-lab\design-commitment-check.ps1"; why = "the direction reached the source" },
  @{ name = "track-belajar";       path = "reality-gate\verify-track-belajar.ps1"; why = "the reference implementation survives a real render" },
  @{ name = "skills-spec";         path = "skills-spec\verify-skills-spec.ps1";     why = "Agent Skills spec v1.0: name/description required fields and format" },
  @{ name = "evidence-ledger";   path = "hackathon\verify-evidence-ledger.ps1";   why = "anti-fabrication rules against a real honest ledger" },
  @{ name = "problem-brief";     path = "hackathon\verify-problem-brief.ps1";     why = "brief carries evidence and states its validation level" },
  @{ name = "solution-mvp";      path = "hackathon\verify-solution-mvp.ps1";      why = "MVP is cut to a minimum and prioritises honestly" },
  @{ name = "anti-fabrication";  path = "hackathon\verify-anti-fabrication.ps1";  why = "each checker blocks the fixture built to defeat it" }
)
$fullSuites = @(
  @{ name = "lifecycle-drills";    path = "product-maturity-program\verify-lifecycle-drills.ps1"; why = "install / update / rollback / repair drills" },
  @{ name = "release-v15";         path = "real-product-lifecycle\verify-release-v15.ps1"; why = "v1.5.0 packaging, install, rollback, reproducibility" }
)

if ($args -contains "-Full") { $suites = $coreSuites + $fullSuites } else { $suites = $coreSuites }

$floorPath = Join-Path $Global_ "AGENTS.md"
$floorSha = if (Test-Path $floorPath) { (Get-FileHash $floorPath -Algorithm SHA256).Hash } else { "MISSING" }

Write-Output "=============================================================="
Write-Output " GLOBAL AI WORKBENCH - aggregate gate check"
Write-Output "=============================================================="
Write-Output ("floor      : " + (Join-Path $Global_ "AGENTS.md"))
if (Test-Path $floorPath) {
  Write-Output ("floor sha  : " + $floorSha.Substring(0,16))
  Write-Output ("floor lines: " + [System.IO.File]::ReadAllLines($floorPath).Count)
}
Write-Output ("suites     : " + $suites.Count + $(if ($args -contains "-Full") { " (core + full)" } else { " (core only; -Full adds packaging suites)" }))
Write-Output ""

# A suite path may be lab-relative or absolute. The workbench's own audit lives
# in the global config, outside the lab tree, so Join-Path alone cannot reach it
# -- and a gate that cannot see the global workbench is how 7 unnoticed FAILs
# accumulated there.
function Resolve-SuitePath($s) {
    if ([System.IO.Path]::IsPathRooted($s.path)) { return $s.path }
    return (Join-Path $Lab $s.path)
}

# ---------------------------------------------------------------- preflight
$missing = @()
foreach ($s in $suites) { if (-not (Test-Path (Resolve-SuitePath $s))) { $missing += $s.name } }
if ($missing.Count -gt 0) {
  Write-Output "ABORTED - these suites are named but absent, so 'green' would be a lie:"
  $missing | ForEach-Object { Write-Output ("  - " + $_) }
  exit 2
}

# ---------------------------------------------------------------- prior state
$prior = $null
if (Test-Path $StateFile) { $prior = Get-Content $StateFile -Raw | ConvertFrom-Json }

# ---------------------------------------------------------------- run
# Each suite was checked for a shared write path before this ran: distinct
# server ports (reality 8791, track-belajar 8793), distinct temp prefixes
# (rel15 / rel12wr / pcdrill), one evidence file each, and no suite reads
# another's output. Only then do they overlap. The four long suites
# (release-v15 ~31 s, reality ~21 s, track-belajar ~19 s, verify ~17 s) are
# what made the sequential runner take ~105 s; keeping them apart from each
# other is the whole point of the batches below.
#
# Output is still emitted in suite order -- a batch launches together, then
# prints as it is collected -- so the report shape matches the sequential
# runner. Batch size is capped rather than unlimited: reality and track-belajar
# each hold a live Playwright render, and uncapped concurrency would trade wall
# time for a machine-load-dependent result, which is the opposite of what a
# trust check should produce.
$cap = 4
$results = @()
$i = 0
# Wall clock, not the sum of suite durations. Those two numbers were identical
# by construction in the sequential runner; now that suites overlap they diverge
# (sum ~120 s, actual ~57 s). The TOTAL row answers "how long did the gate
# take", so it reports elapsed time.
$runStart = [System.Diagnostics.Stopwatch]::StartNew()
for ($bStart = 0; $bStart -lt $suites.Count; $bStart += $cap) {
  $bEnd = [Math]::Min($bStart + $cap - 1, $suites.Count - 1)
  $batch = @($suites[$bStart..$bEnd])

  $live = @()
  foreach ($s in $batch) {
    $full = Resolve-SuitePath $s
    # Which suites read the floor? Ask the script, do not maintain a list by hand.
    $readsFloor = (Select-String -LiteralPath $full -Pattern 'AGENTS\.md' -Quiet)
    $stale = $false
    if ($prior -and $readsFloor -and $prior.floorSha -and $prior.floorSha -ne $floorSha) {
      $known = $prior.suites | Where-Object { $_.name -eq $s.name }
      if ($known -and $known.floorSha -eq $prior.floorSha) { $stale = $true }
    }
    $so = Join-Path $env:TEMP ("wbchk-" + $PID + "-" + $s.name + ".out")
    $se = Join-Path $env:TEMP ("wbchk-" + $PID + "-" + $s.name + ".err")
    Remove-Item -LiteralPath $so -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath $se -Force -ErrorAction SilentlyContinue
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    # Deliberately the same switches the sequential runner used (profile loaded,
    # no -NoProfile): changing that changes what a suite sees, not just how fast
    # it runs, and would make this comparison meaningless.
    #
    # $full is quoted because it may contain a space. The lab path
    # (C:\laragon\...) has none, so this only bit when a suite pointed outside
    # the lab -- at the global workbench, whose path contains "DELLLATITUDE
    # 5300". Start-Process does not quote -ArgumentList entries for you: the
    # unquoted form became `-File C:\Users\DELLLATITUDE`, powershell exited
    # non-zero with "does not have a .ps1 extension", and the suite reported
    # UNKNOWN. Quoting makes an absolute, space-containing path work.
    $p = Start-Process -FilePath "powershell" `
         -ArgumentList @('-ExecutionPolicy','Bypass','-File',"`"$full`"") `
         -RedirectStandardOutput $so -RedirectStandardError $se `
         -NoNewWindow -PassThru
    # Touch .Handle before waiting. PowerShell 5.1 leaves ExitCode null on a
    # redirected child unless the handle is opened first, and a null exit code
    # reported every green suite as FAIL: failCount parsed to 0, but 0 <> $exit,
    # so the PASS branch never matched. Measured directly -- without this line
    # ExitCode reads NULL; with it, exit 0 and exit 1 both read back correctly.
    $null = $p.Handle
    $live += [pscustomobject]@{ s = $s; p = $p; so = $so; se = $se; sw = $sw
                                readsFloor = $readsFloor; stale = $stale }
  }

  # Stop each clock when ITS process ends, not when we reach it while collecting.
  # Collecting in order would otherwise hand a fast suite the batch's slowest
  # elapsed time, and duration is what the summary table reports.
  $pending = @($live)
  while ($pending.Count -gt 0) {
    $next = @()
    foreach ($l in $pending) {
      if ($l.p.HasExited) { $l.sw.Stop() } else { $next += $l }
    }
    $pending = $next
    if ($pending.Count -gt 0) { Start-Sleep -Milliseconds 40 }
  }

  foreach ($l in $live) {
    $s = $l.s
    $i++
    $exit = $l.p.ExitCode

    $out = @()
    if (Test-Path -LiteralPath $l.so) { $out += @(Get-Content -LiteralPath $l.so) }
    if (Test-Path -LiteralPath $l.se) { $out += @(Get-Content -LiteralPath $l.se) }
    Remove-Item -LiteralPath $l.so -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath $l.se -Force -ErrorAction SilentlyContinue

    Write-Output ("[{0}/{1}] {2}" -f $i, $suites.Count, $s.name)
    Write-Output ("      " + $s.why)
    if ($l.stale) {
      Write-Output ("      NOTE: floor changed since this suite was last green -> its prior result is STALE (AGENTS.md 7.2)")
    }

    # Suites report either "RESULT: n passed, m failed" or "TOTAL: n PASSED: n FAILED: n".
    # Parse the failure COUNT explicitly. An earlier version of this line used
    # `(?i)\b[1-9]\d*\s+failed`, which matches "84 FAILED: 0" -- i.e. it read
    # "84 passed, 0 failed" as a failure. Three green suites were reported red.
    $line = ($out | Where-Object { $_ -match '^(RESULT:|TOTAL:)' } | Select-Object -Last 1)
    $summary = if ($line) { ($line -replace '\s+', ' ').Trim() } else { "no summary line produced" }

    $failCount = $null
    if ($summary -match '(?i)RESULT:\s*\d+\s+passed,?\s*(\d+)\s+failed') { $failCount = [int]$Matches[1] }
    elseif ($summary -match '(?i)TOTAL:.*PASSED:\s*\d+\s*FAILED:\s*(\d+)') { $failCount = [int]$Matches[1] }
    # The hackathon checkers report "n passed, m blocked" instead of "failed".
    # Without this arm their summaries parse to no count, which the code below
    # correctly reports as UNKNOWN -- never as green. That default is why this
    # arm can be added without first proving it cannot fake a pass.
    elseif ($summary -match '(?i)RESULT:\s*\d+\s+passed,?\s*(\d+)\s+blocked') { $failCount = [int]$Matches[1] }

    $status = if ($summary -match 'ABORTED') { "ABORTED" }
              elseif ($null -eq $failCount) { "UNKNOWN" }
              elseif ($failCount -eq 0 -and $exit -eq 0) { "PASS" }
              else { "FAIL" }

    $results += [pscustomobject]@{
      name = $s.name; status = $status; exit = $exit
      durationMs = [int]$l.sw.ElapsedMilliseconds
      summary = $summary; readsFloor = [bool]$l.readsFloor; floorSha = $floorSha
      script = $s.path
    }

    $flag = switch ($status) { "PASS" { "ok  " } "FAIL" { "FAIL" } "ABORTED" { "ABRT" } "UNKNOWN" { "UNKN" } }
    Write-Output ("      {0}  {1,7} ms  {2}" -f $flag, ("{0:N0}" -f $l.sw.ElapsedMilliseconds), $summary)
    if ($status -ne "PASS") {
      Write-Output "      --- failing lines ---"
      # Anchor on a line that STARTS with FAIL, so a summary line containing the
      # word FAILED (as in "FAILED: 0") is not reprinted as a failure.
      ($out | Where-Object { $_ -match '^FAIL\b|^BLOCK\b' } | Select-Object -First 8) | ForEach-Object { Write-Output ("      " + $_) }
      if ($status -eq "UNKNOWN") {
        Write-Output "      no parsable pass/fail count in the summary; treating as NOT VERIFIED, not as green"
      }
    }
    Write-Output ""
  }
}

# ---------------------------------------------------------------- summary
$runStart.Stop()
$totalMs = [int]$runStart.ElapsedMilliseconds
$sumMs = ($results | Measure-Object -Property durationMs -Sum).Sum
$failed = @($results | Where-Object { $_.status -ne "PASS" })

Write-Output "=============================================================="
Write-Output " SUMMARY"
Write-Output "=============================================================="
"{0,-20} {1,-8} {2,10}  {3}" -f "SUITE", "STATUS", "DURATION", "READS FLOOR"
foreach ($r in $results) {
  $rf = if ($r.readsFloor) { "yes" } else { "no" }
  "{0,-20} {1,-8} {2,10}  {3}" -f $r.name, $r.status, ("{0:N0} ms" -f $r.durationMs), $rf
}
"{0,-20} {1,-8} {2,10}" -f "TOTAL", $(if ($failed.Count -eq 0) { "GREEN" } else { "RED" }), ("{0:N0} ms" -f $totalMs)
Write-Output ""
Write-Output ("floor-dependent suites: " + (@($results | Where-Object { $_.readsFloor }).name -join ", "))
Write-Output "If the floor is edited, those suites' earlier green results are STALE until re-run."
Write-Output "That is why this runner exists: to make re-running all of them the path of least resistance."

# ---------------------------------------------------------------- context budget
# Read-only, informational, and deliberately not a gate.
#
# AGENTS.md is loaded on EVERY turn, whether or not the task touches the rules in
# it. That makes it the single largest recurring context cost in the system, and
# until now nobody had measured it. Making it visible is the precondition for
# spending it well; a rule nobody has counted is a rule nobody has tuned.
#
# This measures BYTES ON DISK, which is a proxy for context cost, not the same
# thing: tokenisation, prompt caching and what the host actually injects are not
# observed here. Treat it as an upper-bound indicator, not a measurement of load.
function Measure-Part($label, $path, $always) {
  if (-not (Test-Path $path)) { return }
  $f = Get-Item $path
  if ($f.PSIsContainer) {
    $files = Get-ChildItem $path -Recurse -File
    $bytes = ($files | Measure-Object -Property Length -Sum).Sum
    $count = $files.Count
  } else {
    $bytes = $f.Length
    $count = 1
  }
  [pscustomobject]@{
    part = $label
    files = $count
    bytes = [int]$bytes
    always = $always
  }
}

$parts = @()
# Counts in these two labels are read from disk, not typed: both had gone stale
# silently (the agents label said 7 with 11 on disk, the skills label said 51
# with 71) because nobody re-reads a label. A label that cannot go stale cannot
# mislead a reader about the budget it describes.
$agentLabelCount = @(Get-ChildItem (Join-Path $Global_ "agents") -File -Filter '*.md').Count
$skillLabelCount = @(Get-ChildItem (Join-Path $Global_ "skills") -Directory).Count
$parts += Measure-Part "AGENTS.md (floor)" (Join-Path $Global_ "AGENTS.md") $true
$parts += Measure-Part "agents/orchestrator.md" (Join-Path $Global_ "agents\orchestrator.md") $true
$parts += Measure-Part "agents/ (all $agentLabelCount)" (Join-Path $Global_ "agents") $true
$parts += Measure-Part "skills/ ($skillLabelCount, on demand)" (Join-Path $Global_ "skills") $false
$parts += Measure-Part "capability-graph.json" (Join-Path $Global_ "capability-graph.json") $false
$parts += Measure-Part "verification-map.json" (Join-Path $Global_ "verification-map.json") $false

Write-Output ""
Write-Output "=============================================================="
Write-Output " CONTEXT BUDGET (informational, not a gate)"
Write-Output "=============================================================="
"{0,-28} {1,7} {2,10}  {3}" -f "PART", "FILES", "BYTES", "LOADED"
foreach ($p in $parts) {
  "{0,-28} {1,7} {2,10}  {3}" -f $p.part, $p.files, ("{0:N0}" -f $p.bytes), $(if ($p.always) { "every turn" } else { "on demand" })
}
$alwaysBytes = ($parts | Where-Object { $_.always -and $_.part -notlike "agents/ (*" } | Measure-Object -Property bytes -Sum).Sum
Write-Output ""
Write-Output ("always-loaded: " + ("{0:N0}" -f $alwaysBytes) + " bytes (floor + orchestrator)")
Write-Output ("rough token proxy at 4 chars/token: " + ("{0:N0}" -f [int]($alwaysBytes / 4)) + " tokens")
Write-Output "NOT MEASURED: actual tokenisation, cache hits, or what the host injects."
Write-Output "MEASURED: bytes on disk. Floor is the number to watch when adding a rule."

if ($failed.Count -eq 0) {
  $state = [pscustomobject]@{
    ranAt = (Get-Date).ToString("o")
    floorSha = $floorSha
    suites = $results | Select-Object name, status, floorSha, durationMs, summary, exit, readsFloor
    alwaysLoadedBytes = [int]$alwaysBytes
  }
  $state | ConvertTo-Json -Depth 5 | Set-Content $StateFile -Encoding UTF8
  Write-Output ""
  Write-Output ("GREEN - state written to " + (Split-Path -Leaf $StateFile))

  # Floor-freshness mark for the global repo's pre-commit hook (2026-10-16).
  #
  # The floor is always-loaded and six gate suites read it, so one AGENTS.md edit
  # stales all six at once - and nothing re-runs them by itself. On 2026-10-12 the
  # floor changed three minutes after a green run and four suites stayed red for
  # four days. The hook cannot know a green run happened unless the run leaves a
  # mark, so a green run leaves one in the repo it validated: the gitignored
  # .workbench/last-gate.json. The key is the git object id of AGENTS.md, so the
  # hook compares like for like with no line-ending guesswork (this repo stores
  # bytes verbatim: `* -text`).
  #
  # Written on GREEN only, for the same reason the state file above is: a red run
  # must not be able to leave something a later reader could mistake for verified.
  # Never fatal to the gate - this mark is a convenience for the hook, not a check.
  $stampPath = Join-Path (Join-Path $Global_ ".workbench") "last-gate.json"
  $floorBlob = ""
  try { $floorBlob = (@(& git -C $Global_ hash-object -- AGENTS.md 2>$null) | Select-Object -First 1) } catch { $floorBlob = "" }
  if ($floorBlob -and "$floorBlob" -match '^[0-9a-f]{40}$') {
    $stamp = [pscustomobject]@{
      floorBlob  = "$floorBlob"
      floorLines = @(Get-Content -LiteralPath (Join-Path $Global_ "AGENTS.md")).Count
      ranAt      = (Get-Date).ToString("o")
      status     = "GREEN"
      suites     = "$(@($results).Count)/$(@($results).Count)"
      command    = "powershell -NoProfile -ExecutionPolicy Bypass -File " + ((Join-Path $Lab "wb-check.ps1").Replace('\','/')) + $(if ($args -contains "-Full") { " -Full" } else { "" })
      writtenBy  = "wb-check.ps1 (ai-workbench-lab)"
    }
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $stampPath) | Out-Null
    $stamp | ConvertTo-Json -Depth 4 | Set-Content $stampPath -Encoding UTF8
    Write-Output ("floor mark  : " + "$floorBlob".Substring(0,16) + " -> .workbench\last-gate.json (global, gitignored)")
  } else {
    Write-Output "floor mark  : SKIPPED - git could not hash AGENTS.md, so the hook has no mark to compare"
  }
  Write-Output ("NOT MEASURED: how fast this makes real work. Only how long the checks take.")
  exit 0
} else {
  Write-Output ""
  Write-Output ("RED - " + (@($failed | ForEach-Object { $_.name }) -join ", "))
  Write-Output "State NOT updated, so a later run cannot mistake this for a green baseline."
  exit 1
}