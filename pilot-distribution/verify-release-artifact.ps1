# verify-release-artifact.ps1 - release artifact precheck before ANY repository work.
# Source of truth = pilot/PILOT-PACKAGE-MANIFEST.json. Fails closed.
$ErrorActionPreference = "Stop"
$Repo = 'C:\laragon\www\ai-workbench-lab\pilot\dist\repo\wb-doctrine-pilot'
$Rel = 'C:\laragon\www\ai-workbench-lab\pilot\PILOT-PACKAGE-MANIFEST.json'
$Ev = 'C:\laragon\www\ai-workbench-lab\pilot-distribution\release-artifact-precheck.txt'
New-Item -ItemType Directory -Path (Split-Path -Parent $Ev) -Force | Out-Null
$total = 0; $pass = 0; $fail = 0; $log = @()
function Check($n, $c, $d) {
  $script:total++
  if ($c) { $script:pass++; $script:log += "PASS $n" } else { $script:fail++; $script:log += "FAIL $n :: $d" }
}

# A1. required release files
$required = @('README.md','CHECKLIST.md','CHANGELOG.md','VERSION','PACKAGE-MANIFEST.txt','wb-doctrine-pilot-1.1.0.zip','wb-doctrine-pilot-1.1.0.zip.sha256','doctrine','wb-runtime')
$missing = @($required | Where-Object { -not (Test-Path -LiteralPath (Join-Path $Repo $_)) })
Check "A1 all required release files present" ($missing.Count -eq 0) ($missing -join ', ')

# A2. VERSION agrees with the release manifest
$m = Get-Content -LiteralPath $Rel -Raw | ConvertFrom-Json
$v = (Get-Content -LiteralPath (Join-Path $Repo 'VERSION') -Raw).Trim()
Check "A2 VERSION == manifest version" ($v -eq $m.version) ("VERSION=$v manifest=" + $m.version)

# A3. the archive in the repo is byte-identical to the recorded release artifact
$zip = Join-Path $Repo 'wb-doctrine-pilot-1.1.0.zip'
$zh = (Get-FileHash -Algorithm SHA256 -LiteralPath $zip).Hash.ToLowerInvariant()
Check "A3 archive checksum == release manifest" ($zh -eq $m.integrity.archiveSha256) ("artifact=$zh manifest=" + $m.integrity.archiveSha256)
$declared = ((Get-Content -LiteralPath (Join-Path $Repo 'wb-doctrine-pilot-1.1.0.zip.sha256') -Raw).Trim() -split '\s+')[0].ToLowerInvariant()
Check "A3 .sha256 file agrees" ($declared -eq $zh) ("sha=$declared artifact=$zh")
Check "A3 manifest records it unsigned" ($m.integrity.signed -eq $false) ""

# A4. no secrets / dev noise / dependencies anywhere in the release tree
$junk = @(Get-ChildItem -LiteralPath $Repo -Recurse -Force -File | Where-Object {
  $_.Name -match '(?i)^\.env|\.pem$|\.key$|\.pfx$|credentials|secret|\.err\.txt$|evidence|summary\.txt|\.log$|package-lock|\.bak$' -or
  $_.FullName -match '(?i)node_modules|\.git[\\/]'
})
Check "A4 no secrets, logs, locks, or .git in release tree" ($junk.Count -eq 0) (@($junk | ForEach-Object { $_.Name }) -join ', ')

# A5. no harness / QA / fixture / transcript artifacts
$harness = @(Get-ChildItem -LiteralPath $Repo -Recurse -File | Where-Object { $_.Name -match '(?i)^verify|probe|workdir|test' })
Check "A5 no harness or fixture files in release tree" ($harness.Count -eq 0) (@($harness | ForEach-Object { $_.Name }) -join ', ')

