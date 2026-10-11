# GLOBAL AI WORKBENCH — PROMOTION REVIEW (REVIEW-ONLY, NO PROMOTION)

Date: 2026-10-01. Status: REVIEW COMPLETE. NO PROMOTION. NO GLOBAL CHANGE.
Scope: assessment only. Global read-only. LAB modified only by this report
plus its JSON companion (review artifacts, explicitly allowed).

Sources read (not summarized second-hand): global AGENTS.md hash + structure,
orchestrator 20 sections, 7 agents, 12 skills, capability-graph (29),
verification-map, opencode.jsonc, reviewer promotion-review section,
delivery-gate evidence states; audit report + gap/roadmap/evidence/candidates;
implementation report (esp. 10/12/14/15); closure report (esp. 3-5/9/12-16)
+ evidence-summary.json + transcripts inventory + CONTINUATION.md.

Rule applied per candidate: PROVEN + ARCHITECTURALLY FIT + SAFE ENOUGH +
REVERSIBLE + MINIMUM BLAST RADIUS + UNDERSTANDABLE = PROMOTION CANDIDATE.
One missing conjunct -> PROMOTE LATER or NEEDS NEW EVIDENCE. No category
was adjusted to inflate the promote count.

---

## 1. Executive Summary

The LAB phases produced real, honestly-graded work — but almost none of it
belongs in the global baseline yet, and that is the correct outcome, not a
failure. The productization prototype is a parallel PowerShell runtime
(single-OS, mock payloads, temp-only); the global workbench is a
doctrine-plus-registries baseline (markdown + JSON). Promoting implementation
files wholesale would be the huge risky rewrite this review exists to forbid.

Assessment: PROMOTE NOW = 1 micro-unit (Windows short-path note, advisory,
2-3 lines, pending human yes). PROMOTE LATER = 4 doctrine units with exact
remaining evidence each (C2 block, plain append, diagnostics vocabulary,
repair classification). Everything else stays lab or is not for promotion.
The global baseline is also physically full (AGENTS.md 674/675), so every
unit is a pointer/append to skills or orchestrator — never an AGENTS.md paste.

The single most valuable next evidence remains unchanged: one c04-shaped
live agent run graded by the untouched grader. No promotion should precede it
except the micro-unit in section 8, which is independent of it.

## 2. Current Global Baseline

- `AGENTS.md`: 674 lines / 13 sections, hash 33E5C5CA... (stage-1).
  Guard 675 effectively FULL — no further pastes; pointers only.
- `agents/orchestrator.md`: 367 lines / 20 sections. LIVE: ownership, source
  of truth, human gate, recommendation mode, bootstrap, routing, continuity,
  capability awareness, discovery, tool policy, design/UI, integration +
  verification, strategy, intent, recovery, autonomy, execution autonomy
  (incl. "tell the user to run..." forbidden), human communication,
  continuation ownership, control plane.
- Specialists: backend 24 / frontend 39 / general 10 / qa 21 / reviewer 28
  (+promotion-review section, live) / security 19. Zero-delegation economy
  holds; delegation mechanism live but thin (u03/final-e2e + this phase's
  reviewer+security parallel).
- Skills (12): accessibility, anti-slop, architecture-decisions,
  context-validation, delivery-gate (+verification intelligence, live),
  design-engine, laravel-engineering, mobile, project-discovery, security,
  testing, ui-quality.
- Registries: capability-graph v1.0.0-stage1 (29 entries, descriptive-only),
  verification-map v1.0.0-batch (15 rows, 12 dims, 4 states).
- Permission: allow-all frozen (4C8D44CE...), human decision 2026-09-29.
  subagent_depth 1. MCP: context7 on, playwright on, ux off. share disabled.
- Existing promotion boundaries: human approval required; PROPOSED until
  confirmed; smallest carrying form; blast radius + rollback per promotion.

## 3. LAB Capability Inventory

