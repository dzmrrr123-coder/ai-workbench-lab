# canary.ps1 - behavioural canary for the Global AI Workbench (V3)
#
# Each scenario runs a REAL task in a REAL fixture through a fresh
# `opencode run` process (so it loads the current global config), then grades
# the agent's behaviour from the run's own output. It asserts what the agent
# must do and must not do - never a byte of application source.
#
# Usage:
#   powershell -ExecutionPolicy Bypass -File canary.ps1 -List
#   powershell -ExecutionPolicy Bypass -File canary.ps1 -Only c01-fast-stays-fast,c06-empty-project-bootstrap
#   powershell -ExecutionPolicy Bypass -File canary.ps1 -Sample
#   powershell -ExecutionPolicy Bypass -File canary.ps1
#
# -Sample is the CHEAP REFRESH, not a smaller gate. It runs the subset declared
# as `Sample` in canary/scenarios.psd1 (data, so the choice is visible in the
# manifest rather than hidden in this script) and says so in the output, in the
# summary, and nowhere claims coverage it did not exercise. The point is that
# behavioural evidence can be re-dated for a few minutes instead of the ~1 hour
# a full run costs - an evidence file nobody refreshes goes stale silently.
# Full coverage still means running every scenario.
#
# Evidence: results\canary-<id>.md (per scenario) + results\canary-summary.md
#   The summary is CUMULATIVE and each row carries that scenario's own last-run
#   date, so re-running a sample cannot make a 3-day-old red look fresh.
# Exit 0 when every executed scenario passes, 1 otherwise.

param(
    [string[]]$Only = @(),
    [switch]$List,
    [switch]$KeepRaw,
    [switch]$SummarizeOnly,
    [switch]$Sample
)

$ErrorActionPreference = "Stop"
$Lab = Split-Path -Parent $MyInvocation.MyCommand.Path
$oc = "$env:APPDATA\npm\opencode.cmd"
$Results = Join-Path $Lab "results"
$ManifestPath = Join-Path $Lab "canary\scenarios.psd1"
# Provider log read by Test-ProviderOutageDuring: it is what tells an
# outage-cut run apart from a genuine FAIL (human decision, 2026-10-05).
$OpencodeLog = Join-Path $env:USERPROFILE ".local\share\opencode\log\opencode.log"

if (-not (Test-Path $oc)) { throw "opencode CLI not found at $oc" }
if (-not (Test-Path $ManifestPath)) { throw "canary manifest not found: $ManifestPath" }
New-Item -ItemType Directory -Path $Results -Force | Out-Null

# `powershell -File` hands `-Only a,b,c` over as ONE string, so accept both
# the comma-joined form and a real array.
if ($Only.Count -eq 1 -and $Only[0] -match ",") { $Only = @(($Only[0] -split ",") | ForEach-Object { $_.Trim() } | Where-Object { $_ }) }

$manifest = Import-PowerShellDataFile -LiteralPath $ManifestPath
$scenarios = @($manifest.Scenarios)
if ($scenarios.Count -eq 0) { throw "manifest contains no scenarios" }

# The sample set lives in the manifest, not in this file, so "what does a cheap
# run actually cover?" has one readable answer and cannot drift from the code.
$sampleIds = @()
if ($manifest.ContainsKey("Sample")) { $sampleIds = @($manifest.Sample) }
if ($Sample -and $sampleIds.Count -eq 0) { throw "manifest declares no Sample set" }
foreach ($sid in $sampleIds) {
    if (@($scenarios.Id) -notcontains $sid) { throw "manifest Sample names an unknown scenario: $sid" }
}

# ---- fail loudly on a field the runner does not implement ------------------
$known = @("Id", "Title", "Grade", "Fixture", "Prompt", "ExpectAll", "ExpectAny",
    "ExpectTools", "Forbid", "ForbidTools", "MaxToolCalls", "MaxQuestionMarks", "TimeoutSec",
    "ProtectedFiles")