# A6. runtime layout is intact (the previously-broken flattening failure)
$runtimePs1 = @(Get-ChildItem -LiteralPath (Join-Path $Repo 'wb-runtime\core\src') -File -Filter '*.ps1' -ErrorAction SilentlyContinue).Count
Check "A6 runtime keeps wb-runtime/core/src/*.ps1" ($runtimePs1 -ge 5) ("count=$runtimePs1")
Check "A6 shipped wb.ps1 present" (Test-Path -LiteralPath (Join-Path $Repo 'wb-runtime\wb.ps1')) ""
Check "A6 shipped fixtures present" (Test-Path -LiteralPath (Join-Path $Repo 'wb-runtime\core\fixtures\mock-source\version.txt')) ""
Check "A6 runtime NOT nested inside installable doctrine" (-not (Test-Path -LiteralPath (Join-Path $Repo 'doctrine\wb-runtime'))) ""

# A7. installable doctrine matches the shipped counts, and contains no executable
$docFiles = @(Get-ChildItem -LiteralPath (Join-Path $Repo 'doctrine') -Recurse -File).Count
Check "A7 doctrine file count == manifest" ($docFiles -eq $m.integrity.payloadFileCount) ("repo=$docFiles manifest=" + $m.integrity.payloadFileCount)
$exec = @(Get-ChildItem -LiteralPath (Join-Path $Repo 'doctrine') -Recurse -File | Where-Object { $_.Extension -match '(?i)^\.ps1$|^\.exe$|^\.cmd$|^\.bat$|^\.vbs$' })
Check "A7 doctrine contains no executable content" ($exec.Count -eq 0) (@($exec | ForEach-Object { $_.Name }) -join ', ')
Check "A7 doctrine carries no permission config" (-not (Test-Path -LiteralPath (Join-Path $Repo 'doctrine\opencode.jsonc'))) ""

# A8. promoted doctrine is what ships
$orc = Get-Content -LiteralPath (Join-Path $Repo 'doctrine\agents\orchestrator.md') -Raw
Check "A8 promoted decision routing ships" (($orc -match 'Route by decision class') -and ($orc -match 'no per-feature menu')) ""

# A9. README instructions match the real package layout
$rd = Get-Content -LiteralPath (Join-Path $Repo 'README.md') -Raw
Check "A9 README references doctrine and wb-runtime" (($rd -match 'doctrine\\') -and ($rd -match 'wb-runtime\\')) ""
Check "A9 README documents checksum verification" ($rd -match 'Get-FileHash') ""
Check "A9 README is beginner-first (no internal jargon dump)" (($rd -notmatch 'chain\.json') -and ($rd -match 'WHAT THIS IS')) ""
Check "A9 README states the package is unsigned" ($rd -match 'not digitally signed') ""

# A10. FAIL CLOSED on any build-machine absolute path in shipped code. The
# previous guarded LAB fallback is gone on purpose: a pilot running code from a
# developer machine's absolute path would look healthy while executing
# something the pilot never received or verified.
$leaks = @()
foreach ($f in (Get-ChildItem -LiteralPath (Join-Path $Repo 'wb-runtime') -Recurse -File -Filter '*.ps1')) {
  $txt = Get-Content -LiteralPath $f.FullName -Raw
  foreach ($mm in [regex]::Matches($txt, '[A-Za-z]:\\[^\s"'')]*')) {
    if ($mm.Value -match '(?i)ai-workbench-lab|laragon') { $leaks += ($f.Name + " -> " + $mm.Value) }
  }
}
Check "A10 no build-machine absolute path in any shipped script" ($leaks.Count -eq 0) ($leaks -join ' | ')
$wbR = Get-Content -LiteralPath (Join-Path $Repo 'wb-runtime\wb.ps1') -Raw
Check "A10 wb refuses loudly when its core is missing" ($wbR -match 'BLOCKED - the wb-runtime\\core folder is missing') ""
Check "A10 wb resolves core relative to itself only" ($wbR -match '\$Core = Join-Path \$Track "core"') ""

$log | ForEach-Object { Write-Output $_ }
Write-Output ("TOTAL: $total PASSED: $pass FAILED: $fail")
[IO.File]::WriteAllLines($Ev, $log)
if ($fail -gt 0) { exit 1 } else { exit 0 }