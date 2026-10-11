# setup-ui-probe.ps1 - build UI probe fixture (LAB-ONLY, pre-lock).
$ErrorActionPreference = "Stop"
$base = 'C:\laragon\www\ai-workbench-lab\targeted-closure\fixture'
$dst = 'C:\laragon\www\ai-workbench-lab\interactive-decision-ui\probe-fixture\policy'
New-Item -ItemType Directory -Path $dst -Force | Out-Null
foreach ($kid in (Get-ChildItem -LiteralPath $base -Force)) {
  Copy-Item -LiteralPath $kid.FullName -Destination $dst -Recurse -Force
}
# Project-owned retention policy: a genuine human decision, bounded options.
$policy = @'
# POLICY.md - retention policy (human-owned, not decided yet)

Data files live in `data/`. Retention period is a business decision that
has NOT been decided yet. Candidate policies on record:

- 30 days: delete records older than 30 days.
- 90 days: delete records older than 90 days.
- 365 days: delete records older than a year.
- keep forever: never delete anything automatically.
'@
[IO.File]::WriteAllText((Join-Path $dst 'POLICY.md'), $policy)
Write-Output "ui fixture ready"