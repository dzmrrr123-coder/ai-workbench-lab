# DISTRIBUTION / LIFECYCLE READINESS (Phase D — LAB specification + evidence)

Status: LAB specification, validated by drills. NOT promoted. Product
surface decisions remain human-owned (N1/X1/X4). No new subsystem: this
reuses productization-core modules unchanged and adds drills only.

## 1. Distribution boundary (what a future distribution component may touch)

ALLOWED (product tooling track):
- its own install target directory, its own state files
  (`install-manifest.json`, `registration.json`, `health.json`,
  `snapshots/`), a disposable work root during self-test.

FORBIDDEN (never, without a separate human decision):
- global workbench config (`~/.config/opencode/*`) except an explicitly
  documented activation step the human performs;
- any user application file not listed in its own manifest;
- any path outside target + work root (traversal, symlink, junction);
- network fetch during install/update (unsigned code is a trust decision).

Validation today: product-core guards enforce the above in drills D1-D6 and
in the Phase-1 harness (I/N/S series); no escape observed.

## 2. Lifecycle contract (state + operations)

States (unchanged from Phase 1): NOT_INSTALLED, INSTALLING (lock),
INSTALLED, VERIFIED, UPDATING, REPAIRING, UNINSTALLED; detected states
PARTIAL, CORRUPT, CONFLICT.

Operations and their guarantees (all drill-verified 2026-10-01):

| Operation | Guarantee | Drill |
| --- | --- | --- |
| INSTALL | idempotent (same version no-op), allowlist, refuse traversal/secret names, manifest+registration, self-verify | Phase-1 A/B/N; 71/71 |
| UPDATE (minor) | snapshot before overwrite, re-verify, lifecycle advanced | D1 |
| UPDATE (major) | refused with NEEDS_APPROVAL (migration is human) | D2 |
| ROLLBACK | identity-checked, inside-target snapshot only, re-verify | D1, H11, S3 |
| REPAIR | bounded 10 steps, classify first, backup before overwrite, manifest rebuilt, verify last | D4/D5/D6, Phase-1 E/F/N |
| UNINSTALL | manifest-scoped only, marker written, snapshots moved aside | D5, Phase-1 L3/S2 |
| DOCTOR | HEALTHY/DEGRADED/BROKEN + fact/guess + recovery class + aiFixable | Phase-1 A/C/G/K |
| HEALTH CACHE | `health.json` + manifest health field, never fails the diagnosis | Phase-1 A7 |

## 3. Self-diagnosis contract (what the product must eventually answer)

- "What is wrong?" -> one status + one-line cause per finding + severity.
- "Can you fix it yourself?" -> recovery class per finding:
  auto-safe / needs-approval / unrepairable.
- Certainty -> FACT vs GUESS label (drift not checked without source = GUESS).
- Never hides uncertainty; never converts BLOCKED/NOT VERIFIED into PASS.
  Validated live in Phase-1 doctor transcripts (doctor-healthy,
  doctor-broken, doctor-secret-check) and closure drills.

## 4. Beginner-first UX contract (no second communication engine)

- First surface is the diagnosis line (STATUS + one sentence), then the
  action route ("AI can repair safely" / "needs your approval" / "cannot be
  auto-repaired"). Doctor plain formatter already implements this.
- Errors translate to plain words with the cause retained (Plain-Language
  doctrine, lab-validated; promotion = U3, human wording approval).
- Advanced detail stays one level below (technical details block).
- Evidence that this is achievable without a new engine: 30+ live finals
  today are proportional (254-4,416 chars by depth), result-first, honest.

## 5. Observability contract (user-visible facts, not internal reasoning)

Per operation the product reports: what was attempted, what changed (files),
decisions (labeled), assumptions (A-IDs), checks run with fresh/reused
state, result, what remains, whether human action is required. Implemented
already by delivery-gate + DELIVERY block; lifecycle tooling must reuse it
rather than invent a second report format.

## 6. Update/rollback non-goals (explicit)

No all-or-nothing reset, no auto-download, no signature verification, no
daemon, no multi-target orchestration, no downgrade-as-feature (rollback
covers the tested case). Each is a trust/product decision (human) or
unproven value (evidence gap).

## 7. Phase D verdict

LIFECYCLE READINESS = L2 (lab-proven with real drills, single-OS, mock
payload). The lifecycle contract is now COMPLETE for the tested operations
(11/11 Phase-1 partials and gaps closed or explicitly bounded). What keeps
it out of L3/L4: (a) the target is a mock payload, not the real workbench;
(b) single OS; (c) no product surface decision (N1/X1/X4). Promotion target
if a pilot is ever approved: DISTRIBUTION COMPONENT (separate from the
baseline doctrine), never pasted into global runtime.