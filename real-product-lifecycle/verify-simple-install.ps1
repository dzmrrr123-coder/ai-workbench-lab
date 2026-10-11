# verify-simple-install.ps1
# Regression for the ONE-COMMAND install a real pilot actually types.
#
# Before: `wb install` demanded -Source and -Target, and every verb defaulted
# $Target to a fresh temp dir. That made the product report HEALTHY while
# nothing opencode actually read was installed. These tests pin the opposite
# contract, and pin the security boundary that had to be relaxed to allow it.
# ASCII only. PowerShell 5.1.

$ErrorActionPreference = "Stop"
$repo = Split-Path -Parent $PSScriptRoot
$lab = Join-Path $repo "real-product-lifecycle"
$zip = Join-Path $lab "dist-v1.3.0\wb-workbench-pilot-1.3.0.zip"
$wbSrc = Join-Path $repo "human-product-decisions\product-track\wb.ps1"
$core = Join-Path $repo "productization-core\src"

$pass = 0; $fail = 0
function Check { param([string]$name, [bool]$ok, [string]$note = "")
  if ($ok) { Write-Host ("  PASS " + $name); $script:pass++ }
  else { Write-Host ("  FAIL " + $name + $(if ($note) { " :: " + $note })); $script:fail++ }
}

# --- helpers ---------------------------------------------------------------
$stage = Join-Path $env:TEMP ("wb-simple-" + [guid]::NewGuid().ToString("N").Substring(0,8))
New-Item -ItemType Directory -Path $stage -Force | Out-Null
Add-Type -AssemblyName System.IO.Compression.FileSystem

function New-Pilot { param([string]$Name)
  # A clean extraction plus a throwaway config dir stands in for one pilot
  # machine. OPENCODE_CONFIG is how a real user's location is discovered, so we
  # point it at the sandbox instead of the developer's real setup.
  $root = Join-Path $stage $Name
  [IO.Compression.ZipFile]::ExtractToDirectory($zip, $root)
  $cfg = Join-Path $root "config"
  $env:OPENCODE_CONFIG = $cfg
  [pscustomobject]@{ Root = $root; Cfg = $cfg; Wb = (Join-Path $root "wb-runtime\wb.ps1") }
}

function Run-Wb { param([string]$Wb, [string[]]$WbArgs)
  $out = & powershell -NoProfile -ExecutionPolicy Bypass -File $Wb @WbArgs 2>&1 | Out-String
  return @{ Text = $out; Code = $LASTEXITCODE }
}

Write-Host "== S1 the simple path: no arguments at all =="
$p = New-Pilot "A"
$r = Run-Wb $p.Wb @("install")
Check "S1 install with zero arguments succeeds" ($r.Code -eq 0 -and $r.Text -match "INSTALL: INSTALLED") $r.Text
Check "S1 integrity is checked automatically" ($r.Text -match "verified 28 files against the manifest") $r.Text
Check "S1 it lands in the real opencode config dir" ($r.Text -match [regex]::Escape($p.Cfg)) $r.Text
Check "S1 it says what to do next" ($r.Text -match "Close and reopen opencode") $r.Text
Check "S1 no source/target argument was demanded" ($r.Text -notmatch "tell me which folder") $r.Text

Write-Host "== S2 it really wrote the doctrine where opencode reads it =="
Check "S2 AGENTS.md present" (Test-Path (Join-Path $p.Cfg "AGENTS.md"))
Check "S2 skills present" (Test-Path (Join-Path $p.Cfg "skills\design-engine\SKILL.md"))
Check "S2 companions shipped, not just SKILL.md" (Test-Path (Join-Path $p.Cfg "skills\design-engine\SOUL.md"))
$n = @(Get-ChildItem $p.Cfg -Recurse -File).Count
Check "S2 file count is payload+manifest (>=30)" ($n -ge 30) ("count=" + $n)

Write-Host "== S3 the developer's own permission model is never touched =="
Check "S3 opencode.jsonc was not created" (-not (Test-Path (Join-Path $p.Cfg "opencode.jsonc")))

Write-Host "== S4 running it twice is safe and honest =="
$before = @(Get-ChildItem $p.Cfg -Recurse -File).Count
$r2 = Run-Wb $p.Wb @("install")
Check "S4 second run reports ALREADY_INSTALLED" ($r2.Text -match "ALREADY_INSTALLED") $r2.Text
Check "S4 second run is not an error" ($r2.Code -eq 0) ("code=" + $r2.Code)
Check "S4 second run invents no backup" ($r2.Text -notmatch "backed up") $r2.Text
$after = @(Get-ChildItem $p.Cfg -Recurse -File).Count
Check "S4 file count unchanged" ($before -eq $after) ("$before -> $after")

