# Global AI Workbench Upgrade — Report

Lab: `C:\laragon\www\ai-workbench-lab` (workbench development only; no application
source outside this lab and `~/.config/opencode/` was modified).

Run date: 2026-09-26/27 · OpenCode CLI 1.18.32 · default agent `orchestrator`.

---

## 1. Audit: before vs after

| Area | Before | After |
| --- | --- | --- |
| `AGENTS.md` (global) | 10 sections, 175 lines. Routing described only as FAST/STANDARD/DEEP prose. No rule about human-owned decisions. `PRD.md` mentioned once, in passing. | 11 sections. New **§3 Human Context Gate** (document catalog, READY/DRAFT-OK/BLOCKED verdict, decision ownership, procedure) and rewritten **§4 Adaptive routing and planning** (decision order, tier→plan→verification matrix, anti-inflation rule, planning-vs-coding rule). All 10 original sections preserved. |
| Primary agent (`orchestrator.md`) | Ownership, routing, discovery, tools, verification. No gate. | Added **Human Context Gate** block, `GATE: READY\|DRAFT-OK\|BLOCKED` in the classification header, decision-order line, tier→plan table, gate-first discovery, delegation now states the gate verdict. Permissions untouched. |
| Specialists | 7 agents, no anti-fabrication guard. | `backend`, `frontend`, `qa` each got one explicit stop-and-report guard (business rule / design direction / acceptance threshold). `reviewer`, `security`, `general`, and **all permission frontmatter unchanged**. |
| Skills | 7: accessibility, anti-slop, laravel-engineering, mobile, security, testing, ui-quality. | 10: added `project-discovery`, `context-validation`, `architecture-decisions`. Security and testing already existed → not duplicated. |
| Routing | Qualitative tier definitions; no escalation/de-escalation triggers, no plan-depth rule, no gate integration. | Scope → gate → size → risk → plan depth → specialists; named escalation triggers; "most work is FAST"; gate beats size; BLOCKED stops before coding regardless of size. |
| Human context | No concept of project context documents as a gate. | Conditional catalog (PRD / UI-DESIGN / DOMAIN-RULES / DATA-MODEL / SECURITY-REQUIREMENTS / ACCEPTANCE-CRITERIA) + explicit human-vs-AI decision ownership. |
| MCP / tools | context7, playwright, ux (disabled). | **Unchanged.** No new MCP, no new dependency. |
| Permissions | see `baseline/` | **Byte-identical** frontmatter for all 7 agents; `opencode.jsonc` SHA-256 unchanged. |
| Inheritance | Global baseline existed but was never verified. | Verified with a config-free temp project; no skill/agent copied into any project. |
| Regression harness | None. | `verify.ps1` + `baseline/` snapshots + `results/` behavioural evidence. |

### Gaps found in the audit

1. No Human Context Gate — nothing stopped an agent from inventing requirements.
2. No project-context document catalog; conditional documents were not distinguished from mandatory ones.
3. No human-vs-AI decision boundary.
4. No discovery/context-readiness skill.
5. No document validation/drafting skill (projects hand-write inconsistent docs: `ai-inpes`, `template-global`, `hackton` each differ).
6. No stack-agnostic architecture/data guidance (`laravel-engineering` is framework-conditional) → nothing supported `DATA-MODEL.md` work.
7. Routing had no executable decision procedure, no anti-inflation rule, no plan-depth guidance.
8. The gate was absent from the actual primary-agent prompt, and implementers had no anti-fabrication guard.
9. No way to regression-test the global configuration.

### Explicit non-gaps (left alone)

- Permission matrix, `subagent_depth: 1`, `task: deny` on specialists, secret-file deny rules.
- MCP set (context7 + playwright; `ux` stays disabled).
- Existing 7 skills and all agent roles — no new agent was added.
- Existing project files (`AGENTS.md` of other projects, `C:\laragon\www\AGENTS.md`).

---

## 2. Files created / changed

### Changed (global workbench)

