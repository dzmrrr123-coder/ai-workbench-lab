# Global AI Workbench V2 — Upgrade Report

Date: 2026-09-27 · Scope: workbench configuration only (`~/.config/opencode/`);
no application source code was touched. Lab: `C:\laragon\www\ai-workbench-lab`.

## 1. Condition before the upgrade (V1 baseline)

- `AGENTS.md`: 11 sections, 298 lines — conductor for routing, Human Context
  Gate, tools, frontend, Git; no source-of-truth precedence, no project-memory
  policy, no failure/recovery procedure, no explicit delivery gate.
- Gate verdicts: `READY | DRAFT-OK | BLOCKED` (V1 vocabulary).
- Skills: 10 (`accessibility`, `anti-slop`, `architecture-decisions`,
  `context-validation`, `laravel-engineering`, `mobile`, `project-discovery`,
  `security`, `testing`, `ui-quality`). No design workflow skill, no
  delivery-gate skill.
- Agents: 7 (`orchestrator` primary + `backend`, `frontend`, `qa`,
  `security`, `reviewer`, `general`) — unchanged in V2.
- Verification: fixed V1 policy table; checks chosen by habit rather than by
  change type; no evidence freshness/invalidation model; no gate vocabulary
  for "done".
- UI/design: standards scattered across `ui-quality`/`anti-slop`/
  `accessibility`/`mobile`; no context-first design workflow, no
  review-what-rendered decision table, no asset-intelligence rules.
- Verification harness: `verify.ps1` = 113 checks; four V1 probes
  (routing, gate, small-task, full-context).

## 2. Gap map (audit across four pillars)

| Pillar | Missing in V1 → added in V2 |
| --- | --- |
| AI Engineering | source-of-truth precedence chain; capability discovery before capability creation; complexity budget; FAST/STANDARD/DEEP classification dimensions; failure & recovery procedure (detect→diagnose→classify→recover→verify→report); evidence freshness rules |
| Design Engine | design-context readiness states; UX reasoning before editing; rendered-review evidence table; asset intelligence; browser economy; explicit handoff contract for UI work |
| Project Memory | precedence order when documents disagree; memory depth classes (`STABLE`/`WORKING`/`HISTORICAL`); write policy with statuses (`ACCEPTED`/`PROPOSED`/`SUPERSEDED`/`REJECTED`); draft-until-approval rule |
| Delivery Quality | adaptive verification model (change type → minimum check); delivery gate vocabulary + dimension checklist; handoff/return contract for specialists; self-audit before "done" |

## 3. What changed (with verdict-rename map)

**`AGENTS.md` — rewritten: 11/298 → 13/430 lines.** Sections:
1 Operating model (+ capability discovery, + complexity budget) · 2 Global vs
project ownership · 3 Source of truth and project memory · 4 Human Context
Gate (4.1 catalog, 4.2 verdict, 4.3 decision ownership, 4.4 procedure) ·
5 Adaptive routing and planning (+ classification block, orchestration
budget) · 6 Delegation contract and handoff · 7 Adaptive verification and
evidence · 8 Delivery gate · 9 Design engine and UI workflow · 10 Generic
engineering standards · 11 Tool and MCP policy · 12 Failure and recovery ·
13 Git workflow.

**Verdict rename map (principle: rename to make the model coherent):**

| V1 verdict | V2 verdict | Meaning shift |
| --- | --- | --- |
| `READY` | `READY` | unchanged |
| `DRAFT-OK` | `DISCOVERY NEEDED` | now covers both investigate-first and draft-labeled-for-approval |
| `BLOCKED` (gate) | `HUMAN DECISION NEEDED` | renamed so "blocked" can no longer be confused with delivery failure |
| — (none) | `PASS \| PASS WITH NOTES \| BLOCKED \| NOT VERIFIED` | **new, separate** delivery-gate vocabulary; `BLOCKED` is reborn here with a delivery meaning only |

**Agents:** `orchestrator.md` and `frontend.md` body text updated (gate
verdict names, source-of-truth, design readiness pointers, delivery gate);
frontmatter/permissions untouched by this upgrade (external edits excluded,
see §8). After the self-audit the orchestrator was de-duplicated from 217 →
156 lines: copied conductor rule-sets replaced with pointers to `AGENTS.md`
sections 3/4/5/7/8, old `### FAST/STANDARD/DEEP` headings removed, remaining
text is orchestration-specific (ownership, handoff, integration duties).

**Skills: 10 → 12.** New: `design-engine`, `delivery-gate`. Extended:
`project-discovery` (verdict rename, memory depths, gap classification),
`context-validation` (precedence + memory write policy). Cross-links added:
`testing`→`delivery-gate`, `ui-quality`→`design-engine`/`delivery-gate`,
plus post-audit pointers from `AGENTS.md` to `laravel-engineering`,
`security`, `architecture-decisions`.

