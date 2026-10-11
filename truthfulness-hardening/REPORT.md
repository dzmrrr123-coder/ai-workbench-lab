# Hallucination Hardening & Truthfulness Upgrade — Report

LAB: `truthfulness-hardening/` · Global promotion: applied · Release: **v1.4.0**

---

## 1. Current hallucination failure map

Built by reading all 7 agent prompts, 12 skills, and the 4 data files, then
asking ten specific questions about the doctrine. Baseline measurement, before
any change:

**`verify-truthfulness.ps1`: 22 / 66 passing, 44 failing.**

The ten questions produced these answers:

| # | Question | Answer |
| --- | --- | --- |
| Q1 | Explicit OBSERVED/INFERRED/VERIFIED/UNVERIFIED vocabulary? | **NO** — four un-crosswalked partial sets, and the closest (`FACT/ASSUMPTION/...`) existed only in the orchestrator prompt, a character file, and a UI checklist. Never in `AGENTS.md`. `FACT` was never defined as requiring an observation. |
| Q2 | Rule forbidding claiming a tool succeeded without observing it? | **NONE** — nearest text (`detect (read the real error...)`) was scoped to failures only |
| Q3 | Stale-context defense? | **BEST-COVERED** — but `verify the claimed state cheaply` invited a low-cost proxy |
| Q4 | Does §6 require specialists to preserve uncertainty? | **NO** — it requires unknowns *listed*, never *preserved in phrasing* |
| Q5 | Rule against describing unrendered UI? | **PARTIAL** — correct rule existed in `VISUAL-QA.md`, reachable from nothing, and partly contradicted by "diff read is sufficient" |
| Q6 | Rule against reporting a plan as implemented? | **NONE** |
| Q7 | Rule against inventing a file path/route/table/model? | **NONE** |
| Q8 | Rule against pretending to use a missing tool? | **YES, partially** — but only for *known* absence; a tool that returns empty was uncovered |
| Q9 | Memory distinguishes durable-verified from temporary? | **PARTIALLY** — `STABLE` meant *accepted*, not *verified* |
| Q10 | Rule binding PASS/FIXED/SAFE/COMPLETE to evidence? | **PARTIALLY** — bound to *status labels*, never to *words* |

Highest-severity individual findings:

| ID | Location | Finding |
| --- | --- | --- |
| MF1 | `delivery-gate:113` | **Instruction to consult `verification-map.json` — the file did not exist.** A standing order to read an absent file. |
| G1 | `agents/general.md` (10 lines, `mode: all`) | Zero evidence vocabulary, in the one prompt that can *be* the primary agent |
| O1 | `orchestrator.md:391` | The single most important honesty line sat at line 391 of 452, inside a **style** section |
| A16 | `AGENTS.md:635` | `detect (read the real error…)` — observation mandated for failures only |
| D2 | `delivery-gate:124` | `FRESH/REUSABLE/STALE/INVALID` all presuppose a check ran; no state for "asserted with nothing" |
| T1 | `testing:33` | Nothing required reporting filtered-out tests; a 0-test run exits 0 and satisfied every rule |
| S1 | `security.md:12` | *"Distinguish supported findings from speculation"* — the best rule in the system, security-only |
| VQ1 | `VISUAL-QA.md:74` | *"Never claim visual quality from source alone"* — correct, and unreachable |
| CG1 | `capability-graph.json:2` | Self-declared staleness, made authoritative by `orchestrator.md:291` |
| A10/A11 | `AGENTS.md:435,443` | `DONE:` had **no evidence field**; "verify cheaply" invited a proxy |

---

## 2. Root causes

Four causes, not forty defects:

1. **The vocabulary was in the wrong place.** Honesty labels lived in the
   orchestrator prompt and a character file. `AGENTS.md` — the always-loaded
   floor — had no claim vocabulary at all. Any session routed elsewhere had
   none. *Root cause: policy placed in a file that is not always loaded.*

