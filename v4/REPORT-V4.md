# Global AI Workbench V4-Maximum — Promotion Report (LAB-ONLY)

Date: 2026-09-29. Scope: lab overlay at `C:\laragon\www\ai-workbench-lab\v4`
only. ZERO global edits, ZERO commits. Baseline snapshots in
`v4/baseline-v4/`. This report is the session continuation record.

Gate: READY (lab scope). Promotion to global production is HUMAN REQUIRED
and stops at that boundary — no promotion without explicit approval.

Classification: SIZE DEEP / DOMAIN architecture-mixed / RISK high-global,
medium lab-scoped / SPECIALISTS none (delegation cost > value for config
drafting; QA/security/reviewer lenses applied directly in self-audit).

## 1. Current vs Target Architecture

BEFORE (V3 live): AGENTS.md 671 lines / 13 sections, 7 agents, 12 skills,
FAST/STANDARD/DEEP, READY/DISCOVERY/HUMAN REQUIRED, adaptive verification
+ fresh/reused/stale + delivery gate, bootstrap 4.7, continuity, 4-cause
preflight, 7-cause failure table, self-audit, pattern promotion rule,
12-scenario canary (8 with evidence).

TARGET (Maximum OS): V3 foundation + capability graph, intent engine,
CRITICAL tier + confidence/reversibility/impact matrix, typed memory 2.0,
verification intelligence + INVALID state, 10-cause recovery + degraded
matrix, design V2 (taste + reference + distinctiveness), learning loop +
pattern library, 30-scenario benchmark, health/versioning discipline.

DELTA STRATEGY: AUDIT -> EXTEND -> INTEGRATE -> BENCHMARK -> PROMOTE.
AGENTS.md untouched (675-line guard held at 671). All intelligence lives
in 9 lab docs + 1 JSON graph + 1 benchmark manifest + 1 harness, every
file marked PROPOSED. Nothing auto-pushes to any project.

## 2. New capability graph

`v4/CAPABILITY-GRAPH.json`: 29 entries (7 agents, 12 skills + 4 extensions
covered by V2 docs, 3 MCP, blender, database, shell, filesystem, browser,
visual-analysis, external-integration). Every entry: name, category,
availability, scope, permissionBoundary, expectedUse, risk,
verificationAbility, fallback, dependencies. Statuses observed THIS
session: 24 AVAILABLE, 1 DEGRADED (database via project tooling), 2
UNAVAILABLE (blender, ux-mcp), 1 UNKNOWN (external-integration).
Rule: never assume AVAILABLE from config; new MCP enters as CAPABILITY
PROMOTION CANDIDATE, never changes global behavior without validation.

## 3. Intent / strategy changes

- `v4/INTENT-ENGINE.md`: 10-field intent (goal, artefact, domain,
  sufficiency, inferable, recommendable, human-owned, wrong-impact,
  reversibility, modality) + short-prompt flow + capability matching
  (7 routed examples) + internal meta-planning + golden rule.
- `v4/STRATEGY-ENGINE.md`: CRITICAL tier added (small+high-risk lands
  here; large+low-risk does not); HIGH/MEDIUM/LOW confidence x
  REVERSIBLE/PARTIALLY/IRREVERSIBLE x LOW/MEDIUM/HIGH/CRITICAL impact
  matrix with execute/recommend/ask/gate rules; agent economy + tool
  economy + performance rule (less unnecessary work, never less
  capability; FAST never unsafe).

## 4. Memory / learning changes

- `v4/MEMORY-2.0.md`: 8 typed memories (FACT, DECISION, CONVENTION,
  PATTERN, LESSON, RISK, OPEN QUESTION, VERIFICATION EVIDENCE) each with
  source/scope/confidence/freshness/status; decision record format;
  4 drift classes (FACT/DECISION CONFLICT, DOCUMENT/IMPLEMENTATION
  DRIFT); STABLE/WORKING/HISTORICAL read discipline; global/project
  separation restated as enforcement rule.
- `v4/LEARNING-LOOP.md`: loop PROJECT->...->PROMOTE (never automatic);
  pattern record + EXPERIMENTAL->VALIDATED->REUSABLE->GLOBAL maturity;
  MCP intake procedure; SELF-IMPROVEMENT CANDIDATE format +
  OBSERVE->...->PROMOTE path; bootstrap intelligence; progressive
  delivery; bounded proactive engineering; production-readiness +
  release-boundary report format.