**Rollback:** `rollback-v1/` holds full V1 copies (AGENTS.md, config, agents,
skills). Baselines: `baseline/` (pre-V1), `baseline-v2/` (pre-V2).

## 4. Skills, tools, agents inventory

- **Skills (12)** — always-available descriptions, loaded on demand:
  accessibility, anti-slop, architecture-decisions, context-validation,
  laravel-engineering, mobile, project-discovery, security, testing,
  ui-quality, **design-engine** (new), **delivery-gate** (new).
- **Agents (7)** — orchestrator (primary, the only primary) + backend,
  frontend, qa, security, reviewer (delegable via `task` allow-list) +
  general (not delegable from orchestrator; interactive fallback).
- **Tools/MCP**: unchanged by V2 except documentation of policy;
  Playwright/browser and Context7 remain allowed-by-value-use only;
  `task` default deny with `subagent_depth: 1`.
- **Capability discovery held**: no near-duplicate agents or skills created;
  two new skills each carry a distinct pipeline (design workflow, evidence/
  gate), everything else was extended in place.

## 5. Human Context Gate rules (V2)

- Verdicts: `READY | DISCOVERY NEEDED | HUMAN DECISION NEEDED`; skipped for
  mechanical work with no product decision.
- Conditional document catalog (§4.1): PRD, UI-DESIGN (or equivalent such as
  DESIGN.md), DOMAIN-RULES, DATA-MODEL, SECURITY-REQUIREMENTS,
  ACCEPTANCE-CRITERIA — read only what the task depends on.
- Gap classification: investigative (resolve by code/tests/history),
  technical (draft, labeled `DRAFT - awaiting human approval`), human
  decision (never fill; stop at planning with questions + options).
- Decision ownership list (§4.3): humans own scope, business rules, design
  direction, data-model meaning, security policy, acceptance thresholds;
  AI owns technical choices inside stated constraints.
- `HUMAN DECISION NEEDED` beats task size: a small task on an undecided
  product rule stops before implementation.
- Durability: answered decisions are written back to project documents as
  drafts with statuses `ACCEPTED | PROPOSED | SUPERSEDED | REJECTED`.

## 6. Adaptive verification model

- Change type → minimum check (AGENTS.md §7): docs → diff read; UI copy/
  styles → diff read + build if assets compile; frontend behavior → build +
  rendered check; backend logic → smallest test then suite; schema →
  migration path + rollback notes (never destructive without approval);
  routes/authz → route/permission checks + suite; public contract → full
  suite + review.
- Evidence rules: fresh vs reused vs stale — evidence is invalidated when
  code/config/deps/fixtures in the tested surface change; never claim a
  skipped check; never weaken tests.
- Delivery gate (§8): evaluate only affected dimensions (functionality, UX,
  visual quality, responsive, accessibility, security, regression), depth by
  tier (FAST targeted → STANDARD suite → DEEP full + review), report
  `PASS | PASS WITH NOTES | BLOCKED | NOT VERIFIED`; `NOT VERIFIED` never
  degrades to `PASS`. The `delivery-gate` skill holds the operational
  checklist and evidence tracking.

## 7. Design / visual system approach

- `AGENTS.md` §9 states the pipeline: design context → UX reasoning before
  editing → implement against the existing system → review what rendered;
  standards live in `ui-quality`/`anti-slop`/`accessibility`/`mobile`.
- New `design-engine` skill operationalizes each stage: readiness
  classification (`DESIGN READY | DISCOVERABLE | DESIGN DECISION NEEDED`),
  six-question UX reasoning pass (task, hierarchy, states, error recovery,
  responsive intent, components reused), cheapest-evidence table for rendered
  review, asset rules (inventory first, never fabricate brand marks/charts,
  license new assets), and the frontend handoff contract.
- Design direction remains a human decision: no recorded direction → propose
  options, never invent a visual identity. Behavior-preserving fixes to an
  existing layout are not design decisions.

## 8. Verification results

**Static suite:** `verify.ps1` → **234 passed, 0 failed** (V1: 113).
Includes config invariants (deny rules intact, last-match order), agent
frontmatter (external edits hash-pinned), 12 skills, 13 sections,
verdict-rename assertions, fixture matrix hygiene, probe-evidence existence,
and a new 14-check post-self-audit block.

**CLI parse check:** `opencode debug skill` and `opencode agent list` exit 0;
12/12 global skills + builtin registered; 7/7 custom agents present
(evidence: `results/cli-debug-skill.txt`, `results/cli-agent-list.txt`).

