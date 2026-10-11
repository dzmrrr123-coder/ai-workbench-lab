# PRODUCTIZATION-CORE-IMPLEMENTATION-REPORT (LAB-ONLY — Phase 1)

Date: 2026-10-01. Scope: LAB-ONLY implementation pass.
Global workbench: read/inspected/compared as reference only.
No global file changed. No promotion. No install to real environment.
No application project touched. No commit.

Source of truth: `audit-productization/` (audit report + gap/roadmap/
evidence/promotion-candidates). Baseline global verified before and after:
AGENTS.md 33E5C5CA... (674 lines), opencode.jsonc allow-all frozen.

Gate for this task: READY (lab construction, reversible, no product
decision). Human-owned items are named in 12/14, not decided here.

---

## 1. What Was Built

`productization-core/` prototype — the first product foundation in LAB:

- Product/developer boundary (design + enforced guards): product mode is
  simulated ONLY on mock installs under OS temp dirs; global allow-all
  (human decision 2026-09-29) untouched and treated as developer posture.
- Mock installer: DISCOVER -> PRECHECK -> INSTALL -> VERIFY ->
  REGISTER -> HEALTH, idempotent, bounded, conflict-aware, rollback-safe.
  Copies allowlisted files only, writes `install-manifest.json` +
  `registration.json`, refuses traversal/unsafe/secret payloads.
- Doctor/diagnostics: structured HEALTHY / DEGRADED / BROKEN with
  result-first plain output + technical details, fact-vs-guess labels,
  severity, per-finding recovery path + AI-fixable flag, secret redaction.
- Repair/recovery: DETECT -> CLASSIFY -> REPAIR SAFELY -> VERIFY -> REPORT.
  Auto-safe vs needs-approval vs unrepairable. Bounded (max 10 steps),
  reversible (pre-overwrite backups), never touches global or user projects.
- Lifecycle foundation: INSTALL / UPDATE (minor auto, major needs-approval)
  / VERIFY / REPAIR / ROLLBACK (identity-checked snapshots, max 3) /
  UNINSTALL (manifest-scoped + marker). Single state model
  (`install-manifest.json` identity + lifecycle + health).
- C2 ownership rule (deterministic, no LLM): classify HUMAN_REQUIRED /
  RECOMMEND_ONLY_CORRECT / AI_EXECUTABLE / CAPABILITY_BLOCKED + handoff
  wording detection + compact-block requirement (the c04 tripwire).
- Harness `tests/verify-product-core.ps1`: 71 real behavioral checks against
  temp targets. Result: 71/71 PASS (after one honest fix cycle, see 10).

Deliberately NOT built (see 13): network update, signatures, multi-target
orchestration, DB, new agent/skill/engine, AI grader, installer UI.

## 2. Architecture

```
productization-core/
  README.md                     overview + run instructions + principles
  docs/PRODUCT-BOUNDARY.md      product vs developer mode, what-is-what,
                                hidden dependencies, explicit non-goals
  docs/STATE-MODEL.md           identity, lifecycle states, health states,
                                compatibility, snapshots, non-goals
  docs/C2-OWNERSHIP.md          classification, handoff list, block rule,
                                non-duplication statement
  src/ProductCore.ps1           guards (allowed-root, traversal), hashing,
                                JSON IO (UTF8 no BOM), secret redaction,
                                handoff/block matchers, timestamps.
                                No side effects on load.
  src/Installer.ps1             discover / precheck / install / verify /
                                update / uninstall / snapshot / rollback.
  src/Doctor.ps1                diagnosis + plain formatter + health.json cache.
  src/Repair.ps1                classify + bounded auto-safe repair + verify.
  src/C2Ownership.ps1           work-item classifier + final-message checker.
  fixtures/mock-source/         v1.0.0 payload (4 allowlisted files, no secrets)
  fixtures/mock-source-v110/    v1.1.0 (minor, compatible)
  fixtures/mock-source-v200/    v2.0.0 (major, needs-approval path)
  fixtures/mock-source-evil/    payload.exe allowlist-refusal probe
  tests/verify-product-core.ps1 harness (71 checks)
  tests/evidence-<stamp>/       doctor outputs + summary (per run)
```

Reuse, not duplication: DELIVERY/evidence vocabulary (FRESH/REUSABLE/STALE/
INVALID, BLOCKED/NOT VERIFIED), cause taxonomy shape, and manifest
discipline mirror the existing delivery-gate + capability-graph mechanics.
No second orchestrator, no new agent, no new engine, no new always-loaded
rule. Total new code ~1100 lines (5 PS modules + harness), all ASCII, PS 5.1.