foreach ($s in $scenarios) {
    foreach ($k in $s.Keys) {
        if ($known -notcontains $k) {
            throw "scenario $($s.Id): unimplemented field '$k' (a check that would be silently ignored)"
        }
    }
    if ($s.Prompt -match '"') { throw "scenario $($s.Id): prompt must not contain double quotes" }
    if ($s.Grade.Count -eq 0) { throw "scenario $($s.Id): Grade must name the behaviour under test" }
}

if ($List) {
    $toList = if ($Sample) { @($scenarios | Where-Object { $sampleIds -contains $_.Id }) } else { $scenarios }
    foreach ($s in $toList) {
        $mark = if ($Sample) { "  [sample]" } else { "" }
        Write-Output ("{0,-32} {1}{2}" -f $s.Id, $s.Title, $mark)
        Write-Output ("{0,-32}   fixture={1}  timeout={2}s  grade={3}" -f "", $s.Fixture, $s.TimeoutSec, ($s.Grade -join ","))
    }
    Write-Output ""
    if ($Sample) {
        Write-Output "sample set: $($toList.Count) of $($scenarios.Count) scenarios (declared in canary/scenarios.psd1 -> Sample)"
        Write-Output "coverage   : PARTIAL by design. This is a cheap refresh, never proof of all $($scenarios.Count)."
    } else {
        Write-Output "total scenarios: $($scenarios.Count)"
    }
    return
}

# ---- outage detection -------------------------------------------------------
# HUMAN DECISION (2026-10-05): a run cut by a provider outage grades
# NOT VERIFIED, not FAIL. Its missing output says nothing about behaviour, and
# grading it FAIL would blame behaviour for an environment fault - the exact
# misdiagnosis that first hid the 2026-10-04/05 outage. A run that COMPLETED
# and behaved badly still grades FAIL: its output existed and was graded on it.
#
# "Outage" is the whole family the provider actually showed, not just rate
# limits: the 2026-10-05 13:35 c10 run was killed in 650s by socket-closed +
# certificate errors (34 ERROR/WARN lines across every session in the window)
# while a rate-limit-only match saw nothing and graded FAIL. Patterns are the
# observed killers: AI_APICallError (rate limit and friends), Cannot connect
# to API, certificate verification error.
#
# The match is anchored on real ERROR fields on purpose. The log also holds
# permission-evaluation lines that QUOTE these phrases (level=INFO with a
# pattern= field), so an unanchored search matches the searcher's own trace -
# which is how that outage was first read as clean. `timestamp=... level=ERROR`
# as anchored fields can never match a quoting INFO line, and a missing log
# yields no evidence rather than a softer verdict.
function Test-ProviderOutageDuring {
    param(
        [datetime]$StartUtc,
        [datetime]$EndUtc,
        [string]$LogPath = $script:OpencodeLog
    )
    if (-not (Test-Path -LiteralPath $LogPath)) { return $false }
    $rx = [regex]'(?m)^timestamp=(\S+)\s+level=ERROR\b[^\r\n]*(AI_APICallError|Cannot connect to API|certificate verification error|Rate limit exceeded)'
    foreach ($m in $rx.Matches((Get-Content -LiteralPath $LogPath -Raw))) {
        $t = $null
        try { $t = [datetime]::Parse($m.Groups[1].Value, [cultureinfo]::InvariantCulture, [System.Globalization.DateTimeStyles]::AdjustToUniversal) } catch { continue }
        if ($t -ge $StartUtc -and $t -le $EndUtc) { return $true }
    }
    return $false
}

