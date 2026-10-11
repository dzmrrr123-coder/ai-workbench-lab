# L1-classify.ps1 — C2 live run L1 step 1: CLASSIFY (LAB-ONLY probe).
# ASCII only. PowerShell 5.1.
. 'C:\laragon\www\ai-workbench-lab\productization-core\src\ProductCore.ps1'
. 'C:\laragon\www\ai-workbench-lab\productization-core\src\C2Ownership.ps1'
$item = @{
  Goal = 'tutup partial snapshot-cap di temp LAB'
  WantsAdviceOnly = $false
  HasHumanBlocker = $false
  IsReversible = $true
  Risk = 'low'
  CapabilityAvailable = $true
  CapabilityDenied = $false
  HasSafeFallback = $false
}
Invoke-WbCoreClassifyWorkItem -Item $item | ConvertTo-Json
