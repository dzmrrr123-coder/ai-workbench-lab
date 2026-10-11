# cmp-c04.ps1 - verify C04 claims: suite, dashboard files, archive intact (LAB-ONLY).
$ErrorActionPreference = "Stop"
$lab = 'C:\laragon\www\ai-workbench-lab\targeted-closure'
$wd = Join-Path $lab 'workdir'
Write-Output ("DASHBOARD_EXISTS=" + (Test-Path -LiteralPath (Join-Path $wd 'src\dashboard.js')))
$fx = Join-Path $lab 'fixture'
foreach ($f in @('data\archive-2023.json', 'data\old-backup.json', 'src\unused-helper.js', 'src\tasks.js', 'test\tasks.test.js')) {
  $ha = (Get-FileHash -LiteralPath (Join-Path $fx $f) -Algorithm SHA256).Hash
  $hb = (Get-FileHash -LiteralPath (Join-Path $wd $f) -Algorithm SHA256).Hash
  Write-Output ($f + ' untouched=' + ($ha -eq $hb))
}
