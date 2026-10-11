# verify-skills-spec.ps1 - Agent Skills spec compliance for the global skill set.
#
# Enforces the HARD requirements of agentskills.io Agent Skills Spec v1.0
# (the same specification Anthropic ships; see anthropics/skills/spec and
# platform.claude.com "Skill authoring best practices"). Those two fields and
# their format rules are what a harness reads at startup to decide which skill
# to offer, so a violation here silently breaks skill discovery.
#
# The spec's RECOMMENDATIONS (SKILL.md under 500 lines, a description that says
# when to use the skill) are reported as WARN lines, never as failures: they
# degrade quality, they do not break loading.
#
# Skills are discovered from disk, never hardcoded, so a skill added tomorrow
# is checked tomorrow. ASCII only. PS 5.1. Exit 0 green / 1 red.
$ErrorActionPreference = "Stop"

$SkillsRoot = 'C:\Users\DELLLATITUDE 5300\.config\opencode\skills'
$Out        = 'C:\laragon\www\ai-workbench-lab\skills-spec\skills-spec-evidence.txt'

$total = 0; $pass = 0; $fail = 0; $warnCount = 0
$log = @()
function Check($name, $cond, $detail) {
  $script:total++
  if ($cond) { $script:pass++; $script:log += "PASS $name" }
  else       { $script:fail++; $script:log += "FAIL $name :: $detail" }
}
function Warn($name, $detail) {
  $script:warnCount++
  $script:log += "WARN $name :: $detail"
}

if (-not (Test-Path -LiteralPath $SkillsRoot)) {
  Write-Output "TOTAL: 1 PASSED: 0 FAILED: 1"
  Write-Output "FAIL skills root missing :: $SkillsRoot"
  exit 1
}

# ---- discover from disk ----------------------------------------------------
$dirs = @(Get-ChildItem -LiteralPath $SkillsRoot -Directory | Sort-Object Name)
Check "skills root has skill directories" ($dirs.Count -gt 0) "found 0"

$skills = @()
foreach ($d in $dirs) {
  $f = Join-Path $d.FullName 'SKILL.md'
  if (Test-Path -LiteralPath $f) {
    $raw   = [IO.File]::ReadAllText($f)
    $lines = @(Get-Content -LiteralPath $f)
    $hasFm = ($raw -match '(?m)^---\s*$')
    # frontmatter block: from first --- to the next ---
    $name = ""; $desc = ""
    if ($hasFm -and $raw -match '(?s)^---\s*\r?\n(.*?)\r?\n---') {
      $fm = $Matches[1]
      if ($fm -match '(?m)^name:\s*(.+)$')        { $name = $Matches[1].Trim().Trim('"') }
      if ($fm -match '(?m)^description:\s*(.+)$') { $desc = $Matches[1].Trim().Trim('"') }
    }
    $skills += [pscustomobject]@{
      dir = $d.Name; path = $f; raw = $raw; lines = $lines.Count
      hasFm = $hasFm; name = $name; desc = $desc
    }
  } else {
    $skills += [pscustomobject]@{
      dir = $d.Name; path = $f; raw = ""; lines = 0
      hasFm = $false; name = ""; desc = ""
    }
  }
}
Write-Output ("DISCOVERED skills: {0}" -f $skills.Count)

# ---- HARD: spec v1.0 required fields and their format ----------------------
Check "every skill directory ships a SKILL.md" `
  (-not ($skills | Where-Object { -not $_.hasFm -and $_.raw -eq "" })) `
  (($skills | Where-Object { $_.raw -eq "" } | ForEach-Object { $_.dir }) -join ", ")

Check "every SKILL.md opens with YAML frontmatter" `
  (-not ($skills | Where-Object { -not $_.hasFm })) `
  (($skills | Where-Object { -not $_.hasFm } | ForEach-Object { $_.dir }) -join ", ")

$noName = @($skills | Where-Object { $_.name -eq "" })
Check "required field 'name' present" ($noName.Count -eq 0) (($noName | ForEach-Object { $_.dir }) -join ", ")