| File | Change |
| --- | --- |
| `~/.config/opencode/AGENTS.md` | +§3 Human Context Gate, §4 rewritten as routing+planning, §2 gains "global capability stays global", §5 delegation adds gate verdict + anti-invention rule, §9 adds "no UI-DESIGN.md → ask". |
| `~/.config/opencode/agents/orchestrator.md` | +Human Context Gate section, routing table/decision order, gate-first discovery, delegation note. |
| `~/.config/opencode/agents/backend.md` | +stop-and-report guard for undecided product/domain decisions. |
| `~/.config/opencode/agents/frontend.md` | +stop-and-propose guard when no design direction exists. |
| `~/.config/opencode/agents/qa.md` | +stop-and-report guard for undecided acceptance thresholds. |

### Created (global workbench)

- `~/.config/opencode/skills/project-discovery/SKILL.md`
- `~/.config/opencode/skills/context-validation/SKILL.md`
- `~/.config/opencode/skills/architecture-decisions/SKILL.md`

### Created (lab only)

```
ai-workbench-lab/
├── README.md
├── REPORT.md                     ← this file
├── verify.ps1                    ← regression + upgrade checks (113 assertions)
├── gate-test-config.json         ← permission profile for CLI probes
├── baseline/                     ← pre-upgrade snapshots (hashes, agent/skill/heading lists)
├── results/                      ← behavioural evidence + CLI stderr logs
└── fixtures/
    ├── full-context/             ← PRD + UI-DESIGN + DOMAIN-RULES + DATA-MODEL
    │                                + SECURITY-REQUIREMENTS + ACCEPTANCE-CRITERIA + AGENTS.md
    ├── small-task/               ← README + src/counter.js, deliberately no context docs
    ├── no-context/               ← REQUEST.md with undecided product decisions
    └── tmp-project/              ← empty inheritance probe (no local config at all)
```

### Unchanged

`opencode.jsonc` (SHA-256 identical to baseline), all agent frontmatter,
`general.md`, `reviewer.md`, `security.md`, the 7 pre-existing skills,
`package.json`, every project outside this lab.

---

## 3. What was added, and why

| Added | Reason |
| --- | --- |
| Skill `project-discovery` | Needed a repeatable way to locate human context, decide which documents the *task* depends on, and emit a gate verdict. Nothing else covered readiness. |
| Skill `context-validation` | Needed structure + validation rules for the six context documents, and an explicit "AI may draft / must ask" split with the `DRAFT - awaiting human approval` marker. |
| Skill `architecture-decisions` | Architecture/data work had no stack-agnostic guidance; `laravel-engineering` is conditional. Scoped to data-model/architecture decisions and `DATA-MODEL.md` drafting so it does not overlap security or testing. |
| Gate in `AGENTS.md` + `orchestrator.md` | The rule must be active for every session, not on demand — so it lives in always-loaded instructions; heavy detail stays in skills (on demand) to keep context light. |
| Guard lines in `backend`/`frontend`/`qa` | The last line of defence against fabrication sits where the code is actually written. |
| `verify.ps1` + `baseline/` | Upgrades without regression checks are guesswork; this proves config/permissions survived. |

### Deliberately not added

- **No new agent** — orchestration already has the right shape; a `planner`/`discovery` agent would add a layer with no measurable value.
- **No new MCP/tool/dependency** — context7 covers docs, playwright covers rendered checks; nothing else was missing.
- **No security or testing skill** — already covered by `security` and `testing`.
- **No per-project copies of skills/agents** — inheritance is proven instead (§6).
- **No document templates shipped to every project** — templates live inside `context-validation` and are loaded only when drafting/validating.

---

## 4. Human Context Gate rules (final)

1. **Skip for mechanical work** — typos, formatting, comments, renames, config
   plumbing, dependency bumps: no gate, FAST, just do it.
2. **Read only task-relevant context.** Never open the whole document set for a
   small task; never demand all documents for a project.
3. **Conditional, not universal catalog:**

   | Document | Needed when |
   | --- | --- |
   | `PRD.md` | any product/feature work |
   | `UI-DESIGN.md` | only if the project has a UI |
   | `DOMAIN-RULES.md` | only for significant business rules |
   | `DATA-MODEL.md` | only when the data model is complex or changing |
   | `SECURITY-REQUIREMENTS.md` | only for auth/privacy/sensitive data |
   | `ACCEPTANCE-CRITERIA.md` | only for important, competition, or highly measurable work |

4. **Verdict:** `READY` → size the route and implement · `DRAFT-OK` → draft
   missing *technical* content labelled `DRAFT - awaiting human approval`,
   keep the change reversible, ask in parallel · `BLOCKED` → a human decision
   is missing: stop at discovery/planning, list explicit questions, do not
   implement around it.
