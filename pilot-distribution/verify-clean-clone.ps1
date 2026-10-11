# verify-clean-clone.ps1 - prove a consumer clone matches the verified release
# and installs from it. Fails closed on any absolute build-machine path.
# Clone path and remote are parameters so the SAME verification can run against
# the local bare remote and against the hosted private repository.
param(
  [string]$Clone = 'C:\laragon\www\ai-workbench-lab\pilot-distribution\pilot-clean-clone',
  [string]$Remote = 'C:\laragon\www\ai-workbench-lab\pilot-distribution\private-remote\wb-doctrine-pilot.git'
)
$ErrorActionPreference = "Stop"
$Artifact = 'C:\laragon\www\ai-workbench-lab\pilot\dist\repo\wb-doctrine-pilot'
$Rel = 'C:\laragon\www\ai-workbench-lab\pilot\PILOT-PACKAGE-MANIFEST.json'
$Ev = 'C:\laragon\www\ai-workbench-lab\pilot-distribution\clean-clone-evidence.txt'
$label = (Split-Path -Leaf $Remote)
$total = 0; $pass = 0; $fail = 0; $log = @()
function Check($n, $c, $d) {
  $script:total++
  if ($c) { $script:pass++; $script:log += "PASS $n" } else { $script:fail++; $script:log += "FAIL $n :: $d" }
}
$m = Get-Content -LiteralPath $Rel -Raw | ConvertFrom-Json

# C1. the clone is at the release commit, detached on the tag
$head = (git -C $Clone rev-parse HEAD).Trim()
# The release commit is taken from the clone itself (HEAD) and cross-checked
# against the tag as the remote reports it. For a hosted remote we ask the
# remote through ls-remote instead of --git-dir, which only works on a local
# bare repository.
if ($Remote -like '*://*') {
  # No ref patterns: filtering suppresses the peeled "^{}" entry that proves
  # the annotated tag points at the release commit.
  $remoteRefs = @(git ls-remote $Remote 2>&1)
  $tagLine = @($remoteRefs | Where-Object { $_ -match 'refs/tags/v1\.1\.0\^\{\}$' })
  $mainLine = @($remoteRefs | Where-Object { $_ -match 'refs/heads/main$' })
  $tagCommit = if ($tagLine.Count -eq 1) { ($tagLine[0] -split '\s+')[0] } else { "" }
  $mainCommit = if ($mainLine.Count -eq 1) { ($mainLine[0] -split '\s+')[0] } else { "" }
  Check "C0 remote exposes main and an annotated v1.1.0 tag" (($mainCommit -ne "") -and ($tagCommit -ne "")) ($remoteRefs -join ' | ')
  Check "C0 remote tag peels to the remote main commit" ($tagCommit -eq $mainCommit) ("tag=$tagCommit main=$mainCommit")
} else {
  $tagCommit = (git --git-dir=$Remote rev-list -n1 v1.1.0).Trim()
}
Check "C1 clone HEAD == release commit" ($head -eq $tagCommit) ("clone=$head release=$tagCommit")

# C2. Extract the archive the way a pilot does, BEFORE anything else. The
# archive is the install source; the repo layout is the fetch source. Both must
# stand on their own.
Add-Type -AssemblyName System.IO.Compression.FileSystem
$cloneEx = Join-Path $env:TEMP ("cloneextract-" + (Get-Date -Format "yyyyMMddHHmmss"))
if (Test-Path -LiteralPath $cloneEx) { Remove-Item -LiteralPath $cloneEx -Recurse -Force }
[IO.Compression.ZipFile]::ExtractToDirectory((Join-Path $Clone 'wb-doctrine-pilot-1.1.0.zip'), $cloneEx)