Write-Host "== S5 the other verbs work with no arguments too =="
$rd = Run-Wb $p.Wb @("diagnose")
Check "S5 diagnose reaches HEALTHY on the real target" ($rd.Text -match "STATUS: HEALTHY") $rd.Text
Check "S5 diagnose does not report a bogus drift" ($rd.Text -notmatch "drift") $rd.Text
$rs = Run-Wb $p.Wb @("snapshot")
Check "S5 snapshot works with no arguments" ($rs.Text -match "SNAPSHOT: created") $rs.Text

Write-Host "== S6 an explicit -Target is still a safe dry run =="
$q = New-Pilot "B"
$iso = Join-Path $stage "B-isolated"
$r3 = Run-Wb $q.Wb @("install", "-Target", $iso)
Check "S6 copy-only install succeeds" ($r3.Code -eq 0 -and $r3.Text -match "INSTALL: INSTALLED") $r3.Text
Check "S6 it admits opencode is not using it" ($r3.Text -match "opencode is not using it yet") $r3.Text
Check "S6 it did not write to the config dir" (-not (Test-Path (Join-Path $q.Cfg "AGENTS.md")))

Write-Host "== S7 a damaged download is refused, not installed =="
$b = New-Pilot "C"
$victim = Join-Path $b.Root "doctrine\AGENTS.md"
Add-Content -LiteralPath $victim -Value "`n<!-- tampered -->"
$r4 = Run-Wb $b.Wb @("install")
Check "S7 tampered package is blocked" ($r4.Code -ne 0 -and $r4.Text -match "BLOCKED") $r4.Text
Check "S7 nothing was installed from a bad zip" (-not (Test-Path (Join-Path $b.Cfg "AGENTS.md")))
Check "S7 the message points at a fresh copy" ($r4.Text -match "fresh copy") $r4.Text

Write-Host "== S8 the relaxed boundary stays narrow =="
# The whole change hinges on one new allowance: the opencode config dir. It must
# not become "any directory is installable".
. (Join-Path $core "ProductCore.ps1")
$env:OPENCODE_CONFIG = $p.Cfg
$cfgFull = [IO.Path]::GetFullPath($p.Cfg).TrimEnd([IO.Path]::DirectorySeparatorChar)
$wr = Join-Path $stage "wr"
Check "S8 config dir itself allowed" (Test-WbCoreTargetAllowed -Target $cfgFull -WorkRoot $wr -AllowOpenCodeConfig)
Check "S8 file inside config dir allowed" (Test-WbCoreTargetAllowed -Target (Join-Path $cfgFull "AGENTS.md") -WorkRoot $wr -AllowOpenCodeConfig)
Check "S8 sibling opencode-evil still refused" (-not (Test-WbCoreTargetAllowed -Target ($cfgFull + "-evil") -WorkRoot $wr -AllowOpenCodeConfig))
Check "S8 unrelated dir still refused" (-not (Test-WbCoreTargetAllowed -Target (Join-Path $stage "somewhere-else") -WorkRoot $wr -AllowOpenCodeConfig))
Check "S8 config dir refused without the flag" (-not (Test-WbCoreTargetAllowed -Target $cfgFull -WorkRoot $wr))
Check "S8 system dir still refused" (-not (Test-WbCoreTargetAllowed -Target "C:\Windows\System32" -WorkRoot $wr -AllowOpenCodeConfig))

Write-Host "== S9 an existing config is backed up, not clobbered =="
$c = New-Pilot "D"
New-Item -ItemType Directory -Path $c.Cfg -Force | Out-Null
$mine = Join-Path $c.Cfg "AGENTS.md"
Set-Content -LiteralPath $mine -Value "my own notes" -Encoding ASCII
$r5 = Run-Wb $c.Wb @("install")
Check "S9 install still succeeds" ($r5.Code -eq 0) $r5.Text
Check "S9 it reports a backup" ($r5.Text -match "backed up") $r5.Text
$bkLine = ($r5.Text -split "`r?`n" | Where-Object { $_ -match "backed up" } | Select-Object -First 1)
if ($bkLine) {
  $bk = ($bkLine -split ":", 2)[1].Trim()
  $bkFile = Join-Path $bk "AGENTS.md"
  Check "S9 the old file is recoverable from the backup" ((Test-Path $bkFile) -and ((Get-Content -LiteralPath $bkFile -Raw) -match "my own notes"))
} else {
  Check "S9 the old file is recoverable from the backup" $false "no backup path in output"
}

Write-Host ""
Write-Host ("TOTAL: " + ($pass + $fail) + " PASSED: " + $pass + " FAILED: " + $fail)
if ($fail -gt 0) { exit 1 }
exit 0