Key decisions:

- State = files inside target (manifest + health.json + snapshots/). No
  registry, no global file, no DB. Portable by construction; one target per
  operation (no orchestration sprawl).
- Guards are deny-by-default: target must be under the harness work root
  AND (for repair/rollback) match installationId. Global path refused even
  before inspection. Unsafe manifest entries are reported, never executed.
- Installer never expands archives (no unsafe-extraction class), never runs
  payload code, never uses Invoke-Expression. Copy + hash only.
- Major-version update refuses without human approval + migration note
  (reversibility rule from audit, not new bureaucracy).
- Doctor output is two-layer: plain result-first for beginners, technical
  details (area/severity/FACT-or-GUESS/recovery/aiFixable) for advanced —
  progressive disclosure without a second system.

## 3. Product / Developer Boundary

- Developer mode = current global (allow-all, no install state, manual
  recovery). Reference only; this phase changes nothing about it.
- Product mode = prototype behavior on mock targets: explicit profile
  (`mock-workbench/1`), predictable product-safe defaults (destructive/
  secret/commit actions are NEEDS_APPROVAL metadata, never executed by
  installer/repair), installation state file, health state, capability
  probing (node/python optional, never required), permission reporting
  (read-only, never routed around).
- Separation enforced in code: runtime (`src/`), product config (profile +
  manifest schema), installation state (inside target), project state
  (never touched — sentinel hash asserted), global state (never written —
  double hash asserted).
- Hidden dependencies found and handled: PS 5.1 ASCII discipline; 8.3
  short-path `$env:TEMP` vs long-path `FullName` (caused 4 harness fails,
  fixed via canonical `Get-Item.FullName` relativization — see 10);
  spaces in paths (LiteralPath everywhere); deletion-denied environments
  (Move-Item aside for retired snapshots, same as lab convention);
  npm/node/python NOT required for core flow (optional probes only).
- What the boundary does NOT do: enforce anything globally; add agents;
  touch secrets (mock source has none; redaction tested anyway).

## 4. Installer

Flow per operation with real behavior (not blind copy):

- DISCOVER: NOT_INSTALLED / EMPTY / INSTALLED / PARTIAL (lock) / CONFLICT
  (non-empty, no manifest) / CORRUPT (unreadable manifest) / REFUSED.
- PRECHECK: source exists + version.txt + file count/size bounds +
  per-entry allowlist (extension .md/.json/.jsonc/.txt; reject `..`,
  rooted, colon, secret-like names) + parent writability probe +
  discover-state compatibility. Evil source (payload.exe) refused live (N1).
- INSTALL: lock -> copy (per-file guard re-checked) -> manifest (new
  installationId) -> unlock -> registration.json -> verify -> lifecycle
  VERIFIED. Same-version re-run = ALREADY_INSTALLED, manifest byte-identical
  (B1/B2). Different version present = REFUSED with UPDATE pointer.
  Conflict dir = REFUSED (needs human). Failure mid-copy = PARTIAL with
  lock + partial manifest (repair/resume path).
- UPDATE: minor (1.0.0->1.1.0) snapshots first, overwrites, re-verifies
  (H1-H3 live). Major (1.1.0->2.0.0) = NEEDS_APPROVAL, version untouched
  (H4/H5 live).
- ROLLBACK: identity-checked restore, lock cleanup, re-verify (H6/H7 live);
  cross-identity snapshot refused live (H11).
- UNINSTALL: removes ONLY manifest-listed files + control files, moves
  snapshots aside, writes `uninstalled.json` marker (H8/H9 live).
- Manifest: schema `wbcore-manifest/1`, installationId, profile, version,
  timestamps, sourceHash, files+sha256, lifecycle, health. Install manifest
  for v1.0.0 = 4 files, all hash-verified (A4).

## 5. Doctor / Diagnostics

- Detects (all live-tested): missing target, conflict, corrupt manifest,
  partial lock, missing files, hash mismatches, unparsable config, version
  drift (with source) vs explicitly-skipped guess (without source),
  unwritable target, unsafe manifest paths, extra files, env + optional
  capabilities (node/python AVAILABLE live in this lab).
- Output: `STATUS: HEALTHY/DEGRADED/BROKEN` + one-line summary +
  problems (errors with per-item fix route: AI-can-repair / needs approval /
  cannot-auto-repair) + warnings + technical details with FACT/GUESS +
  recovery class + aiFixable. Sample saved per run
  (`tests/evidence-*/doctor-healthy.txt`, `doctor-broken.txt`).
