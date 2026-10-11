# Verification Intelligence + Evidence Engine (V4 promotion candidate, LAB-ONLY)

Status: PROPOSED. Extends AGENTS.md section 7; the check table there stays
the minimum. This file adds the mapping and the INVALID state.

## 1. Before choosing checks, answer: WHAT changed? WHAT can break? WHAT evidence is needed?

## 2. Change -> evidence mapping (minimums; widen only on named trigger)

- source-only (wording, comments) -> diff read; no suite.
- UI copy/styles, no layout -> diff read; project build if assets compile.
- frontend behavior/layout/interaction -> build + rendered check (browser).
- responsive layout as the change -> three-viewport sweep (mobile skill).
- backend/domain logic -> smallest relevant test, then relevant suite.
- schema/migration -> migration path test + rollback notes; never
  destructive without approval.
- routes/middleware/authorization -> route + permission checks + suite.
- 3D scene/object -> scene inspection (Blender when AVAILABLE, else code
  review + mark live 3D NOT VERIFIED).
- production composition -> integration verification.
- major cross-domain -> broad regression + review.

Never full regression as ritual; never source inspection as proof when a
runtime check is required.

## 3. Modality mapping (multi-modal engineering)

- UI visually broken -> browser/screenshot, not CSS reading alone.
- 3D broken -> inspect the scene.
- migration -> inspect the actual schema.
- runtime error -> run the actual program.
- reference-driven design -> visual analysis of the reference, then render.

## 4. Evidence states

FRESH (run now for this change) | REUSABLE (surface untouched since last
pass: same scope, same env assumptions, no conflicting change; say why) |
STALE (surface moved -> re-run or NOT VERIFIED) | INVALID (wrong scope,
wrong env, or contradicted by a later change -> never reuse).

Reuse rules: relevant boundary unchanged + same scope + same environment
+ no conflicting change. Crossing a trust, auth, data, schema,
architecture, or public-contract boundary always re-runs. So does a
behavior-altering dep/toolchain change, compaction, or rebuild.

## 5. Change impact analysis (verify only what moved)

Dimensions: FUNCTIONALITY, SECURITY, DATA, UI, RESPONSIVE, PERFORMANCE,
OBSERVABILITY, INTEGRATION, DEPLOYMENT, DOCUMENTATION, ACCESSIBILITY,
VISUAL-QUALITY. Verify affected dimensions; list the rest as
NOT APPLICABLE, never silently skipped. (Stage-2 alignment 2026-09-30:
ACCESSIBILITY and VISUAL-QUALITY added to match the 12-dimension set used
by IMPACT-EVIDENCE-MAP.json; no existing row changed.)

## 6. Honesty rules

Never write "verified" without evidence. Never write "skipped" without
why. Never weaken a test to make it pass. A check that could not run is
NOT VERIFIED with cause (tool/permission/restriction/host fault). BLOCKED
and NOT VERIFIED never degrade into PASS.

## 7. Self-audit (one bounded pass)

After significant work: requirements met? scope drift? security?
permission? tests? docs? design? runtime? tool correctness? stale
assumptions? hidden failure modes? One focused pass; loop again only on a
real defect found. Policy/config changes audit the change itself, with a
regression check per silently-returnable finding.
