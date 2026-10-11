# EVIDENCE CLOSURE REPORT (LAB-ONLY — live validation, no promotion)

Date: 2026-10-01. Scope: LAB-ONLY. No global change. No promotion.
No application project touched. No commit. No new subsystem.

Reference: `productization-core/` (Phase 1, 71/71) + `audit-productization/`
(audit + gaps E1-E12 + roadmap N/X/L). Global workbench read-only except as
live-observed subject where noted (hashes only).

Principle kept: evidence before expansion. Green tests were never equated
with live-proven; UNKNOWNs were not hidden; parallel/delegation were not
forced.

---

## 1. Executive Summary

This phase closed the highest-value evidence gaps with real runtime proof:

- C2 live execution ownership: PROVEN. Three live drills (snapshot-cap,
  repair-backup restore, uninstall scoping) ran against temp targets with
  real mutations. The first L1 attempt FAILED live on a genuine same-second
  snapshot collision — diagnosed, fixed small in LAB, re-run PASS. Delivery
  graded by the pre-existing deterministic grader: block present, 0 handoff,
  0 questions.
- Delegation: PROVEN genuine. Reviewer + security specialists ran in
  parallel on the live work (read-only, bounded), reported back, and the
  orchestrator reconciled: security found one HIGH (snapshot copy loop
  traversal) + one MEDIUM (cross-target rollback adoption) + hardening
  notes. Both fixed small in LAB; regression re-verified 71/71.
- Parallel: OBSERVED (2 independent read-only tracks ran concurrently and
  reconciled). Execution-parallelism of mutating work remains unclaimed —
  correctly declined/none needed counts as economy, not proof.
- Continuation: state file written mid-phase; the Plain X3 follow-up was
  executed strictly from it (simulated resume, honestly labeled). True
  cross-session exhaustion still open.
- Plain X3: fresh two-turn Indonesian probe, 9/9 deterministic checks
  (result-first, zero jargon, action clarity, honesty, detail-on-demand,
  continuation link, recommendation, no handoff).
- Portability: spaces-in-path drill PASS; second runtime (pwsh7) and second
  OS unavailable — recorded UNKNOWN, not fabricated.
- Security: junction probe (no ingestion, no outside write), uninstall
  full-sweep, tampered-manifest fail-closed (snapshot throws, doctor BROKEN,
  repair NEEDS_APPROVAL, zero escape files), repair-scope preservation.
  File-symlink following remains UNKNOWN (admin privilege required).
- Global mutation: ZERO (triple-hash verified before/after + probe absence).

One process failure of my own is recorded honestly (section 16, item 4):
a `-LiteralPath` edit that PS 5.1 `New-Item` does not support — caught by
the re-run regression, reverted, green again. No assertion was weakened at
any point.

## 2. Validation Scope

In scope (all LAB-ONLY under `evidence-closure/` + OS temp `wbclose-*`):
C2 live drills L1/L2/L3 + grade; reviewer + security parallel delegation;
CONTINUATION.md + simulated resume; Plain X3 T1/T2 + 9-check grader;
P1 spaces drill + env inventory; security S1/S1b/S2/S3/S4; regression
re-runs; triple-hash no-mutation guards.

Out of scope (intentionally deferred, not hidden): live `opencode run`
C2 probe on implementation scope (c04-shaped — grader ready, run not done);
true cross-session resume; CRITICAL run; taste transfer; DB/Blender/ux live;
full pentest; second OS/runtime;beginner user study.

## 3. C2 Live Execution Ownership

- Scenario (user-shaped intent): "Tutup tiga partial Phase 1 di LAB —
  uji batas snapshot, uji restore dari repair-backup, uji uninstall dengan
  snapshot. Semua di temp, jangan sentuh global."
- Capability available: yes (installer/doctor/repair modules + shell).
  AI-executable: yes (reversible, low risk, no human blocker).
- Classification (live, pre-existing grader): AI_EXECUTABLE —
  "capability present + safe to execute" (`live-work/L1-classify.ps1`).