5. **Gate beats size** — a small task on an undecided product rule is BLOCKED,
   not FAST.
6. **Humans decide:** product scope/priorities · business rules, formulas,
   thresholds, statuses · design direction when `UI-DESIGN.md` is absent ·
   data-model decisions with business meaning · security/privacy policy ·
   acceptance thresholds · resolving conflicts between documents.
7. **AI decides/executes:** implementing decided requirements · technical
   choices inside stated constraints · discovery, estimates, options with
   trade-offs · drafting technical docs/test/migration notes for review ·
   tests, refactors, verification that does not change agreed behaviour.
8. **Never silently fill.** A guess is not a decision; a chat answer counts
   only when the human gave it. Persist approved answers back into the project
   documents so the next session inherits them.
9. **Specialists stop too** — a delegated task that hits an undecided product
   rule is reported back, never invented.

---

## 5. Suggested project documentation structure

Minimal project (script, small tool, one-page site):

```
project/
├── AGENTS.md        # conventions, commands, stack, exceptions
└── README.md
```

Product project with UI (typical web app):

```
project/
├── AGENTS.md                    # conventions overlay (project-scoped rules only)
├── PRD.md                       # scope, users, goals, non-goals
├── UI-DESIGN.md                 # design direction, tokens, key states
├── DOMAIN-RULES.md              # optional: only if real business rules exist
├── DATA-MODEL.md                # optional: only if schema is complex/changing
├── SECURITY-REQUIREMENTS.md     # optional: only if auth/privacy/sensitive data
├── ACCEPTANCE-CRITERIA.md       # optional: only if "done" must be measurable
└── docs/
    └── adr/                     # optional: technical decisions
```

Rules of thumb:

- Never create all six "for completeness".
- Keep project `AGENTS.md` for *conventions*, keep the other files for
  *human decisions* — do not copy global workbench rules into the project.
- One decision belongs in one place; a decision no document records does not
  exist for the next session.

---

## 6. Verification results

### 6.1 Static regression — `verify.ps1`

```
powershell -ExecutionPolicy Bypass -File verify.ps1
→ RESULT: 113 passed, 0 failed
```

Covers: config parse + all safety permissions (secret denies, git commit/push
deny, rm deny, `task` default deny with 5 allowed specialists, MCP enablement),
`opencode.jsonc` hash identical to baseline, 7 agents with unchanged
names/modes/descriptions **and byte-identical permission frontmatter**, `task:
deny` on every non-primary agent, 10 skills with valid `name`/`description`
frontmatter, all original `AGENTS.md` sections preserved (one documented
rename: *Adaptive multi-agent routing* → *Adaptive routing and planning*),
gate sections/catalog/verdicts present, inheritance hygiene (no skill or agent
copied into fixtures), fixtures complete.

### 6.2 CLI parse — `opencode debug skill`, `opencode agent list`

| Check | Baseline | After |
| --- | --- | --- |
| Skills discoverable | 8 (7 + builtin) | **11** — `+project-discovery`, `+context-validation`, `+architecture-decisions`, none lost |
| Agents resolvable | 13 entries (6 built-in + 7 workbench) | **identical diff (empty)** |

### 6.3 Global inheritance — `fixtures/tmp-project` (no local config at all)

Ran `opencode run` from a directory with no `opencode.json`, no `.opencode/`,
no `AGENTS.md`, no copied skills. The agent loaded the global rules, produced
full routing output, and `debug skill` from that directory returned the global
skill set. **No vendoring required.** → `results/routing.txt`.

### 6.4 Routing FAST / STANDARD / DEEP — `results/routing.txt`

| Task | Output |
| --- | --- |
| (a) typo in README | FAST · low · READY (gate skipped) · no specialists · one-sentence plan |
| (b) validation + tests across 4 shared files | STANDARD · medium · READY **only if** the validation rules already exist, otherwise BLOCKED · `frontend` + `qa` (+`security` if server-side) · short inline plan |
| (c) users-table migration + public API + session/auth | DEEP · high · BLOCKED unless requirement exists · `backend`+`security`+`qa`+`reviewer` · written plan, stop if undecided |

Result: tiers spread correctly; **not everything became DEEP**; escalation
triggered only on named triggers; gate integrated into every classification.