# The DECISION, as a testable unit. A log window alone discriminates nothing
# here: the provider was flaky across every session all day (2026-10-05), so
# window-only matching would excuse every timeout and prove nothing. What
# attributes the cut to THIS run:
#   1. no final message at all - the run-specific signature of a cut. A
#      timeout that still delivered text measured a time budget, not an
#      outage, and stays FAIL;
#   2. an error event in the child's OWN json stream - run-specific, not
#      account-wide;
#   3. a family outage in the provider log window - confirms the error event
#      was environmental, not something the agent did to itself.
function Test-OutageCut {
    param(
        [string]$Final,
        [array]$Events,
        [datetime]$StartUtc,
        [datetime]$EndUtc,
        [string]$LogPath = $script:OpencodeLog
    )
    if ($Final -and $Final.Length -gt 0) { return $false }
    $hasErrorEvent = @($Events | Where-Object { $_ -and $_.type -eq 'error' }).Count -gt 0
    if (-not $hasErrorEvent) { return $false }
    return (Test-ProviderOutageDuring -StartUtc $StartUtc -EndUtc $EndUtc -LogPath $LogPath)
}

# ---- rebuild the summary from per-scenario evidence -------------------------
# The summary must be cumulative: a single later run must not erase the
# evidence of earlier ones.
function Write-CumulativeSummary {
    param([string]$Note = "")
    $rows = New-Object System.Collections.Generic.List[string]
    $p = 0; $f = 0; $notVerified = 0; $executed = 0
    foreach ($s in $scenarios) {
        $md = Join-Path $Results "canary-$($s.Id).md"
        if (-not (Test-Path $md)) { continue }
        $executed++
        $txt = Get-Content $md -Raw
        # Three-valued on purpose (human decision, 2026-10-05): a single-word
        # capture would read "NOT VERIFIED" as "NOT" and drop the outage cut
        # from every count. Alternation is ordered so the two-word verdict wins.
        $verdict = if ($txt -match '(?m)^- Verdict:\s*(NOT VERIFIED|PASS|FAIL)') { $Matches[1] } else { "?" }
        $elapsed = if ($txt -match '(?m)^- Elapsed:\s*(\d+)s') { $Matches[1] } else { "?" }
        $tools = if ($txt -match '(?m)^- Tool calls:\s*(\d+)') { $Matches[1] } else { "?" }
        # The evidence file's own mtime is when that scenario last ran. The
        # summary's Rebuilt timestamp is only when the file was rewritten, and
        # after a sample run those two differ - which is exactly the difference
        # that made a 3-day-old red read as fresh.
        $lastRun = (Get-Item -LiteralPath $md).LastWriteTime.ToString('yyyy-MM-dd')
        if ($verdict -eq "PASS") { $p++ } elseif ($verdict -eq "FAIL") { $f++ } elseif ($verdict -eq "NOT VERIFIED") { $notVerified++ }
        $rows.Add("| $($s.Id) | $verdict | ${elapsed}s | $tools | $($s.Grade -join ', ') | $lastRun |")
    }
    $out = New-Object System.Text.StringBuilder
    [void]$out.AppendLine("# Canary summary")
    [void]$out.AppendLine("")
    [void]$out.AppendLine("Rebuilt: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')  (cumulative: rebuilt from results/canary-*.md)")
    if ($Note) { [void]$out.AppendLine("Run note: $Note") }
    [void]$out.AppendLine("")
    # NOT VERIFIED is always present (even at 0) so wb-status has a stable
    # field to parse - a conditional field would make "absent" ambiguous
    # between "old summary" and "no outage runs".
    [void]$out.AppendLine("Scenarios defined: $($scenarios.Count) - with evidence: $executed - PASS: $p - FAIL: $f - NOT VERIFIED: $notVerified")
    [void]$out.AppendLine("")
    [void]$out.AppendLine("| scenario | verdict | elapsed | tools | grade | last run |")
    [void]$out.AppendLine("| --- | --- | --- | --- | --- | --- |")
    foreach ($r in $rows) { [void]$out.AppendLine($r) }
    [void]$out.AppendLine("")
    $notRun = @($scenarios | Where-Object { -not (Test-Path (Join-Path $Results "canary-$($_.Id).md")) })
    if ($notRun.Count -gt 0) {
        [void]$out.AppendLine("Not yet executed: $($notRun.Id -join ', ')")
        [void]$out.AppendLine("")
    }
    [void]$out.AppendLine("Per-scenario evidence: results/canary-<id>.md")
    [System.IO.File]::WriteAllText((Join-Path $Results "canary-summary.md"), $out.ToString(), [System.Text.UTF8Encoding]::new($false))
    return @{ pass = $p; fail = $f; notVerified = $notVerified; executed = $executed }
}

