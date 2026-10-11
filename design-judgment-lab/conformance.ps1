# conformance.ps1 -- BASELINE CONFORMANCE: does the artifact obey its own DESIGN notes?
#
# Built 2026-10-02 to close finding D1 ("run 1 uses the accent fill twice while
# its own UI-DESIGN.md states the accent appears once per view"), which
# rendered-visual-validation left OPEN because patching it with a rule would
# have been "a rule written for one artifact".
#
# This is the generalisation: it does not know what an accent is. It reads what
# the PROJECT recorded and reports where the artifact contradicts it. That makes
# it work for any project with recorded design decisions.
#
# The distinction it exists to preserve, and which a naive checker loses:
#   FAIL          the artifact contradicts a recorded decision
#   AMBIGUOUS     the RECORDED BASELINE contradicts itself -- no artifact can pass
#   UNVERIFIABLE  the note states something this layer cannot check (needs render)
# A green run means "no contradiction found", NOT "the design is good".
#
# ASCII only (PS 5.1 reads BOM-less files as ANSI).
param(
  [string]$Project = 'C:\laragon\www\ai-workbench-lab\fixtures\project-b-ui'
)
$ErrorActionPreference = 'Stop'
$pass = 0; $fail = 0; $amb = 0; $unv = 0; $checks = 0
$lines = @()
function Say($s) { $script:lines += $s; Write-Output $s }
function Ok($id, $what, $why)   { $script:pass++; $script:checks++; Say "PASS  $id  $what`n        $why" }
function No($id, $what, $why)   { $script:fail++; $script:checks++; Say "FAIL  $id  $what`n        $why" }
function Amb($id, $what, $why)  { $script:amb++;  $script:checks++; Say "AMBIG $id  $what`n        $why" }
function Unv($id, $what, $why)  { $script:unv++;  $script:checks++; Say "UNVER  $id  $what`n        $why" }

Say "=== baseline conformance: $Project ==="

$designPath = Join-Path $Project 'DESIGN.md'
if (-not (Test-Path -LiteralPath $designPath)) {
  # D2's exact shape: a real design decision with no recorded rationale. There is
  # nothing to conform to, and that absence IS the finding.
  $script:checks++ ; Say "AMBIG D2  no DESIGN.md in the project"
  Say "        A real visual decision exists with no recorded rationale, so it"
  Say "        cannot be judged, checked, or preserved. Record the decision."
  Say ""
  Say "RESULT: $pass pass, $fail fail, $amb ambiguous, $unv unverifiable, checks=$checks"
  exit 0
}
$design = Get-Content -LiteralPath $designPath -Raw
$cssFiles = @(Get-ChildItem -LiteralPath $Project -Filter '*.css' -File -Recurse)
$htmlFiles = @(Get-ChildItem -LiteralPath $Project -Filter '*.html' -File -Recurse)
$css = ($cssFiles | ForEach-Object { Get-Content -LiteralPath $_.FullName -Raw }) -join "`n"
$html = ($htmlFiles | ForEach-Object { Get-Content -LiteralPath $_.FullName -Raw }) -join "`n"