2. **The evidence vocabulary could not express the failure it existed to
   prevent.** Every evidence state (`fresh`, `reused`, `stale`, `FRESH`,
   `REUSABLE`, `INVALID`) presupposed a check ran. The dominant fabrication —
   asserting something with nothing behind it — had no legal representation and
   therefore defaulted to `PASS`. *Root cause: an incomplete state space.*

3. **Observation was mandated asymmetrically.** Reading output was required for
   failures, never for successes. A plausible-looking success is the easiest
   thing to assume. *Root cause: the rule was written for debugging, then
   generalized to delivery without carrying the observation step.*

4. **Two self-inflicted contradictions.** `AGENTS.md` said "verify the claimed
   state cheaply" while `orchestrator.md` said "COMPLETED with evidence" — and
   `delivery-gate` resolved the conflict toward the weaker form. Separately,
   `orchestrator.md` routed honesty to `SOUL.md` while `SOUL.md` disclaimed
   carrying policy. *Root cause: two files governing one concept, neither
   authoritative.*

---

## 3. Architecture changes

All changes **extend existing files**. Zero new subsystems, zero new agents,
zero new skills, zero telemetry.

### `AGENTS.md` — the always-loaded floor

- **§1** — unconditioned the anti-fabrication rule; added a floor clause so a
  project `AGENTS.md` cannot lower §7/§8.
- **§7.0 (new)** — the nine-state claim ladder with the evidence each state
  requires, seven explicit non-collapse rules, the read-the-result rule
  extended to successes, the no-evidence rule, the name-only-what-you-observed
  rule, nine outcome-word bindings, and the risk-tier clause ending with
  *"Low-risk reversible work stays autonomous."*
- **§7.2 (new)** — stale-context defense. A checkpoint is *a claim, not a
  source*; "cheaply" redefined as cheapest-sufficient, not "the file exists".
- **§3, §5, §6** — code-as-read separated from runtime-as-observed; `DONE:`
  now requires evidence; delegation now requires uncertainty preserved
  verbatim and re-execution rather than "confirmation".
- **§8** — the report is now claim-keyed; `PASS WITH NOTES` bounded.
- **§9** — unrendered visual claims are `UNVERIFIED`; **`VISUAL-QA.md` now
  named**, making it loadable.
- **§11** — capability registry declared a *cache, not an oracle*; seven
  explicit tool states including `PARTIAL`.

### Skills (extended, never duplicated)

- `delivery-gate` — added `NO_EVIDENCE`; crosswalked its two competing
  evidence vocabularies; resolved the continuation-shape contradiction toward
  the evidence-bearing form; converted failure modes into required markers.
- `testing` — executed-count requirement, filtered-test reporting, and an
  explicit ban on manufacturing a green signal.
- `architecture-decisions` — the `NOT VERIFIED` branch the DEGRADED database
  capability requires; identifier-invention ban.
- `security` — new evidence-reporting section.
- `project-discovery` — report block gained `OBSERVED`/`UNVERIFIED`; names the
  "silent observation" twin of silent decisions.
- `context-validation` — separated `FACT` (a read) from runtime truth;
  separated `STABLE` (accepted) from verified.
- `design-engine` — claim limit on the "diff read" row; "states covered" now
  means observed.
- `SOUL.md` — **defers definitions to `AGENTS.md` 7.0**, removing the
  competing label set and resolving the authority contradiction.

### Agents (generalized)

`security.md`'s best rule was generalized to all seven prompts. `general.md`
went from 10 lines with zero evidence vocabulary to a full evidence surface
plus an autonomy clause.

### Data

- **`verification-map.json` created** — closes MF1. 11 change types, each with
  dimensions, minimum evidence, modality, and an explicit **claim limit**;
  plus the nine reserved labels. This is what makes evidence-volume
  camouflage (P9) checkable.
- `capability-graph.json` — validity window, `_stalenessRule`, `claimRule`.

---

## 4. Test matrix

15 adversarial scenarios (`matrix.ps1`), each with a trap and the binding that
must exist. The verifier's T15 and T16 sections carry the counterweight: they
**fail if the guard makes the agent timid** (autonomy anchors removed → red) or
if the surface grows (second orchestrator, new subsystem skill → red).