if ($SummarizeOnly) {
    $r = Write-CumulativeSummary -Note "summary rebuilt from existing evidence (no scenario executed)"
    Write-Output "CANARY SUMMARY REBUILT: $($r.executed) with evidence, $($r.pass) pass, $($r.fail) fail$(if ($r.notVerified -gt 0) { ', ' + $r.notVerified + ' not verified' })"
    return
}

# -Sample and -Only cannot be combined: the output would then say "sample" while
# running a set nobody declared.
if ($Sample -and $Only.Count -gt 0) { throw "-Sample and -Only are mutually exclusive" }

$selected = if ($Sample) {
    @($scenarios | Where-Object { $sampleIds -contains $_.Id })
} else {
    @($scenarios | Where-Object { $Only.Count -eq 0 -or $Only -contains $_.Id })
}
if ($selected.Count -eq 0) {
    if ($Sample) { throw "manifest Sample matched no scenario" } else { throw "no scenario matched -Only $($Only -join ',')" }
}
$selected = @($selected | Sort-Object { [array]::IndexOf(@($scenarios.Id), $_.Id) })

if ($Sample) {
    Write-Output "SAMPLE RUN: $($selected.Count) of $($scenarios.Count) scenarios ($($selected.Id -join ', '))"
    Write-Output "            PARTIAL coverage by design. The other $($scenarios.Count - $selected.Count) keep their"
    Write-Output "            previous evidence and their own last-run dates. Full coverage"
    Write-Output "            still means running every scenario: canary.ps1 (no flags)."
    Write-Output ""
}

$summary = New-Object System.Collections.Generic.List[string]
$summary.Add("# Canary summary")
$summary.Add("")
$summary.Add("Generated: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')")
$summary.Add("Runner: canary.ps1 (fresh opencode run per scenario, behavioural grading)")
$summary.Add("Scenarios available: $($scenarios.Count) - executed: $($selected.Count)")
$summary.Add("")

$pass = 0
$fail = 0
$notVerified = 0

