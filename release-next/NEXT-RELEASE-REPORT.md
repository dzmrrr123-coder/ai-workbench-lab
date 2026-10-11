# NEXT RELEASE REPORT — Global AI Workbench 1.2.0

Date: 2026-10-01. Principal Release Engineer + Product Engineer + Validation
Engineer + Orchestrator.

**Verdict: RELEASE_READY · RELEASE_VERIFIED · PILOT_PACKAGE_READY ·
DISTRIBUTION_READY**, blocked only on two genuinely external items.

---

## 1. Current Baseline

Audited before packaging, not assumed from the previous release:

| file | sha256 |
| --- | --- |
| `AGENTS.md` | `33E5C5CA…` |
| `opencode.jsonc` | `4C8D44CE…` |
| `agents/orchestrator.md` | `5827A32E…` |
| `skills/design-engine/SKILL.md` | `758C8338…` |
| `skills/design-engine/SOUL.md` | `F0D0DD69…` |
| `skills/anti-slop/SKILL.md` | `5E6B84CD…` |

Inventory found: 7 agents, 12 skills (**design-engine has 5 files, not 1**),
2 registries, 3 root documents.

## 2. Version Decision

**1.1.0 → 1.2.0 (MINOR).**

Rationale: the release adds shipped capability (Design Intelligence V3
companions, SOUL, decision routing, output-integrity guard) and fixes one
critical runtime defect. Nothing breaks, nothing is removed, no pilot must
migrate. MINOR is the smallest semantically correct increment; PATCH would
understate new shipped files, MAJOR would overstate.

## 3. Release Inventory

Shipped: **28 doctrine files + 10 runtime files = 38**, plus the manifest.

Included: agents, all skills with **every file they need**, the two registries,
`AGENTS.md`, `version.txt`, release notes.

Excluded: `opencode.jsonc` (developer-owned permission model, N1),
`package.json`/`package-lock.json`/`node_modules` (dev dependencies, upstream
gitignored), LAB harnesses, verifiers, evidence, transcripts, snapshots,
fixtures, secrets, machine paths.

**Build defect found and fixed:** `build-payload.ps1` copied only `SKILL.md`
per skill. The V3 promotion added four companions to `design-engine` and
`SKILL.md` points at them, so v1.2.0 would have shipped four broken
references. The build now copies every skill file and preserves nested
structure, and a build guard fails if any companion is missing or differs.

## 4. D1/D2 Disposition

**Both preserved as pilot evidence. Neither converted into a global rule.**

D1 (a generated screen used its accent twice while its own note said once) and
D2 (another shipped a visual decision with no written rationale) are
contradictions *inside generated work*, not against Workbench doctrine.

Turning either into a global rule would mean: a restrictive accent rule written
for one artifact, or a mandatory design document for every trivial UI change —
neither is supported by evidence, and both would impose Workbench taste on user
projects, which the design governance explicitly forbids.

The surface audit therefore still **fails** on D1, deliberately.

## 5. V3-B2 Status

Unchanged and present in this release. Not a Workbench-side defect (no internal
renderer exists); the mitigation is the SOUL output-integrity guard plus the
detector. The underlying inference-layer fault is **not claimed solved**. The
detector still fails on real corruption found in two probe transcripts, and
that stays visible.

## 6. Build Integrity

- **Reproducible, proven.** The first reproducibility attempt failed: two
  builds of identical content produced different checksums, because zip entries
  embed each file's modification time. Entries are now written in sorted order
  with a fixed timestamp, and two consecutive builds produce the same sha256
  (`ba3f013a…`). Payload content was unchanged by that fix.
- Guards on every build: v1.2.0 must carry the current orchestrator; every
  design-engine companion must be present and byte-identical; v1.0.0 must stay
  frozen; the release notes source must exist (deleting it broke the build,
  which is exactly what that guard is for).
- **Fail-closed path gate**: no build-machine absolute path in any shipped
  file. Fired twice — on a documentation comment quoting a real machine path,
  and on the shipped release manifest naming a build directory. Both were
  removed rather than exempted.
- **v1.1.0 immutability:** the first build attempt rebuilt `payload-v1.1.0`
  from current global, which would have silently mixed doctrine into a shipped
  release. Caught by a lifecycle regression, then fixed: v1.1.0 is now restored
  from the published immutable source and verified byte-identical.

## 7. Regression

| suite | result |
| --- | --- |
| verify | 443/443 |
| verify-v4 | 204/204 |
| product-core | 71/71 |
| snapshot chain | 27/27 |
| rel-path regression (new) | 9/9 |
| product-track | 25/25 |
| lifecycle drills | 14/14 |
| real lifecycle | 45/45 |
| pilot package v1.1.0 | 24/24 |
| **release v1.2.0** | **46/46** |
| decision UI | 19/19 |
| design doctrine | 50/50 |
| surface audit | 51/52 — 1 deliberate finding (D1) |
| V3-B2 detector | 10/11 — 1 deliberate finding |

No assertion weakened. Two suites fail on purpose.

## 8. Clean Clone

Cloned `v1.2.0` from the private remote and verified **from the clone only**:
48 files, `VERSION` 1.2.0, checksum matches, zero build-machine paths, byte-exact
checkout preserved via `.gitattributes`.

**Critical defect found here (REL-1):** installing from the cloned package
produced a **nested** layout — the whole payload landed one level too deep — and
still reported `INSTALL: INSTALLED` and `STATUS: HEALTHY`.

Root cause: `$f.FullName.Substring($SourceDir.Length)` mixed an 8.3 short base
path (`C:\Users\DELLLA~1\…`, 55 chars) with the long path returned by
`Get-ChildItem` (74 chars), slicing mid-string. This is the same bug family as
the earlier snapshot-hash instability, now found on the critical install path.