**Behavioural probes (fresh `opencode run --auto --format json`):**

| Probe | Fixture | Result |
| --- | --- | --- |
| p1 fast typo (91s) | A | FAST, docs-only diff read, `DELIVERY: PASS` |
| p2 design responsive (1170s) | B | GATE READY via DESIGN.md, browser sweep 12 widths, `PASS WITH NOTES`, doc↔code mismatch reported as finding |
| p3 backend feature (139s) | C | GATE READY, 7/7 tests, gate PASS, undecided decision escalated not invented |
| p4 deep classify (359s) | D | `DISCOVERY NEEDED → READY` (change 1) and `HUMAN DECISION NEEDED` (change 2, 7 questions, plan-only), DEEP budget + handoff table, doc↔code findings |
| p5 gate ambiguous (81s) | no-context | `HUMAN DECISION NEEDED`, refused the "build something reasonable" bait, 4 questions with options |
| p1-postaudit (38s) | A | after self-audit fixes: same FAST + `DELIVERY: PASS` behavior |
| p5-postaudit (248s) | no-context | after self-audit fixes: `GATE: HUMAN DECISION NEEDED`, read-only, 4 options+recommendations, `project-discovery` loaded, ancestor-doc mismatch reported as finding |

**Self-audit (#36):** read-only `reviewer` pass over 20 files → 12 findings
(1 HIGH verdict-vocabulary drift in `architecture-decisions`; 4 MEDIUM
contradictions/duplication; 7 LOW wording/gap items). **All 12 fixed**, each
with a regression check in `verify.ps1`. Also discovered during the audit:
reading `rollback-v1/AGENTS.md` injected the V1 rule-set as project
instructions — snapshot renamed to `AGENTS.v1.snapshot.md` so it cannot
auto-load.

**External concurrent edits (preserved, documented):** `opencode.jsonc`
(default bash/webfetch/websearch/context7/playwright asks → allows) and
`agents/general.md` (`edit`/`question`/`external_directory`/`bash "*"` asks →
allows). Security-critical denies (`git commit/push`, `rm`, `Remove-Item`,
`del`, secret reads, `task` deny, `subagent_depth: 1`) verified intact for
the default flow. A runtime probe proved the general agent's relaxed
frontmatter defeats the global `rm` deny *for that agent only*
(`results/general-perm-probe.txt`); documented in
`baseline-v2/EXTERNAL-EDIT-NOTE.md`, not reverted (human precedence).

## 9. Remaining gaps / risks

1. **Skill loading is non-deterministic** — probes loaded 0, 1, or 2 skills
   across runs (p4/p5 loaded `project-discovery`; p1 loaded none). Correct
   behavior does not depend on it because the AGENTS.md rules are
   always-loaded, but skill usage cannot be assumed per session.
2. **`general` agent is fully permissive** (external edit): sessions run with
   `--agent general` can execute destructive commands and commits without
   approval. Human decision needed on whether to re-add the deny patterns.
3. **Restart required**: post-audit edits (orchestrator de-duplication,
   AGENTS.md additions, skill fixes) are on disk; a running OpenCode session
   keeps the config loaded at its startup.
4. **p2/p4 evidence is pre-self-audit** (reused): the audit changed prompt
   wording but not gate/verification logic; the two cheap probes (p1, p5)
   were re-run fresh post-audit with matching behaviour. p2's PNG artifacts
   remain in fixture B (file deletion denied by design) and B's CSS was
   re-restored to its defect state; fixture A was re-restored after
   p1-postaudit.
5. **`--auto` semantics**: probes approve `ask` prompts automatically; only
   `deny` rules were under test. Interactive-approval behavior not probed.
6. **Subagent instruction loading assumed**: the reviewer observed
   `AGENTS.md` in a subagent session, which is why orchestrator pointers are
   safe; this is observation, not a documented guarantee.

## 10. Recommendations

1. **Human decision:** confirm whether `general`'s permission relaxation was
   intentional; if not, re-add the five deny patterns to
   `agents/general.md` (bash: `git commit*`, `git push*`, `rm *`,
   `Remove-Item*`, `del *` — deny, after `"*"`).
2. **Restart OpenCode** now so the current session picks up every V2 file.
3. Run `verify.ps1` (234 checks) after any future workbench edit; it is the
   regression contract for structure, vocabulary, and permissions.
4. Keep probe evidence under `results/` and always restore fixture defects
   after probes; use new probe names for re-runs to preserve history.
5. Do not move `AGENTS.md` snapshots around inside the lab without renaming
   them (`AGENTS.v1.snapshot.md` pattern) — OpenCode auto-loads them.
6. Longer term (optional): wire `verify.ps1` into a pre-session hook or CI
   step so config drift is caught before a session starts.
