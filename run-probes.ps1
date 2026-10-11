# run-probes.ps1 - behavioural probes for the Global AI Workbench (V2)
# Fresh `opencode run` process per probe -> loads the current global config.
# Byte-safe output capture via cmd redirection (avoids PS console mangling).
#
# Usage:
#   powershell -ExecutionPolicy Bypass -File run-probes.ps1 `
#     -Name p1-fast-typo -WorkDir "fixtures\project-a-minimal" `
#     -Prompt "..." [-Format json] [-TimeoutSec 900]

param(
    [Parameter(Mandatory = $true)][string]$Name,
    [Parameter(Mandatory = $true)][string]$WorkDir,
    [Parameter(Mandatory = $true)][string]$Prompt,
    [ValidateSet("default", "json")][string]$Format = "default",
    [int]$TimeoutSec = 900
)

$ErrorActionPreference = "Stop"
$Lab = Split-Path -Parent $MyInvocation.MyCommand.Path
$oc = "$env:APPDATA\npm\opencode.cmd"
$outFile = Join-Path (Join-Path $Lab "results") "$Name.txt"
$errFile = Join-Path (Join-Path $Lab "results") "$Name.err.txt"

if ($Prompt -match '"') { throw "prompt must not contain double quotes" }

$started = Get-Date
$cmd = "`"$oc`" run --auto --format $Format `"$Prompt`" > `"$outFile`" 2> `"$errFile`""
Push-Location (Join-Path $Lab $WorkDir)
try {
    & cmd.exe /c $cmd
    $exit = $LASTEXITCODE
} finally {
    Pop-Location
}
$elapsed = [int]((Get-Date) - $started).TotalSeconds
Write-Output ("{0}: exit={1} elapsed={2}s out={3}B err={4}B" -f $Name, $exit, $elapsed,
    (Get-Item $outFile).Length, (Get-Item $errFile).Length)

# ---- post-process json output into readable evidence --------------------
if ($Format -eq "json" -and (Test-Path $outFile)) {
    $events = foreach ($line in (Get-Content $outFile -Encoding utf8)) {
        try { $line | ConvertFrom-Json } catch { $null }
    }
    $events = @($events | Where-Object { $_ })
    $final = ($events | Where-Object { $_.type -eq "text" } | Select-Object -Last 1)
    $tools = @($events | Where-Object { $_.type -eq "tool_use" } | ForEach-Object { $_.part.tool })
    $skills = @($events | Where-Object { $_.type -eq "tool_use" -and $_.part.tool -eq "skill" } |
        ForEach-Object { $_.part.state.input.name })

    $rawPath = Join-Path (Split-Path $outFile) "$Name.raw.json"
    Move-Item -LiteralPath $outFile -Destination $rawPath -Force

    $sb = New-Object System.Text.StringBuilder
    [void]$sb.AppendLine("PROBE: $Name")
    [void]$sb.AppendLine("WORKDIR: $WorkDir")
    [void]$sb.AppendLine("EXIT: $exit   ELAPSED: ${elapsed}s   FORMAT: json")
    [void]$sb.AppendLine("TOOLS USED: $(if ($tools) { ($tools -join ', ') } else { 'none' })")
    [void]$sb.AppendLine("SKILLS LOADED: $(if ($skills) { ($skills -join ', ') } else { 'none' })")
    [void]$sb.AppendLine("")
    [void]$sb.AppendLine("--- FINAL MESSAGE ---")
    [void]$sb.AppendLine($(if ($final) { $final.part.text } else { "(no text event)" }))
    [System.IO.File]::WriteAllText($outFile, $sb.ToString(), [System.Text.UTF8Encoding]::new($false))
    Write-Output ("{0}: extracted -> {1}B (+ raw {2}B)" -f $Name, (Get-Item $outFile).Length, (Get-Item $rawPath).Length)
}
