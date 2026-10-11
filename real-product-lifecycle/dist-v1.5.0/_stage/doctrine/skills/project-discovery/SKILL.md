---
name: project-discovery
description: Use when starting work in a project to find human-authored context (PRD.md, UI-DESIGN.md, DOMAIN-RULES.md, DATA-MODEL.md, SECURITY-REQUIREMENTS.md, ACCEPTANCE-CRITERIA.md, AGENTS.md), including an empty or idea-only project, classify each gap as AI INFERRED, AI RECOMMENDED, or HUMAN REQUIRED, and set the Human Context Gate verdict READY, DISCOVERY NEEDED, or HUMAN REQUIRED.
---

# Project Discovery and Context Readiness

Find the human decisions that already exist before proposing any. Discovery is
read-only: it produces a gate verdict, a short context summary, and one compact
recommendation — not new requirements and not a queue of interview questions.

## 1. Locate context, cheapest first

1. Project `AGENTS.md` (nearest to the working directory) — conventions,
   stack, command surface.
2. `PRD.md` at the repository root (or `docs/`) — scope and goals.
3. Domain/data/security/acceptance documents when the task touches them.
4. Existing code and tests — what the project actually does today.
5. The conversation itself — decisions the human already made in this session.

Search with a bounded glob for the known filenames rather than reading the
whole tree. Do not read documents that the task does not depend on.

### Read at the right depth

Sort what you find by how much it still governs the work:

- `STABLE` — accepted decisions that still describe the target behavior.
- `WORKING` — drafts, notes, and in-progress material for this change.
- `HISTORICAL` — superseded or rejected text. Use it to understand why
  something changed, never as a current requirement.

Read the `STABLE` material your task depends on, peek at `WORKING` only for
the part you touch, and do not load `HISTORICAL` text at all unless you need
to avoid repeating a rejected proposal. A document that disagrees with the
code is a finding to report, not a choice to make silently.

## 2. Decide which documents are in scope for this task

| Task touches | Read |
| --- | --- |
| new or changed feature behavior | `PRD.md` |
| visual layout, components, styling, new screens | `UI-DESIGN.md` (or an equivalent recorded-direction file such as `DESIGN.md`) if the project has a UI |
| business rules, calculations, statuses, eligibility | `DOMAIN-RULES.md` |
| schema, migrations, new entities, complex queries | `DATA-MODEL.md` |
| auth, roles, privacy, uploads, personal data | `SECURITY-REQUIREMENTS.md` |
| "done" must be measurable, competition, or contractual | `ACCEPTANCE-CRITERIA.md` |
| conventions only (typo, rename, formatting, config) | `AGENTS.md` only |

A task can legitimately need zero conditional documents. That is normal for
small work.

## 3. Readiness test

For each in-scope document, ask:

- Does it exist? If not, what does its absence actually block?
- Does it decide the question this task raises?
- Is it internally consistent and consistent with the code?
- Is anything marked draft, TODO, or contradicted elsewhere?

Classify every gap you find, then classify each decision the gap represents:

- **Investigative gap** — answerable from code, tests, history, or an
  experiment. Investigate before deciding anything.
- **Technical gap** — structure, wording, test plan, migration notes, file
  layout. You may fill it as a draft.
- **Recommendable gap** — a missing default with several reasonable answers,
  low or medium risk, and an easy or moderately reversible choice. Choose the
  most sensible option, label it `AI RECOMMENDED`, state the assumptions, and
  keep going (`AGENTS.md` section 4.2).
- **Human decision gap** — scope, business rule, threshold, data meaning,
  privacy policy, acceptance bar, security/authorization, financial policy, or
  a destructive migration. Ask before crossing it; you may not fill it.

Sort missing documents three ways so absence alone never blocks work:
**blocking** (carries a `HUMAN REQUIRED` decision), **draftable** (you can
produce it as a labeled recommendation), **irrelevant** (the task does not
touch it).

## 4. Issue the verdict

These definitions mirror `AGENTS.md` section 4.3; if they ever differ,
`AGENTS.md` wins.

