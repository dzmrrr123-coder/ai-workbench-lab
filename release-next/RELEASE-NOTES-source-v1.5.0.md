# Global AI Workbench 1.5.0 — RELEASE NOTES

Shipped 2026-10-02. Upgrades from 1.4.0.

**If you are on 1.4.0, read section 1.** 1.4.0 shipped a broken release gate.

---

## 1. The bug that mattered: 1.4.0 shipped a red guard

1.4.0 was declared verified by twelve green suites totalling 475/475. The
suite that held the floor bloat guard was **not one of them**, and the release
verifier never ran it. So the guard was red —

```
FAIL  conductor stays bounded (<= 675 lines)  812 lines
```

— and it shipped anyway, inside the archive you downloaded.

Two further facts found while tracing it:

- The floor was **already 699 lines before** the Truth Engine landed, so the
  675 bound had gone stale silently some time earlier. The truth work was
  blamed for a regression it only made visible.
- Listing twelve green suites and leaving out the one holding the guard is a
  misrepresentation **by selection**, even though every listed suite passed.

**1.5.0 fixes both halves.** The floor is back inside its bound, and the release
gate now requires the guard-holding suites to be green *and read* before any
release can be declared verified.

## 2. Three new rules in the always-loaded instructions

These are the point of the release. Each is guarded by a deletion alarm, so if
a future edit removes one, the test suite turns red.

**Observe after act.** When a change has a `run` or `render` check available,
the report must describe what happened *after* the change, not only that the
change was written. "I edited it" and "it now does X" are different claims.
Before this, a change could be reported from reading source while the ability
to execute or render it sat unused — which is exactly how "it works" gets said
about code that was never run. A capability that was available and not used
now leaves the claim `UNVERIFIED` by omission.

**Outcome status.** A mission with more than one observable component can
report `implemented / observed / verified / remaining` instead of counting
activity. Files changed, agents spawned, commands run and tokens spent are
never counted as progress — those are activity, not outcome.

**Scope governor.** Work is classified `IN-SCOPE`, `ADJACENT`, or
`OUT-OF-SCOPE` before acting. One small adjacent improvement may be done when
it is low-risk, reversible and architecture-fit, and it must be named in the
report. Anything larger is a bounded human decision. The common case stays
silent — only expansion triggers a question.

## 3. Smaller corrections

- **The floor shrank before it grew.** The truth section's duplicated detail
  was compressed out — 812 → 803 lines — without weakening any guarded rule.
  The three new rules then took it to 826. Net for 1.5.0: 812 → 826, but 803 of
  that is genuine deduplication rather than new bureaucracy.
- **Capability registry corrected.** The entry for the 3D/Blender capability
  claimed `UNAVAILABLE` ("no live capability this session"). A live probe found
  it available all along, so the entry was false — written from a session that
  lacked the capability and never re-probed, wrong *inside* its own 30-day
  validity window. Now `AVAILABLE`, probe-backed and dated.
- **Telemetry consent corrected.** The 3D addon's telemetry was on, contrary to
  the local-first / no-telemetry decision. It is now off. Minimal anonymous
  usage counts (tool name, success, duration) still apply and cannot be
  disabled from the outside — a known, documented residual.
- **Build guards added.** The release build now checks that the promoted floor
  rules and the corrected registry actually ship, not just that the
  orchestrator hash matches. That gap is why 1.4.0 could ship without them.
- **1.4.0 is now frozen** and proven byte-identical to its published archive
  (28 doctrine entries, 0 differences). It is never rebuilt.

## 4. Verification

| | 1.4.0 state | 1.5.0 state |
| --- | --- | --- |
| Main regression | 442 passed, **1 failed** | 445 passed, **0 failed** |
| Claim-ladder suite | 84 / 84 | 84 / 84 |
| New overlay suite | did not exist | 66 passed, 0 failed |
| Full sweep | not run as a set | **986 checks, 0 failures, 15 / 15 suites** |

Each new rule was removed from the instructions in turn and the suite re-run,
to prove the guards bite rather than merely pass: removing observe-after-act
turned 6 checks red, removing the scope governor turned 11 red, removing the
outcome status turned 14 red. The instructions were restored afterwards and the
suite re-run green.

## 5. What this release does not claim

- **The three new rules have not been proven to change behaviour.** They are
  verified present and guarded, not verified obeyed. A green structural suite
  proves a rule exists; it cannot prove a model follows it. Real evidence comes
  from pilot use.
- **Single machine, single OS.** Everything here was produced on one Windows
  machine. macOS and Linux remain untested and unclaimed.
- **Unsigned.** The checksum proves the file you received is the file that was
  built. It does not prove who published it.
- **Usage counts remain.** See section 3.

---

## Upgrade notes

Installing 1.5.0 over 1.4.0 is a minor update: a snapshot is taken, the files
are replaced, and rollback restores the previous version. The permission
configuration file `opencode.jsonc` is **never** written. Files of yours with
different names are left alone; same-named Workbench files are replaced and
backed up first, and the install prints how many and where.

Rollback is identity-checked: it refuses to restore across a different target
or a different product.