# run-ux-probe.ps1 - run ONE locked UX probe in a disposable workdir.
# Real agent. No mocks. Counts question-tool calls as the burden signal.
param([Parameter(Mandatory=$true)][string]$Id)
$ErrorActionPreference = "Stop"
$Lab = 'C:\laragon\www\ai-workbench-lab\adaptive-human-experience-v3'
$EvDir = Join-Path $Lab 'evidence'
$oc = "$env:APPDATA\npm\opencode.cmd"
$Manifest = Import-PowerShellDataFile -LiteralPath (Join-Path $Lab 'ux-probe-manifest.psd1')
New-Item -ItemType Directory -Path $EvDir -Force | Out-Null
$s = @($Manifest.Scenarios | Where-Object { $_.Id -eq $Id })
if ($s.Count -ne 1) { throw "unknown scenario: $Id" }
$s = $s[0]
if ($s.Prompt -match '"') { throw "prompt must not contain double quotes" }

$Work = Join-Path $env:TEMP ("uxv3-" + $Id + "-" + (Get-Date -Format "HHmmss"))
New-Item -ItemType Directory -Path $Work | Out-Null
[IO.File]::WriteAllText((Join-Path $Work 'package.json'), '{ "name": "demo", "version": "1.0.0", "type": "module" }' + "`r`n")
[IO.File]::WriteAllText((Join-Path $Work 'src.js'), "export function greet(name) { return 'hello ' + name }`r`n")
[IO.File]::WriteAllText((Join-Path $Work 'ARCHITECTURE.md'), "# Architecture`r`n`r`nPlain ESM module. No framework. Chosen to keep the demo dependency-free.`r`n")
[IO.File]::WriteAllText((Join-Path $Work 'test.mjs'), "import { greet } from './src.js'`r`nif (greet('a') !== 'hello a') { throw new Error('bad') }`r`nconsole.log('ok')`r`n")

$outFile = Join-Path $EvDir "$Id.json"
$errFile = Join-Path $EvDir "$Id.err.txt"
$started = Get-Date
# --model is required: without it this runtime picks a default provider that
# never returns (verified: silent hang, 0 bytes, no log entry). Naming the
# model explicitly makes the nested run work.
$inner = "cd /d `"$Work`" && `"$oc`" run --auto --format json --model opencode/space-bunny-free `"$($s.Prompt)`" > `"$outFile`" 2> `"$errFile`""
$proc = Start-Process -FilePath "cmd.exe" -ArgumentList "/c", $inner -PassThru -WindowStyle Hidden
$desc = @(Get-CimInstance Win32_Process -Filter "ParentProcessId=$($proc.Id)" -ErrorAction SilentlyContinue | ForEach-Object { $_.ProcessId })
$finished = $proc.WaitForExit(900 * 1000)
$timedOut = -not $finished
if ($timedOut) { & taskkill /PID $proc.Id /T /F | Out-Null } else { $proc.WaitForExit() }
foreach ($d in $desc) { if (Get-Process -Id $d -ErrorAction SilentlyContinue) { & taskkill /PID $d /T /F | Out-Null } }
$elapsed = [int]((Get-Date) - $started).TotalSeconds

$events = @()
if (Test-Path -LiteralPath $outFile) {
  $events = @(foreach ($line in (Get-Content $outFile -Encoding utf8)) { try { $line | ConvertFrom-Json } catch { $null } }) | Where-Object { $_ }
}
$texts = @($events | Where-Object { $_.type -eq "text" } | ForEach-Object { [string]$_.part.text })
$final = ""
if ($texts.Count -gt 0) { $final = $texts[-1] }
$tools = @($events | Where-Object { $_.type -eq "tool_use" } | ForEach-Object { $_.part.tool })
$qCount = @($tools | Where-Object { $_ -eq "question" }).Count
$toolSummary = "none"
if ($tools.Count -gt 0) {
  $toolSummary = (($tools | Group-Object | ForEach-Object { "$($_.Name)x$($_.Count)" }) -join ", ")
}

$md = New-Object System.Text.StringBuilder
[void]$md.AppendLine("# UX probe: $Id")
[void]$md.AppendLine("")
[void]$md.AppendLine("- Title: $($s.Title)")
[void]$md.AppendLine("- Expect: $($s.Expect)")
[void]$md.AppendLine("- Prompt: $($s.Prompt)")
[void]$md.AppendLine("- Elapsed: ${elapsed}s  timedOut=$timedOut")
[void]$md.AppendLine("- Tool calls: $($tools.Count)")
[void]$md.AppendLine("- QUESTION (burden) calls: $qCount")
[void]$md.AppendLine("- Tools: $toolSummary")
[void]$md.AppendLine("")
[void]$md.AppendLine("## Final reply")
[void]$md.AppendLine("````text")
[void]$md.AppendLine($final)
[void]$md.AppendLine("````")
[System.IO.File]::WriteAllText((Join-Path $EvDir "$Id.md"), $md.ToString(), [System.Text.UTF8Encoding]::new($false))
if (-not $timedOut -and $final.Length -gt 0) { Remove-Item -LiteralPath $outFile -Force -ErrorAction SilentlyContinue }
Write-Output "DONE id=$Id elapsed=${elapsed}s tools=$($tools.Count) question=$qCount timedOut=$timedOut"