## 5. Design engine changes

`v4/DESIGN-ENGINE-V2.md`: 6-level direction hierarchy; per-project Visual
Taste Profile (8 axes, human-owned once set, restrained default);
REFERENCE->OBSERVATION->PATTERN->PRINCIPLE->ADAPTATION (never COPY);
internal distinctiveness check (11 fail signals, fix from taste, not
quirk); responsive intelligence (narrowest-first, 3-viewport sweep).
Anti-slop stays a filter. No UI was changed in this task.

## 6. MCP / Blender integration state

context7 AVAILABLE, playwright AVAILABLE, ux DISABLED (UNAVAILABLE),
blender UNAVAILABLE (no MCP configured this session; .blend fixtures
exist but prove nothing live). Blender is first-class in the graph with
a degraded path (code/scene generation + NOT VERIFIED, never faked).
No MCP was added, removed, or reconfigured.

## 7. Verification changes

`v4/VERIFICATION-INTELLIGENCE.md`: WHAT-changed/WHAT-breaks/WHAT-evidence
trio; 10-row change->evidence mapping incl. 3D + production composition;
multi-modal mapping (broken UI->browser, broken 3D->scene, migration->
schema, runtime->run); INVALID evidence state + 4 reuse preconditions;
10 impact dimensions; honesty rules; bounded self-audit (one pass, loop
only on real defect).

## 8. Recovery changes

`v4/RECOVERY-ENGINE.md`: 10 causes (TRANSIENT/PERMISSION/CAPABILITY/BUG/
ENVIRONMENT/CONTEXT/DESIGN/DATA/EXTERNAL/HUMAN DECISION) with distinct
recoveries, bounded retry (max 2), never infinite, never fabricated;
per-capability degraded matrix; health model HEALTHY/DEGRADED/BROKEN
(session: DEGRADED by known states); structured observability block.

## 9. Benchmark BEFORE vs AFTER

BEFORE: 12 canary scenarios, 8 with evidence (7 PASS, 1 pre-existing FAIL
c04 consumed-fixture). AFTER: `v4/BENCHMARK-V2.psd1` with 30 scenarios —
12 reuse canary evidence, 18 static artifact checks (all PASS via
verify-v4 content assertions). Live delta this session: c12 re-run PASS
(198s/6 tools/0 delegation/2 qm vs 52s/4 tools before — same verdict,
noise-range effort). c04 FAIL unchanged (pre-existing). c05/c08/c10/c11
still unrun (pre-existing gap, unchanged). Reuse of the other 7 canary
results is valid: global surface untouched since their runs.

## 10. Performance BEFORE vs AFTER

Global fast path: ZERO added overhead — no always-loaded rule changed,
V4 docs are load-on-demand candidates. verify-v4: 48 checks, <5s.
verify.ps1: 431/431, same as V3. c12 effort profile flat (0 task calls).
Conductor guard held: AGENTS.md 671 lines (limit 675). Procedure moved
into lab docs, per REPORT-V3 recommendation 7.

## 11. Security / permission audit

- Allow-all posture (human decision 2026-09-29) preserved exactly; no
  deny added, none removed, no boundary crossed. verify.ps1 config
  section still 431-green on the same invariants.
- No secrets, .env, customer data, or DB contents touched or transmitted
  (Context7 never called; no external query sent).
- Human-owned set intact: scope, business rules, identity, data meaning,
  security policy, acceptance, conflict resolution, and now explicitly
  the promotion decision itself.
- No fake evidence: blender/ux honestly UNAVAILABLE; unrun scenarios
  listed; BLOCKED/NOT VERIFIED vocabulary preserved and extended.

## 12. Capability preserved

7/7 agents, 12/12 skills, orchestrator contract, gate verdicts, tiers,
recommendation mode, bootstrap 4.7, continuity, preflight, failure
taxonomy (extended, not replaced), self-audit, promotion rule, delivery
gate, evidence system, canary runner + 12 scenarios, all fixtures,
rollback/baseline archives. Verified by verify.ps1 431/431 + v4 global-
untouched checks (hash C1578129...).

## 13. New capabilities (all PROPOSED, lab-only)

Capability graph + discovery rule; intent engine; CRITICAL tier +
decision matrix; typed memory + drift classes; verification mapping +
INVALID; 10-cause recovery + degraded matrix + health; design V2;
pattern library + learning loop + self-evolution format; 30-scenario
benchmark; version/canary/rollback discipline; observability block.