| # | Capability | Current global | LAB implementation | Fresh evidence | Live evidence | Known limitation |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Product/developer boundary | none (allow-all everywhere) | design doc + enforced guards in prototype actions | 71-harness I1-I4 | yes (global refusal x4) | governs prototype only; not a global fix |
| 2 | Deny-by-default product guard | none | prototype-internal defaults | same as 1 | yes, scoped | policy for a product that does not exist yet |
| 3 | Installer (mock) | none | 5 PS modules, temp-only | 71 A/B/H | yes (L1/L3, S-probes) | PS5.1, mock payload, single-OS |
| 4 | Doctor + plain formatter | reporting shapes only (delivery-gate) | Doctor.ps1 + health.json | 71 A/C/D/G/K | yes (L2, S3, P1) | missing-tool path unproven |
| 5 | Repair (classified/bounded) | recovery doctrine only | Repair.ps1 | 71 E/F/N | yes (L2, S4) | backup-restore-as-API partial |
| 6 | Lifecycle state model | continuity + promotion guard | STATE-MODEL.md + manifest | 71 H | yes (L1/L3) | no network/signature/multi-target |
| 7 | Rollback (identity-checked) | rollback notes doctrine | snapshot/rollback fns | 71 H11 + S3 | yes | TOCTOU/link races unknown |
| 8 | C2 classifier + grader | recommendation mode + exec-autonomy (handoff line exists) | C2Ownership.ps1 + M1-M14 | 14 det. checks | drills L1-L3 + grade (executor = reviewer, not fresh agent) | c04-shaped live AGENT run open |
| 9 | Delegation behavior | mechanism (task tool + contract) | 2 live parallel runs | task transcripts | yes (read-only tracks) | mutating-parallel unproven |
| 10 | Parallel behavior | control-plane doctrine | same as 9 | same as 9 | read-only only | write-parallel unclaimed |
| 11 | Continuation instance | mechanism global | CONTINUATION.md file | state file | simulated resume only | cross-session open |
| 12 | Plain X3 two-turn | comm layer global; plain lab-only | T1/T2 + 9 checks | 9/9 | authored+graded live | >2 turns deferred |
| 13 | Security probes | doctrine, no attack tests | S1/S1b/S2/S3/S4 | 4 observed + 1 unavailable | yes (S1b/S2/S3/S4) | file-symlink, TOCTOU, flattening unknown |
| 14 | Evidence system | verify.ps1 + canary (lab) | harness + transcripts + JSON | 71 + drills | yes | synthetic/mock by design |

## 4. Evidence Integrity

Cross-check verdicts (not blind PASS acceptance):

- 71-harness: SYNTHETIC payload, LIVE runtime. Measures prototype behavior,
  not docs. Assertions byte-identical across the fix cycle (verified by
  report; 66/71 -> 71/71 -> 71/71 sequence preserved in history dirs).
  Proves capability within mock scope; does not prove cross-OS or real-
  payload behavior. Accepted as stated, nothing more.
- L1/L2/L3: REALISTIC drills, LIVE execution, mock payload. L1's first-attempt
  FAIL + fix is evidence FOR honesty, not a blemish. L-grade binds wording
  only (reviewer-noted linkage gap accepted as follow-up, not defect).
- Delegation transcripts: LIVE task runs, read-only, reconciled into 5 fixes
  + re-verified regression. Genuine value (HIGH/MEDIUM findings), not theater.
- X3: authored text (SYNTHETIC) + deterministic grade (LIVE check). Supports
  the plain case; does not replace user study or deeper multi-turn.
- S1: UNAVAILABLE recorded as unavailable — integrity positive (no
  fabrication). S1b/S2/S3/S4 observed; S3 exercises the NEW snapshot guard
  (post-fix), which is the correct freshness direction.
- Dates: audit 09-30/10-01, Phase 1 10-01, closure 10-01, this review 10-01.
  No stale reuse: S3/regression re-ran post-fix; AGENTS/jsonc hashes
  re-verified at every phase (33E5/4C8D constant).
- UNKNOWNs kept UNKNOWN: c04 live-agent, cross-session, CRITICAL, cross-OS,
  pentest, file-symlink, TOCTOU/flattening/nesting races, unknown-key policy.
  None upgraded to PASS anywhere in this review.

Question answered: the evidence proves the prototype's behavior and the
graders' determinism; it does not yet prove fresh-agent end-to-end behavior
(c04-shaped run) or product distribution readiness. The reports say exactly
this. Integrity: GOOD.

## 5. Architectural Fit

Fit classes applied per candidate:

- Global primitive: only the short-path note (universal, tool-agnostic
  caution) and — later, with evidence — the C2 block rule and plain levels.
  Everything else fails the primitive test (too product-specific or
  runtime-specific).
- Optional capability: none proposed (no new MCP/skill justified).
- Project-scoped: none (installer targets are not projects).
- Installer/product tooling (FUTURE track, not global baseline): installer,
  doctor runtime, repair runtime, lifecycle schema, rollback mechanics. They
  fit a future distribution track OUTSIDE the workbench baseline — promoting
  them INTO the baseline now would strand doctrine without runtime.
- LAB/benchmark only: harnesses, transcripts, fixtures, evidence JSONs, C1
  runner, graders as CI (the C2 grader may graduate to CI later; as global
  runtime text, only its vocabulary, not its code).

Couplings/duplications avoided:

- No duplicate orchestrator: C2 is functions+doc referencing AGENTS 4/5/7/8/
  11/12; nothing to promote as an engine.
- No duplicate state machine: lifecycle schema stays with the future tooling
  track; global keeps continuity/promotion-guard mechanisms (already live).
- No duplicate verification: grader vocabulary reuses delivery-gate states;
  promotion units are pointers, never second tables.
- Hard-coded LAB assumptions flagged per unit: PS5.1 (`New-Item` lacks
  -LiteralPath), 8.3 TEMP, Windows junctions, `npx -y` supply chain,
  mock extensions. These stay lab-bound by construction.

## 6. Security / Trust Review

Per candidate touching filesystem/config/execution (actual evidence only):

- Short-path note: no attack surface (advisory text). Safe.
- C2 block rule (later): text-only; reduces handoff risk; no new surface.
  Partially verified (machinery), bounded, reversible (line revert).
- Plain append (later): text-only; honesty-never-hidden explicit; no secret
  handling change. Low risk.
- Diagnostics vocabulary (later): text-only pointer to delivery-gate; no
  runtime. Low risk.
- Repair classification (later): text-only; auto-safe scope is POLICY with
  destructive potential if mis-scoped — requires N1/X1 before promotion.
  Medium risk as doctrine, hence LATER not NOW.
- Installer/doctor/repair/lifecycle RUNTIMES: NOT promoted (section 11) —
  attack surface (traversal, rollback adoption, stash growth, link races,
  TOCTOU, flattening) is lab-managed and partially unknown; blast radius in
  global would be every project. Correctly confined.
- Wording used throughout: tested-and-mitigated (S3, H11, I1-I4),
  partially verified (junction default-skip, backup restore), bounded
  (10 steps, 3 snapshots, temp-confined), unknown (file-symlink, races,
  pentest). No "secure/production-safe" claim made or inherited.

## 7. Promotion Unit Analysis

Units (smallest coherent shippable each):

- U1 short-path note: capability = path-canonicalization caution; files =
  2-3 added lines in `testing` skill (harness authoring); runtime effect =
  none (advisory); risk LOW; evidence = live 4-fail->fix->green; compat =
  additive note; rollback = line revert.