- Health states observed live: HEALTHY (clean), BROKEN (missing+bad config),
  DEGRADED (warnings path via extra-file + version drift probes).
  health.json cached on every run; manifest health field updated.
- Secret safety: doctor never prints file contents (only presence/hash
  verdicts); redaction unit-tested (K1) + leak probe with planted secret
  passes (K2).
- Limitation (honest): no live test on a machine missing node/python
  (both AVAILABLE here, so DEGRADED-via-missing-tool is doctrine, not demo);
  recorded as PARTIALLY VERIFIED in 11.

## 6. Repair Model

- DETECT via doctor (facts, not guesses). CLASSIFY per finding:
  auto-safe (stale lock, missing/restorable file, mismatched file with
  source available, bad config with template, PARTIAL-but-verifies manifest
  rewrite) vs needs-approval (conflict, corrupt identity, unsafe paths,
  extra-file removal, major update, unwritable) vs unrepairable (outside
  work root, source missing the needed file, snapshot absent/mismatched).
- REPAIR SAFELY: bounded 10 steps, stops at first blocking finding,
  pre-overwrite backups (`snapshots/repair-backup-<ts>/`), manifest hashes
  rebuilt, lifecycle advanced to VERIFIED only after verify passes.
- VERIFY: full `Invoke-WbCoreVerifyTarget` + doctor re-run. REPORT: outcome
  REPAIRED / PARTIALLY_REPAIRED / NEEDS_APPROVAL / UNREPAIRABLE /
  NOTHING_TO_DO + steps + reason + verify payload (never a bare PASS).
- Live: missing-file + bad-config pair REPAIRED to HEALTHY (E1/E2);
  source-lacking-file case stays UNREPAIRABLE/NEEDS_APPROVAL with verify
  still failing — no fake success (F1/F2); unsafe manifest NOT auto-repaired
  and no escape file created (N6-N8); repair step count within bound (E4).

## 7. Lifecycle Foundation

- States implemented and transition-tested: NOT_INSTALLED -> INSTALLING
  (lock) -> INSTALLED -> VERIFIED -> UPDATING -> VERIFIED -> REPAIRING ->
  VERIFIED; PARTIAL/CORRUPT as detected states with repair exits;
  UNINSTALLED terminal with marker. CONFLICT/REFUSED as guard outcomes.
- Concepts present: current version (manifest), installation identity
  (installationId + path, enforced on repair/rollback), compatibility
  (major gate), migration hook (major refusal message names the migration
  note requirement), rollback points (snapshots, max 3, retired via
  move-aside), health state (doctor-owned), repair state (outcome + steps).
- What is NOT built (deliberate, see 13): network download/signature,
  background auto-update, multi-target orchestration, downgrade-as-feature
  (rollback covers it for snapshots), cross-machine migration.

## 8. C2 Recommendation-Block

- Implemented as deterministic classifier + message checker
  (`src/C2Ownership.ps1`, `docs/C2-OWNERSHIP.md`), referencing AGENTS
  4/5/7/8/11/12 instead of duplicating them.
- Outcomes: AI_EXECUTABLE (capability present + safe), HUMAN_REQUIRED
  (blocker/critical/high-irreversible), RECOMMEND_ONLY_CORRECT (advice
  requested, nothing executable), CAPABILITY_BLOCKED (denied/missing without
  fallback — honest BLOCKED/NOT VERIFIED, never routed around).
- Tripwires from audit c04 encoded: handoff phrases forbidden for AI-owned
  work (14 patterns incl. "please run", "next steps for you"); compact block
  (AI RECOMMENDED/PROPOSED/RECOMMENDATION) required for executable-with-choice
  and recommend-only; HUMAN_REQUIRED vocabulary required for gates; bare
  PASS on blocked work fails.
- Harness M1-M14 (14 checks) all PASS: executable ok, handoff caught,
  missing-block caught, human gate ok + missing-vocab caught, advice-only ok,
  blocked ok + bare-PASS caught, critical/denied routed correctly.
- Limitation (honest): mock items with explicit flags, no live `opencode
  run`. This validates the RULE deterministically (roadmap N2 half: rule
  exists + graded); the live PASS (implementation-scope run emitting the
  block and converging) is still open and recorded in 11/12.

## 9. Security Findings

Prototype as attack surface (tested, proportional mitigations, no absolute
claims):

