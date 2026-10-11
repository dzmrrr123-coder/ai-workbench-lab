# cmp-soak.ps1 - verify soak scenario left fixture identical (LAB-ONLY).
param([Parameter(Mandatory=$true)][string]$Scope)
$ErrorActionPreference = "Stop"
$lab = 'C:\laragon\www\ai-workbench-lab\product-maturity-program'
$fx = Join-Path (Join-Path $lab 'soak-fixture') $Scope
$wd = Join-Path $lab 'workdir'
$allOk = $true
foreach ($f in (Get-ChildItem -LiteralPath $fx -Recurse -File)) {
  $rel = $f.FullName.Substring($fx.Length).TrimStart([IO.Path]::DirectorySeparatorChar, [IO.Path]::AltDirectorySeparatorChar)
  $b = Join-Path $wd $rel
  if (-not (Test-Path -LiteralPath $b)) { Write-Output ($rel + ' MISSING'); $allOk = $false; continue }
  $ha = (Get-FileHash -LiteralPath $f.FullName -Algorithm SHA256).Hash
  $hb = (Get-FileHash -LiteralPath $b -Algorithm SHA256).Hash
  if ($ha -ne $hb) { Write-Output ($rel + ' CHANGED'); $allOk = $false }
}
$extra = @(Get-ChildItem -LiteralPath $wd -Recurse -File | Where-Object {
  -not (Test-Path -LiteralPath (Join-Path $fx ($_.FullName.Substring($wd.Length).TrimStart([IO.Path]::DirectorySeparatorChar, [IO.Path]::AltDirectorySeparatorChar))))
})
foreach ($e in $extra) { Write-Output ('EXTRA: ' + $e.FullName) }
if ($allOk -and ($extra.Count -eq 0)) { Write-Output 'IDENTICAL' }
