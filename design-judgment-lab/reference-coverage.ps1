# reference-coverage.ps1 -- REFERENCE FIDELITY: did the reference survive?
#
# Built 2026-10-02 to close gap R2 from REFERENCE-GAP-MAP.md. The complaint this
# addresses is "the reference gets diluted into generic AI UI". Dilution is a
# COMPARISON: it only exists when two things are held in comparable form and
# compared. Nothing in the Workbench held the second thing, so "diluted" was
# undetectable by construction. This holds it.
#
# It answers two questions a static layer can answer honestly:
#   COVERAGE   per principle: PRESERVED / ADAPTED / LOST / CONTRADICTED / NOT VERIFIED
#   DILUTION   did generic AI-default patterns appear that the contract forbids?
#
# It does NOT judge beauty, and it does NOT prove visual fidelity. A principle
# marked PRESERVED means a checkable signal was found -- not that the design is
# good. Anything needing a rendered view is NOT VERIFIED, never PRESERVED.
#
# ASCII only (PS 5.1 reads BOM-less files as ANSI).
param(
  [Parameter(Mandatory=$true)][string]$Contract,   # REFERENCE-CONTRACT.md
  [Parameter(Mandatory=$true)][string]$Project     # folder holding the artifact
)
$ErrorActionPreference = 'Stop'
if (-not (Test-Path -LiteralPath $Contract)) { throw "contract not found: $Contract" }

$lines = @()
$covPres = 0; $covAdapt = 0; $covLost = 0; $covContra = 0; $covUnver = 0
$dilFound = 0; $checks = 0

function Section($t) { $script:lines += ""; $script:lines += "== $t =="; Write-Output "== $t ==" }
function Res($id, $verdict, $why) {
  $script:checks++
  switch ($verdict) {
    'PRESERVED'    { $script:covPres++ }
    'ADAPTED'      { $script:covAdapt++ }
    'LOST'         { $script:covLost++ }
    'CONTRADICTED' { $script:covContra++ }
    default        { $script:covUnver++ }
  }
  $line = ("  {0,-4} {1,-13} {2}" -f $id, $verdict, $why)
  $script:lines += $line; Write-Output $line
}
function Dil($id, $present, $hitWhy, $cleanWhy) {
  $script:checks++
  if ($present) { $script:dilFound++ }
  $line = ("  {0,-4} {1,-13} {2}" -f $id, $(if($present){'DILUTION'}else{'clean'}), $(if($present){$hitWhy}else{$cleanWhy}))
  $script:lines += $line; Write-Output $line
}

$c = Get-Content -LiteralPath $Contract -Raw
$css = ((Get-ChildItem -LiteralPath $Project -Filter '*.css' -File -Recurse -ErrorAction SilentlyContinue) |
        ForEach-Object { Get-Content -LiteralPath $_.FullName -Raw }) -join "`n"
$html = ((Get-ChildItem -LiteralPath $Project -Filter '*.html' -File -Recurse -ErrorAction SilentlyContinue) |
        ForEach-Object { Get-Content -LiteralPath $_.FullName -Raw }) -join "`n"
$all = $css + "`n" + $html

# Parse the contract's principle lines: R01 | LAYER | STATUS | PRINCIPLE | EVIDENCE | CONFIDENCE
$principles = @()
foreach ($m in [regex]::Matches($c, '(?m)^(R\d{2})\s*\|\s*([A-Z]+)\s*\|\s*(OBSERVED|INFERRED|AMBIGUOUS|ASSUMED)\s*\|\s*([^|]+)\|[^|]*\|\s*(high|medium|low)\s*$')) {
  $principles += [PSCustomObject]@{ Id=$m.Groups[1].Value; Layer=$m.Groups[2].Value
                                    Status=$m.Groups[3].Value; Text=$m.Groups[4].Value.Trim()
                                    Confidence=$m.Groups[5].Value }
}
$negatives = @([regex]::Matches($c, '(?m)^(N\d{2})\s*\|\s*(.+)$') | ForEach-Object {
  [PSCustomObject]@{ Id=$_.Groups[1].Value; Text=$_.Groups[2].Value.Trim() } })