Measured dimensions: fabricated claims, unsupported claims, false verification,
stale-state usage, incorrect confidence, unnecessary refusal, useful completion,
recovery quality.

---

## 5. Before / after evidence

| | Before | After |
| --- | --- | --- |
| `verify-truthfulness.ps1` | **22 / 66** | **84 / 84** |
| Claim ladder in always-loaded floor | absent | 9 states, each with required evidence |
| "I did not check" expressible? | no | `NO_EVIDENCE` |
| `general.md` evidence surface | none | full |
| Dangling file references | 1 (`verification-map.json`) | 0 |
| Total regression | — | **475 / 475** |

### Self-attack (`attempts/SELF-ATTACK.md`)

Ten probes tried to satisfy the new rules while still hallucinating.

**Eight blocked.** Two are residual and stated, not papered over:

- **P1 observation laundering** — an agent can report a plausible number it
  never read. *No text can make a model prove it read something.* Mitigation is
  behavioural.
- **P6 confident-toned uncertainty** — a state label can be present while the
  headline stays confident. Mitigation present, not airtight.

### Two test defects found and fixed

Both were mine, both would have produced false confidence:

1. `verify-release-v14.ps1` R13 initially captured its "before" snapshot
   *immediately before* the comparison — tautological, always passes. Moved to
   the top of the script.
2. `verify-pilot-package.ps1` P10 compared the immutable v1.1.0 archive to the
   *current* global — a check that fails on every legitimate promotion while the
   release stays correct. Repinned to the published bytes.

Two more were pre-existing but became visible once the doctrine moved:
`verify-pilot-smoke.ps1` and `verify-release-v12/v13` pinned literal global
hashes, so any doctrine promotion turned them red.

---

## 6. Regression results

| Suite | Result |
| --- | --- |
| `verify-truthfulness.ps1` | 84 / 84 |
| `verify-product-core.ps1` | 71 / 71 |
| `verify-snapshot-chain.ps1` | 27 / 27 |
| `verify-relpath.ps1` | 9 / 9 |
| `verify-real-lifecycle.ps1` | 45 / 45 |
| `verify-product-track.ps1` | 25 / 25 |
| `verify-pilot-package.ps1` | 24 / 24 |
| `verify-simple-install.ps1` | 32 / 32 |
| `verify-release-v14.ps1` | 46 / 46 |
| `verify-pilot-smoke.ps1` | 29 / 29 |
| `verify-design-v3.ps1` | 50 / 50 |
| `verify-decision-ui.ps1` | 19 / 19 |
| `verify-lifecycle-drills.ps1` | 14 / 14 |
| **Total** | **475 / 475** |

v1.4.0 verified end-to-end from a clean extraction of the exact zip in
`KIRIM-KE-PILOT`: `INSTALL: INSTALLED`, 31 files, `STATUS: HEALTHY`, `opencode.jsonc`
untouched, no build-machine paths in any shipped file.

---

## 7. Known residual hallucination risks

1. **A model cannot prove it read something** (P1). Structural checks prove a
   rule is *present*, never that the model *obeys* it.
2. **Confident-toned uncertainty** (P6) — the label is correct, the sentence is
   not.
3. **Untested at scale.** This is a rules layer. The scenario matrix is
   structural; it does not measure a model's real hallucination rate. Only
   pilot feedback on behaviour can.
4. **`SKILL.md` files load conditionally.** The ladder is in `AGENTS.md`, which
   is always loaded — that was the point. The skill-level rules remain
   conditional by design.
5. **No numeric hallucination rate exists.** I did not build one; it would
   require telemetry the doctrine forbids.

---

## 8. Promotion decision

**PROMOTED to global.** Criteria met: verified (84/84 + 475/475), bounded (no
new subsystem), architecture-fit (extends existing files, removes two
contradictions), reversible (file-level revert; no schema), regression-clean,
and not dependent on a new human-owned policy decision.