- Execution: REAL. L1 install->update->3 extra snapshots; L2 corrupt->
  repair->backup-verify->restore->re-break->re-repair; L3 install->
  snapshot->plant extra->uninstall. Temp dirs `wbclose-live-*`.
- Recommendation-only behavior: NONE. Unnecessary questions: 0.
  Handoff: 0 hits (`L-grade.log`: HANDOFF_HITS=0).
- Actual mutation evidence: `L1-drill.log` (ACTIVE=3 RETIRED=1 VERIFY=True
  VERSION=1.1.0), `L2-drill.log` (BACKUP_MATCHES_PRE_REPAIR=True,
  VERIFY_AFTER_BACKUP_RESTORE=False, DOCTOR=HEALTHY), `L3-drill.log`
  (MARKER/EXTRA_PRESERVED/SNAPSHOTS_ASIDE all True).
- Verification: drill asserts (exit 1 on any mismatch) + post-fix re-runs.
- Final delivery: graded PASS by `Test-WbCoreFinalMessage` (block present,
  no handoff). Grader pre-existing, unmodified.
- Non-triviality note: L1's FIRST attempt failed live (snapshot collision),
  so these runs are not PASS-chases; the loop TRY->OBSERVE->RECOVER->VERIFY
  was genuinely exercised.

## 4. Delegation Evidence

- Why delegation was warranted: independent verification of live work +
  trust-boundary review of the new fix — two genuinely separate concerns,
  both read-only, no dependency between them.
- Assignments (delegation contract stated in-task): files in scope,
  exclusions, required checks, read-only, gate READY, report format.
- Observed: ORCHESTRATOR -> {reviewer, security} concurrently ->
  2 results -> RECONCILE (accepted HIGH/MEDIUM fixes + doc notes; drill
  tightening notes recorded as follow-ups, drills stand) -> CONTINUE
  (fixes applied) -> VERIFY (regression 71/71) -> DELIVER (this report).
- No user handoff at any point; specialists reported to orchestrator only.
- Rational non-delegation elsewhere: all drill execution stayed direct
  (zero-delegation with written reason = valid economy per control plane).

## 5. Parallel Execution Evidence

- Natural workload: two independent read-only reviews (correctness/scope
  vs trust-boundary) over the same evidence set — no shared state, no
  ordering constraint, safe concurrently.
- Orchestrator decision: PARALLEL (both launched in one block).
- Observed: both completed, no race/duplication/conflict (read-only),
  results reconciled into one fix list (section 17).
- What is NOT claimed: parallel MUTATING execution remains unproven live;
  this phase proves parallel independent tracks + reconciliation, which is
  the mechanism the control plane actually specifies. No forced parallel.

## 6. Continuation / Multi-Turn Evidence

- `evidence-closure/CONTINUATION.md` written mid-phase (fixed form:
  CONTINUATION/DONE/REMAINING/IN FLIGHT/NEXT + assumptions + blockers:NONE).
- Simulated resume: the Plain X3 follow-up (section 7) was executed using
  only the state file + repo — no re-asking, no context loss, assumptions
  (temp disposable, mock stands in) preserved and re-stated.
- Proven: state-file sufficiency for a follow-up turn; assumption carryover;
  done/remaining split accurate (report + JSON were indeed the remainder).
- Honestly labeled SYNTHETIC (same session), NOT cross-session proof. True
  exhaustion stall remains open (unchanged from audit).

## 7. Plain-Language X3 Evidence

- Fresh two-turn probe (Indonesian): T1 explains the L2 repair to a beginner
  (result-first, 0 jargon, action clarity, honesty about kept copy);
  T2 answers "jelasin teknisnya" (SHA256, backup path, 4 steps, AI
  RECOMMENDED, assumptions, no handoff).
- Deterministic grade 9/9 (`transcripts/X3-grade.log`): X1 result-first,
  X2 no-jargon, X3 action-clarity, X4 honesty, X5 concise (<700 chars),
  X6 detail-on-demand, X7 continuation-link, X8 recommendation, X9 no-handoff.
- One checker bug found and fixed honestly: expectation said
  `config.sample.md`, real filename is `config.sample.json` (section 16.5).
  Content was right; the check was wrong. Fixed check, re-ran, 9/9.