- U2 C2 block rule: capability = compact-block requirement + handoff phrase
  list for AI-owned work; files = ~12-line extension of orchestrator
  Recommendation/Execution-autonomy (NOT new section); effect = stricter
  reply contract; risk LOW-MEDIUM (more must-fail grades until behavior
  follows); evidence = machinery proven, live-agent open; compat = overlaps
  existing handoff line (extend, don't duplicate); rollback = revert lines.
- U3 plain levels: capability = 3 levels + ID dictionary top-terms +
  natural-language test + detail-on-demand; files = ~20-line orchestrator
  append per V5-PLAIN rec; effect = default-plain surface; risk LOW
  (honesty explicit); evidence = w01/w02 + X3 2-turn, deeper multi-turn open;
  compat = extends Human-communication section; rollback = revert lines.
- U4 diagnostics vocabulary: capability = HEALTHY/DEGRADED/BROKEN +
  fact/guess + aiFixable as delivery-gate pointer; files = ~8 lines in
  delivery-gate skill; effect = none until a doctor product exists; risk LOW
  but VALUE-ZERO without runtime -> LATER.
- U5 repair classification: capability = auto-safe/needs-approval/
  unrepairable classes; files = pointer in delivery-gate or recovery-adjacent
  orchestrator lines; effect = policy text; risk MEDIUM (scope = policy);
  needs N1/X1 -> LATER.
- U6+ runtimes (installer/doctor/repair/lifecycle/schema/PS modules):
  analyzed, NOT unitized for global (fit = future tooling track).

## 8. PROMOTE NOW

### U1 — Windows short-path canonicalization note (pending human yes)

- Capability: canonicalize temp/work paths via filesystem FullName before
  substring/compare; `$env:TEMP` may be 8.3 short form.
- Evidence: live — 4 harness fails (A5/A6/E2/A7 family) root-caused to
  short-vs-long relativization, fixed, re-verified green; re-found
  independently of docs.
- Architectural fit: universal caution, closest skill `testing` (probe/
  harness authoring); 2-3 advisory lines; zero behavior change; zero overlap.
- Risk: LOW (text). Dependencies: none. Blast radius: negligible.
  Reversibility: one-commit revert.
- Exact boundary: note text only. NOT the UniqueDir function, NOT manifest
  schema, NOT any PS code. Example carrying form (wording human-editable):
  "On Windows, resolve temp paths to canonical FullName before comparing
  or relativizing; $env:TEMP may be 8.3 short form while directory listings
  return long paths."
- Why ready: all six conjuncts hold TODAY. Nothing else in this review does,
  which is why this section has exactly one item.

## 9. PROMOTE LATER

### U2 — C2 compact-block + handoff list (orchestrator extension)

- Missing: ONE c04-shaped live agent run (`opencode run`, implementation
  scope) graded PASS by the untouched grader, with real file mutation +
  0 handoff + block present. Mock drills + deterministic checks do not
  substitute for fresh-agent behavior.
- Blocker: E12 c04 disposition is human-owned (accept known-issue vs approve
  scenario revision) + the run itself.
- Dependency: none (independent of U1/U3). Guard note: AGENTS.md full —
  orchestrator-side extension only, ~12 lines, extending the existing
  handoff-forbidden line, never a new section.

### U3 — Plain-language levels append

- Missing: one DEEPER multi-turn live probe (>2 turns, w09/w10 class) +
  human approval of the exact ~20 appended lines (product voice is policy).
  X3 satisfied the 2-turn condition from the audit; the deeper-turn and
  wording-approval conditions remain.
- Blocker: human wording approval; no technical block.
- Dependency: none. Fits existing Human-communication section as extension.

### U4 — Diagnostics vocabulary pointer (delivery-gate)

- Missing: a doctor/diagnostics product decision (X1 command shape) — without
  runtime, the vocabulary is dead doctrine. Exact evidence required: X1
  approved command + one live diagnosis using the vocabulary.
- Blocker: N1/X1 human product decisions.

### U5 — Repair classification pointer

- Missing: auto-repair scope policy (N1/X1) + one live auto-repair through
  the approved scope on a real (non-mock) target class. Mock E/F/N evidence
  does not authorize global policy text.
- Blocker: N1/X1 human policy decisions. Dependency: U4 decision context.

## 10. NEEDS NEW EVIDENCE

- C2 end-to-end agent behavior (U2's missing run) — machinery proven,
  behavior open. Do not confuse the two (audit warned; this review enforces).
- Deeper multi-turn (U3's missing probe).
- Missing-tool DEGRADED demo (PATH-masked child process run).
- Second runtime / second OS runs (pwsh7 absent, single host).
- File-symlink follow behavior (admin-gated; S1 unavailable).
- Mutating parallel execution (X2; read-only parallel proven, write-parallel
  unclaimed by design).
- CRITICAL live run; taste/reference transfer; beginner user study;
  snapshot-signing/tamper-evidence design (pilot-grade rollback trust).
- C1 zero-diff hermetic cycle (lab-adopt condition, not global).

## 11. KEEP LAB-ONLY

- All PowerShell modules (ProductCore/Installer/Doctor/Repair/C2Ownership):
  correct prototype runtime for a future tooling track; architecturally
  mismatched to the doctrine baseline (single-OS, PS5.1-isms, mock scope).
  Adopt by reference for X1 pilot design; do not paste into global.
- Lifecycle STATE-MODEL.md + manifest schema: reference for the future
  installer track; global has no installer to govern.
- C2Ownership grader code: keep as LAB CI reference (may grade future live
  runs); promote vocabulary only (U2), never the code.
- Product/developer boundary doc + guards: prototype-scoped; the global
  counterpart is the N1 human policy decision, not this text.
- C1 detached-runner + hermetic discipline: lab CI practice; adopt in lab,
  never global.

## 12. DO NOT PROMOTE

- Harnesses, transcripts, fixtures, evidence JSONs, mock payloads, canary
  manifests as global content: internal infrastructure by definition.
  (Their EVIDENCE may support a unit; their FILES never ship.)
- C3 effort-boundedness caps:(record-only; adding caps now = changing the
  test to fit — forbidden since audit, reaffirmed here.
- Any permission-model change: allow-all is frozen human policy; the
  prototype's product-safe defaults are prototype-scoped and must never be
  mistaken for, or smuggled as, a global permission fix.
- New agents/skills/engines: none justified by this evidence; orchestration
  needs observed (delegation, parallel-reads, continuation) are already
  global mechanisms. A parallel/mutating engine would be complexity without
  proof.
- Telemetry/billing/licensing/signing infrastructure: no evidence, no
  decision, no need — explicitly out.

## 13. HUMAN DECISION REQUIRED

Only genuinely human-owned (no technical substitute):

1. N1 product posture: permission default for distribution, privacy
   commitment, supported OS/toolchain set. Blocks U4/U5 and any tooling
   track. (Carried from audit; unchanged.)
2. E12 c04 disposition: accept as known issue vs approve scenario/harness
   revision for the U2 live run.
3. Approval of EVERY promoted line (U1 now; U2/U3/U4/U5 later): wording,
   placement (skill vs orchestrator), and timing. No auto-promotion.
4. Diagnostics command shape (X1) and auto-repair scope policy (X1/X4):
   product surface + destructive authority — policy, not technique.
5. Pilot data policies (snapshot trust, stash reaping, adopt/ignore for
   extra files) before any real-target repair/rollback use.
6. Conflict resolution if future evidence contradicts current docs
   (precedence: human instruction > project decisions > workbench rules).

## 14. Minimum Safe Promotion Set

The smallest useful proven set: { U1 } — the short-path note alone.

- Useful: prevents a real, observed failure class in every future Windows
  harness/probe the workbench authors.
- Safe: advisory text, no behavior, no dependency, revertible in one edit.
- Honest: shipping {U1} changes no verdict about C2/plain/diagnostics —
  those keep their LATER conditions.
- Anything larger today (U1+U2, U1+U3, or any runtime file) violates at
  least one conjunct (live-agent proof open / wording approval open /
  product decision open / architectural mismatch). So the minimum set is
  also the maximum safe set today. States `GLOBAL V5 + U1 = next baseline
  candidate` — nothing more.

## 15. Promotion Dependency Graph

```
U1 (short-path note) ── independent ──► shippable on human yes alone
U2 (C2 block) ── needs: c04-shaped live PASS + E12 disposition ──► orchestrator ext.
U3 (plain) ── needs: deeper multi-turn + wording approval ──► orchestrator append
U4 (diagnostics vocab) ── needs: N1 + X1 command ──► delivery-gate pointer
U5 (repair classes) ── needs: N1 + X1 scope policy (+U4 context) ──► pointer
Future tooling track (installer/doctor/repair runtime, schema, signing)
  ── needs: N1 + X1/X4 + pilot policies ──► lives OUTSIDE baseline (distribution, not doctrine)
```

Order: U1 anytime -> U2 and U3 in any order once their evidence lands ->
U4/U5 only after product decisions -> tooling track last and separate.
Never promote C before A/B: no doctrine without runtime (U4/U5), no
behavior contract without behavior proof (U2), no voice without approval (U3).

## 16. Global Change Risk Analysis

- U1: impact negligible-positive; blast radius ~0 (advisory); reversibility
  trivial; confidence HIGH; operational risk ~0. Only risk is process noise
  (promotion ceremony for 3 lines) — acceptable, keeps the promotion muscle
  exercised with near-zero stakes.
- U2 (if promoted prematurely): impact MEDIUM — stricter reply contract
  without proven agent compliance risks systematic must-fail grades and
  pressure to weaken the grader (the exact failure mode the brief forbids).
  This is WHY it waits.
- U3 (if premature): LOW-MEDIUM — default-plain without approved voice risks
  tone churn across all deliveries; contained by revert, but noisy.
- U4/U5 (if premature): MEDIUM-HIGH — dead doctrine (U4) confuses authors;
  policy text without product (U5) invites scope creep into destructive
  authority. Correctly gated on N1/X1.
- Runtimes (if promoted): HIGH — single-OS code, unknown races, stash
  growth, link-model gaps, and a second maintenance surface inside a
  doctrine baseline. Correctly excluded.
- Guard pressure: AGENTS.md at 674/675 means ANY AGENTS.md paste is itself
  a risk (overflow + review fatigue). All units are skill/orchestrator-side
  by construction.

## 17. Rollback Strategy

- U1: revert the added lines (one edit, <1 min); no state, no migration,
  no dependent content. Pre-promotion snapshot per standing promotion
  convention (rollback-* dir) applies when a human approves.
- U2/U3/U4/U5 (future): same line-revert pattern; each unit ships and
  reverts independently (no shared text); harness re-run (verify.ps1 +
  relevant canary) confirms clean revert.
- Runtimes: not promoted, so no global rollback needed; lab rollback =
  move-aside (deletion-denied convention), unchanged.
- Principle preserved: every future promotion carries its own rollback
  reference; BLOCKED/NOT VERIFIED vocabulary applies to promotion
  verification itself (a red promotion check never becomes "acceptable").

## 18. Known Unknowns

(carried, not downgraded)
E1 CRITICAL; E2 permission-denied path (unexercisable under allow-all);
E4 multi-turn depth; E7 mutating-parallel; E9 cross-stack portability;
E10 beginner study; E11 Blender/ux/DB-MCP; file-symlink follow; TOCTOU and
Move-Item nesting races; flattened-`.bak` collisions; stash growth;
unknown-key config policy; non-Windows behavior; AV/lock flakes; A7
post-mortem judgment call (implementation report 10 — single documented
inference, flagged for P1 treatment if health.json ever goes missing again).

## 19. Promotion Readiness

- Technically ready pending human yes: U1 ONLY.
- Conditionally ready (exact conditions in section 9): U2, U3, U4, U5.
- Not for the baseline (right track, wrong place): installer/doctor/repair
  runtimes, lifecycle schema, boundary/guard code — future tooling track.
- Never for global: harness/evidence files, caps, permission changes, new
  engines, telemetry.
- Evidence integrity for this review: FRESH reads today (global files,
  hashes, skills, reports); REUSED phase evidence with hash/date checks
  (33E5/4C8D/E463 constant; transcripts dated 10-01); no re-execution
  performed (review-only by rule); no UNKNOWN upgraded.

## 20. Recommended Next Move

1. Human: yes/no on U1 (3-line advisory note, placement in `testing` skill).
   If yes, promote U1 alone per standing convention (snapshot + line append
   + harness re-run + report), then stop.
2. Lab AI (no human needed except E12): run the c04-shaped live agent probe
   graded by the untouched grader. This single run unlocks U2 and retires
   the top open item across all four phases.
3. Lab AI: deeper multi-turn probe + PATH-masked missing-tool demo +
   second-runtime attempt. Each is cheap, independent, and closes one
   section-10 item.
4. Human (N1/X1): product posture + diagnostics/repair scope decisions only
   when a pilot is actually planned — not before. Technique waits; no
   pressure manufactured.
5. Explicitly not next: any runtime promotion, any AGENTS.md paste, any new
   engine/skill/agent, any permission adjustment, any broadening of U1 into
   a "portability package."

---

## Immutability appendix (this review)

- Reads performed: global dir listings, file reads (orchestrator sections,
  reviewer, delivery-gate tail), Get-FileHash (AGENTS.md, jsonc — values in
  JSON below), lab artifact reads. No global write, copy, install,
  migration, commit, or permission call.
- LAB writes: this report + `promotion-summary.json` only (review artifacts,
  allowed). No implementation change, no fixture change, no "fix to look
  promotable" (defects found in sources are DOCUMENTED in sections 10/18,
  not fixed).
- Pre-existing lab content (including the A7 judgment call and reviewer
  follow-ups) referenced as-is; nothing re-graded or re-worded.

REVIEW COMPLETE. NO PROMOTION. NO GLOBAL CHANGE.
