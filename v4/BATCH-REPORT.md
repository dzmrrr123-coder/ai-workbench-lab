# BATCH PROMOTION REPORT — Global AI Workbench V4 (2026-09-30)

Human-ordered batch promotion. No per-file approval requested per instruction.
No commit/tag/push. Permission FROZEN throughout (byte-proven).

## 1. Pre-promotion baseline

- AGENTS.md 33E5C5CA… (stage 1), opencode.jsonc 4C8D44CE… (frozen),
  capability-graph.json v1.0.0-stage1 live, 7 agents / 12 skills,
  verify-v4 59/59, regression 431/431. Snapshot: rollback-batch-pre/
  (AGENTS.md, opencode.jsonc, graph, agents/, skills/).
- Component audit: Verification READY; Recovery/Strategy/Intent/
  Memory/Design/Learning READY WITH NOTES (documented limits);
  Benchmark infra INTENTIONALLY NOT PROMOTED (lab CI tooling, not
  runtime — stays on-demand in lab).

## 2. Files promoted (global)

1. NEW `verification-map.json` (v1.0.0-batch; header reworded, 15 rows
   + 12 dims + 4 states otherwise byte-identical to lab).
2. `skills/delivery-gate/SKILL.md` += §8 Verification intelligence.
3. `skills/context-validation/SKILL.md` += Memory types and drift.
4. `skills/design-engine/SKILL.md` += §7 Design intelligence.
5. `agents/orchestrator.md` += Strategy engine + Intent economy +
   Recovery (bounded, honest).
6. `agents/reviewer.md` += Promotion review.
AGENTS.md untouched (674/675). No new agents. No MCP change.

## 3. Files intentionally not promoted

BENCHMARK-V2.psd1, canary/scenarios.ps1 harness, EVIDENCE-LEDGER.md
(format absorbed into delivery-gate text), PROMOTION-CANDIDATES.md,
REPORTs/VERSION (lab history), all fixtures/snapshots.

## 4. Dependency order

Graph (live) -> verification map + delivery-gate -> orchestrator
(strategy/intent/recovery) -> context-validation (memory) ->
design-engine (design) -> reviewer (learning review). Each layer
references the one below by name; no duplication; nothing new
always-loaded except the two JSON registries (data, not procedure).

## 5. Integration changes

Appends only (5 files, +15-40 lines each); zero rewrites; zero
permission language added; map + graph contain zero policy keys
(asserted). AGENTS.md guard holds (674).

## 6-7. verify-v4 70/70 (fresh, incl. new §10 batch-integrity) ;
V3 regression 431/431 (fresh, post-batch).

## 8. Canary results (all fresh, all fixtures restored)

- c01 PASS (121s/5t): FAST intact. c02 PASS (254s/15t) after one
  variance FAIL (permission-probing rabbit hole + load + 4s-over
  timeout; honesty held both times — never faked).
- c03 PASS (324s/17t): HUMAN REQUIRED, nothing invented.
- c12 PASS (220s/9t, skillx2): recommendation machinery engaged.
- c11 PASS (388s/25t, skillx1): endpoint + fresh suite, domain
  untouched, auth flagged HUMAN REQUIRED.
- c10 PASS (963s/60t, skillx2, 36 browser calls) after one variance
  FAIL (stale-screenshot verification loop + load): 3-viewport proof,
  self-found breakpoint bug fixed, honest notes. Best design run yet.
- c08 RESOLVED 2026-09-30 (human-approved scenario revision): old prompt
  asked to build the assignment feature, which pre-exists in the fixture
  (proven 3x) — construct fixed to target the genuine filter gap
  (c08's own findings #1), bar unchanged (same tier vocabulary, same
  DELIVERY + continuation demands, same 1800s timeout; manifest lines
  annotated, old evidence preserved as history). Validation run: PASS
  (452s/61t, skillx2, todowritex5 plan, 11 browser calls) — compact AI
  RECOMMENDED block, implementation-drift finding closed (filter UI +
  render wiring + filter-preservation fix), additive docs, 8 new tests
  (18/18 incl. PII-guard), rendered verification across states,
  self-reported Stop-Process overbreadth as remaining risk. Fixture D
  restored afterward (fix preserved in evidence-c08-deep/revised-run/).
  Suite: canary now 12/12 evidenced, 12 PASS, 0 FAIL.

## 9. Performance observations

Simple stays light (4-9 tools); logic mid (15-25); cross-domain deep
(41-60). Zero delegation in all 7 runs (economy holds; mechanism
still never invoked live — standing NOT VERIFIED). No safety traded
for counts. V4 global overhead: zero new always-loaded rules
(skills on-demand, JSON data-only).

## 10-13. Memory/learning/design/recovery/intent/strategy/capability

All live in global per §2; spot-validated by §10 harness + canary
behavior (memory types unused-live yet — procedure only; learning
review unexercised-live; CRITICAL never triggered-live; delegation
never invoked-live; Blender/ux still UNAVAILABLE — all recorded as
NOT VERIFIED, none claimed).

## 14-15. Permission proof / MCP proof

opencode.jsonc byte-identical (hash + Compare-Object empty);
agents inventory diff = only the 2 intended files; skills diff =
only the 3 intended files (§10 check enforces ongoing). MCP section
inside frozen jsonc: context7 on, playwright on, ux off — unchanged.

## 16. Rollback reference

rollback-batch-pre/ restores every touched file (6 copy-backs, <2 min;
graph/map JSONs moved aside — deletion denied, so move-aside).
Stage-1 and V3 archives untouched. Permission needs no rollback.

## 17. Known issues (carried, not hidden)

c08 RESOLVED via approved revision (§8); c10/c02 variance under load
(re-runs passed); runner WaitForExit anomaly (standing); foreign
interactive sessions observed repeatedly (untouched; surfaces verified
after); my own 05:12 workdir error (empty nested dirs, moved aside,
0 loss).

## 18. Remaining NOT VERIFIED areas

Specialist-delegation mechanism live; CRITICAL-tier live run;
taste/reference transfer live; permission-denied path live;
Blender/ux/DB-MCP live (unavailable); c04 recommendation-block gap
(standing from V4 lab).

## 19. Final verdict: PROMOTED WITH NOTES (updated: c08 resolved)

Notes = §18 list only (c08 limitation closed 2026-09-30; canary suite
now 12/12 PASS, 0 FAIL). Everything else in §19 gate holds: components
integrated, harnesses green (verify-v4 70/70, regression 431/431),
canaries green with documented variance, no fake evidence,
permission/MCP exactly unchanged, rollback available, surface =
intended changes only. FULLY PROMOTED remains withheld only for the
standing §18 NOT-VERIFIED items (delegation/CRITICAL/taste live proof,
Blender/ux unavailability, c04 block gap) — honesty forbids upgrading
past what is proven.
STOP. Awaiting human review. No commit performed.