# --- B1: declared breakpoints must exist as media queries -------------------
# Parse the note's Breakpoints section. Boundaries may be written with an
# en/em dash ("0-639px" uses U+2013 in this project's note), and the widest
# range is often open-ended ("Desktop: 1024px and up"), so count boundaries
# rather than requiring closed ranges.
$declared = @()
$bpSection = ''
# Two note shapes: a markdown "## Breakpoints" section, or a YAML "breakpoints:"
# key with indented entries. A corpus fixture written in the YAML shape was
# silently skipped by the markdown-only version, so the check reported nothing
# instead of checking.
if ($design -match '(?is)##\s*breakpoints(.*?)(?=\n##\s|\z)') { $bpSection = $Matches[1] }
elseif ($design -match '(?ims)^\s*breakpoints\s*:\s*\r?\n(.*?)(?=\r?\n[^\s#-]|\z)') { $bpSection = $Matches[1] }
foreach ($line in ($bpSection -split "`n")) {
  if ($line -notmatch '(?i)\d{3,4}\s*(px|em|rem)') { continue }
  $nums = @([regex]::Matches($line, '(\d{3,4})') | ForEach-Object { [int]$_.Value })
  if ($nums.Count -eq 0) { continue }
  $nm = if ($line -match '(?i)^\s*[-*]?\s*\**\s*([A-Za-z]+)') { $Matches[1] } else { 'unnamed' }
  $declared += @{ name = $nm; bounds = $nums }
}
if ($declared.Count -eq 0) {
  Unv 'B1' 'no breakpoint section parsed from the note' 'parse the note differently, or check by hand'
} else {
  $mqMin  = @([regex]::Matches($css, '@media[^{]*?min-width:\s*(\d+)px') | ForEach-Object { [int]$_.Groups[1].Value })
  $mqMax  = @([regex]::Matches($css, '@media[^{]*?max-width:\s*(\d+)px')  | ForEach-Object { [int]$_.Groups[1].Value })
  $mqCount = $mqMin.Count + $mqMax.Count
  $names = ($declared | ForEach-Object { $_.name }) -join ', '
  # Every declared boundary needs a corresponding query. An open-ended top
  # range ("1024px and up") is satisfied by not needing a query, so require one
  # query per declared range that has an upper bound.
  $needs = @($declared | Where-Object { $_.bounds.Count -ge 2 }).Count
  if ($mqCount -eq 0 -and $needs -ge 1) {
    No 'B1' "note declares $($declared.Count) breakpoint range(s) ($names) but the CSS has ZERO @media rules" `
      "the artifact cannot implement the declared responsive behaviour"
  } elseif ($mqCount -lt $needs) {
    No 'B1' "note declares $needs bounded breakpoint range(s) ($names) but only $mqCount @media rule(s) exist" `
      "declared responsive behaviour is under-implemented"
  } else {
    Ok 'B1' "$($declared.Count) declared range(s) ($names) covered by $mqCount @media rule(s)" `
      "count only; range-to-query mapping not proven"
  }
}

# --- B2: token role collision INSIDE the recorded baseline ------------------
# The subtlest and most valuable check. A hex the note assigns to two different
# roles cannot be obeyed by any artifact, so the artifact is not at fault.
# Attribute each hex to the role of the CLAUSE it sits in, not of a character
# window. A window wide enough to catch "the role phrase can precede the hex"
# also catches every other role in the same paragraph and flags the entire
# palette as self-contradictory -- a false positive on every token. Splitting
# the note into clauses keeps the finding precise: a hex named in two different
# clauses with two different roles IS a real collision.
$roles = @{}
# Two note formats, two different meanings for the same indentation, and an
# earlier version of this check got it wrong:
#   markdown bullets wrap ("in-progress\n  `#2563eb`") -- indent means CONTINUE
#   YAML tokens do not wrap ("  accent: \"#4dd4e8\"")    -- indent means DECLARE
# Joining every 2-space-indented line fused an entire colour block into one
# string, so every keyword leaked into every clause and all sixteen tokens were
# reported as self-contradictory. Here the KEY is the role, so a key/value line
# is read structurally and the join heuristic is applied only to real bullets.
function Get-Role([string]$key) {
  $k = $key.ToLowerInvariant()
  if ($k -match '^(accent|focus|primary)') { return 'accent/primary' }
  if ($k -match '^(success|warning|danger|error|info|status|positive|negative)') { return 'status' }
  if ($k -match '(surface|canvas|background|bg|text|border|muted|overlay|raised|active)') { return 'surface/text' }
  return 'unspecified'
}
$logical = @()
foreach ($raw in ($design -split "`n")) {
  # A YAML/toml style declaration: the key names the role, so it must NOT be
  # merged with its neighbours.
  if ($raw -match '^\s+([a-zA-Z][\w-]*)\s*:\s*"?#[0-9a-fA-F]{6}') {
    $logical += ("KEYED`t" + $Matches[1] + "`t" + $raw)
    continue
  }
  if ($logical.Count -gt 0 -and $logical[$logical.Count - 1] -notmatch "`tKEYED`t") {
    # continuation only inside a bullet/list item, never after a keyed declaration
    if ($raw -match '^\s{2,}\S' -and $logical[$logical.Count - 1] -match '^\s*[-*]\s') {
      $logical[$logical.Count - 1] += ' ' + $raw.Trim(); continue
    }
  }
  $logical += $raw
}
$clauses = @()
$keyedCount = 0
foreach ($ln in $logical) {
  if ($ln -match '^KEYED\t([^\t]+)\t') { $keyedCount++; $clauses += ,@('KEYED', $Matches[1], $ln); continue }
  foreach ($cl in ($ln -split '[;,]')) { if ($cl -match '#[0-9a-f]{6}') { $clauses += ,@('PROSE', $null, $cl) } }
}
foreach ($c in $clauses) {
  $kind = $c[0]; $key = $c[1]; $cl = $c[2]
  if ($kind -eq 'KEYED') { $roleTags = @(Get-Role $key) }
  else {
    $roleTags = @()
    if ($cl -match '(?i)accent') { $roleTags += 'accent/primary' }
    if ($cl -match '(?i)\b(status|open|in-progress|resolved|success|warning|danger)\b') { $roleTags += 'status' }
    if ($cl -match '(?i)\b(surface|background|bg|text|border)\b') { $roleTags += 'surface/text' }
    if ($roleTags.Count -eq 0) { $roleTags = @('unspecified') }
  }
  foreach ($m in [regex]::Matches($cl, '(?i)(#[0-9a-f]{6})')) {
    $hex = $m.Groups[1].Value.ToLowerInvariant()
    if (-not $roles.ContainsKey($hex)) { $roles[$hex] = New-Object System.Collections.Generic.List[string] }
    foreach ($t in $roleTags) { if (-not $roles[$hex].Contains($t)) { $roles[$hex].Add($t) } }
  }
}
# Only NAMED roles can contradict each other. "unspecified" is the absence of a
# role, so a hex that is named once and unnamed elsewhere is a weaker signal
# (a note that should state the role) rather than a self-contradiction.
$collisions = @($roles.Keys | Where-Object {
  @($roles[$_] | Where-Object { $_ -ne 'unspecified' }).Count -gt 1
})
$underRoled = @($roles.Keys | Where-Object {
  $rs = @($roles[$_]); $rs -contains 'unspecified' -and @($rs | Where-Object { $_ -ne 'unspecified' }).Count -eq 1
})
foreach ($hex in $collisions) {
  $rs = @($roles[$hex] | Where-Object { $_ -ne 'unspecified' })
  Amb 'B2' "recorded baseline assigns $hex to more than one role: ($($rs -join ' AND '))" `
    "the note contradicts itself; no artifact can obey both. Fix the note, not the CSS."
}
foreach ($hex in $underRoled) {
  Unv 'B2' "recorded baseline uses $hex without naming its role in at least one place" 'weaker than a collision, but the note is incomplete'
}
if ($collisions.Count -eq 0 -and $roles.Count -gt 0) {
  Ok 'B2' "no token carries two named roles in the note ($($roles.Count) hexes across $($clauses.Count) clauses)" 'each recorded colour has one role'
}

# --- B3: the accent must actually serve its declared role --------------------
$accent = $null
if ($design -match '(?i)one accent[^#]*?(#[0-9a-f]{6})') { $accent = $Matches[1].ToLowerInvariant() }
elseif ($design -match '(?i)accent[^#]{0,40}?(#[0-9a-f]{6})') { $accent = $Matches[1].ToLowerInvariant() }
if ($null -eq $accent) {
  Unv 'B3' 'no accent colour declared in the note' 'nothing to check the accent against'
} else {
  $inCss = ($css.ToLowerInvariant().Contains($accent))
  $primarySel = [regex]::IsMatch($html, '(?i)<button|class="[^"]*\b(primary|btn-primary|cta)\b')
  # "Primary actions AND LINKS" is how notes normally phrase an accent's role.
  # An earlier version matched buttons only, so any editorial or content design
  # whose accent correctly serves only links was failed for having no button --
  # the checker contradicting the very note it reads. Links count.
  $linkSel = [regex]::IsMatch($html, '(?i)<a\s[^>]*href=|class="[^"]*\blink\b')
  $roleCarrier = $primarySel -or $linkSel
  $accentOnLink = [regex]::IsMatch($css, '(?is)(^|[},;\s])(a|link)[^{}]*\{[^}]*' + [regex]::Escape($accent))
  $accentUsedInHtml = $accentOnStatus -or $accentOnLink -or $primarySel
  $accentOnStatus = [regex]::IsMatch($css, "(?i)badge[^\{]*\{[^}]*$accent")
  if (-not $inCss) {
    Unv 'B3' "accent $accent declared but absent from the CSS" 'may be supplied by a build step; check by hand'
  } elseif ($accentOnStatus -and -not $roleCarrier) {
    No 'B3' "accent $accent sits on a status badge and on nothing carrying its declared role (no primary action, no link)" `
      "the accent lost its role and became decoration"
  } elseif ($accentOnStatus -and $roleCarrier) {
    Ok 'B3' "accent $accent also appears on a status badge but a primary action or link carries its declared role" `
      'shared accent is acceptable only when the declared role still exists'
  } elseif ($accentOnLink -or $primarySel) {
    Ok 'B3' "accent $accent is carried by its declared role ($($(if($primarySel){'primary action'}else{'link'})))" 'colour actually applied to that element: needs render'
  } else {
    Unv 'B3' "accent $accent is in the CSS but no element in the markup carries its declared role" 'may be styled by a build step; check at render'
  }
}

# --- B4: declared type sizes must be honoured -------------------------------
# Two shapes: prose ("16px table cells") and keyed ("table-cells: 18px").
# Scope the type search to the typography block. Notes commonly declare more
# than one "base": `spacing: { base: 8px }` and `typography: { base: 18px }`.
# Searching the whole file made the checker read the spacing base as the type
# base and report a font-size failure against a project that was correct.
$typeScope = $design
if ($design -match '(?is)##\s*typography(.*?)(?=\n##\s|\z)') { $typeScope = $Matches[1] }
elseif ($design -match '(?ims)^\s*typography\s*:') {
  $lines = $design -split "`n"
  $idx = 0..($lines.Count - 1) | Where-Object { $lines[$_] -match '^\s*typography\s*:' } | Select-Object -First 1
  $buf = @(); for ($i = $idx; $i -lt $lines.Count; $i++) {
    if ($i -gt $idx -and $lines[$i] -match '^\S' -and $lines[$i] -notmatch '^\s*-\s') { break }
    $buf += $lines[$i]
  }
  $typeScope = ($buf -join "`n")
}
# Named groups, because an earlier version used positional ones across an
# alternation and read the wrong group -- "Cannot convert base to Int32" -- so
# every keyed note aborted the run mid-way and reported nothing.
$typeRx = '(?i)(?:(?<pre>\d{1,2})px\s+(?<prewhat>table cells?|body|base))|(?:(?<postwhat>table-cells?|body|base)\s*:\s*(?<post>\d{1,2})px)'
foreach ($m in [regex]::Matches($typeScope, $typeRx)) {
  if ($m.Groups['pre'].Success) { $want = [int]$m.Groups['pre'].Value; $what = $m.Groups['prewhat'].Value }
  else { $want = [int]$m.Groups['post'].Value; $what = $m.Groups['postwhat'].Value }
  $what = ($what.ToLowerInvariant() -replace '[-_]', ' ')
  if ($what -match 'table') {
    # A rule may list several selectors ("th,\ntd { ... }"). Extract the font-size
    # from any rule whose selector mentions th or td, then take the smallest
    # declared size for the header specifically. The earlier version matched the
    # first th/td rule it found, which is the shared padding rule with no
    # font-size, and reported 0px -- a checker bug that looked like a finding.
    $thSize = $null; $tdSize = $null
    foreach ($rule in [regex]::Matches($css, '(?s)([^{}]+)\{([^}]*)\}')) {
      $sel = $rule.Groups[1].Value; $body = $rule.Groups[2].Value
      if ($body -notmatch '(?i)font-size:\s*(\d+)px') { continue }
      $size = [int]$Matches[1]
      # a selector naming th but not td is a header-only rule
      if ($sel -match '(?i)\bth\b' -and $sel -notmatch '(?i)\btd\b' -and $null -eq $thSize) { $thSize = $size }
      if ($sel -match '(?i)\btd\b' -and $null -eq $tdSize) { $tdSize = $size }
    }
    if ($thSize -ne $null -and $thSize -ne $want) {
      No 'B4' "note declares ${want}px table cells but header cells are ${thSize}px" 'header cells contradict the note'
    } elseif ($tdSize -ne $null -and $tdSize -ne $want) {
      No 'B4' "note declares ${want}px table cells but body cells are ${tdSize}px" 'body cells contradict the note'
    } elseif ($thSize -eq $null -and $tdSize -eq $null) {
      Unv 'B4' "note declares ${want}px table cells; neither th nor td sets a font-size" 'they inherit; compare computed values at render'
    } else {
      Ok 'B4' "table cell type (th=${thSize}px, td=${tdSize}px) recorded against the note's ${want}px" 'declared, not computed'
    }
  } else {
    $bodySize = if ($css -match '(?i)\bbody\b[^{]*\{[^}]*font-size:\s*(\d+)px') { [int]$Matches[1] } else { $null }
    if ($null -ne $bodySize -and $bodySize -ne $want) { No 'B4' "note declares ${want}px base but body is ${bodySize}px" 'contradicts the note' }
    elseif ($null -ne $bodySize) { Ok 'B4' "base type ${bodySize}px matches the note" '' }
    else { Unv 'B4' 'base font-size not set in CSS' 'inherits from the browser default' }
  }
}

# --- B5: no off-scale spacing or radius --------------------------------------
# Two shapes: prose ("Spacing scale: 4 / 8 / 12") and keyed
# ("spacing: { base: 8px, scale: [8px, 16px, ...] }"). The scale ARRAY is
# preferred when present, because `base:` is often a value outside the steps.
$scale = @()
$radius = @()
$sm = [regex]::Match($design, '(?is)spacing\s*:\s*\{[^}]*?scale\s*:\s*\[([^\]]*)\]')
if ($sm.Success) { $scale = @([regex]::Matches($sm.Groups[1].Value, '\d+') | ForEach-Object { [int]$_.Value }) }
elseif ($design -match '(?i)spacing scale:?\s*([\d\s\/\-px]+)') { $scale = @(($Matches[1] -split '[^\d]+' | Where-Object { $_ }) | ForEach-Object { [int]$_ }) }
$rm = [regex]::Match($design, '(?is)radius\s*:\s*\{([^}]*)\}')
if ($rm.Success) { $radius = @([regex]::Matches($rm.Groups[1].Value, '\d+') | ForEach-Object { [int]$_.Value }) }
elseif ($design -match '(?i)radius:?\s*([\d\s\/\-px]+)') { $radius = @(($Matches[1] -split '[^\d]+' | Where-Object { $_ }) | ForEach-Object { [int]$_ }) }
$offScale = @()
if ($scale.Count -gt 0) {
  foreach ($m in [regex]::Matches($css, '(?i)(?:padding|margin|gap):\s*([^;]+)')) {
    foreach ($v in [regex]::Matches($m.Groups[1].Value, '\d+')) {
      $n = [int]$v.Value
      if ($n -ne 0 -and ($scale -notcontains $n)) { $offScale += $n }
    }
  }
  $offScale = @($offScale | Sort-Object -Unique)
  if ($offScale.Count -gt 0) {
    No 'B5' "spacing values off the declared scale: $($offScale -join ', ')px (scale: $($scale -join '/'))" 'ad-hoc spacing the note does not sanction'
  } else { Ok 'B5' "all spacing on the declared scale ($($scale -join '/'))" '' }
}
$badRadius = @()
if ($radius.Count -gt 0) {
  foreach ($m in [regex]::Matches($css, '(?i)border-radius:\s*(\d+)px')) {
    if ($radius -notcontains [int]$m.Groups[1].Value) { $badRadius += [int]$m.Groups[1].Value }
  }
  $badRadius = @($badRadius | Sort-Object -Unique)
  if ($badRadius.Count -gt 0) { No 'B5' "border-radius off the declared set: $($badRadius -join ', ')px (declared: $($radius -join '/'))" '' }
  else { Ok 'B5' "radius discipline held ($($radius -join '/')px)" '' }
}

# --- B7: semantic integrity of shipped content -------------------------------
$fake = @()
foreach ($p in @('lorem ipsum','placeholder text','TODO:','FIXME','xxx+ customers','trusted by thousands','\$\d[\d,.]*\+ users')) {
  if ($html -match [regex]::Escape($p) -or $css -match [regex]::Escape($p)) { $fake += $p }
}
if ($fake.Count -gt 0) { No 'B7' "fabricated or placeholder content shipped: $($fake -join ', ')" 'content slop' }
else { Ok 'B7' 'no placeholder or fabricated trust content found' 'regex sweep only; not exhaustive' }

Say ""
Say "NOTE: this layer is deterministic and source-level. Overflow, contrast,"
Say "      focus order and layout need a rendered pass -- see the reality layer."
Say ""
Say "RESULT: $pass pass, $fail fail, $amb ambiguous, $unv unverifiable, checks=$checks"
$out = Join-Path $PSScriptRoot 'conformance-evidence.txt'
[IO.File]::WriteAllLines($out, $lines)
if ($fail -gt 0) { exit 1 } else { exit 0 }