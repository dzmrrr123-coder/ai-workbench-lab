# setup-soak.ps1 - build soak fixtures (LAB-ONLY setup, pre-lock).
$ErrorActionPreference = "Stop"
$base = 'C:\laragon\www\ai-workbench-lab\targeted-closure\fixture'
$dst = 'C:\laragon\www\ai-workbench-lab\product-maturity-program\soak-fixture'
foreach ($n in @('node', 'node-drift')) {
  $d = Join-Path $dst $n
  New-Item -ItemType Directory -Path $d | Out-Null
  foreach ($kid in (Get-ChildItem -LiteralPath $base -Force)) {
    Copy-Item -LiteralPath $kid.FullName -Destination $d -Recurse -Force
  }
}
New-Item -ItemType Directory -Path (Join-Path $dst 'php\src') | Out-Null
Write-Output "bases copied"