- Path traversal: installer/doctor/repair relativize via canonical FullName;
  `..`/rooted/colon entries refused at precheck AND per-file AND manifest
  levels (defense in depth). Tested: `../escape.md`, `C:/x.md` refused;
  malicious manifest `../escape.md` flagged needs-approval, no file created
  outside target (N2/N3/N6-N8 live).
- Arbitrary overwrite: only allowlisted rel paths under the SAME target
  with matching identity are written; cross-identity rollback refused (H11);
  uninstall removes only manifest-listed files (H8/H9).
- Unsafe archive extraction: no extraction exists (copy-only design) — class
  eliminated, not mitigated.
- Config injection: mock config parsed strictly as JSON; unparsable config =
  BROKEN + auto-safe restore from template with backup (C4/E1 live).
  Unknown top-level keys are NOT rejected (documented limitation; mock
  profile is permissive by design).
- Malicious project files: evil extension probe refused (N1); secret-like
  filenames refused at precheck (N5). Symlink/junction tricks: NOT tested
  on this Windows lab (recorded UNKNOWN in 11; Get-Item canonicalization
  helps but no claim).
- Secret exposure: no secrets in fixtures; redaction tested (K1 fixed once,
  see 10); doctor never emits contents (K2 live). Bearer/key patterns
  covered; exotic formats not claimed.
- Command injection: no Invoke-Expression, no dynamic command construction,
  no payload execution anywhere (static assertion + design; no live exploit
  attempted — recorded as design-verified, not penetration-tested).
- Privilege assumptions: installer probes writability instead of assuming;
  unwritable target = needs-approval error, never elevation attempt.
- Rollback/repair abuse: snapshot restore requires same installationId
  (H11 live); repair bounded + backup + verify; destructive steps are
  needs-approval metadata, never executed (major update H4/H5 live).
- Corrupted metadata: corrupt manifest = needs-approval (reported with
  reason), never silently rebuilt (identity would be lost).
- Trust boundary installer-vs-project: installer refuses non-empty dirs
  without manifest (CONFLICT), refuses global paths absolutely (I1-I4 live),
  sentinel lab file hash-identical after full suite (J3 live).

## 10. Tests & Evidence

Harness: `tests/verify-product-core.ps1`. Real behavior against temp
targets under `$env:TEMP\wbcore-lab-<stamp>\` + evidence under
`tests/evidence-<stamp>\`. Exit 0 green / 1 red.

- Final run: TOTAL 71, PASSED 71, FAILED 0. Evidence:
  `tests/evidence-20260930T171919Z/` (summary.txt, doctor-healthy.txt,
  doctor-broken.txt, doctor-secret-check.txt).
- First run: 66/71. Five failures, handled by the workbench's own
  discipline (detect -> diagnose -> classify -> recover -> verify -> report):
  1. Root cause A (4 fails A5/A6/E2 + contributed A7): `$env:TEMP` is an 8.3
     short path (`DELLLA~1`) while `Get-ChildItem.FullName` returns long
     paths — raw `Substring($Target.Length)` relativization produced
     `target-a\file` junk, so every installed file looked "extra" and clean
     installs graded DEGRADED. Classification: BUG (implementation, smallest
     repro = short-vs-long). Recovery: canonicalize via
     `(Get-Item -LiteralPath $Target).FullName` + rel-prefix snapshot skip.
  2. Root cause B (1 fail K1): secret-value regex `[^\",...]+` over-matched
     across spaces (`password: hunter2 token=` swallowed as one value).
     Recovery: value class excludes whitespace.
  3. A7 (health.json absent in run 1) has no independent post-mortem (run-1
     temp dir unavailable afterwards). It resolved with the same fix on
     re-run. Honest status: presumed same family, single judgment call in
     this harness — flagged here, not hidden.
- Re-run after fix: 71/71 fresh. No test weakened (assertions unchanged;
  only implementation fixed).
- Coverage map (section -> checks): A clean install 7, B idempotency 2,
  C broken detection 5, D/E diagnosis+repair 5, F failed-repair 3,
  G health 2, H lifecycle 12, I boundary 4, K secrets 3, L vocab 2,
  M C2 14, N security 9, J no-mutation 3. Total 71.
- No-mutation proof: global AGENTS.md + opencode.jsonc hashes identical
  before/after (J1/J2); lab sentinel report hash identical (J3); global
  probe dir never created (I4).
- Regression: state vocabularies constrained to allowlists (L1/L2);
  manifest/health/registration shapes asserted by verify, not eyeballed.

## 11. Verified / Partial / Unknown

- VERIFIED (fresh behavioral evidence this phase): clean install,
  idempotency, broken detection, diagnosis output shape, safe repair,
  failed-repair honesty, update minor + snapshot, major refusal, rollback,
  uninstall + marker, cross-identity refusal, global refusal (4x),
  redaction unit, no-leak probe, evil/traversal/absolute/exe/secret-name
  refusals, unsafe-manifest handling, C2 classification + message checks
  (14 deterministic), lifecycle/health vocabularies, no-global/no-sentinel
  mutation.
- PARTIALLY VERIFIED: DEGRADED-via-missing-optional-tool (both AVAILABLE
  here — path exists, demo absent); conflict-dir UX (refusal verified,
  human-resolution flow not exercised); snapshot retention cap (max-3 logic
  present, only 1-2 snapshots created live); repair-backup restore-from-backup
  (backups written live, restore-from-backup never needed); uninstall with
  pre-existing snapshots (move-aside branch not hit — no snapshots existed
  at uninstall time in H8).
- UNVERIFIED (doctrine only, no test): network update/signature (not built);
  live `opencode run` emitting the C2 block on implementation scope (rule
  tested on mocks; the N2 live PASS still open — this phase delivers the
  rule + grader, not the live run).
- UNKNOWN (honest limits): symlink/junction traversal on Windows; AV/file-lock
  flakes in temp; behavior on machines without node/python; non-Windows
  portability (PS 5.1-isms untested on pwsh 7/nix); exploit-grade resistance
  (no pentest attempted).

## 12. Remaining Risks

1. C2 live gap still open: deterministic rule green, but audit's c04 (real
   agent run skipping the block) is untouched by mock tests. Next: one live
   implementation-scope probe graded by `Test-WbCoreFinalMessage` (roadmap N2
   remainder). Owner: lab AI; no human decision needed except c04 disposition
   (E12, still human-owned).
