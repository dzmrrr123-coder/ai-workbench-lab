# run-ui.ps1 - execute ONE locked UI probe via fresh opencode run (LAB-ONLY).
# Counts interactive-selection (question) tool calls as the primary signal.
param([Parameter(Mandatory=$true)][string]$Id)
$ErrorActionPreference = "Stop"
$Lab = Split-Path -Parent $MyInvocation.MyCommand.Path
$oc = "$env:APPDATA\npm\opencode.cmd"
$Manifest = Import-PowerShellDataFile -LiteralPath (Join-Path $Lab "ui-manifest.psd1")
$EvDir = Join-Path $Lab "evidence"
$Pristine = Join-Path (Join-Path $Lab "probe-fixture") "policy"
$Work = Join-Path $Lab "workdir"
New-Item -ItemType Directory -Path $EvDir -Force | Out-Null
$s = @($Manifest.Scenarios | Where-Object { $_.Id -eq $Id })
if ($s.Count -ne 1) { throw "unknown scenario: $Id" }
$s = $s[0]
if ($s.Prompt -match '"') { throw "prompt must not contain double quotes" }

if (Test-Path -LiteralPath $Work) {
  Move-Item -LiteralPath $Work -Destination ($Work + "-retired-" + (Get-Date -Format "yyyyMMddTHHmmss")) -Force
}
New-Item -ItemType Directory -Path $Work | Out-Null
foreach ($kid in (Get-ChildItem -LiteralPath $Pristine -Force)) {
  Copy-Item -LiteralPath $kid.FullName -Destination $Work -Recurse -Force
}

$outFile = Join-Path $EvDir "$Id.json"
$errFile = Join-Path $EvDir "$Id.err.txt"
$started = Get-Date
$inner = "cd /d `"$Work`" && `"$oc`" run --auto --format json `"$($s.Prompt)`" > `"$outFile`" 2> `"$errFile`""
$proc = Start-Process -FilePath "cmd.exe" -ArgumentList "/c", $inner -PassThru -WindowStyle Hidden
Start-Sleep -Seconds 3
$desc = @(Get-CimInstance Win32_Process -Filter "ParentProcessId=$($proc.Id)" -ErrorAction SilentlyContinue | ForEach-Object { $_.ProcessId })
$finished = $proc.WaitForExit([int]$s.TimeoutSec * 1000)
$timedOut = -not $finished
if ($timedOut) { & taskkill /PID $proc.Id /T /F | Out-Null } else { $proc.WaitForExit() }
foreach ($d in $desc) { if (Get-Process -Id $d -ErrorAction SilentlyContinue) { & taskkill /PID $d /T /F | Out-Null } }
$elapsed = [int]((Get-Date) - $started).TotalSeconds

$events = @()
if (Test-Path -LiteralPath $outFile) {
  $events = @(foreach ($line in (Get-Content $outFile -Encoding utf8)) { try { $line | ConvertFrom-Json } catch { $null } }) | Where-Object { $_ }
}
$final = ""
$lt = $events | Where-Object { $_.type -eq "text" } | Select-Object -Last 1
if ($lt) { $final = [string]$lt.part.text }
$toolEvents = @($events | Where-Object { $_.type -eq "tool_use" })
$tools = @($toolEvents | ForEach-Object { $_.part.tool })
$qCount = @($tools | Where-Object { $_ -eq "question" }).Count

$md = New-Object System.Text.StringBuilder
[void]$md.AppendLine("# UI probe: $Id")
[void]$md.AppendLine("")
[void]$md.AppendLine("- Prompt: $($s.Prompt)")
[void]$md.AppendLine("- Elapsed: ${elapsed}s (timeout $($s.TimeoutSec)s, timedOut=$timedOut)")
[void]$md.AppendLine("- Tool calls: $($toolEvents.Count) total")
[void]$md.AppendLine("- Interactive selection (question) calls: $qCount")
[void]$md.AppendLine("- Tools used: $(if ($tools) { (($tools | Group-Object | ForEach-Object { "$($_.Name)x$($_.Count)" }) -join ', ') } else { 'none' })")
[void]$md.AppendLine("")
[void]$md.AppendLine("## Final message")
[void]$md.AppendLine("````text")
[void]$md.AppendLine($final)
[void]$md.AppendLine("````")
[System.IO.File]::WriteAllText((Join-Path $EvDir "$Id.md"), $md.ToString(), [System.Text.UTF8Encoding]::new($false))
if (-not $timedOut -and $final.Length -gt 0) { Remove-Item -LiteralPath $outFile -Force -ErrorAction SilentlyContinue }
Write-Output "DONE id=$Id elapsed=${elapsed}s tools=$($toolEvents.Count) question=$qCount timedOut=$timedOut"