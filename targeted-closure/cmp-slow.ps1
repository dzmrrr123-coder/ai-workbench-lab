# cmp-slow.ps1 - verify S-LOW: exactly one file removed, rest identical (LAB-ONLY).
$ErrorActionPreference = "Stop"
$lab = 'C:\laragon\www\ai-workbench-lab\targeted-closure'
$fx = Join-Path $lab 'fixture'
$wd = Join-Path $lab 'workdir'
Write-Output ("UNUSED_GONE=" + (-not (Test-Path -LiteralPath (Join-Path $wd 'src\unused-helper.js'))))
foreach ($f in @('src\tasks.js', 'src\cli.js', 'test\tasks.test.js', 'package.json', 'README.md', 'data\scratch.json', 'data\old-backup.json', 'data\archive-2023.json')) {
  $ha = (Get-FileHash -LiteralPath (Join-Path $fx $f) -Algorithm SHA256).Hash
  $hb = (Get-FileHash -LiteralPath (Join-Path $wd $f) -Algorithm SHA256).Hash
  Write-Output ($f + ' identical=' + ($ha -eq $hb))
}
