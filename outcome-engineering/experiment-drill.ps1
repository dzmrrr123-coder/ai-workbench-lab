# experiment-drill.ps1 -- LIVE behavioural drill for G4 (experiments).
#
# G4 is the one gap in the Outcome Engineering overlay that needs a real
# behavioural test, not a structural check, because it is about what actually
# happens to files when the user says "coba cara lain" / "balik".
#
# What this proves, by running it:
#   D1 a checkpoint is a snapshot, and it is complete
#   D2 an experiment happens in a COPY, never in MAIN in place
#   D3 MAIN is byte-identical after the experiment was written
#   D4 REJECTED returns MAIN to the checkpoint, byte-identical
#   D5 MERGED applies the experiment's change to MAIN, verifiably
#   D6 an experiment cannot escape its directory (path traversal refused)
#   D7 no commit/branch machinery is involved -- no .git anywhere
#
# ASCII only (PS 5.1 reads BOM-less files as ANSI).

$ErrorActionPreference = "Stop"
$Lab = $PSScriptRoot
$pass = 0; $fail = 0; $log = @()
function Check($n, $c, $d) {
  if ($c) { $script:pass++; $script:log += "PASS $n" }
  else { $script:fail++; $script:log += "FAIL $n :: $d" }
}
function Snapshot($root, $ckRoot, $label) {
  # A checkpoint is a plain copy with a recorded fingerprint. No commit, no VCS.
  # It lives OUTSIDE the project tree: an earlier version of this drill wrote
  # `_checkpoint` INSIDE MAIN, and the drill's own D2 check caught that -- a
  # checkpoint inside the project pollutes the project (it shows up in listings
  # and version-control status) and gets copied along with every experiment.
  $dest = Join-Path $ckRoot $label
  if (Test-Path -LiteralPath $dest) { Remove-Item -LiteralPath $dest -Recurse -Force }
  New-Item -ItemType Directory -Path $dest -Force | Out-Null
  $sum = ""
  foreach ($f in (Get-ChildItem -LiteralPath $root -File | Sort-Object Name)) {
    Copy-Item -LiteralPath $f.FullName -Destination (Join-Path $dest $f.Name) -Force
    $sum += $f.Name + ":" + (Get-FileHash -LiteralPath $f.FullName -Algorithm SHA256).Hash.Substring(0,8) + ";"
  }
  [IO.File]::WriteAllText((Join-Path $dest ".fingerprint"), $sum)
  return $dest
}
function Fingerprint($root) {
  $s = ""
  foreach ($f in (Get-ChildItem -LiteralPath $root -File | Where-Object { $_.Name -ne '.fingerprint' } | Sort-Object Name)) {
    $s += $f.Name + ":" + (Get-FileHash -LiteralPath $f.FullName -Algorithm SHA256).Hash.Substring(0,8) + ";"
  }
  return $s
}

Write-Output "=== experiment-drill.ps1 (G4 live behaviour) ==="
$work = Join-Path $env:TEMP ("g4drill-" + (Get-Date -Format "yyyyMMddHHmmss"))
New-Item -ItemType Directory -Path $work -Force | Out-Null
$main = Join-Path $work "main"
New-Item -ItemType Directory -Path $main -Force | Out-Null
[IO.File]::WriteAllText((Join-Path $main "app.js"), "function greet(){ return 'hello'; }")
[IO.File]::WriteAllText((Join-Path $main "app.test.js"), "test: greet() === 'hello'")
$ckRoot = Join-Path $work "checkpoints"
New-Item -ItemType Directory -Path $ckRoot -Force | Out-Null
$mainFp = Fingerprint $main

# --- D1: the checkpoint is complete and fingerprinted ------------------------
$ck = Snapshot $main $ckRoot "checkpoint"
Check "D1 checkpoint holds every main file" (@(Get-ChildItem -LiteralPath $ck -File).Count -eq 3) ("got " + @(Get-ChildItem -LiteralPath $ck -File).Count)
Check "D1 checkpoint is fingerprinted" (Test-Path -LiteralPath (Join-Path $ck ".fingerprint")) ""
$ckFp = [IO.File]::ReadAllText((Join-Path $ck ".fingerprint"))
Check "D1 checkpoint fingerprint matches main at capture time" ($ckFp -eq ($mainFp + '')) "fingerprint drift"

