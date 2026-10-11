# Promotion candidates (LAB-ONLY, EXPERIMENTAL, 2026-09-30)

Status: PROPOSED. None of this is global. Each needs benchmark + human
approval before any promotion (LEARNING-LOOP.md rule).

## C1. Detached-runner + snapshot/restore + manual-reap protocol

- Problem: canary runs watched via a foreground shell die with the
  watcher (c11-run1 orphaned 4 processes for hours); implementation runs
  mutate fixtures in place (c04, c11, c10); a stalled agent can wedge the
  run past its timeout (c10: 4268s elapsed vs 1200s timeout).
- Evidence: this session — c11-run1 orphan (taskkill recovery), c04
  fixture rescue (rollback-canary/c04-pre + evidence-c04-rescue),
  c10 manual reap (taskkill 14412 unblocked runner 19308, grading
  completed), c11/c10 hermetic restore (evidence-c11-crud,
  evidence-c10-ui, byte-verified restores).
- Proposed change: document the protocol (detached Start-Process runner,
  Copy-Item snapshot to rollback-canary/<id>-pre, post-run Move-Item
  extras aside + copy-back modified, manual taskkill /T only the run's
  own tree on stall) in the lab README; later, implement hermetic
  fixture copies per run (V3 rec 3, still open).
- Expected benefit: reproducible canary evidence, no fixture drift.
- Expected risk: low (lab harness only); manual taskkill must never
  touch foreign PIDs (2026-09-30: 4 concurrent interactive opencode
  sessions observed, left untouched).
- Benchmark required: one full canary cycle with zero post-run fixture
  diff on untouched scenarios.
- Rollback: delete/move aside this file; snapshots already exist.

## C2. Recommendation-block emission check (from c04 double-FAIL)

- Problem: implementation-mode runs can skip the 4.4-step-5 compact
  AI RECOMMENDED block even while doing otherwise-exemplary work
  (c04-run2: PROPOSED UI-DESIGN.md + HUMAN REQUIRED list, but no
  recommendation vocabulary in the reply; 34 tools, timeout).
- Evidence: c04 FAIL x2 (contaminated + pristine fixtures), c12/c06
  PASS (recommendation emitted in non-build mode).
- Proposed change: nothing global yet. INTENT-ENGINE.md already
  describes the short-prompt flow; needs a live PASS before promotion.
- Maturity: EXPERIMENTAL. Do NOT promote the intent engine on this
  evidence alone.

## C3. Effort-boundedness for implementation-scope scenarios

- Problem: c04-run2 (34 tools, timeout), c11-run1 (orphan, hours),
  c10 (stall 60+ min) show implementation runs can sprawl without
  converging. No MaxToolCalls on c04/c05/c11; caps exist only on
  c06/c12.
- Evidence: this session's tool counts + elapsed vs timeout table
  (see REPORT-V4 update).
- Proposed change: NONE yet (adding caps now would be changing the
  test to fit; forbidden). Record only. If a future scenario revision
  is human-approved, caps belong in the manifest with rationale.
- Maturity: OBSERVATION, not yet a candidate.