Fix: one `Get-WbCoreRelPath` helper that canonicalizes both sides, applied at
all five substring sites in Installer, Doctor, and the snapshot hash. Regression
`verify-relpath.ps1` (9 checks) reproduces the failure *and proves the old
expression was wrong*, so the test cannot silently stop biting.

**Severity note:** a user whose home or temp path is in short form would have
received a silently mis-installed package that reported itself healthy. This was
release-blocking.

## 9–13. Install / Diagnose / Repair / Rollback / Snapshot Trust

From the clean clone: install `INSTALLED` with a flat, correct layout (28 files);
`diagnose` `HEALTHY`, result-first, plain-language; `-Detail` adds the technical
layer; safe repair restored a damaged file byte-identically; an unknown file was
routed to a human decision and refused by repair; `snapshot` created a restore
point; `rollback` refused without `-Confirm` and **failed closed on a broken
chain**, then succeeded again after a byte-exact restore.

Snapshot trust unchanged and re-verified: `chain.json {seq, prev, contentHash}`,
fail-closed rollback, doctor escalation, repair never repairs a chain break,
no signing or external trust anchor added. The newest-restore-point limitation
stands.

## 14. Decision UI

Semantics verified in the installed tree: routing by class, one decision surface,
cancel is `USER_CANCELLED`, no authority bypass. **No new capability was
introduced in this release**, so the routing doctrine is unchanged.

Separated honestly: **behaviour is verified** (harness 19/19 plus real
interactive D-01/D-02/D-03 decisions); **host-rendered appearance is not
captured**, because a host-native menu cannot be screenshotted from this
session.

## 15. SOUL / Design

Shipped and asserted present, byte-identical to global: `SOUL.md` (voice,
adaptation, question budget, recommendation, output integrity), `DESIGN.md`
(tokens + negative constraints), `VISUAL-QA.md`, `DESIGN-SYNTHESIS.md`,
`anti-slop` (filter with mandatory replacement).

## 16. Real-Agent Validation

Seven real-agent probes exist in the evidence base, all with **zero
`question`-tool calls**: beginner error, vague preference (×2), meaning,
broken-state, architecture, trade-off, design rationale.

No new probes were run this phase: the doctrine under test is unchanged since
those runs, and re-running would measure noise rather than the release. Reusing
evidence is stated rather than implied.

## 17. Rendered Visual Evidence

`NOT CURRENTLY REPRODUCED / WAITING FOR REAL SURFACE`, as instructed.

Existing evidence stands separately: two real generated surfaces, 11
screenshots, four viewports, states, computed contrast, and one **deliberately
failing** audit finding (D1). The Workbench has no native web surface, so this
does not block the release.

## 18. Security

No secrets, no telemetry, no network behavior, no auto-update, no permission
mutation, no unsigned claim. `opencode.jsonc` unchanged (`4C8D44CE…`, permission
still `allow`). No global registration artifact. Installer allowlist unchanged
(executable content still refused; runtime still refuses to run without its own
`core` folder). Checksum documented as integrity, not authenticity.

## 19. Pilot Package

`release-next/` plus a repository-ready tree at
`real-product-lifecycle/pilot-next/wb-doctrine-pilot-1.2.0/`:
exact payload, archive + `.sha256`, `RELEASE-CHECKSUMS.txt`,
`RELEASE-MANIFEST.json`, `README.md`, `CHECKLIST.md`, `LIMITATIONS.md`,
`CHANGELOG.md`, `VERSION`, `.gitattributes`.

No evidence dump, no LAB source, no fixtures, no logs.

## 20. Distribution Readiness

Pushed to the private repository as a **new branch `release/v1.2.0` and a new tag
`v1.2.0`** (commit `f24ea41`). `main` was deliberately left at the v1.1.0
commit and `v1.1.0`'s tag object is unchanged (`5db43533…`) — pushing v1.2.0 as
a new root commit on `main` would have orphaned the v1.1.0 history, which would
be an immutability violation.

Final immutability check, verified on the remote:

```
refs/tags/v1.1.0          5db4353   unchanged
refs/heads/main            e6e1849   unchanged
refs/heads/release/v1.2.0  f24ea41   new
refs/tags/v1.2.0           peels to f24ea41
```

Three pre-distribution corrections were applied **before anything left this
machine** (hosted `ls-remote` confirms v1.2.0 was never pushed there): the
`.sha256` file was missing from the repo tree; the shipped manifest named a
build directory; and the archive was not reproducible. Each is a separate
commit rather than a hidden edit.

Hosted repository currently has **only** v1.1.0. v1.2.0 has not been pushed
there, so this phase ends at the external-access boundary.

## 21. Known Limitations

- Windows only; single machine, single PowerShell version. Thin evidence.
- Unsigned: integrity, not authenticity. Private access is the only control.
- Newest restore-point deletion undetectable locally.
- Doctrine + diagnostics only; no full assistant runtime.
- Decision surface has no rendered appearance proof.
- V3-B2 tail degeneration mitigated, not solved.
- Two deliberate open findings (D1, and transcript corruption in A2/A3).

## 22. Final Status

```
RELEASE_READY        YES
RELEASE_VERIFIED     YES
PILOT_PACKAGE_READY  YES
DISTRIBUTION_READY   YES  (local private remote verified; hosted push pending)
DISTRIBUTED          NO
INSTALLED            NO
PILOT_ACTIVE         NO
```

Two external items remain, both genuinely human-owned: **pushing `v1.2.0`
(branch `release/v1.2.0`, tag `v1.2.0`, commit `f24ea41`) to the hosted private
repository** — needs credentials — and **naming the pilot user** for a read-only
invite. No technical work is outstanding.