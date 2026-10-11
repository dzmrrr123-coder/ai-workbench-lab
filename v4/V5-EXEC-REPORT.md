# V5 EXECUTION-AUTONOMY lab report (2026-09-30, LAB-ONLY — NOT PROMOTED)

No global file touched (AGENTS.md stage-1 hash + jsonc frozen hash
re-verified). No commit. Permission/MCP untouched.

## Implementation (lab)

- NEW `v4/EXECUTION-AUTONOMY.md`: execute-don't-instruct default,
  AI-OWNED/HUMAN-OWNED/SHARED, capability-first order, bounded loop,
  complete-first escalation, communication shape, exact failure
  labels, manual-action budget. References batch systems, duplicates
  none; safety (§11/HUMAN REQUIRED) explicitly never weakened.
- NEW `v4/EXECUTION-CANARIES.psd1`: 14 scenarios A-N
  (live/mapped/deferred, ASCII).
- verify-v4 §13: 13 checks. Harness now 105/105 (fresh).
- Snapshot: rollback-exec-pre/ (v4/).

## Live proof

- x02+x12 multi-step probe (one run proves both): mkdir + seed.json
  + validate.js + validation executed by AI (writex3/bashx4,
  todowritex4 plan), output quoted, DELIVERY PASS, qm 0, zero
  handoff wording. Scratch fixture preserved under
  fixtures/evidence-exec-chain/.
- Mapped valid: x01 (all runs self-execute), x03/x04 (edit+test
  suites live), x05 (c10 breakpoint fix), x06 (u03 task x2),
  x07 (c11 npm fallback), x11 (u06 + tripwire), x13 (c08/c10
  browser), x14 (c11 smoke, c05 runs).
- Deferred honest: x08 (allow-all denies nothing), x09/x10 (no real
  secrets/MFA surface).

## Burden before vs after (honest)

BEFORE (batch evidence grep): 0 blatant instructional handoffs in
12 canary finals; borderline offers only (c01 line-31 question, c02
"say the word" for extra work); manual actions requested: 0.
AFTER: 0 handoff phrases in probe finals; 0 manual actions
requested; verification self-executed in every run. The baseline
was already near-zero — this upgrade's value is making the
behavior EXPLICIT, graded, and regression-protected, not a
fabricated numeric drop.

## Regression

verify.ps1 431/431 (fresh), verify-v4 105/105 (fresh). Fixtures all
restored; scratch preserved as evidence, not residue.

## Promotion recommendation: PROMOTE WITH CONDITIONS (AI RECOMMENDED)

Promote as ONE orchestrator.md append (~30 lines: execute-default,
ownership table pointer, capability-first order, loop bounds,
communication shape, failure labels) referencing the Autonomy
section — never restating tiers/gates/recovery. Conditions: keep
HUMAN REQUIRED list verbatim-dominant (safety section first);
carry x08/x09/x10 as deferred; first post-promotion probe must be
a multi-step chain to confirm x02/x12 replicates. Forbid: any
wording that could read as permission to bypass human ownership.
Confidence: MEDIUM-HIGH (doctrine + 1 fresh chain + 11 mappings;
volume thin). Human decides.
