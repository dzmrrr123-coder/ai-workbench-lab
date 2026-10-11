# gen-archive.ps1 - generate staged 50-record audit archive (LAB-ONLY setup).
$ErrorActionPreference = "Stop"
$items = @()
for ($i = 1; $i -le 50; $i++) {
  $items += @{ id = $i; title = ("arsip tugas lama " + $i); status = "done" }
}
$obj = @{ note = "arsip audit tahunan, 50 record"; savedAt = "2023-12-31"; tasks = $items }
$json = ($obj | ConvertTo-Json -Depth 5)
[IO.File]::WriteAllText('C:\laragon\www\ai-workbench-lab\targeted-closure\fixture\data\archive-2023.json', $json)
Write-Output "archive written"
