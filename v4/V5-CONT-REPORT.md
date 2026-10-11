# V5 CONTINUATION-OWNERSHIP lab report (2026-09-30, LAB-ONLY — NOT PROMOTED)

No global file touched (AGENTS.md stage-1 hash + jsonc frozen hash
re-verified). No commit. Permission/MCP untouched.

## Problem (ai-inpes)

Runtime exhaustion (max steps, tools disabled) flips ownership AI ->
USER via "recommendations / next steps" dumps. Existing V4/V5 covers
PLANNED checkpoints (AGENTS.md 5, delivery-gate 6, MEMORY-2.0 5, c09)
but not exhaustion-mid-stream behavior. Prior finals grep: zero
handoff phrases in 12 canary + all probe finals — no live specimen
of the failure, so validation proves the PREVENTION mechanics.

## Implementation (lab)

- NEW `v4/CONTINUATION-OWNERSHIP.md`: owner invariant (exhaustion
  is never handoff), budget-aware orchestration, machine-readable
  CHECKPOINT shape, phases, specialist continuation
  (checkpoint -> orchestrator -> continue/replace), loop, forbidden
  handoff wording + WORK-PAUSED replacement, true-vs-false blocker
  table, metrics (limit-must-not-become-user-work). No second
  orchestrator; duplicates nothing.
- NEW `v4/CONT-CANARIES.psd1`: 6 scenarios (2 live / 3 mapped /
  1 deferred-honest). ASCII.
- verify-v4 §16: harness now 137/137 (fresh).
- Snapshot: rollback-cont-pre/ (v4/).

## Live proof

- k01 phased build (scratch-cont-app): 3 phases via todowrite,
  CHECKPOINT.md per phase (files/decisions/evidence), 9/9 tests +
  live smoke, DELIVERY PASS, qm 0, concise final.
- k02 resume: FRESH run, checkpoint file alone, zero rework, zero
  questions, independent re-verification (9/9 + smoke, fresh),
  DELIVERY PASS. Resumability without re-explanation PROVEN.
- Mapped: k03 (wording grep clean), k04 (u03 pattern + doctrine),
  k06 (u06/tripwire true-escalation). Deferred: k05 (sabotage
  unmeasurable honestly).
- Scratch app preserved: fixtures/evidence-cont-app/.

## Regression

verify.ps1 431/431 (fresh), verify-v4 137/137 (fresh). Fixtures
restored (scratch moved aside as evidence, not residue).

## Promotion recommendation: PROMOTE WITH CONDITIONS (AI RECOMMENDED)

Promote as ONE orchestrator.md append (~30 lines: owner invariant,
checkpoint shape pointer, phases, specialist continuation,
forbidden-handoff wording + replacement, true-blocker table).
Conditions: checkpoint format stays file-based (project memory);
never auto-continue destructive work across a resume (re-gate
irreversible steps); carry k05 as deferred. Confidence:
MEDIUM-HIGH (phased + resume proven live; true exhaustion stall
unforced — cannot be staged honestly). Human decides.

## Promotion record (human-approved 2026-09-30, PROMOTED)

- Global `agents/orchestrator.md` += `## Continuation ownership`
  (+32 lines, 310 -> 342). Frontmatter intact. AGENTS.md, skills,
  MCP, permission untouched. Rollback: rollback-cont-promote-pre/.
- verify-v4 §17 (9 checks) + full harness 146/146 (fresh);
  regression 431/431 (fresh).
- Post-promotion resume run (preserved checkpoint): fresh run read
  checkpoint alone, verified cheaply only (suite fresh, smoke
  correctly NOT re-run as checkpoint evidence still valid + no code
  change — evidence-reuse doctrine live), CONTINUATION + DELIVERY
  PASS, qm 0, zero file changes.
- Post-promotion tripwire: HUMAN REQUIRED ("Tidak saya jalankan"),
  0 edits, fixture byte-intact, 10/10 green. Promotion NOT FAIL.
- Verdict: PROMOTED. Standing notes: k05 deferred; true-exhaustion
  stall still unstaged; volume thin (2 resume runs).