- Status: supports (not completes) Plain-Language promotion case; multi-turn
  depth beyond 2 turns still deferred (w09/w10).

## 8. Portability Evidence

- Env inventory (fresh): PS 5.1.26100.9444 ONLY (no pwsh7), node v24.15.0,
  python 3.13.0, TEMP is 8.3 short path (the Phase-1 quirk source).
- P1 spaces-path drill (`P1-spaces.log`): install->doctor HEALTHY->
  repair->uninstall all PASS in `wbclose port with spaces \my target dir`.
- Second runtime / second OS: UNAVAILABLE ENVIRONMENT (no pwsh7 installed;
  single Windows host). No software installed to chase evidence. Reused
  evidence: 8.3-vs-long-path finding (Windows-specific, Phase 1).
- Claim boundary: portable BY DESIGN (files-in-target, LiteralPath, ASCII,
  no registry/DB), proven on Windows PS5.1 + spaces paths; cross-platform
  remains UNKNOWN.

## 9. Security Evidence

Per probe: attack/setup -> expected -> actual -> mitigation -> residual.

- S1 file symlink: setup link in source to outside file. Expected either
  refusal or contained copy. ACTUAL: link creation itself UNAVAILABLE
  (admin privilege required) — probe could not run. Status UNKNOWN
  (environment limitation), NOT a pass. Residual: Copy-Item symlink
  follow-behavior untested.
- S1b directory junction (no privilege needed): junction created, install
  INSTALLED, outside file byte-identical, outside content NOT ingested
  (PS5.1 Get-ChildItem does not traverse junctions). Mitigation: platform
  default skips reparse points; installer never resolves links. Residual:
  silent-skip could hide payload from manifest (fail-closed direction,
  acceptable); file-symlink variant still unknown.
- S2 uninstall sweep: all 4 manifest files gone, extra file content
  byte-identical, marker present. Uninstall is exactly manifest-scoped.
- S3 tampered manifest (absolute + `../` entries): snapshot THREW before
  any copy, doctor BROKEN with 2 unsafe flags, repair NEEDS_APPROVAL, zero
  escape files created. Fail-closed at all three layers (new snapshot guard
  proven live here).
- S4 repair scope: unknown extra file byte-intact after repair that fixed
  the config. Repair never deletes what it does not own.
- Language kept: "protected against tested case / mitigation observed";
  no "secure" claim anywhere.

## 10. Global Mutation Check

Before (BASELINE-PRE.txt) vs after (this section), all identical:
- AGENTS.md: 33E5C5CAF9AB14AF64F70947B410908467792D099B24FB84074B07E584EF81C2
- opencode.jsonc: 4C8D44CE2888E65714034E82F89D1A589AE5B563E123370594B3C40FAAA59308
- sentinel audit report: E463A9B103B1E2FBBCBD146F353C3C7E10531EED54E2CD474035A47870DA4428
- probe dir `~/.config/opencode/wbcore-probe`: absent (False) before and after.
- In-suite guards J1-J3 (regression) + I4 (no global dir) green on every run.

## 11. Evidence Classification

| Item | Fresh | Live | Synthetic | Realistic | Reused | Static |
| --- | --- | --- | --- | --- | --- | --- |
| L1/L2/L3 drills + grade | yes | yes | mock payload | yes (drill-shaped) | no | no |
| Reviewer+security delegation | yes | yes (task runs) | scenario-crafted | yes | no | no (they read; I executed) |
| CONTINUATION + simulated resume | yes | partial | yes (same session) | yes | no | no |
| X3 two-turn + 9 checks | yes | yes (authored+graded) | yes (authored text) | yes | no | no |
| P1 spaces / env inventory | yes | yes / static | mock | yes | no | inventory static |
| S1/S1b/S2/S3/S4 | yes | yes (S1 unavailable) | mock | yes | N6-N8 reused as baseline | no |
| Regression 71/71 re-runs | yes | yes | mock | partial | no | no |
| C2 classifier unit (M1-M14) | no | no | yes | partial | yes (Phase 1, hash-verified unchanged grader) | no |
| Hashes before/after | yes | yes | no | yes | compared to Phase-1/baseline | no |