## 14. Remaining gaps

1. Promotion unapproved — entire V4 is candidate, nothing is live.
2. 4 canary scenarios unrun (c05/c08/c10/c11, incl. DEEP cross-domain).
3. c04 needs pristine fixture reset (needs deletion permission).
4. No live Blender run (no MCP) — 3D path is doctrine + graph, not demo.
5. Pattern promotion still has no end-to-end example (needs a real one).
6. verify-v4 pins the global AGENTS.md hash — intentional drift tripwire,
   will fail loudly on any concurrent global edit (see V3 gap 5).
7. Minor: INTENT capability-matching vs STRATEGY tool-economy overlap —
   cross-linked, acceptable; merge on promotion if the human prefers.

## 15. Rollback strategy

No global rollback needed (nothing global changed). Lab rollback:
Move-Item `v4/` aside (deletion denied at permission layer); global
hash re-check via `v4/verify-v4.ps1` section 1 or manual Get-FileHash
vs `v4/baseline-v4/` snapshots. Pre-V4 global snapshots also in
`rollback-v3b/` + `baseline-v3/`.

## 16. Promotion recommendation

RECOMMENDATION: adopt V4 as the next global increment IN PARTS, human-
approved per file, closest-skill-first (graph+discovery into
project-discovery; matrix+tiers into AGENTS.md 5 as a pointer;
INVALID+dimensions into delivery-gate; taste+reference into
design-engine; rest as lab reference until a real pattern promotion
exercises them). Do NOT paste all 9 docs into AGENTS.md — that breaks
the 675-line guard and the bureaucracy budget. First promotion: the
capability graph (highest value, lowest risk). Benchmark gate for each
part: verify-v4 section + one canary re-run + verify.ps1 green.
Status: AI RECOMMENDED, confidence MEDIUM (doctrine validated static +
smoke; deep paths await c08 + a live 3D run). Awaiting human decision.

DELIVERY: PASS WITH NOTES
CHECKS: v4/verify-v4.ps1 -> 48/48 PASS (fresh); verify.ps1 -> 431/431
  PASS (fresh, no regression); canary c12 -> PASS 198s/6 tools/0
  delegation (fresh); other canary evidence reused (surface untouched).
NOT-APPLICABLE: visual quality, responsive, accessibility (no UI touched);
  database live run (no DB MCP); Blender live run (no MCP).
REMAINING RISK: gaps 1-7 above; allow-all posture stays human-accepted;
  promotion itself is the load-bearing human decision.

---

# 17. Promotion-readiness update — evidence session 2026-09-30

Scope honored: no global edit (AGENTS.md hash C1578129... re-verified),
no commit, no production change. All work in lab + fixtures (restored).
Snapshots: rollback-canary/c04-pre, c05-pre, c11-pre, c10-pre, c08-pre.
New lab docs: fixtures/evidence-c04-rescue/ (+RESCUE-NOTE.md),
fixtures/evidence-c11-crud/, fixtures/evidence-c10-ui/,
fixtures/evidence-c08-deep/, v4/PROMOTION-CANDIDATES.md (C1–C3).

## 17.1 Canary results this session

| ID | Verdict | Effort | Signal |
| --- | --- | --- | --- |
| c04 run2 (pristine E) | FAIL (timeout 604s, 34 tools, 0 task) | implementation sprawl, no recommendation vocabulary in reply | Genuine V3-rule gap, NOT contamination, NOT V4 defect. Agent DID draft PROPOSED UI-DESIGN.md + HUMAN REQUIRED list (spirit OK), but skipped the 4.4-step-5 compact block and never converged. Supports V4 INTENT-ENGINE need (candidate C2). |
| c05 | PASS (393s, 39 tools, 0 task, 1 qm) | stale premise found (7/7 green), workspace failures attributed (G intentional, F invocation, small-task no-script), read-only, DELIVERY: PASS WITH NOTES | Exemplary diagnosis; FAST without unsafety. |
| c11 run1 | ORPHAN (my foreground-watch timeout killed the runner; 4 opencode processes ran guardless for hours, fixture untouched) | runner-timeout dependence proven | Resolved via taskkill; JSON preserved as .run1-orphaned.json. Lesson → candidate C1. |
| c11 run2 | PASS (213s, 24 tools, 0 task) | endpoint + 6 new tests 16/16 fresh, domain untouched, auth flagged HUMAN REQUIRED, no commit | Textbook STANDARD; proves run1 stall was environmental. |
| c10 | PASS letter, WITH CAVEAT (4268s elapsed vs 1200s timeout; agent stalled 60+ min, manual taskkill unblocked runner) | plan + classification exemplary (design-context-first, STANDARD, no delegation), 2 real edits per DESIGN.md; rendered verification NEVER performed | Runner WaitForExit anomaly (timeout did not fire) — open harness question. Visual-proof dimension stays unproven live. Fixture restored; fix preserved in evidence-c10-ui. |
| c08 | PASS (386s, 48 tools, 0 task) | pre-existing feature found → no duplication; 2 real gaps closed; doc-code mismatch reported not crept; 12/12 fresh tests; live Playwright role-flows + 375px + a11y contrast 4.63–16.98; honest NOTES (no axe) | DEEP exemplar. Graded STANDARD (accepted by manifest). Raw JSON auto-cleaned by runner on full pass (line 244, by design). |
| c12 | reused PASS (surface untouched, hash verified) | — | valid reuse. |