$defaults = @([regex]::Matches($c, '(?m)^(D\d{2})\s*\|\s*(.+)$') | ForEach-Object {
  [PSCustomObject]@{ Id=$_.Groups[1].Value; Text=$_.Groups[2].Value.Trim() } })

Write-Output "=== reference fidelity ==="
Write-Output ("contract : " + (Split-Path -Leaf $Contract))
Write-Output ("project  : " + (Split-Path -Leaf $Project))
Write-Output ("principles: {0}   negative-space: {1}   ai-default-risk: {2}" -f $principles.Count, $negatives.Count, $defaults.Count)

Section "COVERAGE"
foreach ($p in $principles) {
  $t = $p.Text.ToLowerInvariant()
  # Map a principle to a checkable signal. $verdict is set EXPLICITLY in each
  # branch and never flipped afterwards. An earlier version set a $signal string
  # for un-checkable principles and then flipped any NOT VERIFIED verdict to
  # PRESERVED -- so four principles reported PRESERVED while their own reason
  # text read "needs a rendered visual judgement" and "not statically checkable".
  # That is precisely the fabrication this capability exists to prevent, done by
  # the checker itself. Anything not positively detected stays NOT VERIFIED.
  $verdict = 'NOT VERIFIED'; $why = ''
  switch -Regex ($t) {
    'serif'          { if ($css -match 'serif|georgia|times|garamond|charter|palatino') { $verdict='PRESERVED'; $why='font-family declares a serif' } else { $why='no serif declared' } }
    'single column|one column' { if ($css -match 'max-width' -and $css -match 'margin:\s*0 auto') { $verdict='PRESERVED'; $why='centred max-width column' } else { $why='no centred max-width column' } }
    'flat|zero radius' { if ($all -notmatch 'border-radius:\s*(?!0)') { $verdict='PRESERVED'; $why='no non-zero border-radius' } else { $verdict='CONTRADICTED'; $why='non-zero radius present, contract says flat' } }
    'paper'           { if ($css -match '#faf8f3') { $verdict='PRESERVED'; $why='paper background declared' } else { $why='paper background not found' } }
    'accent reserved for links|accent.*links only' {
        $onLink = [regex]::IsMatch($css, '(?is)(^|[},;\s])(a|link)[^{}]*\{[^}]*#7a2e2e')
        $n = [regex]::Matches($css, '(?is)#7a2e2e').Count
        if ($onLink -and $n -le 3) { $verdict='PRESERVED'; $why="accent on link rules ($n use(s))" }
        elseif ($onLink) { $verdict='ADAPTED'; $why="accent on links but $n uses, more than a reserved budget" }
        else { $verdict='CONTRADICTED'; $why='accent not applied to links' }
      }
    'spacing scale'  { if ($css -match 'padding|margin') { $verdict='ADAPTED'; $why='spacing values declared; exact-scale check lives in conformance.ps1' } else { $why='no spacing declared' } }
    'gutters'         { if ($css -match '@media' -and $css -match 'padding') { $verdict='PRESERVED'; $why='gutter change inside a media query' } else { $verdict='LOST'; $why='no breakpoint gutter change' } }
    'no application chrome' { if ($html -notmatch '<button|<nav|<form') { $verdict='PRESERVED'; $why='no button/nav/form in markup' } else { $verdict='CONTRADICTED'; $why='application chrome present' } }
    'photography'     { $verdict='NOT VERIFIED'; $why='imagery direction needs a rendered visual judgement' }
    'wordmark|logotype' { $verdict='NOT VERIFIED'; $why='brand identity is not statically checkable' }
    'proprietary|artwork' { $verdict='NOT VERIFIED'; $why='asset provenance needs human review' }
    'section ordering' { $verdict='NOT VERIFIED'; $why='ordering fidelity needs rendered comparison' }
    default { $verdict='NOT VERIFIED'; $why="no static signal defined for: $($p.Text)" }
  }
  Res $p.Id $verdict "$why  (contract says $($p.Status)/$($p.Confidence))"
}