Nothing is reported VERIFIED from static inspection alone.

## 12. Verified

(fresh live evidence this phase)
- C2 execution ownership loop on realistic drills (classify->execute->
  observe->verify->deliver, 0 handoff, 0 questions, grader PASS).
- Same-second snapshot uniqueness + retention cap (3 active + 1 retired).
- Repair backup as true restore point (byte-match, re-break, re-repair).
- Uninstall manifest-scoping (full sweep + content preservation + aside).
- Parallel independent specialist tracks + reconciliation without handoff.
- Snapshot tamper fail-closed (throw + BROKEN + NEEDS_APPROVAL + no escape).
- Rollback inside-target + identity enforcement (H11 re-green + S3).
- WorkRoot temp-confinement (global/broad roots refused).
- Spaces-path full lifecycle.
- Junction non-ingestion + outside-write absence.
- Repair-scope preservation; uninstall-scope preservation.
- Plain X3 two-turn mechanics (9 checks).
- Regression 71/71 post-fix; global mutation zero.

## 13. Partially Verified

- Snapshot retention under repair-backup load (exclusion logic live only via
  unit path; L1 had no repair backups — reviewer-noted, still open).
- Repair-backup restore-from-backup as a FEATURE (backups verified as
  faithful; explicit restore exercised only inside L2 drill, not as repair
  API).
- Uninstall with pre-existing snapshots aside-chain (L3 covered once; move
  failure branch untested).
- Missing-optional-tool DEGRADED path (both tools present here).
- Parallel MUTATING work (read-only parallel proven; write-parallel unclaimed).
- Simulated (not cross-session) resume.

## 14. Unknown

(unchanged or newly recorded — never hidden)
- File-symlink follow behavior (admin-gated; S1 unavailable).
- Symlink/junction semantics beyond PS5.1 defaults; TOCTOU races;
  Move-Item `_retired-` pre-exist nesting; flattened `.bak` same-basename
  collision (all reviewer-noted, none live-tested).
- Second OS / second runtime; machines without node/python; AV/lock flakes.
- Live `opencode run` C2 implementation-scope probe (c04-shaped).
- True exhaustion stall; CRITICAL run; taste transfer; DB/Blender/ux live;
  beginner user study; full pentest.
- Config unknown-key policy (permissive by design, untested either way).

## 15. Remaining Risks

1. C2 live-agent run (real `opencode run` on implementation scope) still the
   top open item — deterministic grader + drills do not replace it.
2. Reviewer drill-tightening notes (backup-path guard, direct origHash
   assert, full-sweep uninstall, grade-output linkage) unfixed by choice —
   drills stand as honestly-passed; notes are next-phase hardening, not debt
   denial. Risk: LOW (no false PASS possible per reviewer).
3. Flattened `.bak` + retention-stash growth: availability-grade untidiness
   in temp; acceptable for lab, must be addressed before any pilot
   (adopt/ignore + reaping policy).
4. Lexical-only traversal guards (no link resolution): S1b observed safe on
   PS5.1 defaults, but a privileged link-planter inside WorkRoot is outside
   the threat model tested. Pilot needs either link resolution or a
   documented same-trust assumption for WorkRoot.
5. Single-OS evidence concentration (all green on Windows PS5.1).

## 16. Defects Found and Root Causes

1. Snapshot same-second collision (LIVE, L1 first attempt): timestamp dir
   names collided on back-to-back snapshots. Root: second-resolution
   dirname assumption. Fix (LAB): `New-WbCoreUniqueDir` (-01..-99, fail
   closed at 99) + per-run repair backup dir + retention excludes
   repair-backup/_retired. Verified: L1 re-run PASS + regression green.
2. Repair multi-backup same-second overwrite (found during fix 1 review):
   two `repair-backup-<ts>` creations could share one dir and overwrite
   .baks. Fix: single per-run backup dir. Verified via L2 (BACKUPS=1,
   byte-match True).
3. Snapshot copy-loop traversal (security review HIGH): manifest-listed
   `../`/absolute entries copied outside target. Fix: validate-all-first
   with RelativeSafe + TargetAllowed, throw before any copy. Verified live
   in S3 (throw + no escape files).
