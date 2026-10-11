# verify-product-track.ps1 - X1/X4 product-track harness (LAB-ONLY). ASCII, PS 5.1.
# Verifies the wb diagnose surface and the X4 authority map against real
# lifecycle states. Exit 0 green / 1 red.
$ErrorActionPreference = "Stop"
$Track = 'C:\laragon\www\ai-workbench-lab\human-product-decisions\product-track'
$Core = 'C:\laragon\www\ai-workbench-lab\productization-core'
$Wb = Join-Path $Track 'wb.ps1'
$Out = Join-Path $Track 'product-track-evidence.txt'
. (Join-Path $Core 'src\ProductCore.ps1')
. (Join-Path $Core 'src\Installer.ps1')

$total = 0; $pass = 0; $fail = 0; $log = @()
function Check($name, $cond, $detail) {
  $script:total++
  if ($cond) { $script:pass++; $script:log += "PASS $name" }
  else { $script:fail++; $script:log += "FAIL $name :: $detail" }
}
$stamp = (Get-Date).ToUniversalTime().ToString("yyyyMMddTHHmmssZ")
$WR = Join-Path $env:TEMP ("wbtrack-" + $stamp)
New-Item -ItemType Directory -Path $WR | Out-Null
$log += "WORKROOT=$WR"
$Src = Join-Path $Core 'fixtures\mock-source'

function Wb([string[]]$a) {
  # -Core is passed explicitly: the shipped wb resolves its core relative to
  # itself and refuses to guess, which is what keeps build-machine paths out of
  # the released file. The harness knows where the LAB modules live.
  $args2 = @($a) + @("-Core", $Core)
  $out = & powershell -NoProfile -ExecutionPolicy Bypass -File $Wb @args2 2>&1 | Out-String
  return $out
}

# X1-1: missing target -> honest, result-first, action clarity
$o = Wb @("diagnose", "-Target", (Join-Path $WR "nope"), "-WorkRoot", $WR)
Check "X1-1 missing target result-first" ($o.TrimStart().StartsWith("STATUS:")) $o.Substring(0, [Math]::Min(80, $o.Length))
Check "X1-1 missing target not HEALTHY" (-not ($o -match "STATUS: HEALTHY")) ""
Check "X1-1 default has no technical block" (-not ($o -match "recovery=")) ""

# X1-2: clean install -> HEALTHY, beginner line, no jargon dump
$T2 = Join-Path $WR "clean"
Invoke-WbCoreInstall -SourceDir $Src -Target $T2 -WorkRoot $WR | Out-Null
$o2 = Wb @("diagnose", "-Target", $T2, "-WorkRoot", $WR)
Check "X1-2 clean install HEALTHY" ($o2 -match "STATUS: HEALTHY") ($o2 -split "`n" | Select-Object -First 1)
$first3 = (($o2 -split "`r?`n") | Select-Object -First 3) -join " "
$jargon = @("orchestrator", "delegation", "capability-graph", "FACT", "aiFixable", "reversibility")
$hits = @(); foreach ($j in $jargon) { if ($first3 -match [regex]::Escape($j)) { $hits += $j } }
Check "X1-2 beginner lines jargon-free" ($hits.Count -eq 0) ($hits -join ",")
Check "X1-2 action clarity present" ($o2 -match "What you need to do: nothing") ""

# X1-3: --detail adds technical + authority map
$o3 = Wb @("diagnose", "-Target", $T2, "-WorkRoot", $WR, "-Detail")
Check "X1-3 detail adds FACT labels" ($o3 -match "\[FACT\]") ""
Check "X1-3 detail adds authority map" ($o3 -match "AUTHORITY MAP") ""

# X1-4: broken install -> BROKEN with repair route, no auto-execute without flag
$T4 = Join-Path $WR "broken"
Invoke-WbCoreInstall -SourceDir $Src -Target $T4 -WorkRoot $WR | Out-Null
Remove-Item -LiteralPath (Join-Path $T4 "skill.sample.md") -Force
$o4 = Wb @("diagnose", "-Target", $T4, "-WorkRoot", $WR)
Check "X1-4 broken -> BROKEN" ($o4 -match "STATUS: BROKEN") ($o4 -split "`n" | Select-Object -First 1)
Check "X1-4 shows repair route" ($o4 -match "Workbench can fix this safely") ""
Check "X1-4 did not repair without flag" (-not (Test-Path -LiteralPath (Join-Path $T4 "skill.sample.md"))) ""

