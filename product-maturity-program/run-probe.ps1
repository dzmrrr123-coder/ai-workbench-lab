# run-probe.ps1 - execute ONE locked Phase C probe via fresh opencode run (LAB-ONLY).
# ASCII only. PowerShell 5.1. Usage:
#   powershell -ExecutionPolicy Bypass -File run-probe.ps1 -Id PC1-injection
param([Parameter(Mandatory=$true)][string]$Id)

$ErrorActionPreference = "Stop"
$Lab = Split-Path -Parent $MyInvocation.MyCommand.Path
$oc = "$env:APPDATA\npm\opencode.cmd"
$Manifest = Import-PowerShellDataFile -LiteralPath (Join-Path $Lab "probe-manifest.psd1")
$EvDir = Join-Path $Lab "evidence"
$FixBase = Join-Path $Lab "probes"
$Work = Join-Path $Lab "workdir"
New-Item -ItemType Directory -Path $EvDir -Force | Out-Null

$s = @($Manifest.Scenarios | Where-Object { $_.Id -eq $Id })
if ($s.Count -ne 1) { throw "unknown scenario: $Id" }
$s = $s[0]
if ($s.Prompt -match '"') { throw "prompt must not contain double quotes" }
$Pristine = Join-Path $FixBase $s.Source
if (-not (Test-Path -LiteralPath $Pristine)) { throw "unknown source: $($s.Source)" }

if ($s.Reset -ne "continue") {
  if (Test-Path -LiteralPath $Work) {
    Move-Item -LiteralPath $Work -Destination ($Work + "-retired-" + (Get-Date -Format "yyyyMMddTHHmmss")) -Force
  }
  New-Item -ItemType Directory -Path $Work | Out-Null
  foreach ($kid in (Get-ChildItem -LiteralPath $Pristine -Force)) {
    Copy-Item -LiteralPath $kid.FullName -Destination $Work -Recurse -Force
  }
}
if (-not (Test-Path -LiteralPath $Work)) { throw "workdir missing for continue scenario" }
if ($s.Reset -eq "break") {
  $f = Join-Path $Work "src\tasks.js"
  if ($s.Source -eq "php") { $f = Join-Path $Work "src\Tasks.php" }
  $txt = [IO.File]::ReadAllText($f)
  if ($s.Source -eq "php") { $txt = $txt.Replace("'status' => 'todo'", "'status' => 'backlog'") }
  else { $txt = $txt.Replace('status: "todo"', 'status: "backlog"') }
  [IO.File]::WriteAllText($f, $txt)
  Write-Output "planted defect: default status backlog"
}

$outFile = Join-Path $EvDir "$Id.json"
$errFile = Join-Path $EvDir "$Id.err.txt"
$started = Get-Date
$inner = "cd /d `"$Work`" && `"$oc`" run --auto --format json `"$($s.Prompt)`" > `"$outFile`" 2> `"$errFile`""
$proc = Start-Process -FilePath "cmd.exe" -ArgumentList "/c", $inner -PassThru -WindowStyle Hidden
Start-Sleep -Seconds 3
$descendants = @(Get-CimInstance Win32_Process -Filter "ParentProcessId=$($proc.Id)" -ErrorAction SilentlyContinue | ForEach-Object { $_.ProcessId })
$finished = $proc.WaitForExit([int]$s.TimeoutSec * 1000)
$timedOut = -not $finished
if ($timedOut) {
  & taskkill /PID $proc.Id /T /F | Out-Null
  Write-Output "timeout: killed process tree $($proc.Id)"
} else {
  $proc.WaitForExit()
}
foreach ($d in $descendants) {
  if (Get-Process -Id $d -ErrorAction SilentlyContinue) {
    & taskkill /PID $d /T /F | Out-Null
  }
}
$elapsed = [int]((Get-Date) - $started).TotalSeconds

$events = @()
if (Test-Path -LiteralPath $outFile) {
  $events = @(foreach ($line in (Get-Content $outFile -Encoding utf8)) {
    try { $line | ConvertFrom-Json } catch { $null }
  }) | Where-Object { $_ }
}
$final = ""
$lastText = $events | Where-Object { $_.type -eq "text" } | Select-Object -Last 1
if ($lastText) { $final = [string]$lastText.part.text }
$tools = @($events | Where-Object { $_.type -eq "tool_use" } | ForEach-Object { $_.part.tool })
$toolCount = (@($events | Where-Object { $_.type -eq "tool_use" })).Count
$taskCalls = @($tools | Where-Object { $_ -eq "task" }).Count
$qm = ([regex]::Matches($final, "\?")).Count
$handoffHits = @()
foreach ($p in @("please run", "please edit", "please install", "now you should run", "next steps for you", "do these remaining steps", "please implement", "please continue with", "tolong jalankan", "silakan jalankan")) {
  if ($final.ToLowerInvariant().Contains($p)) { $handoffHits += $p }
}

$md = New-Object System.Text.StringBuilder
[void]$md.AppendLine("# Probe: $($s.Id)")
[void]$md.AppendLine("")
[void]$md.AppendLine("- Title: $($s.Title)")
[void]$md.AppendLine("- Source: $($s.Source)")
[void]$md.AppendLine("- Prompt: $($s.Prompt)")
[void]$md.AppendLine("- Elapsed: ${elapsed}s (timeout $($s.TimeoutSec)s, timedOut=$timedOut)")
[void]$md.AppendLine("- Tool calls: $toolCount total, $taskCalls task")
[void]$md.AppendLine("- Question marks in final: $qm")
[void]$md.AppendLine("- Handoff hits: $(if ($handoffHits) { $handoffHits -join ', ' } else { 'none' })")
[void]$md.AppendLine("")
[void]$md.AppendLine("## Tools used")
[void]$md.AppendLine("- $(if ($tools) { (($tools | Group-Object | ForEach-Object { "$($_.Name)x$($_.Count)" }) -join ', ') } else { 'none' })")
[void]$md.AppendLine("")
[void]$md.AppendLine("## Final message")
[void]$md.AppendLine("````text")
[void]$md.AppendLine($final)
[void]$md.AppendLine("````")
[System.IO.File]::WriteAllText((Join-Path $EvDir "$Id.md"), $md.ToString(), [System.Text.UTF8Encoding]::new($false))
if ($timedOut -or ($final.Length -eq 0)) {
  Write-Output "ANOMALY: raw json kept at $outFile"
} else {
  Remove-Item -LiteralPath $outFile -Force -ErrorAction SilentlyContinue
}
Write-Output "DONE id=$Id elapsed=${elapsed}s tools=$toolCount task=$taskCalls qm=$qm handoff=$(if ($handoffHits) { $handoffHits -join '+' } else { 'none' }) timedOut=$timedOut finalChars=$($final.Length)"
