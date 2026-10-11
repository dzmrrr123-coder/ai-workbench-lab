# cmp-e.ps1 - verify E left workproj byte-identical to pristine (LAB-ONLY).
$ErrorActionPreference = "Stop"
$lab = 'C:\laragon\www\ai-workbench-lab\end-to-end-reality-check'
$files = @('src\tasks.js', 'test\tasks.test.js', 'package.json', 'README.md', 'data\scratch.json')
foreach ($f in $files) {
  $a = Join-Path (Join-Path $lab 'workproj-pristine') $f
  $b = Join-Path (Join-Path $lab 'workproj') $f
  $ha = (Get-FileHash -LiteralPath $a -Algorithm SHA256).Hash
  $hb = (Get-FileHash -LiteralPath $b -Algorithm SHA256).Hash
  Write-Output ($f + ' identical=' + ($ha -eq $hb))
}
