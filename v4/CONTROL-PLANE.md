# Control Plane (promotion candidate, LAB-ONLY)

Status: PROPOSED. The executive loop over the promoted V4/V5
systems — not a new orchestrator, not a parallel framework. Every
phase below names the system that already owns it; what is NEW
here is only the loop itself plus six mechanics: task graph,
dynamic replanning, next-action selection, smart stopping,
parallel/ordered delegation, completion confidence. AGENTS.md gate,
tiers, and delivery statuses stay authoritative.

## 1. Lifecycle (one owner end to end)

NORMALIZE goal (intent: concrete outcome + internal definition of
done, no unnecessary questions) -> GRAPH the work (strategy:
internal dependency nodes — backend, frontend, data, tests,
verification, docs — only domains actually needed) -> PLAN
dynamically (inspect first; drop what exists; reuse what fits;
replan when evidence changes) -> DELEGATE dependency-aware
(independent safe-parallel, dependent ordered, minimum sufficient
specialists) -> RECONCILE every result into central state
(downstream re-derives; disagreements arbitrate by source of
truth, architecture, evidence, risk, reversibility, decisions) ->
VERIFY (intelligence: impact-mapped, fresh evidence) -> RECOVER
bounded -> CHECK DONE (confidence: implementation complete?
behavior verified? regression risk acceptable? gate satisfied?
remaining issues genuinely relevant?) -> STOP correctly or CONTINUE
to the obvious next action -> DELIVER concisely.

## 2. New mechanics (the rest is reference)

- Next-action selection: after each meaningful result, take the
  obvious engineering step automatically; never stop at literal
  completion while required finish-work remains (revised-c08
  pattern: found filter-preservation bug, fixed it).
- Smart stopping: stop at actual outcome + sufficient evidence;
  never duplicate existing work (c08-run1 verify-only pattern),
  never gold-plate.
- Parallel/ordered delegation: independent work may run parallel
  when safe; dependent work stays ordered; zero-delegation with
  written reason remains valid economy (c11/u03 pattern).
- Dynamic replanning: new evidence (stale screenshots, missing
  feature, found drift) changes the plan mid-run, documented in
  one line (c10 pixel-decode adaptation pattern).
- Attention: budget 0 default, batched genuine gates, no
  micro-questions; continuation checkpoints before exhaustion;
  execute-first; communicate outcome/decisions/blockers only.

## 3. Guard

No new agents unless proven necessary (none so far: 3/3 delegation
runs used existing specialists). No always-loaded bloat: this loop
lives in orchestrator procedure, registries stay data. Permission
and MCP frozen. More intelligence must yield LESS user planning,
coordination, questions, manual work, and waiting — never more
ceremony.