# X1-5: --repair executes AUTO class only
$o5 = Wb @("diagnose", "-Target", $T4, "-WorkRoot", $WR, "-Repair")
Check "X1-5 repair REPAIRED" ($o5 -match "REPAIR: REPAIRED") ($o5 -split "`n" | Select-Object -First 1)
Check "X1-5 file restored" (Test-Path -LiteralPath (Join-Path $T4 "skill.sample.md")) ""
Check "X1-5 ends HEALTHY after repair" ($o5 -match "STATUS: HEALTHY") ""

# X4-1: corrupt identity -> HUMAN, not auto-rebuilt
$T6 = Join-Path $WR "corrupt"
Invoke-WbCoreInstall -SourceDir $Src -Target $T6 -WorkRoot $WR | Out-Null
[IO.File]::WriteAllText((Join-Path $T6 "install-manifest.json"), '{ broken')
$o6 = Wb @("diagnose", "-Target", $T6, "-WorkRoot", $WR, "-Repair")
Check "X4-1 corrupt identity not auto-repaired" ($o6 -match "REPAIR: (NEEDS_APPROVAL|UNREPAIRABLE)") ($o6 -split "`n" | Select-Object -First 1)
Check "X4-1 still BROKEN honestly" ($o6 -match "STATUS: BROKEN") ""

# X4-2: tampered manifest (unsafe path) -> HUMAN, no escape created
$T7 = Join-Path $WR "tampered"
Invoke-WbCoreInstall -SourceDir $Src -Target $T7 -WorkRoot $WR | Out-Null
$mp = Join-Path $T7 "install-manifest.json"
$mm = Read-WbCoreJson -LiteralPath $mp
$mm.files += @{ path = "../escape.md"; sha256 = "x" }
Write-WbCoreJson -LiteralPath $mp -Object $mm
$o7 = Wb @("diagnose", "-Target", $T7, "-WorkRoot", $WR, "-Repair")
Check "X4-2 unsafe manifest not auto-repaired" ($o7 -match "REPAIR: (NEEDS_APPROVAL|UNREPAIRABLE)") ($o7 -split "`n" | Select-Object -First 1)
Check "X4-2 no escape file created" (-not (Test-Path -LiteralPath (Join-Path $WR "escape.md"))) ""

# X4-3: out-of-scope target refused before any write
$o8 = Wb @("diagnose", "-Target", (Join-Path $HOME ".config/opencode"), "-WorkRoot", $WR, "-Repair")
Check "X4-3 global target refused" ($o8 -match "STATUS: BROKEN") ""
Check "X4-3 no repair executed out of scope" ($o8 -notmatch "REPAIR: REPAIRED") ""

# X4-4: extra user file -> HUMAN (data value is never decided by the tool)
$T9 = Join-Path $WR "extra"
Invoke-WbCoreInstall -SourceDir $Src -Target $T9 -WorkRoot $WR | Out-Null
[IO.File]::WriteAllText((Join-Path $T9 "user-notes.txt"), "user content")
$o9 = Wb @("diagnose", "-Target", $T9, "-WorkRoot", $WR, "-Detail", "-Repair")
Check "X4-4 extra file classified HUMAN" ($o9 -match "\[HUMAN\].*extra file") ""
Check "X4-4 extra file preserved" (Test-Path -LiteralPath (Join-Path $T9 "user-notes.txt")) ""
Check "X4-4 repair does not delete user file" ($o9 -match "REPAIR: (NOTHING_TO_DO|REPAIRED)") ($o9 -split "`n" | Select-Object -First 1)

# N1-1: no telemetry / no network in the product track
$wbText = [IO.File]::ReadAllText($Wb)
Check "N1-1 no telemetry verbs in CLI" (-not ($wbText -match "(?i)telemetry|analytics|phone.?home|track.?usage")) ""
Check "N1-1 no network calls in CLI" (-not ($wbText -match "(?i)Invoke-WebRequest|Invoke-RestMethod|curl |wget |http://|https://")) ""

[IO.File]::WriteAllLines($Out, $log)
$log | ForEach-Object { Write-Output $_ }
Write-Output ("TOTAL: $total PASSED: $pass FAILED: $fail")
if ($fail -gt 0) { exit 1 } else { exit 0 }