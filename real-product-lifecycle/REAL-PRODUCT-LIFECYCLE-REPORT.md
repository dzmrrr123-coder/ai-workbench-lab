# REAL PRODUCT LIFECYCLE — REPORT (LAB-ONLY, real payload)

Date 2026-10-01. Payload built from the LIVE global workbench (read-only
source) and installed to disposable temp targets. Global mutation: ZERO.
Final verdict based on real payload + real install + real diagnose + real
repair + real update/rollback + real uninstall (not mocks).

## 1. Executive Summary

The real payload lifecycle works end to end: DISCOVER -> PRECHECK -> INSTALL
-> VERIFY -> REGISTER -> DIAGNOSE -> REPAIR -> UPDATE -> ROLLBACK ->
UNINSTALL -> CLEANUP, proven against a genuine 23-file workbench payload
(7 agents, 12 skills, 2 registries, AGENTS.md). Final verdict is based on
45/45 real-lifecycle checks. Three real defects were found during this phase
and fixed in LAB (doctor mock-assumption, repair single-pass, rollback
version residue); one harness bug of mine was also corrected. Global
workbench untouched (hashes identical).

## 2. Payload Architecture

Payload = exactly the distributable doctrine bundle of the workbench:
`AGENTS.md`, `agents/*.md` (7), `skills/*/SKILL.md` (12),
`capability-graph.json`, `verification-map.json`, plus `version.txt`.
Excluded by design: `opencode.jsonc` (permission model is developer-owned per
N1 - proven: not installed), `node_modules` and lockfiles (environment
artifacts, not product), package files. Payload v1.0.0 (23 files) and
v1.1.0 (24 files, adds RELEASE-NOTES.md) built for update/rollback proof.
Boundary preserved: the payload never carries or overwrites the developer's
permission config.

## 3. Install

- DISCOVER: NOT_INSTALLED on empty target.
- PRECHECK: source present, version present, file count 23, all entries
  allowlisted, parent writable.
- INSTALL: copies allowlisted files (nested `agents/`, `skills/<name>/`
  supported), writes `install-manifest.json` (installationId, version,
  per-file sha256, lifecycle), `registration.json`; verifies then marks
  VERIFIED.
- Idempotent: second install of the same version = ALREADY_INSTALLED, no
  rewrite (L2).

## 4. Verify

`wb verify` path: every manifest-listed file hashed; all 23 present and
matching; every JSON parses; no unexpected files on a clean install; payload
scope honored (no opencode.jsonc, no node_modules). VERIFIED.

## 5. Diagnose

`wb diagnose` on the real install: **STATUS: HEALTHY**, result-first, no
technical dump, action clarity ("What you need to do: nothing"). `--detail`
adds FACT/GUESS labels + the X4 authority map. On a broken real install it
reports BROKEN with a per-problem route; on a drifted install it reports
DEGRADED with the extra file classified HUMAN.

## 6. Repair (X4 AUTO scope)

Real install with a deleted nested skill, a corrupted JSON registry, and a
stale lock -> `wb diagnose --repair` executed three AUTO repairs (restore
missing nested file, restore unparsable registry, remove stale lock),
rebuilt manifest hashes, re-verified, ended HEALTHY. Missing nested files
and non-`config.sample.json` configs are handled generically (see defect 2/3).

## 7. Update

v1.0.0 -> v1.1.0: snapshot taken first, files overwritten from the new
payload (RELEASE-NOTES.md appears), manifest version 1.1.0, verify passes.
Major-version updates are refused with NEEDS_APPROVAL (unchanged).

## 8. Rollback

Rollback to the 1.0.0 snapshot: version restored, and - after fixing defect 3 -
the 1.1.0-only file (RELEASE-NOTES.md) is moved aside as version residue so
the target matches the restored version. Cross-target rollback refused.
Identity-checked; scope-limited to the target's own snapshots dir.

## 9. Uninstall

Manifest-scoped: all installed files removed, `install-manifest.json` /
`registration.json` cleaned, snapshots moved aside, **user file preserved**,
and `wb diagnose` on the target no longer reports it installed. No
directory-wide delete.

## 10. Failure Recovery

- Corrupt identity (manifest `{ broken`): BROKEN, repair refuses to silently
  rebuild (NEEDS_APPROVAL/UNREPAIRABLE).
- Interrupted install (lock, no manifest): detected PARTIAL; repair refuses
  to guess identity; a fresh install then succeeds.
- Real defect found here: a stale lock masked real file defects behind a
  PARTIAL state, and repair was single-pass, so nested restores were deferred
  (fixed, defect 2).

## 11. Security