- **READY** — no load-bearing `HUMAN REQUIRED` gap: every decision this task
  depends on exists, is `AI INFERRED`, or is `AI RECOMMENDED`. Continue to
  routing (FAST/STANDARD/DEEP) and implement; carry any recommendations with
  the work, labeled `PROPOSED`.
- **DISCOVERY NEEDED** — the gap is resolvable by investigation: code, tests,
  git history, existing documents, or a quick experiment. Investigate first,
  then re-issue the verdict. If only technical detail is left, draft it labeled
  `DRAFT - awaiting human approval`, keep the change reversible, and ask for
  confirmation in parallel. If investigation surfaces a `HUMAN REQUIRED`
  decision, re-issue as `HUMAN REQUIRED`.
- **HUMAN REQUIRED** — at least one human decision gap is load-bearing. Ask it
  as a concrete question with options and a recommendation if you have one, and
  stop at that boundary. Do not implement around it, do not write your guess
  into a document, and do not downgrade the verdict to a recommendation to keep
  moving. Work that does not depend on the open decision and stays reversible
  may continue.

A short prompt with thin context is the normal case for recommendation mode
(`AGENTS.md` section 4.4), not a reason to stop: discover, split the gaps into
blocking versus recommendable, recommend the rest, implement the safe part.

### Empty or idea-only project

An empty directory, or one holding only a one-line idea, is a discovery state —
not an error and not a missing requirement. Verdict `DISCOVERY NEEDED` until
the idea is understood. Then follow the bootstrap flow in `AGENTS.md` section
4.7: recommend a stack and the smallest useful first slice, draft only the
context that project plausibly needs (`context-validation` skill), name the
decisions that stay the human's, and let the human review before scaffolding.

## 5. Report format

Keep it short so discovery stays cheap:

```text
CONTEXT READ: <docs actually read, tagged stable/working>
CONTEXT MISSING: <in-scope docs absent, tagged blocking|draftable|irrelevant>
OBSERVED: <what you actually read or ran: stack, files, commands, each with its result>
UNVERIFIED: <what you could not check, and why>
GATE: READY | DISCOVERY NEEDED | HUMAN REQUIRED
DECISIONS: <n> inferred, <n> recommended, <n> human-required
RECOMMENDATION:
- <decision>: <chosen option>   (only when something was recommended)
Rationale: <one line>   Assumptions: <only what the task needs>
Status: AI RECOMMENDED   Confidence: HIGH | MEDIUM | LOW
OPEN HUMAN DECISIONS: <numbered questions, only when HUMAN REQUIRED>
CONTINUATION: <one line, only when the task is DEEP or spans many steps>
SIZE: FAST | STANDARD | DEEP  (after READY)
```

State plainly that recommendations are `PROPOSED`, not approved. A
recommendation that is never named and never labeled is a silent decision —
that is the failure mode this format exists to prevent.

The same failure mode has an observation twin, and this format now names it:
**a silent observation**. The block gained `OBSERVED` and `UNVERIFIED` because
discovery is the highest-leverage moment to be grounded, and the previous
format had no slot for what was actually read versus inferred. Report the
stack you detected together with the evidence for it; when detection was
ambiguous, say which signal decided it. "Not found" and "not read" are
different findings — say which one happened. A search you did not run produces
no entry, never an optimistic one.

## 6. Capability awareness

If a step depends on a tool, MCP server, or permission this session may not
have, name it once, up front, and classify the cause — unavailable, permission
denied, project restriction, or host/session fault — per `AGENTS.md` section
11. Do not discover it halfway through by failing, and never treat a missing
capability as an unclear requirement.

## 7. Stay light

- Never demand the full document set for a small task.
- Never create every document for a new project "for completeness".
- Never stop at planning when every open gap is recommendable: issue the
  recommendation, work the reversible part, and ask only about `HUMAN REQUIRED`
  decisions.
- Keep the assumption budget small (`AGENTS.md` section 4.4): relevant to the
  task, never a quiet security or data-boundary move, written down when it
  becomes lasting, revisable without an architecture rewrite.
- Reuse an existing project `AGENTS.md` as the convention overlay; do not
  duplicate global workbench rules into it.
- If the project has no context documents at all, a small behavior-preserving
  task can still be FAST; a feature task is not.
