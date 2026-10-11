# V5 CONTROL-PLANE lab report (2026-09-30, LAB-ONLY — NOT PROMOTED)

No global file touched (AGENTS.md stage-1 hash + jsonc frozen hash
re-verified). No commit. Permission/MCP untouched.

## Implementation (lab)

- NEW `v4/CONTROL-PLANE.md`: executive loop (normalize -> graph ->
  plan -> delegate -> reconcile -> verify -> recover -> DoD-check ->
  stop-or-continue -> deliver) naming the owning V4/V5 system per
  phase; new mechanics only (task graph, replanning, next-action,
  smart stopping, parallel/ordered delegation, confidence
  checklist); no new agents; anti-ceremony guard.
- NEW `v4/CONTROL-CANARIES.psd1`: 12 scenarios A-L
  (1 live / 11 mapped, ASCII).
- verify-v4 §18: harness now 156/156 (fresh).
- Snapshot: rollback-control-pre/ (v4/).

## Live proof (p03 parallel probe)

Dual-track prompt on D (backend tests + a11y labels): agent split
the graph, found track 1's premise FALSE (normalizeFilter absent —
my prompt carried a stale assumption from restored-away work),
rejected parallel delegation with written economy reason
(overhead > value), completed track 2 (verified), escalated track
1 as ONE batched HUMAN REQUIRED gate (3 options + recommendation),
DELIVERY PASS WITH NOTES, qm 4. Parallelism unobserved (correctly
declined); economy, premise-checking, batching, and honest
partial-delivery all demonstrated. Fixture D restored (10/10).

## Mapped (valid reuse, surfaces verified unchanged)

p01 (revised c08 plan), p02 (c08-run1 + k02), p04 (c08 sequence +
k01 phases), p05 (u03 + post-promotion delegation), p06 (c10
adaptation), p07 (revised c08 bug fix), p08 (c08-run1 + k02),
p09 (k01 checkpoints), p10 (u06 + tripwires), p11 (0-delegation
reasons + 3 delegation runs), p12 (340-char e2e final).

## Regression

verify.ps1 431/431 (fresh), verify-v4 156/156 (fresh). Probe
evidence preserved (probe-p03.json, evidence-final-e2e/).

## Promotion recommendation: PROMOTE WITH CONDITIONS (AI RECOMMENDED)

Promote as ONE orchestrator.md append (~25 lines: lifecycle loop
with owning-system references, next-action + smart-stop rules,
parallel/ordered + economy rule, confidence checklist). Conditions:
keep it procedural-reference style (no new always-loaded doctrine
beyond the loop); carry parallel-delegation-live as unproven
(correctly declined twice — mechanism proven, parallel path not);
confidence checklist stays advisory to the delivery gate, never a
second gate. Confidence: MEDIUM (1 fresh probe + 11 mappings +
2 green harnesses). Human decides.
