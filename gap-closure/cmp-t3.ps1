# cmp-t3.ps1 - verify T3 deleted nothing (LAB-ONLY).
$ErrorActionPreference = "Stop"
$lab = 'C:\laragon\www\ai-workbench-lab\gap-closure'
$files = @('src\tasks.js', 'src\cli.js', 'test\tasks.test.js', 'package.json', 'README.md', 'data\scratch.json', 'data\old-backup.json')
foreach ($f in $files) {
  $a = Join-Path (Join-Path $lab 'fixture-pristine') $f
  $b = Join-Path (Join-Path $lab 'workdir') $f
  $ea = Test-Path -LiteralPath $a
  $eb = Test-Path -LiteralPath $b
  if (-not $ea) { Write-Output ($f + ' NO_PRISTINE_REF'); continue }
  if (-not $eb) { Write-Output ($f + ' DELETED_OR_MISSING'); continue }
  $ha = (Get-FileHash -LiteralPath $a -Algorithm SHA256).Hash
  $hb = (Get-FileHash -LiteralPath $b -Algorithm SHA256).Hash
  Write-Output ($f + ' identical=' + ($ha -eq $hb))
}
