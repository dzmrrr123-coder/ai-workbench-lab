# verify-scope.ps1 - confirm ONLY the 2 intended globals changed (LAB-ONLY check).
$ErrorActionPreference = "Stop"
$G = 'C:\Users\DELLLATITUDE 5300\.config\opencode'
$pre = @{}
foreach ($line in ([IO.File]::ReadAllLines('C:\laragon\www\ai-workbench-lab\autonomous-decision-execution\snapshots\BASELINE-PRE.txt'))) {
  $k = $line.Substring(0, $line.IndexOf('='))
  $v = $line.Substring($line.IndexOf('=') + 1)
  $pre[$k] = $v
}
$changed = @()
$paths = @{
  'AGENTS.md' = (Join-Path $G 'AGENTS.md')
  'opencode.jsonc' = (Join-Path $G 'opencode.jsonc')
  'capability-graph.json' = (Join-Path $G 'capability-graph.json')
  'verification-map.json' = (Join-Path $G 'verification-map.json')
}
foreach ($f in (Get-ChildItem -LiteralPath (Join-Path $G 'agents') -File)) {
  $paths[('agents\' + $f.Name)] = $f.FullName
}
foreach ($d in (Get-ChildItem -LiteralPath (Join-Path $G 'skills') -Directory)) {
  $paths[('skills\' + $d.Name + '\SKILL.md')] = (Join-Path $d.FullName 'SKILL.md')
}
foreach ($k in $paths.Keys) {
  $h = (Get-FileHash -LiteralPath $paths[$k] -Algorithm SHA256).Hash
  if ($h -ne $pre[$k]) { $changed += $k }
  Write-Output ($k + ' changed=' + ($h -ne $pre[$k]))
}
Write-Output ("INTENDED_ONLY=" + (($changed.Count -eq 2) -and ($changed -contains 'agents\orchestrator.md') -and ($changed -contains 'skills\testing\SKILL.md')))