Tested on the real payload, all disposable: payload `.exe` refused by
allowlist; global target (`~/.config/opencode/...`) refused at precheck and
no directory created; tampered manifest `../` entry blocked (NEEDS_APPROVAL),
no escape file created. Symlink/junction behavior was exercised earlier in
the program (no outside write, no ingestion). No secret material in payload;
doctor redacts; repair never touches user data.

## 12. Payload Integrity

Modified installed file -> detected (hash mismatch) + BROKEN + auto-repaired
by `--repair`. Unexpected (user) file -> DEGRADED + HUMAN (never auto-deleted).
Stale version -> DEGRADED with an update pointer. Identity mismatch ->
cross-target rollback refused. Checksum-based throughout via manifest sha256.
Tamper-evident signing is NOT present (see Unknown).

## 13. Cross-OS

SINGLE-OS VERIFIED (Windows, PowerShell 5.1). Node and PHP payload classes
were proven in the runtime soak; the installer itself remains unproven on
Linux/macOS/pwsh 7 (unavailable; not installed to chase statistics). No
cross-OS claim is made.

## 14. Regression

verify.ps1 440/440; verify-v4 198/198; product-core 71/71; product-track
25/25; lifecycle drills 14/14; real lifecycle 45/45. No assertion weakened.

## 15. Global Immutability

AGENTS.md 33E5... and opencode.jsonc 4C8D... identical before and after;
orchestrator 11E1FE4F... unchanged this phase (no global edit). No global
install, no global registration, no probe directories
(`wbtest`/`wbcore-probe` absent). GLOBAL MUTATION = ZERO.

## 16. Verified

Real-payload install/verify/idempotency/register/diagnose (default+detail)/
repair (3 AUTO classes)/update 1.0.0->1.1.0/rollback (with residue cleanup)/
uninstall (manifest-scoped, user file kept)/integrity (modified, unexpected,
stale, identity)/security (exe, global target, tampered manifest, traversal)/
failure recovery (corrupt identity, interrupted install).

## 17. Partial

Repair convergence is capped at 3 passes (bounded); deeply layered corruption
may need more than one `--repair` invocation (reported honestly as
PARTIALLY_REPAIRED, never fake-green). No uninstall dry-run/undo path.

## 18. Unknown

Snapshot tamper-evidence/signing; cross-OS installer; concurrency (two
installers at once); very large payloads (>50 files hits the allowlist cap);
a real cross-machine migration path.

## 19. Remaining Risks

1. Single-OS (by decision N1) and single-machine evidence.
2. Payload is doctrine-only; a future full runtime payload is unproven.
3. Repair pass cap could under-repair layered corruption (honest, not silent).
4. No snapshot signing: an attacker with disk write could tamper a rollback
   point (mitigated by manifest hashes, not by signatures).
5. `opencode.jsonc` intentionally not shipped - activation is a documented
   human step, not automated (deliberate, N1).

## 20. Distribution Readiness

Behavior-complete for a doctrine payload (L2 lab-proven, single-OS). The
installer now installs, diagnoses, repairs, updates, rolls back, and
uninstalls a REAL workbench bundle safely and idempotently. What remains
before a pilot: cross-OS validation, snapshot signing decision, and the
human activation step for the permission config. Distribution tooling stays
a separate component; none of it was promoted into the baseline.

## 21. Final Recommendation

Ship the doctrine payload as the first real distribution artifact, pilot on
Windows first (per N1), and make the next engineering task snapshot
tamper-evidence (hash-chained or signed manifests) - the only lifecycle gap
that is a trust rather than a capability question. No further blockers in AI
authority; a pilot decision would be human.

---

## Defects Found and Fixed (LAB, this phase)

1. **Doctor mock-assumption (real defect).** Doctor checked a hardcoded
   `config.sample.json`; a real payload (no such file) was mis-diagnosed
   DEGRADED forever. Fixed: generic JSON validation of every manifest-listed
   `.json` (registry or config).
2. **Repair single-pass (real defect).** A stale lock made the install
   PARTIAL; doctor skipped verification; repair cleared the lock and stopped,
   deferring nested-file restores to a second manual run. Fixed: PARTIAL now
   also verifies, and repair loops up to 3 bounded passes until no progress.
3. **Rollback version residue (real defect).** Rollback restored snapshot
   files but left files added by the newer version, so the target did not
   match the restored version. Fixed: files owned by the current manifest but
   absent from the snapshot are moved aside (reversible, in-target).
4. **Harness bug (mine).** L7 expected DEGRADED for a tampered installed
   file; a modified file is correctly BROKEN. Check corrected (tamper ->
   BROKEN, then repair -> HEALTHY, then extra file alone -> DEGRADED).

All fixes are in LAB product-core modules; product-core 71/71 and all other
suites re-verified green after the fixes.