# C2. file inventory matches the verified artifact EXACTLY (this is the real
# remote-content proof; a successful push alone would not prove it)
$cloneFiles = @(Get-ChildItem -LiteralPath $Clone -Recurse -File -Force | Where-Object { $_.FullName -notmatch '\\\.git\\' } | ForEach-Object { $_.FullName.Substring($Clone.Length + 1).Replace('\', '/') } | Sort-Object)
$artFiles = @(Get-ChildItem -LiteralPath $Artifact -Recurse -File -Force | Where-Object { $_.Name -ne '.gitattributes' } | ForEach-Object { $_.FullName.Substring($Artifact.Length + 1).Replace('\', '/') } | Sort-Object)
# .gitattributes exists only in the repository (byte-exact checkout); it is not
# part of the installable artifact, so it is excluded from this comparison.
Check "C2 file inventory identical to the verified artifact" ($cloneFiles.Count -eq ($artFiles.Count + 1)) ("clone=$($cloneFiles.Count) artifact=$($artFiles.Count) expected=" + ($artFiles.Count + 1))
$diff = @(Compare-Object $artFiles @($cloneFiles | Where-Object { $_ -ne '.gitattributes' }))
Check "C2 no payload file added or missing in the clone" ($diff.Count -eq 0) (@($diff | ForEach-Object { $_.SideIndicator + ' ' + $_.InputObject }) -join ', ')
Check "C2 clone carries .gitattributes for byte-exact checkout" (Test-Path -LiteralPath (Join-Path $Clone '.gitattributes')) ""

# C3. every file is byte-identical (line endings included: .gitattributes)
$mismatch = @()
foreach ($rel in $artFiles) {
  $a = Join-Path $Artifact ($rel.Replace('/', '\'))
  $c = Join-Path $Clone ($rel.Replace('/', '\'))
  if ((Get-FileHash -Algorithm SHA256 -LiteralPath $a).Hash -ne (Get-FileHash -Algorithm SHA256 -LiteralPath $c).Hash) { $mismatch += $rel }
}
Check "C3 every payload file byte-identical after clone" ($mismatch.Count -eq 0) ($mismatch -join ', ')
Check "C3 .gitattributes preserved LF bytes (no CRLF rewrite)" ((Get-Content -LiteralPath (Join-Path $Clone '.gitattributes') -Raw) -notmatch "`r`n") ""

# C4. the archive in the clone is the released artifact
$zh = (Get-FileHash -Algorithm SHA256 -LiteralPath (Join-Path $Clone 'wb-doctrine-pilot-1.1.0.zip')).Hash.ToLowerInvariant()
Check "C4 clone archive checksum == release manifest" ($zh -eq $m.integrity.archiveSha256) ("clone=$zh manifest=" + $m.integrity.archiveSha256)

# C5. VERSION + required docs present in the clone
Check "C5 VERSION == 1.1.0" ((Get-Content -LiteralPath (Join-Path $Clone 'VERSION') -Raw).Trim() -eq '1.1.0') ""
foreach ($d in @('README.md', 'CHECKLIST.md', 'CHANGELOG.md', 'PACKAGE-MANIFEST.txt', 'doctrine', 'wb-runtime', '.gitattributes')) {
  Check "C5 clone contains $d" (Test-Path -LiteralPath (Join-Path $Clone $d)) ""
}

# C6. runtime layout survived the clone (the flattening failure)
Check "C6 runtime core/src/*.ps1 intact" (@(Get-ChildItem -LiteralPath (Join-Path $Clone 'wb-runtime\core\src') -File -Filter '*.ps1').Count -ge 5) ""
Check "C6 runtime fixtures intact" (Test-Path -LiteralPath (Join-Path $Clone 'wb-runtime\core\fixtures\mock-source\version.txt')) ""
Check "C6 doctrine has no executable content" (@(Get-ChildItem -LiteralPath (Join-Path $Clone 'doctrine') -Recurse -File | Where-Object { $_.Extension -eq '.ps1' }).Count -eq 0) ""

# C7. FAIL CLOSED on any build-machine absolute path in shipped code
$leaks = @()
foreach ($f in (Get-ChildItem -LiteralPath (Join-Path $Clone 'wb-runtime') -Recurse -File -Filter '*.ps1')) {
  $txt = Get-Content -LiteralPath $f.FullName -Raw
  foreach ($mm in [regex]::Matches($txt, '[A-Za-z]:\\[^\s"'')]*ai-workbench-lab[^\s"'')]*')) {
    $leaks += ($f.Name + " -> " + $mm.Value)
  }
}
Check "C7 no LAB absolute path outside the guarded fallback" ($leaks.Count -eq 0) ($leaks -join ' | ')
# The single documented fallback must still be guarded by a Test-Path check.
$wbTxt = Get-Content -LiteralPath (Join-Path $Clone 'wb-runtime\wb.ps1') -Raw
Check "C7 wb core resolution is guarded" ($wbTxt -match 'if \(-not \(Test-Path -LiteralPath \$Core\)\)') ""
Check "C7 wb prefers its shipped core" ($wbTxt -match '\$Core = Join-Path \$Track "core"') ""

# C8. the clone's manifest verifies against the clone itself
$bad = @(); $checked = 0; $missing = @()
foreach ($line in (Get-Content -LiteralPath (Join-Path $Clone 'PACKAGE-MANIFEST.txt'))) {
  if ($line -match '^([0-9a-f]{64})  (.+)$') {
    $hh = $Matches[1]; $rel2 = $Matches[2].Replace('/', '\')
    # Manifest paths are relative to the package root (doctrine/, wb-runtime/),
    # so they resolve inside the extracted archive, not the clone root.
    $p = Join-Path $cloneEx ($rel2)
    if (-not (Test-Path -LiteralPath $p)) { $missing += $rel2 }
    else { $checked++; if ((Get-FileHash -Algorithm SHA256 -LiteralPath $p).Hash.ToLowerInvariant() -ne $hh) { $bad += $rel2 } }
  }
}
Check "C8 shipped manifest self-verifies from the clone" ($bad.Count -eq 0 -and $checked -ge 33 -and $missing.Count -eq 0) ("checked=$checked bad=" + ($bad -join ', ') + " missing=" + ($missing -join ', '))

$log += "remote: " + $Remote
$log | ForEach-Object { Write-Output $_ }
Write-Output ("TOTAL: $total PASSED: $pass FAILED: $fail")
[IO.File]::WriteAllLines($Ev, $log)
if ($fail -gt 0) { exit 1 } else { exit 0 }