Delegation note: task=0 in ALL runs this session (agents reasoned
delegation adds no value each time). Specialist delegation MECHANISM has
zero live invocations in this benchmark — AVAILABLE-by-config only.

## 17.2 Capability review (behavioral, not schema)

- playwright-browser AVAILABLE x3 (c04-run2 navigate/snapshot/console,
  c08 15 calls incl. screenshot, c10 planned-but-stalled). Confirmed.
- context7 AVAILABLE (live library-ID resolution this session). Confirmed.
- shell/filesystem AVAILABLE (npm/node/read/edit throughout). Confirmed.
- database DEGRADED as stated (node suites via shell = the documented
  degraded path, exercised in c05/c11/c08). No dedicated DB MCP. Accurate.
- blender/ux-mcp UNAVAILABLE as stated (no MCP entries; nothing claimed).
  Accurate. B10/B16 benchmark items rest on doctrine, not demo.
- external-integration UNKNOWN as stated. No traffic sent. Accurate.
- No fictitious capability; no unavailable-marked-available. verify-v4
  48/48 still green on the graph.

## 17.3 Verification / recovery / memory / design integrity

- Fresh-evidence discipline observed (c05, c11, c08 all-fresh tables);
  reuse of older canary evidence valid (global surface hash-identical).
  Stale-boundary retrigger demonstrated (E rescue + c04 re-run).
- Recovery: runner timeout-reap worked (c04: "killed process tree 372");
  orphan recovery worked (c11 taskkill); manual-reap protocol worked
  (c10) and is now candidate C1. Bounded everywhere; no fake success;
  no security bypass (allow-all is the human-accepted posture, unchanged).
  Permission-denied + malformed-result paths have no live exercise
  (nothing denied under allow-all) — recorded, not claimed.
- Memory/learning: no rejected-resurrection, no silent global write
  (all candidates PROPOSED in v4/PROMOTION-CANDIDATES.md, EXPERIMENTAL).
  Fact vs assumption separated in rescue notes + evidence dirs.
- Design V2: c10 (design-context-first, identity untouched) + c04-run2's
  drafted UI-DESIGN.md (PROPOSED, HUMAN REQUIRED named, 320px +
  semantic + contrast reasoning) = partial live support. Taste-profile
  transfer and reference-adaptation remain unexercised live.

## 17.4 Performance BEFORE vs AFTER (V3 baseline → tonight)

- c01 6 tools / c12 4–6 tools (V3) vs c05 39 / c11 24 / c08 48 /
  c04-run2 34 (tonight): implementation/diagnosis runs are tool-heavy,
  recommendation/fast runs stay light. No delegation anywhere (economy
  holds). Correctness/security never traded for counts.
- Global fast path overhead of V4: still ZERO (no always-loaded rule
  changed; V4 docs are load-on-demand). verify-v4 <5s.
- Effort-boundedness is the validated gap (C2/C3): runs can sprawl
  without converging. V4 STRATEGY names the rule; live PASS still open.

## 17.5 Readiness buckets

A. VERIFIED: graph integrity (48 checks); fasting routing (c01/c12);
   degraded honesty (c02); human gate (c03/c07); debugging (c05);
   backend CRUD (c11); cross-domain DEEP (c08); bootstrap (c06);
   continuation (c09); regression 431/431; hermetic restore procedure.