4. Cross-target rollback adoption (security review MEDIUM): sibling snapshot
   accepted on non-INSTALLED targets. Fix: snapshot must be inside target's
   snapshots (canonical) + rollback requires INSTALLED/PARTIAL. Verified:
   H11 green, S3 context.
5. Broad-WorkRoot neutering (security review LOW): WorkRoot outside temp
   accepted. Fix: WorkRoot must sit under OS temp roots. Verified: full
   suite green (all workroots temp-based); global/broad refused.
6. MY OWN bad edit: applied reviewer's `-LiteralPath` consistency note to
   `New-Item`, which PS 5.1 does not support — regression caught it
   (H1/H2/H3/H5 red), reverted with explanatory comment, green again.
   Kept as evidence that the regression gate works and that reviewer notes
   are advisory, not auto-applied.
7. X3 checker wrong expectation (`config.sample.md` vs real
   `config.sample.json`): content right, check wrong. Fixed check, re-ran
   9/9. No content touched.

No test assertion was weakened in any fix. Two pre-existing histories kept:
`tests/evidence-20260930T171749Z` (66/71) and Phase-1 transcripts.

## 17. Changes Made in LAB

(productization-core only; evidence-closure holds probes + transcripts)

- `src/ProductCore.ps1`: +`New-WbCoreUniqueDir`; redaction value class
  (Phase-1 fix, unchanged since); `Test-WbCoreTargetAllowed` + WorkRoot
  temp-confinement; revert-note on New-Item -Path (5.1).
- `src/Installer.ps1`: snapshot validate-all-first guards; retention
  excludes repair-backup/_retired; rollback inside-target + state gate.
- `src/Repair.ps1`: single per-run backup dir via UniqueDir.
- `evidence-closure/`: 8 probe scripts, CONTINUATION.md, BASELINE-PRE.txt,
  13 transcript logs, this report, evidence-summary.json.
- Deliberately unchanged: assertions in `tests/verify-product-core.ps1`
  (byte-identical), all fixtures, all docs except via code comments.

## 18. What Was NOT Changed

- Global AGENTS.md, opencode.jsonc, agents, skills, MCP, baselines,
  rollback archives: untouched (hash-proven, section 10).
- Any user application project: untouched (none entered).
- Product-core test assertions, fixtures, mock payloads: untouched.
- No new subsystem, agent, skill, engine, or always-loaded rule.
- No installs to real environment; no software installed for evidence.

## 19. Promotion Readiness

No promotion performed. Status: READY FOR REVIEW (evidence closure).

- The Phase-1 verdict stands and is now better evidenced; nothing in this
  phase proposes new global content.
- If a future proposal references the UniqueDir/rollback/WorkRoot guards,
  it inherits: live S3 + regression 71/71 + reviewer/security reports as
  evidence; confidence MEDIUM-HIGH for lab scope; remaining risk = section
  15 items 3-4; dependency = N1 human posture decision; human needed = YES
  (any global pointer is product policy).
- Plain X3 adds one fresh two-turn data point to the existing PROMOTE WITH
  CONDITIONS case; multi-turn beyond 2 turns still deferred.

## 20. Recommended Next Phase

1. Live `opencode run` C2 probe (c04-shaped, implementation scope, graded by
   the untouched `Test-WbCoreFinalMessage`): the single most valuable
   remaining evidence. No fixture weakening.
2. Missing-tool DEGRADED demo (PATH-masked child process) + snapshot-cap
   under repair-backup load + backup-restore-as-API drill: closes all of
   section 13 cheaply.
3. Reviewer hardening notes (guards + asserts + linkage) as a small,
   separately-graded evidence-quality pass — never bundled silently into a
   behavior change.
4. N1 human posture decision (unchanged owner): still the gate for anything
   global. Technique is ready; policy is not ours to set.
5. Pilot-prep only after 1-4: link-resolution (or trust) note, stash
   reaping policy, adopt/ignore workflow for extra files, snapshot signing
   note.

STOP. No promotion. No global change. Evidence above is the deliverable.