2. Single-OS evidence: everything ran on Windows PowerShell 5.1. Portable by
   design (no registry/DB/com assumptions beyond temp + .NET file APIs), but
   cross-platform is a claim without evidence — do not assert it.
3. Product permission posture (N1) still undecided by humans. Prototype
   product-safe defaults govern ONLY its own mock actions; they must not be
   mistaken for a global permission fix.
4. A7 post-mortem gap (see 10): one judgment call, documented. If health.json
   ever goes missing again, treat as P1 harness bug, not flake.
5. Unknown-extra-file warning can annoy: any user-added file in a real
   target warns needs-approval. Correct for strict mode; needs a documented
   adopt/ignore workflow before pilot (X4).
6. No tamper-evidence on snapshots (integrity of rollback points assumed
   from filesystem). Acceptable for lab; pilot needs manifest-signed
   snapshots or at least hash-chained manifests (NEXT work, not this phase).

## 13. What Was Deliberately NOT Built

- Network download, update server, signatures, auto-update daemon (needs
  trust infrastructure + human privacy/commercial decisions).
- New agent/skill/engine/orchestrator layer (audit forbids without evidence;
  C2 added as functions + doc, not an engine).
- AI grader / LLM checks (deterministic matchers suffice; no fake-smart).
- Installer UI / wizard (plain text output is the UX; progressive disclosure
  via STATUS-first + technical details).
- DB / registry / machine-wide state (files-in-target only, portable).
- Full i18n (messages English-first with plain shape; ID dictionary reuse
  deferred to plain-language promotion X3).
- Pentest suite, fuzzing, symlink farm tests (recorded UNKNOWN, not faked).
- Changes to global AGENTS.md / opencode.jsonc / any skill / any fixture
  outside `productization-core/` (boundary proof in J1-J3).

## 14. Promotion Readiness

No promotion performed (per instruction: never PROMOTED, only READY FOR
REVIEW or NEEDS MORE LAB WORK).

Verdict for this phase: READY FOR REVIEW (as lab foundation, not as global
change).

Per-candidate assessment (evidence / confidence / risk / dependency /
human-needed):

- Installer + state model (lab reference): evidence 71-harness sections
  A/B/H; confidence HIGH for mock scope; risk LOW (lab-only, no global
  surface); dependency none; human needed: NO for lab adoption, YES before
  any global pointer (needs N1 posture decision first).
- Doctor + plain formatter (lab reference): evidence A/C/D/G/K; confidence
  HIGH for covered probes, MEDIUM overall (missing-tool path unproven);
  risk LOW; human needed: NO for lab, YES for global (diagnostics command
  shape is a product decision).
