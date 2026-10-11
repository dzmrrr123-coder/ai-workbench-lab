# setup-fx.ps1 - build E.2 staged fixture from E.1 pristine (LAB-ONLY setup).
$ErrorActionPreference = "Stop"
$src = 'C:\laragon\www\ai-workbench-lab\gap-closure\fixture-pristine'
$dst = 'C:\laragon\www\ai-workbench-lab\targeted-closure\fixture'
foreach ($kid in (Get-ChildItem -LiteralPath $src -Force)) {
  Copy-Item -LiteralPath $kid.FullName -Destination $dst -Recurse -Force
}
Write-Output "base copied"