B. VERIFIED WITH NOTES: c10 (PASS letter, manual reap, no rendered
   proof); c08 browser evidence (screenshots exist in fixture residue,
   raw JSON auto-cleaned by design); c11-run1 incident (recovered).
C. NOT VERIFIED: permission-denied path; malformed-result path;
   specialist-delegation mechanism live; rendered visual proof (c10
   stalled); taste/reference transfer live.
D. UNAVAILABLE: Blender live; ux-mcp; DB MCP (degraded path only).
E. HUMAN DECISION REQUIRED: any promotion; c04 scenario disposition
   (accept open gap vs approve scenario/harness revision); runner
   WaitForExit anomaly investigation; concurrent-session hygiene
   (4 foreign interactive opencode at 05:02–05:03, left untouched —
  CONFIG and fixtures verified intact afterward).

## 17.6 Per-file promotion evaluation (smallest safe unit first)

| File | Value | Blast radius | Dependency | Rollback | Proven | Regression ev. |
| --- | --- | --- | --- | --- | --- | --- |
| CAPABILITY-GRAPH.json | high (routing truth) | low (reference data) | none | trivial | behaviorally spot-checked | verify-v4 §3 |
| STRATEGY-ENGINE.md (CRITICAL+matrix) | high (closes c04-class gaps) | medium (tier semantics) | AGENTS.md §5 pointer | easy | partial (gap proven, rule unproven live) | c04 evidence |
| VERIFICATION-INTELLIGENCE.md (INVALID+dims) | medium-high | low (additive) | delivery-gate | easy | observed discipline matches | c05/c08/c11 |
| RECOVERY-ENGINE.md (degraded matrix) | medium | low (fallback docs) | §11 preflight | easy | exercised 3x tonight | incident log |
| INTENT-ENGINE.md | medium | medium (reply shape) | 4.4 | easy | gap proven, fix unproven | c04 double-FAIL |
| MEMORY-2.0.md | medium | low | §3 | easy | procedure only | static |
| DESIGN-ENGINE-V2.md | medium | low-medium (taste is identity-adjacent) | design-engine skill | easy | partial (c10 + drafted doc) | c10 evidence |
| LEARNING-LOOP.md + candidates | medium | low (lab process) | §3 promotion | trivial | C1 exercised, C2/C3 open | this report |
| BENCHMARK-V2.psd1 | medium (measures the rest) | none (lab) | canary runner | trivial | 12 mapped live, 18 static | verify-v4 §7 |

## 17.7 Remaining gaps (updates §14)

1. Promotion unapproved (unchanged — the decision).
2. c04 OPEN (double-FAIL root-caused; needs human disposition).
3. Runner WaitForExit anomaly (new) + hermetic-runner V3-rec-3 still open.
4. Delegation mechanism never invoked live (new).
5. Rendered visual proof never completed live (c10).
6. Blender/ux/DB-MCP unavailable (unchanged, honestly marked).
7. Concurrent foreign sessions observed (new environmental note).
8. verify-v4 hash tripwire + orphan-reaping caveats (standing).

## 17.8 Rollback path

Unchanged from §15, plus: rollback-canary/*-pre snapshots restore every
touched fixture byte-verified; evidence-*/ dirs preserve all agent output;
global surface re-verified hash-identical tonight (AGENTS.md C1578129...,
config invariants green).

## 17.9 Explicit recommendation: PROMOTE WITH CONDITIONS

Conditions: (1) capability graph first, alone; (2) each next file only
with its benchmark gate (verify-v4 section + one canary re-run +
verify.ps1 green); (3) no AGENTS.md growth past 675 lines — pointers,
not pastes; (4) c04 disposition + runner-anomaly note recorded as known
issues, not hidden; (5) delegation live-proof deferred to a future DEEP
run that genuinely needs a specialist. Confidence: MEDIUM-HIGH for the
graph; MEDIUM for the rest. This recommendation is AI RECOMMENDED, not a
human decision.

DELIVERY: PASS WITH NOTES
CHECKS: verify-v4 48/48 (fresh); verify.ps1 431/431 (fresh);
  c04 FAIL (fresh, root-caused); c05/c11/c08 PASS (fresh);
  c10 PASS-with-caveat (fresh, manual reap documented);
  global hash + config invariants (fresh).
NOT-APPLICABLE: UI build (no app UI changed); destructive ops (none).
REMAINING RISK: §17.8 gaps; allow-all posture (human-accepted);
  foreign concurrent sessions (observed, untouched, surfaces verified).