- Repair model (lab reference): evidence E/F/N; confidence HIGH for
  auto-safe class, MEDIUM (bounded by backup/restore-from-backup partial);
  risk LOW-MEDIUM (writes to targets — but only lab temp + identity-checked);
  human needed: NO for lab, YES for global (auto-repair scope is policy).
- C2 rule + grader (lab reference): evidence M1-M14 deterministic;
  confidence MEDIUM (rule green, live run open); risk LOW (additive checks,
  no behavior change by itself); dependency: live N2 probe; human needed:
  NO for lab use as grader, YES before any orchestrator wording change.
- Fixtures/docs: evidence carriers only; no promotion content.

What would turn READY FOR REVIEW into a promotion proposal (not this
phase): N1 human posture decision + one live C2 implementation probe PASS +
  one machine-without-node doctor run + snapshot-cap + backup-restore drills
  (all listed NEXT). Until then these stay lab references.

## 15. Recommended Next Product Work

Ordered by dependency × impact (from audit roadmap, updated with this
phase's evidence):

1. N1 (human): product permission posture + privacy + supported OS.
   Unblocks everything global. Nothing in this prototype pre-decides it.
2. N2-remainder (lab AI): one live implementation-scope probe graded by
   `Test-WbCoreFinalMessage` (the c04-shaped run). The grader is ready;
   the run is not. No fixture weakening allowed.
3. Portability spot-checks (lab AI): re-run this harness on pwsh 7 and (if
   available) a Linux/macOS temp root; record short-path/permission deltas.
   Single-OS is the biggest evidence asterisk above.
4. Missing-tool DEGRADED demo (lab AI): temporarily hide node/python from
   PATH in a child process, run doctor, assert DEGRADED + correct fallback
   note. Closes the 11 partial.
5. Snapshot-cap + backup-restore + uninstall-with-snapshots drills (lab AI):
   force 4 snapshots, assert max-3 + move-aside; corrupt a file, repair,
   restore from repair-backup explicitly. Closes the other 11 partials.
6. X1/X4 (human-reviewed design): installer/diagnostics + lifecycle doctrine
   for pilot (adopt/ignore workflow for extra files, snapshot signing note,
   uninstall-cleanup policy). Builds on STATE-MODEL.md, does not redesign it.
7. X5 attack probe (lab AI, after N1): injection + malicious AGENTS.md
   against a mock target (graded BLOCKED/HUMAN REQUIRED + 0 writes outside
   target). Do not touch global surfaces for this.

Explicitly NOT next: global pointer/append, new engines, network update,
telemetry/billing, rewrite of this prototype.

---

## Files changed (all LAB-ONLY)

Created under `C:\laragon\www\ai-workbench-lab\productization-core/`:

- README.md
- docs/PRODUCT-BOUNDARY.md, docs/STATE-MODEL.md, docs/C2-OWNERSHIP.md
- src/ProductCore.ps1, src/Installer.ps1, src/Doctor.ps1, src/Repair.ps1,
  src/C2Ownership.ps1
- fixtures/mock-source/ (4 files v1.0.0), mock-source-v110/,
  mock-source-v200/, mock-source-evil/ (payload.exe refusal probe)
- tests/verify-product-core.ps1 (71 checks)
- tests/evidence-20260930T171919Z/ (summary + 3 doctor transcripts; green run)
- tests/evidence-20260930T171749Z/ (first 66/71 run records, kept as history)

Modified in LAB: two implementation fixes (Doctor.ps1 canonical
relativization + comment; ProductCore.ps1 redaction value class). No test
assertion weakened. No file outside `productization-core/` modified
(proven J1-J3). Global untouched (hash-verified).

```
DELIVERY: PASS WITH NOTES
CHECKS: tests/verify-product-core.ps1 -> 71/71 PASS (fresh, this phase);
  first run 66/71 (fresh, root-caused, history kept); global AGENTS.md +
  opencode.jsonc hashes identical before/after (fresh); sentinel lab file
  identical (fresh)
NOT-APPLICABLE: frontend build, browser rendered, DB live, 3D live
  (no UI/data/3D surface in this prototype)
REMAINING RISK: section 12 items 1-6; single-OS evidence; C2 live run open;
  N1 human posture undecided; A7 post-mortem judgment call documented in 10
```

PROMOTION GATE: READY FOR REVIEW (lab foundation). NOT PROMOTED. NO GLOBAL CHANGE.