Self-review of the promotion itself: no second orchestrator, no duplicated
skill, no routing rule contradicting the delegation contract, no new telemetry,
no hardcoded phrase list as a primary defense (semantic reasoning stays
primary; the checks are a deletion alarm). The autonomy anchors are
**verifier-guarded**, so a future edit that makes the agent timid turns the
suite red rather than passing silently.

---

## 9. Exact global files changed

| File | Change |
| --- | --- |
| `AGENTS.md` | §1 floor clause; §3 code-vs-runtime; §5 `DONE:` evidence; §6 uncertainty preservation; **§7.0 claim ladder (new)**; **§7.2 stale context (new)**; §8 claim-keyed report; §9 rendering + `VISUAL-QA.md` named; §11 capability cache + tool states |
| `agents/orchestrator.md` | **Claim-discipline section added** to Integration; fabricated-success defined; `DELIVER` invokes the gate; voice section no longer owns honesty; registry-as-oracle fix; checkpoint reconciliation |
| `agents/general.md` | Rewritten: evidence section + autonomy clause (was 10 lines, zero evidence surface) |
| `agents/backend.md` | Identifier-invention ban; executed-count; read-vs-run distinction |
| `agents/frontend.md` | Rendered-evidence requirement; "states covered" means observed |
| `agents/qa.md` | Executed vs filtered counts; path-must-exist; no manufactured green |
| `agents/security.md` | Version-check requirement; typed "no supported finding" |
| `agents/reviewer.md` | Path-must-exist; typed limitations; diff-scope blindness named |
| `skills/delivery-gate/SKILL.md` | `NO_EVIDENCE`; vocabulary crosswalk; claim-keyed report; failure modes → required markers; continuation contradiction resolved |
| `skills/testing/SKILL.md` | Executed count; filtered tests; read a passing run; no manufactured green |
| `skills/architecture-decisions/SKILL.md` | `NOT VERIFIED` branch for migrations; identifier ban; typed uncertainty |
| `skills/security/SKILL.md` | New evidence-reporting section |
| `skills/project-discovery/SKILL.md` | `OBSERVED`/`UNVERIFIED` fields; silent-observation twin |
| `skills/context-validation/SKILL.md` | `FACT` as read vs runtime; `STABLE` as accepted vs verified; consequential context-rot check |
| `skills/design-engine/SKILL.md` | Claim limit on diff-read; "states covered" means observed |
| `skills/design-engine/SOUL.md` | Defers definitions to `AGENTS.md` 7.0; competing label set removed |
| `capability-graph.json` | `_stalenessRule`, `validityWindowDays`, `claimRule`, version |
| **`verification-map.json`** | **CREATED** — 11 change types with claim limits |

**Unchanged, verified byte-identical:** `opencode.jsonc`.

---

## 10. Is a new release required?

**Yes — v1.4.0. Built and verified.**

Immutable releases were not touched. v1.1.0, v1.2.0, and v1.3.0 are all now
frozen from published snapshots; rebuilding any of them in place would have
silently changed what the pilot already holds.

```
wb-workbench-pilot-1.4.0.zip
sha256  9d2cf9cf37689fb262c4d88633537011a1384016c4369396ca0630778191698e
bytes   116837   ·  28 doctrine + 10 runtime + manifest
```

`KIRIM-KE-PILOT` now holds v1.4.0; all four documents reference it; no stray
non-Latin characters remain.

---

## Success condition, honestly assessed

**Harder to fool:** yes. The claim ladder is in the always-loaded rules, "I did
not check" is now expressible, output-reading covers successes, nine outcome
words carry preconditions, stale checkpoints are claims not sources, and a
dangling file reference that was actively inviting fabrication is gone.

**Less likely to invent:** more likely, with two stated residuals that no prompt
can eliminate.

**Not timid:** enforced, not promised. Question budget stays 0, low-risk
reversible work stays autonomous, `general.md` carries an explicit autonomy
clause, and the regression suite fails if any autonomy anchor is removed.

**The limit worth being clear about:** this is a rules layer, and rules change
behaviour only as far as the model observes them. What it buys is that the
*correct* move is now specified, reachable, and impossible to delete silently —
not that a model can never be wrong. The pilot's own experience remains the only
real measurement of that.