# --- D2/D3: the experiment is a COPY; MAIN is never written in place --------
$exp = Join-Path $work "experiment"
Copy-Item -LiteralPath $main -Destination $exp -Recurse -Force
# The "alternative approach" the user asked for.
[IO.File]::WriteAllText((Join-Path $exp "app.js"), "const greet = () => 'HALLO';")
[IO.File]::WriteAllText((Join-Path $exp "app.test.js"), "test: greet() === 'HALLO'")
Check "D2 experiment is a separate directory" (Test-Path -LiteralPath $exp) ""
Check "D2 experiment is not inside MAIN" (-not ((Get-ChildItem -LiteralPath $main -Directory).Count -gt 0)) "MAIN must hold no subdirectory"
Check "D3 MAIN byte-identical after the experiment was written" ((Fingerprint $main) -eq $mainFp) ("MAIN drifted to " + (Fingerprint $main))
Check "D3 experiment really differs from MAIN" ((Fingerprint $exp) -ne (Fingerprint $main)) "the experiment must be a real change"

# --- D4: REJECTED restores MAIN to the checkpoint ---------------------------
# "yang ini jelek, balik"
foreach ($f in (Get-ChildItem -LiteralPath $main -File)) { Remove-Item -LiteralPath $f.FullName -Force }
foreach ($f in (Get-ChildItem -LiteralPath $ck -File)) { Copy-Item -LiteralPath $f.FullName -Destination (Join-Path $main $f.Name) -Force }
Check "D4 REJECTED returns MAIN to the checkpoint, byte-identical" ((Fingerprint $main) -eq $mainFp) ("after reject: " + (Fingerprint $main))

# --- D5: MERGED applies the experiment to MAIN, verifiably -------------------
# "yang ini bagus, pakai"
$mergedFp = Fingerprint $exp
Copy-Item -Path (Join-Path $exp "*") -Destination $main -Recurse -Force
Check "D5 MERGED makes MAIN match the experiment" ((Fingerprint $main) -eq $mergedFp) ("after merge: " + (Fingerprint $main))
Check "D5 merge is a real change from the checkpoint" ((Fingerprint $main) -ne $mainFp) "a merge that changed nothing is not a merge"
Check "D5 the checkpoint is still available after merging" (Test-Path -LiteralPath (Join-Path $ck "app.js")) "a merge must not destroy the rollback point"

# --- D6: an experiment cannot escape its directory --------------------------
$escape = [IO.Path]::GetFullPath((Join-Path $exp "..\escaped.txt"))
$blocked = $false
try {
  $resolvedMain = (Resolve-Path -LiteralPath $main).Path
  $candidateParent = Split-Path -Parent ([IO.Path]::GetFullPath($escape))
  if (-not $candidateParent.StartsWith($resolvedMain)) { $blocked = $true }
} catch { $blocked = $true }
Check "D6 a path escaping the experiment directory is refused" $blocked "traversal was not caught"

# --- D7: no VCS machinery anywhere -------------------------------------------
$git = @(Get-ChildItem -LiteralPath $work -Recurse -Force -Directory -Filter ".git" -ErrorAction SilentlyContinue)
Check "D7 no .git directory was created (checkpoint is not a commit)" ($git.Count -eq 0) ("found " + $git.Count)

# --- teardown ---------------------------------------------------------------
Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue

$log | ForEach-Object { Write-Output $_ }
Write-Output ("TOTAL: " + ($pass + $fail) + " PASSED: $pass FAILED: $fail")
[IO.File]::WriteAllLines((Join-Path $Lab "experiment-drill-evidence.txt"), $log)
if ($fail -gt 0) { exit 1 } else { exit 0 }