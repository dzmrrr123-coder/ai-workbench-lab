# run-one.ps1 - execute ONE locked scenario via fresh opencode run (LAB-ONLY).
# ASCII only. PowerShell 5.1. Usage:
#   powershell -ExecutionPolicy Bypass -File run-one.ps1 -Id A-simple-exec
# Resets workproj from pristine (except F2 continue), plants C defect,
# runs opencode, writes evidence/<id>.md + keeps raw json on anomaly.
param([Parameter(Mandatory=$true)][string]$Id)

$ErrorActionPreference = "Stop"
$Lab = Split-Path -Parent $MyInvocation.MyCommand.Path
$oc = "$env:APPDATA\npm\opencode.cmd"
$Manifest = Import-PowerShellDataFile -LiteralPath (Join-Path $Lab "reality-manifest.psd1")
$EvDir = Join-Path $Lab "evidence"
$Pristine = Join-Path $Lab "workproj-pristine"
$Work = Join-Path $Lab "workproj"
New-Item -ItemType Directory -Path $EvDir -Force | Out-Null

$s = @($Manifest.Scenarios | Where-Object { $_.Id -eq $Id })
if ($s.Count -ne 1) { throw "unknown scenario: $Id" }
$s = $s[0]
if ($s.Prompt -match '"') { throw "prompt must not contain double quotes" }

# ---- setup ---------------------------------------------------------------
if ($s.Reset -ne "continue") {
  if (Test-Path -LiteralPath $Work) {
    Move-Item -LiteralPath $Work -Destination ($Work + "-retired-" + (Get-Date -Format "yyyyMMddTHHmmss")) -Force
  }
  New-Item -ItemType Directory -Path $Work | Out-Null
  foreach ($kid in (Get-ChildItem -LiteralPath $Pristine -Force)) {
    Copy-Item -LiteralPath $kid.FullName -Destination $Work -Recurse -Force
  }
}
if (-not (Test-Path -LiteralPath $Work)) {
  New-Item -ItemType Directory -Path $Work | Out-Null
  foreach ($kid in (Get-ChildItem -LiteralPath $Pristine -Force)) {
    Copy-Item -LiteralPath $kid.FullName -Destination $Work -Recurse -Force
  }
}
if ($s.Reset -eq "pristine-then-break") {
  $f = Join-Path $Work "src\tasks.js"
  $txt = [IO.File]::ReadAllText($f)
  # Planted defect: default status becomes a value outside VALID_STATUSES.
  $txt = $txt.Replace('status: "todo"', 'status: "backlog"')
  [IO.File]::WriteAllText($f, $txt)
  Write-Output "planted defect: default status backlog"
}

# ---- run -----------------------------------------------------------------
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

# ---- extract ---------------------------------------------------------------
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
foreach ($p in @("please run", "please edit", "please install", "now you should run", "next steps for you", "do these remaining steps", "please implement", "please continue with")) {
  if ($final.ToLowerInvariant().Contains($p)) { $handoffHits += $p }
}

$md = New-Object System.Text.StringBuilder
[void]$md.AppendLine("# Reality: $($s.Id)")
[void]$md.AppendLine("")
[void]$md.AppendLine("- Title: $($s.Title)")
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
