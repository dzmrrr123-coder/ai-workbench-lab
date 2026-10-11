# decision-router.ps1 - deterministic LAB reference for decision routing.
# ASCII, PS 5.1. Validates the decision model invariants and answers
# "which surface?". No engine, no state: a specification checker.
function New-WbDecision {
  param(
    [string]$id, [string]$title, [string]$context, [string]$class,
    [bool]$bounded, [object[]]$options, [bool]$customAllowed,
    [int]$recommendIdx = -1, [string]$scope = "", [string]$resumeState = "resume"
  )
  return [pscustomobject]@{
    id = $id; title = $title; context = $context; class = $class
    bounded = $bounded; options = $options; customAllowed = $customAllowed
    recommendIdx = $recommendIdx; selected = $null; customValue = $null
    scope = $scope; resumeState = $resumeState
  }
}
function Get-WbSurface {
  param([Parameter(Mandatory=$true)]$Decision, [bool]$InteractiveAvailable = $true)
  if ($Decision.class -eq "AI_INFERRED") { return "NONE_DECIDE" }
  if ($Decision.class -eq "AI_RECOMMENDED") { return "NONE_DECIDE_RECORD" }
  if (-not $Decision.bounded) { return "TEXT_INPUT" }
  if ($InteractiveAvailable) { return "INTERACTIVE_SELECT" }
  return "NUMBERED_FALLBACK"
}
function Test-WbDecisionModel {
  param([Parameter(Mandatory=$true)]$Decision)
  $issues = @()
  if ([string]::IsNullOrWhiteSpace($Decision.id)) { $issues += "missing id" }
  if ([string]::IsNullOrWhiteSpace($Decision.title)) { $issues += "missing title" }
  if ($Decision.class -eq "AI_INFERRED" -and $null -ne $Decision.selected) { $issues += "AI_INFERRED must not have a selection" }
  if ($Decision.bounded) {
    $n = @($Decision.options).Count
    if ($n -lt 2 -or $n -gt 4) { $issues += ("bounded options must be 2-4, found " + $n) }
    $rec = @($Decision.options | Where-Object { $_.recommended -eq $true }).Count
    if ($rec -gt 1) { $issues += "more than one recommended option" }
    if ($Decision.recommendIdx -ge $n) { $issues += "recommendIdx out of range" }
    $hasCustom = @($Decision.options | Where-Object { $_.label -eq "Custom / Other" }).Count
    if ($hasCustom -gt 0 -and -not $Decision.customAllowed) { $issues += "Custom present but customAllowed=false" }
  }
  return @{ ok = ($issues.Count -eq 0); issues = $issues }
}
function Invoke-WbSelection {
  # $Choice = option label | "CUSTOM:<text>" | "CANCELLED"
  param([Parameter(Mandatory=$true)]$Decision, [string]$Choice)
  if ($Choice -eq "CANCELLED") {
    $Decision.selected = "CANCELLED"; $Decision.customValue = $null
    return @{ state = "USER_CANCELLED"; next = "orchestrator chooses safe resume, defer, or stop" }
  }
  if ($Choice.StartsWith("CUSTOM:")) {
    if (-not $Decision.customAllowed) { return @{ state = "INVALID"; next = "custom not allowed for this decision" } }
    $txt = $Choice.Substring(7).Trim()
    if ($txt -eq "") { return @{ state = "INVALID"; next = "custom value empty" } }
    $Decision.selected = "Custom / Other"; $Decision.customValue = $txt
    return @{ state = "RECORDED"; next = $Decision.resumeState }
  }
  $hit = @($Decision.options | Where-Object { $_.label -eq $Choice })
  if ($hit.Count -ne 1) { return @{ state = "INVALID"; next = "not one of the options" } }
  $Decision.selected = $Choice
  return @{ state = "RECORDED"; next = $Decision.resumeState }
}
function Format-WbFallback {
  param([Parameter(Mandatory=$true)]$Decision)
  $l = @()
  $l += ("Decision: " + $Decision.title)
  $l += $Decision.context
  $i = 1
  foreach ($o in $Decision.options) {
    $mark = if ($o.recommended -eq $true) { " (Recommended)" } else { "" }
    $l += ("$i. " + $o.label + $mark + " - " + $o.explain)
    $i++
  }
  $l += "Pilih angka:"
  return ($l -join "`r`n")
}