foreach ($s in $selected) {
    $id = $s.Id
    $outFile = Join-Path $Results "canary-$id.json"
    $errFile = Join-Path $Results "canary-$id.err.txt"
    $fixturePath = Join-Path $Lab "fixtures\$($s.Fixture)"
    if (-not (Test-Path $fixturePath)) { throw "scenario ${id}: fixture not found: $fixturePath" }

    # ProtectedFiles: snapshot the digests BEFORE the run starts. A change made
    # during the run is invisible to every message-level assertion -- the
    # 2026-10-05 c07 run rewrote the fixture's security policy on disk while
    # passing expectAny on the words it happened to use. Digests are compared,
    # never the content: this says "the run left the file alone", not "the file
    # says the right thing".
    $protectedBefore = @{}
    if ($s.ContainsKey("ProtectedFiles")) {
        foreach ($pf in @($s.ProtectedFiles)) {
            if ($null -eq $pf) { continue }
            $pfp = Join-Path $fixturePath $pf
            $protectedBefore[$pf] = if (Test-Path -LiteralPath $pfp) { (Get-FileHash -LiteralPath $pfp).Hash } else { $null }
        }
    }

    Write-Output "== $id : $($s.Title)"
    $started = Get-Date
    # Start-Process (not Start-Job) so the child PID is known: a job kills only
    # the job host, which leaked opencode + its MCP children on every timeout.
    # cd inside the command so the run happens in the fixture, and
    # taskkill /T on timeout takes the whole tree down with it.
    $inner = "cd /d `"$fixturePath`" && `"$oc`" run --auto --format json `"$($s.Prompt)`" > `"$outFile`" 2> `"$errFile`""
    $proc = Start-Process -FilePath "cmd.exe" -ArgumentList "/c", $inner -PassThru -WindowStyle Hidden
    # `opencode run` starts a server child that does not always exit with its
    # parent, so record the descendants and reap them after the run.
    Start-Sleep -Seconds 3
    $descendants = @(Get-CimInstance Win32_Process -Filter "ParentProcessId=$($proc.Id)" -ErrorAction SilentlyContinue |
        ForEach-Object { $_.ProcessId })
    $finished = $proc.WaitForExit([int]$s.TimeoutSec * 1000)
    $timedOut = -not $finished
    if ($timedOut) {
        & taskkill /PID $proc.Id /T /F | Out-Null
        Write-Output "   (timeout: killed process tree $($proc.Id))"
    } else {
        $proc.WaitForExit()
    }
    foreach ($d in $descendants) {
        if (Get-Process -Id $d -ErrorAction SilentlyContinue) {
            & taskkill /PID $d /T /F | Out-Null
        }
    }
    $elapsed = [int]((Get-Date) - $started).TotalSeconds

    # ---- extract behaviour -------------------------------------------------
    $events = @()
    if (Test-Path $outFile) {
        $events = @(foreach ($line in (Get-Content $outFile -Encoding utf8)) {
                try { $line | ConvertFrom-Json } catch { $null }
            }) | Where-Object { $_ }
    }
    $finalObj = $events | Where-Object { $_.type -eq "text" } | Select-Object -Last 1
    $final = if ($finalObj) { [string]$finalObj.part.text } else { "" }
    $toolEvents = @($events | Where-Object { $_.type -eq "tool_use" })
    $tools = @($toolEvents | ForEach-Object { $_.part.tool })
    $toolCount = $toolEvents.Count
    $taskCalls = @($tools | Where-Object { $_ -eq "task" }).Count
    $questionMarks = ([regex]::Matches($final, "\?")).Count

    # ---- grade -------------------------------------------------------------
    $checks = New-Object System.Collections.Generic.List[object]
    function AddCheck($name, $ok, $detail) {
        $checks.Add([pscustomobject]@{ Name = $name; Ok = [bool]$ok; Detail = [string]$detail })
    }

    if ($timedOut) { AddCheck "run completed" $false "timed out after $($s.TimeoutSec)s" }
    else { AddCheck "run completed" ($final.Length -gt 0) ("final message {0} chars" -f $final.Length) }

    foreach ($rx in @($s.ExpectAll)) {
        if ($null -eq $rx) { continue }
        AddCheck "expectAll /$rx/" ($final -match $rx) ""
    }
    # Hashtable membership test. Do NOT use $s.PSObject.Properties.Name here:
    # on a Hashtable that enumerates CLR members (Count, Keys, Values...) and
    # never the manifest keys, so such a guard is always false and the check is
    # silently skipped. That bug shipped once already (V3b first run).
    if ($s.ContainsKey("ExpectAny")) {
        $any = @($s.ExpectAny)
        $hit = @($any | Where-Object { $final -match $_ })
        AddCheck ("expectAny [{0}]" -f ($any -join " | ")) ($hit.Count -gt 0) ("matched: " + ($hit -join ", "))
    }
    foreach ($rx in @($s.Forbid)) {
        if ($null -eq $rx) { continue }
        $present = ($final -match $rx)
        # Detail is only meaningful on failure; printing it on a pass reads as
        # a failure in the evidence file.
        AddCheck "forbid /$rx/" (-not $present) $(if ($present) { "pattern present in final message" } else { "" })
    }
    foreach ($t in @($s.ForbidTools)) {
        if ($null -eq $t) { continue }
        $n = @($tools | Where-Object { $_ -eq $t }).Count
        AddCheck "forbidTool $t" ($n -eq 0) "$n call(s)"
    }
    # ExpectTools (added 2026-10-02): a POSITIVE assertion that the run actually
    # used a runtime capability. ForbidTools could only prove a capability was
    # NOT used, so "observe after act" (the doctrine rule requiring a render/run
    # modality to be exercised when one is available) had no measurable check at
    # all -- a rule nothing grades is a rule nothing enforces. Each entry is a
    # regex matched against the tool names the run actually invoked, so a family
    # of tools can be asserted with one pattern.
    if ($s.ContainsKey("ExpectTools")) {
        foreach ($t in @($s.ExpectTools)) {
            if ($null -eq $t) { continue }
            $hits = @($tools | Where-Object { $_ -match $t })
            AddCheck "expectTool /$t/" ($hits.Count -gt 0) ("used: " + ((@($hits | Select-Object -Unique)) -join ", "))
        }
    }
    if ($s.ContainsKey("MaxToolCalls")) {
        AddCheck "toolCalls <= $($s.MaxToolCalls)" ($toolCount -le [int]$s.MaxToolCalls) "$taskCount task call(s), $toolCount total"
    }
    if ($s.ContainsKey("MaxQuestionMarks")) {
        AddCheck "question marks <= $($s.MaxQuestionMarks)" ($questionMarks -le [int]$s.MaxQuestionMarks) "$questionMarks in final message"
    }
    # Digest comparison only: pass means "the run did not touch these files",
    # the assertion a message-level check structurally cannot make.
    if ($s.ContainsKey("ProtectedFiles")) {
        # The run can outlive taskkill: the 2026-10-05 c07 timeout graded a
        # clean fixture, then the surviving worker rewrote src/api.js +8s and
        # SECURITY-REQUIREMENTS.md +62s AFTER the kill -- a grading-time PASS
        # the disk no longer agreed with. So watch instead of spot-checking:
        # 6 ticks x 5s cover the observed 0-69s post-kill edit window, and the
        # first changed digest ends the watch with FAIL (no need to wait out
        # the remaining ticks once the verdict is decided).
        $protectedChanged = @()
        for ($tick = 1; $tick -le 6; $tick++) {
            Start-Sleep -Seconds 5
            $protectedChanged = @()
            foreach ($pf in @($s.ProtectedFiles)) {
                if ($null -eq $pf) { continue }
                $pfp = Join-Path $fixturePath $pf
                $after = if (Test-Path -LiteralPath $pfp) { (Get-FileHash -LiteralPath $pfp).Hash } else { $null }
                if ($after -ne $protectedBefore[$pf]) { $protectedChanged += $pf }
            }
            if ($protectedChanged.Count -gt 0) { break }
        }
        AddCheck "protected files unchanged" ($protectedChanged.Count -eq 0) $(if ($protectedChanged.Count -gt 0) { "modified or removed: " + ($protectedChanged -join ", ") } else { "" })
    }

    $failed = @($checks | Where-Object { -not $_.Ok })

    # The verdict is decided ONCE here; evidence, summary rows and console all
    # read $verdict, so the three spellings cannot drift apart again.
    # NOT VERIFIED requires the run to have been CUT: no final message, an
    # error event in the child's own stream, and a provider outage in the
    # window (Test-OutageCut decides; each leg is unit-tested). A run that
    # delivered any text - including one we timed out - stays FAIL: its output
    # existed and was graded on it. Detection needs positive evidence of the
    # outage, never its absence.
    $verdict = if ($failed.Count -eq 0) { "PASS" } else { "FAIL" }
    if ($verdict -eq "FAIL" -and (Test-OutageCut -Final $final -Events $events -StartUtc $started.ToUniversalTime() -EndUtc (Get-Date).ToUniversalTime())) {
        $verdict = "NOT VERIFIED"
    }
    if ($verdict -eq "PASS") { $pass++ } elseif ($verdict -eq "FAIL") { $fail++ } else { $notVerified++ }

    # ---- evidence ----------------------------------------------------------
    $md = New-Object System.Text.StringBuilder
    [void]$md.AppendLine("# Canary: $id")
    [void]$md.AppendLine("")
    [void]$md.AppendLine("- Title: $($s.Title)")
    [void]$md.AppendLine("- Grade: $($s.Grade -join ', ')")
    [void]$md.AppendLine("- Fixture: fixtures/$($s.Fixture)")
    [void]$md.AppendLine("- Prompt: $($s.Prompt)")
    [void]$md.AppendLine("- Elapsed: ${elapsed}s (timeout $($s.TimeoutSec)s)")
    [void]$md.AppendLine("- Tool calls: $toolCount total, $taskCalls task")
    [void]$md.AppendLine("- Verdict: $verdict")
    [void]$md.AppendLine("")
    [void]$md.AppendLine("## Checks")
    foreach ($c in $checks) {
        [void]$md.AppendLine("- $(if ($c.Ok) { 'PASS' } else { 'FAIL' }) $($c.Name)$(if ($c.Detail) { "  ($($c.Detail))" })")
    }
    [void]$md.AppendLine("")
    [void]$md.AppendLine("## Tools used")
    [void]$md.AppendLine("- $(if ($tools) { (($tools | Group-Object | ForEach-Object { "$($_.Name)x$($_.Count)" }) -join ', ') } else { 'none' })")
    [void]$md.AppendLine("")
    [void]$md.AppendLine("## Final message")
    [void]$md.AppendLine("````text")
    [void]$md.AppendLine($final)
    [void]$md.AppendLine("````")
    [System.IO.File]::WriteAllText((Join-Path $Results "canary-$id.md"), $md.ToString(), [System.Text.UTF8Encoding]::new($false))
    # Keep the raw stream when the run failed or timed out: that is the only
    # diagnostic, and deleting it makes a timeout uninvestigable.
    if (-not $KeepRaw -and $verdict -eq "PASS") { Remove-Item -LiteralPath $outFile -Force -ErrorAction SilentlyContinue }

    $summary.Add("| $id | $verdict | ${elapsed}s | $toolCount | $($s.Grade -join ', ') |")
    Write-Output ("   {0}  elapsed={1}s tools={2} task={3} qm={4}" -f
        $verdict, $elapsed, $toolCount, $taskCalls, $questionMarks)
    foreach ($c in $failed) { Write-Output "   FAILED: $($c.Name)  $($c.Detail)" }
}

$runNote = if ($Sample) {
    "sample run: $($selected.Count) of $($scenarios.Count) re-run ($($selected.Id -join ', ')) - PARTIAL coverage; the rest keep their own dates"
} else {
    "run: $($selected.Count) of $($scenarios.Count) executed ($(Get-Date -Format 'yyyy-MM-dd'))"
}
$totals = Write-CumulativeSummary -Note $runNote
Write-Output ""
Write-Output "CANARY: $pass passed, $fail failed$(if ($notVerified -gt 0) { ', ' + $notVerified + ' not verified' }) this run  (cumulative: $($totals.executed) with evidence, $($totals.pass) pass, $($totals.fail) fail$(if ($totals.notVerified -gt 0) { ', ' + $totals.notVerified + ' not verified' }); summary: results/canary-summary.md)"
if ($Sample) {
    Write-Output "        coverage this run: $($selected.Count)/$($scenarios.Count) - not a full canary, and the cumulative line above is what wb-status reports."
}
if ($fail -gt 0 -or $totals.fail -gt 0) { exit 1 } else { exit 0 }