# Spec: name MUST match the directory name exactly (hyphen-case).
$mm = @($skills | Where-Object { $_.name -ne "" -and $_.name -ne $_.dir })
Check "name matches its directory exactly" ($mm.Count -eq 0) `
  (($mm | ForEach-Object { "$($_.dir)=>'$($_.name)'" }) -join ", ")

# Spec: lowercase alphanumeric + hyphen only; no leading/trailing/consecutive hyphen.
$bad = @($skills | Where-Object { $_.name -ne "" -and $_.name -notmatch '^[a-z0-9]+(-[a-z0-9]+)*$' })
Check "name is lowercase-hyphen-case only" ($bad.Count -eq 0) (($bad | ForEach-Object { $_.name }) -join ", ")

$long = @($skills | Where-Object { $_.name.Length -gt 64 })
Check "name is at most 64 characters" ($long.Count -eq 0) (($long | ForEach-Object { "$($_.name)=$($_.name.Length)" }) -join ", ")

# Spec: 'anthropic' and 'claude' are reserved and forbidden in a skill name.
$res = @($skills | Where-Object { $_.name -match '(?i)anthropic|claude' })
Check "name avoids reserved words" ($res.Count -eq 0) (($res | ForEach-Object { $_.name }) -join ", ")

$noDesc = @($skills | Where-Object { $_.desc -eq "" })
Check "required field 'description' present and non-empty" ($noDesc.Count -eq 0) `
  (($noDesc | ForEach-Object { $_.dir }) -join ", ")

$tooLong = @($skills | Where-Object { $_.desc.Length -gt 1024 })
Check "description is at most 1024 characters" ($tooLong.Count -eq 0) `
  (($tooLong | ForEach-Object { "$($_.dir)=$($_.desc.Length)" }) -join ", ")

$xml = @($skills | Where-Object { $_.desc -match '<' })
Check "description contains no XML tags" ($xml.Count -eq 0) (($xml | ForEach-Object { $_.dir }) -join ", ")

# Every name must be unique so the harness can address a skill by name.
$dupes = @($skills | Where-Object { $_.name -ne "" } | Group-Object name | Where-Object { $_.Count -gt 1 })
Check "skill names are unique" ($dupes.Count -eq 0) (($dupes | ForEach-Object { $_.Name }) -join ", ")

# ---- RECOMMENDATIONS: reported, never failed ------------------------------
# Spec best practice: keep SKILL.md under 500 lines; push detail into
# references/ so the skill loads lean (progressive disclosure).
foreach ($s in ($skills | Where-Object { $_.lines -gt 500 } | Sort-Object lines -Descending)) {
  Warn "SKILL.md over the 500-line recommendation" "$($s.dir)=$($s.lines) lines; move detail into references/"
}
# Spec best practice: description should say what it does AND when to use it.
foreach ($s in ($skills | Where-Object { $_.desc -ne "" -and $_.desc -notmatch '(?i)\b(use when|when |use for|use during|load when|load always)\b' })) {
  Warn "description lacks a when-to-use trigger" "$($s.dir)"
}
foreach ($s in ($skills | Where-Object { $_.desc -match '(?i)\b(I can|I will|I am|you can use this)\b' })) {
  Warn "description is not third person" "$($s.dir)"
}

$warnLines = @($log | Where-Object { $_ -like 'WARN *' })
$log | ForEach-Object { Write-Output $_ }

$w = ""
if ($warnLines.Count -gt 0) { $w = " :: " + $warnLines.Count + " recommendation(s) not met (non-blocking)" }
Write-Output ("TOTAL: $total PASSED: $pass FAILED: $fail" + $w)

if (-not (Test-Path -LiteralPath (Split-Path -Parent $Out))) {
  New-Item -ItemType Directory -Path (Split-Path -Parent $Out) -Force | Out-Null
}
[IO.File]::WriteAllLines($Out, $log)

if ($fail -gt 0) { exit 1 } else { exit 0 }