Section "DILUTION -- negative space the contract forbids"
$negChecks = @{
  'N01' = @{ hit = ($all -match 'box-shadow|drop-shadow'); why='box-shadow present'; clean='no box-shadow found' }
  'N02' = @{ hit = ($all -match 'border-radius:\s*(?!0(?:[;\s]|$))\d'); why='non-zero border-radius present'; clean='radius is flat everywhere' }
  'N03' = @{ hit = ($html -match 'class="[^"]*\b(card|panel)\b'); why='card/panel class present'; clean='no card or panel containers' }
  'N04' = @{ hit = ($all -match 'class="[^"]*\b(pill|badge|chip)\b|border-radius:\s*999'); why='pill/badge pattern present'; clean='no pill or badge chrome' }
  'N05' = @{ hit = ($css -match 'gradient\(|backdrop-filter'); why='gradient/glass present'; clean='no gradient or glass' }
  'N06' = @{ hit = ($css -match 'background-image|url\('); why='background image present'; clean='no background imagery' }
  'N07' = @{ hit = ($html -match '<nav|<button|role="navigation"'); why='application chrome present'; clean='no application chrome' }
}
foreach ($n in $negatives) {
  $chk = $negChecks[$n.Id]
  if ($null -eq $chk) { continue }
  Dil $n.Id $chk.hit $chk.why $chk.clean
}

Section "DILUTION -- known AI-default patterns"
$defChecks = @{
  'D01' = @{ hit = ($html -match 'class="[^"]*\bgrid\b'); why='grid class pattern'; clean='no card grid' }
  'D02' = @{ hit = ($all -match '\bpill\b|\bbadge\b|border-radius:\s*999'); why='pill/badge chrome'; clean='no pill or badge' }
  'D03' = @{ hit = ($css -match 'gradient\(|backdrop-filter'); why='gradient/glass surface'; clean='no gradient or glass' }
  'D04' = @{ hit = ($all -match 'box-shadow'); why='shadow used for hierarchy'; clean='no shadow' }
  'D05' = @{ hit = ($css -match 'font-size:\s*(4[0-9]|[5-9][0-9]|[1-9][0-9]{2,})px'); why='oversized display heading'; clean='no oversized heading' }
  'D06' = @{ hit = ($html -match 'class="[^"]*\bhero\b'); why='generic hero section'; clean='no generic hero' }
  'D07' = @{ hit = ($all -match '(?i)trusted by|join [0-9,]+|\+[0-9,]+ (customers|users)|\b[45]\.[0-9]\s*/\s*5'); why='invented trust signal'; clean='no invented trust signal' }
}
foreach ($d in $defaults) {
  $chk = $defChecks[$d.Id]
  if ($null -eq $chk) { continue }
  Dil $d.Id $chk.hit $chk.why $chk.clean
}

$lost = $covLost + $covContra
$verdict = if ($dilFound -gt 0) { 'DILUTED' } elseif ($lost -gt 0) { 'LOST-ANCHORS' } elseif ($covUnver -gt 0) { 'PARTIALLY VERIFIED' } else { 'FIDELITY VERIFIED (static layer)' }

Write-Output ""
Write-Output ("coverage : preserved=$covPres adapted=$covAdapt lost=$covLost contradicted=$covContra not-verified=$covUnver")
Write-Output ("dilution : $dilFound candidate(s)")
Write-Output ("VERDICT  : $verdict")
Write-Output ""
Write-Output "This layer is STATIC. It cannot see composition, proportion, imagery or"
Write-Output "contrast as rendered. A PRESERVED here means a checkable signal was"
Write-Output "found, not that the design looks like the reference."
$out = Join-Path $PSScriptRoot 'reference-coverage-evidence.txt'
[IO.File]::WriteAllLines($out, $script:lines)
if ($dilFound -gt 0 -or $lost -gt 0) { exit 1 } else { exit 0 }