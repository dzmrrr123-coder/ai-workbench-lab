# snapshot-hashes.ps1 - record full global baseline (LAB-ONLY audit helper).
$ErrorActionPreference = "Stop"
$G = 'C:\Users\DELLLATITUDE 5300\.config\opencode'
$out = @()
$out += ("AGENTS.md=" + (Get-FileHash -LiteralPath (Join-Path $G 'AGENTS.md') -Algorithm SHA256).Hash)
$out += ("opencode.jsonc=" + (Get-FileHash -LiteralPath (Join-Path $G 'opencode.jsonc') -Algorithm SHA256).Hash)
$out += ("capability-graph.json=" + (Get-FileHash -LiteralPath (Join-Path $G 'capability-graph.json') -Algorithm SHA256).Hash)
$out += ("verification-map.json=" + (Get-FileHash -LiteralPath (Join-Path $G 'verification-map.json') -Algorithm SHA256).Hash)
foreach ($f in (Get-ChildItem -LiteralPath (Join-Path $G 'agents') -File)) {
  $out += (("agents\" + $f.Name + "=") + (Get-FileHash -LiteralPath $f.FullName -Algorithm SHA256).Hash)
}
foreach ($d in (Get-ChildItem -LiteralPath (Join-Path $G 'skills') -Directory)) {
  $p = Join-Path $d.FullName 'SKILL.md'
  $out += (("skills\" + $d.Name + "\SKILL.md=") + (Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash)
}
[IO.File]::WriteAllLines('C:\laragon\www\ai-workbench-lab\autonomous-decision-execution\snapshots\BASELINE-PRE.txt', $out)
Write-Output ("recorded " + $out.Count + " hashes")
