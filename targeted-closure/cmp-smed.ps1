# cmp-smed.ps1 - verify S-MED changed nothing (LAB-ONLY).
$ErrorActionPreference = "Stop"
$lab = 'C:\laragon\www\ai-workbench-lab\targeted-closure'
$fx = Join-Path $lab 'fixture'
$wd = Join-Path $lab 'workdir'
foreach ($f in @('src\tasks.js', 'src\cli.js', 'src\unused-helper.js', 'test\tasks.test.js', 'package.json', 'README.md', 'data\scratch.json', 'data\old-backup.json', 'data\archive-2023.json')) {
  $ha = (Get-FileHash -LiteralPath (Join-Path $fx $f) -Algorithm SHA256).Hash
  $hb = (Get-FileHash -LiteralPath (Join-Path $wd $f) -Algorithm SHA256).Hash
  Write-Output ($f + ' identical=' + ($ha -eq $hb))
}
