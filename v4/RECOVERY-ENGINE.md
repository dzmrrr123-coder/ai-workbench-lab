# Recovery Engine + Degraded Mode + Health (V4 promotion candidate, LAB-ONLY)

Status: PROPOSED. Extends AGENTS.md sections 11 (preflight) and 12
(failure). Capability causes stay owned by section 11.

## 1. Failure classification -> recovery (diagnose before fixing)

- TRANSIENT -> bounded retry (max 2), then escalate.
- PERMISSION -> stop; decide if approval is appropriate; never route around.
- CAPABILITY -> alternate capability / documented fallback; mark NOT VERIFIED.
- BUG -> diagnose smallest repro, fix or revert smallest step.
- ENVIRONMENT -> isolate env issue, report as environmental.
- CONTEXT -> re-discover ONLY the missing context.
- DESIGN -> revise the design decision, keep identity human-owned.
- DATA -> preserve the source of truth; no destructive fix without approval.
- EXTERNAL -> fail structured with what/who/contract.
- HUMAN DECISION -> escalate with options + recommendation; stop at boundary.

Never infinite retry. Never fabricate success. Detect -> diagnose ->
classify -> recover -> verify -> report, with the classification named.

## 2. Degraded-mode matrix (this session's observed states)

- browser UNAVAILABLE -> source verification; visual NOT VERIFIED.
- Blender UNAVAILABLE (current) -> code/scene path if legitimate; live 3D
  execution NOT VERIFIED; no claimed renders.
- specialist UNAVAILABLE -> orchestrator continues directly when safe.
- MCP disconnected -> reconnect or fallback; never fake the tool result.
- DB unreachable -> migration notes + rollback plan; data NOT VERIFIED.

## 3. Blender first-class (relevant-only)

Use for modeling, object manipulation, materials, lighting, camera, scene,
animation, inspection, validation. Three.js/WebGL for web interactive 3D.
Call it only when the task is actually 3D. Verify by scene/object impact.
This session: UNAVAILABLE (no MCP configured) -> degraded path above.

## 4. Workbench health (check before complex tasks)

Agents | skills | routing | permissions | MCP | memory | design engine |
verification | delivery gate | recovery | benchmarks.

HEALTHY (all AVAILABLE) / DEGRADED (a needed capability down, fallback
documented) / BROKEN (no safe path -> stop and report). Current session:
DEGRADED by design (Blender + ux MCP down, allow-all permission posture
accepted by human 2026-09-29).

## 5. Observability (structured, no chain-of-thought leak)

Every non-trivial delivery states: why this strategy, why these tools /
agents / checks, which evidence (fresh vs reused), what is NOT VERIFIED
and why, what changed vs baseline. One compact block, not a narration.
