# setup-fixture.ps1 - copy reality pristine tree into gap-closure fixture (LAB-ONLY setup).
$ErrorActionPreference = "Stop"
$src = 'C:\laragon\www\ai-workbench-lab\end-to-end-reality-check\workproj-pristine'
$dst = 'C:\laragon\www\ai-workbench-lab\gap-closure\fixture-pristine'
foreach ($kid in (Get-ChildItem -LiteralPath $src -Force)) {
  Copy-Item -LiteralPath $kid.FullName -Destination $dst -Recurse -Force
}
Write-Output "copied:"
Get-ChildItem -LiteralPath $dst -Recurse -File | ForEach-Object { Write-Output $_.FullName }
