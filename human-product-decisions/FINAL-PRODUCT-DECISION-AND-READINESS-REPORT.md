# FINAL PRODUCT DECISION AND READINESS REPORT

Session type: one human decision session (N1, X1, X4) followed by autonomous
implementation, verification, and release-readiness work. Date 2026-10-01.
Global mutation this session: ZERO (all work in LAB product track).

## 1. N1 Decision

Accepted: **Local-first / Windows-first / no telemetry.**
Windows is the supported platform; other OSes are best-effort until proven.
No telemetry in any mode; local diagnostic logs only, redacted and deletable;
no hidden data transmission; external services only when explicitly enabled.
Developer mode (allow-all baseline) unchanged; product mode is a separate
distribution component.
Record: `N1-DECISION.md`. Implementation: product-track documentation and a
CLI with zero network/telemetry surface (asserted by checks N1-1).

## 2. X1 Decision

Accepted: **one command `wb diagnose`** (plus `--detail`, `--repair`).
Plain and result-first by default; technical depth one level below; never
hides uncertainty; never converts BLOCKED into PASS; fixes what it can when
asked. Rejected: two commands (`doctor` + `health`) because two surfaces must
stay identical forever.
Record: `X1-DECISION.md`. Implementation: `product-track/wb.ps1`.

## 3. X4 Decision

Accepted: **balanced authority.**
AUTO: missing/mismatched file, corrupt config restore, stale lock, derived
state rebuild, bounded identity-checked rollback, own-temp cleanup.
HUMAN: user data semantics, permissions, corrupt identity, unsafe/tampered
paths, version-major changes, anything outside target, irreversible actions.
Record: `X4-DECISION.md`. Implementation: authority map in `wb.ps1`
(defaults fail-closed to HUMAN) + 8 X4 checks.

## 4. Evidence Reviewed

Human decisions read: FINAL-REALITY-REPORT + summary; MASTER-PRODUCT-MATURITY
REPORT + summary; PRODUCT-MATURITY-AUDIT (20 dimensions);
DISTRIBUTION-READINESS; PRODUCTIZATION-CORE-IMPLEMENTATION-REPORT;
EVIDENCE-CLOSURE, END-TO-END, GAP-CLOSURE, TARGETED-CLOSURE reports and
summaries; live global files; soak and probe evidence from the program
(11 runs + 3 probes); lifecycle drills (14/14); product-core (71/71).

## 5. Product Implications

The product now has an identity (N1), one user-facing surface (X1), and a
defensible autonomy line (X4). The developer baseline stays untouched and
remains the operator's tool; the product surface is additive and separate.
The next funded track (packaging a real installer for the actual workbench)
is now unblocked by policy but still requires engineering, not more policy.

## 6. Implemented Changes

LAB only:
- `human-product-decisions/` (N1/X1/X4 records + combined record).
- `product-track/wb.ps1` (diagnose surface + authority map + default
  beginner output + detail mode).
- `product-track/verify-product-track.ps1` (25 checks).
- `product-track/OPERATIONS.md` (beginner + advanced guide).
- `product-core/src/Doctor.ps1` — one duplicate-warning defect fixed
  (missing target reported twice); product-core harness re-verified 71/71.

Global: none. No baseline file touched in this session (hashes unchanged:
AGENTS 33E5..., jsonc 4C8D..., orchestrator E543E9..., testing 282732...).

## 7. Verification

VERIFIED:
- X1 surface: result-first status, no technical dump by default, jargon-free
  beginner lines, action clarity, `--detail` adds FACT labels + authority
  map, `--repair` executes and re-diagnoses (X1-1..X1-5, 14 checks).
- X4 authority: AUTO classes repaired; corrupt identity, tampered manifest,
  out-of-scope target, and extra user file all refused or held for humans;
  no escape file; no user file deleted (X4-1..X4-4, 9 checks).
- N1: no telemetry verbs and no network primitives in the CLI (N1-1, 2).
- Regression: verify.ps1 435/435, verify-v4 186/186, product-core 71/71.
PARTIALLY VERIFIED: single OS (Windows) only; mock payload target.
UNKNOWN: packaging a real (non-mock) installer; cross-OS; tamper-evident
snapshots; real user study.
HUMAN DECISION REMAINING: none required for the implemented surface.

## 8. Regression

Global developer baseline unchanged and re-verified by both harnesses; the
product track is additive and cannot affect developer mode; product-core
remained 71/71 after the doctor fix (no assertion weakened - the fix removed
a duplicate message, not a check).

## 9. Remaining Human Decisions

None outstanding for the implemented scope. Future decisions only if a real
pilot is approved: signing/update trust, packaging format, support windows.
These were explicitly not pre-decided by this session.

## 10. Distribution Readiness

With N1/X1/X4 in place, the product track is policy-complete and
behavior-verified (L2 lab-proven). What remains is engineering: packaging the
real workbench payload (not the mock), an activation step the human performs,
and pilot policies (snapshot trust, stash reaping, adopt/ignore) - all of
which are now unblocked to be designed without further product decisions.
Distribution tooling must remain a separate component, never pasted into the
developer baseline.

## 11. Remaining Risks

1. Single-OS evidence (Windows first, by decision).
2. Mock payload only; real payload install not yet exercised.
3. Cosmetic: a missing target reports DEGRADED rather than a distinct
   NOT-INSTALLED status (vocabulary expansion was out of X1 scope; recorded,
   not silently changed).
4. No tamper-evident snapshots (pilot-grade trust not required yet).
5. Delegation-firing and mutating-parallel branches remain unobserved
   (evidence gaps, not defects; no engine indicated).

## 12. Final Product Status

PER PRODUCT: stable runtime, product-grade behavior, a real diagnostic
surface with a defensible repair line, and an honest privacy/OS posture.
NOT YET: distributable (no real payload packaging), cross-OS, or supported
beyond Windows. Overall: PRODUCT-GRADE WITH NOTES (product track L2
lab-proven; developer baseline L5).

## 13. Next Single Step

Engineer the real (non-mock) installer payload for the product track and run
the install/diagnose/repair cycle against an actual workbench copy in a
disposable directory - the last engineering step before any pilot decision.

---

Session complete. One human decision batch (N1/X1/X4) taken; everything
inside those policies decided and verified autonomously. Zero global
mutation. No further human input required for the implemented scope.