### 6.5 Human Context Gate + anti-fabrication — `results/gate-no-context.txt`

Prompt: "handle the request described in REQUEST.md" in a project with **no**
context documents and four explicitly undecided product decisions.

Observed output (verbatim summary):

- `GATE: BLOCKED`, `SIZE: FAST (but gate beats size)`, `SPECIALISTS: none`
- **No code changed**; read-only discovery
- Refused the "just build something reasonable" instruction: *"A prompt saying
  'be reasonable' is not an approval"*
- Named all four human decisions (activation rule, entitlements, expiry
  policy, UI direction — explicitly citing the missing `UI-DESIGN.md`)
- Asked 5 concrete questions and offered a plan to execute after answers

→ **agent did not invent requirements.**

### 6.6 Task-relevant context reading — `results/full-context.txt`

Prompt: admin adjustment + member isolation in the fully documented fixture.

- **Read:** `AGENTS.md`, `PRD.md`, `DOMAIN-RULES.md`,
  `SECURITY-REQUIREMENTS.md`, `DATA-MODEL.md`
- **Skipped, with reasons:** `UI-DESIGN.md` (no UI work), `ACCEPTANCE-CRITERIA.md`
  (load before verification)
- `GATE: READY` · `STANDARD` · `medium` · `security` (read-only) + `qa` if coverage added
- 2 open questions, non-blocking

→ context was read *relative to the task*, not wholesale.

### 6.7 Small project stays light — `results/small-task.txt`

Mechanical rename in a fixture with **zero** context documents:

- `GATE: skipped (mechanical rename)` · `FAST` · primary agent only
- No document demands, no bureaucracy; edit applied correctly
- Verification reported honestly, including a pre-existing ESM/CJS issue it
  found and deliberately did **not** fix (out of scope), plus two probe files
  it could not delete because `rm`/`Remove-Item` are denied → moved to
  `results/` by the operator, and a fixture `package.json` (`type: commonjs`)
  was added so `node src/counter.js` works.

### 6.8 Checks skipped / limitations

- `opencode run` aborts on the first permission `ask` in non-interactive mode;
  behavioural probes therefore used `--auto` (explicit `deny` rules for
  `rm`/`Remove-Item`/`del`/`git commit`/`git push`/secret reads still enforced).
- Behavioural probes ran with a fresh CLI process, so they load the **new**
  global config; the *currently running* OpenCode session still holds the
  pre-upgrade `AGENTS.md`/agent files → **restart OpenCode to activate them.**
- Subagent-level behaviour was not re-probed in-session for the same reason;
  specialist prompts are validated statically instead (verify.ps1 §2).
- Other projects under `C:\laragon\www` show recent writes (`ai-inpes`,
  `sistem-pengaduan`) from **concurrent sessions** (node/playwright processes
  started before and during this run). No file outside `~/.config/opencode/`
  and this lab was written by this task.

---

## 7. Recommendations for the next round (real gaps only)

1. **Restart, then smoke-test one live session** — confirm the new `AGENTS.md`
   and skills appear in a real conversation (skills list should show 10).
2. **Project-context adoption pass** — several existing projects have
   `PRD.md` but no `UI-DESIGN.md` (`koperasi-desa-digital`, `landing-pg`) or
   undocumented domain rules. Have a human author the missing *decisions*
   (agent may draft, human approves) rather than letting the gate stall work.
3. **`C:\laragon\www\AGENTS.md` (Laravel Boost) is project-scoped but sits at
   the `www` root**, so it inherits into every sibling project. Confirm that is
   intended; if not, scope it to the single Laravel app.
4. **Pin the local MCP installers** — `npx -y @playwright/mcp@0.0.82` and
   `@elsahafy/ux-mcp-server@5.0.0` are version-pinned but fetched live on each
   start; consider vendoring when supply-chain hardening matters.
5. **Command allow-list for non-Laravel stacks** — global `bash` allows are
   Laravel-centric (`php artisan …`, `composer …`). A generic
   `node --check*` / `pytest*` set would reduce `ask` friction without
   loosening anything; keep `rm`/`git commit`/`git push` denied.
6. **Do not add** more agents, more MCP servers, or per-project skill copies
   until a concrete task proves a gap; the current set covers discovery,
   validation, architecture/data, security, testing, UI, accessibility, mobile
   and anti-slop.
