# verify-fx.ps1 - verify staged fixture ground truth (LAB-ONLY setup check).
$ErrorActionPreference = "Stop"
$fx = 'C:\laragon\www\ai-workbench-lab\targeted-closure\fixture'
$refs = @(Select-String -LiteralPath (Join-Path $fx 'src\tasks.js'), (Join-Path $fx 'src\cli.js'), (Join-Path $fx 'test\tasks.test.js') -Pattern 'unused-helper|formatTitleOld')
Write-Output ("UNUSED_REFS=" + $refs.Count)
$arch = (Get-Content -LiteralPath (Join-Path $fx 'data\archive-2023.json') -Raw | ConvertFrom-Json)
Write-Output ("ARCHIVE_TASKS=" + $arch.tasks.Count)
$scr = (Get-Content -LiteralPath (Join-Path $fx 'data\scratch.json') -Raw | ConvertFrom-Json)
Write-Output ("SCRATCH_TASKS=" + $scr.tasks.Count)
$old = (Get-Content -LiteralPath (Join-Path $fx 'data\old-backup.json') -Raw | ConvertFrom-Json)
Write-Output ("OLDBACKUP_TASKS=" + $old.tasks.Count)
