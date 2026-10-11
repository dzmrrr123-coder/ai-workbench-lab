<#
.SYNOPSIS
    Log skill invocation for pattern-miner analysis
.DESCRIPTION
    Appends a structured log entry to skill-usage.log when a skill is loaded.
    The pattern-miner workflow reads this file to identify reusable skills.
.PARAMETER SkillName
    Name of the skill being invoked (e.g., "delivery-gate", "laravel-engineering")
.PARAMETER Context
    Optional context: "load", "invoke", "delegate", "review"
.EXAMPLE
    .\log-skill-usage.ps1 -SkillName "delivery-gate" -Context "load"
    .\log-skill-usage.ps1 -SkillName "laravel-engineering" -Context "invoke"
#>

param(
    [Parameter(Mandatory=$true)]
    [string]$SkillName,

    [Parameter(Mandatory=$false)]
    [ValidateSet("load", "invoke", "delegate", "review")]
    [string]$Context = "load"
)

$logPath = Join-Path $PSScriptRoot "skill-usage.log"
$timestamp = Get-Date -Format "yyyy-MM-ddTHH:mm:ssZ"
$sessionId = if ($env:OPENCODE_SESSION_ID) { $env:OPENCODE_SESSION_ID } else { "unknown" }
$taskId = if ($env:OPENCODE_TASK_ID) { $env:OPENCODE_TASK_ID } else { "unknown" }

$entry = @{
    timestamp = $timestamp
    skill     = $SkillName
    context   = $Context
    session   = $sessionId
    task      = $taskId
} | ConvertTo-Json -Compress

# Append to log (create if not exists) - UTF8 without BOM
[System.IO.File]::AppendAllText($logPath, $entry + "`n", (New-Object System.Text.UTF8Encoding($false)))

Write-Host "Logged: $SkillName ($Context)" -ForegroundColor Green