---
name: context-validation
description: Use when validating, reviewing, drafting, or bootstrapping project context documents — PRD.md, UI-DESIGN.md, DOMAIN-RULES.md, DATA-MODEL.md, SECURITY-REQUIREMENTS.md, ACCEPTANCE-CRITERIA.md — including for an empty or idea-only new project, what an AI may draft versus what a human must decide, precedence between sources, and the project-memory write policy.
---

# Context Document Validation and Drafting

These documents are the record of human decisions. Your job is to check that
they exist when needed, are usable, and do not contain AI-invented product
rules — and, when asked, to draft technical content for a human to approve.

## Status of each document

| Document | Status | Minimum useful content |
| --- | --- | --- |
| `PRD.md` | Required for product/feature work | problem, users, goals, non-goals, in-scope/out-of-scope features, open questions |
| `UI-DESIGN.md` | Required only if the project has a UI | design direction, palette/type tokens, layout principles, key screen states, component conventions |
| `DOMAIN-RULES.md` | Conditional: significant business rules | rules stated as inputs → outcomes, thresholds, statuses, exceptions, terminology |
| `DATA-MODEL.md` | Conditional: complex or changing data model | entities, fields, relationships, ownership, retention/deletion, invariants, migration notes |
| `SECURITY-REQUIREMENTS.md` | Conditional: auth/privacy/sensitive data | roles, access rules, sensitive data inventory, session/upload rules, threat assumptions |
| `ACCEPTANCE-CRITERIA.md` | Conditional: important or highly measurable work | numbered, testable criteria with observable outcomes |

"Conditional" means it is needed **when the project actually has that concern**
and the current task touches it. Absence is only a defect when the project
needs the document.

## Validation checklist

1. **Existence** — is an in-scope document present?
2. **Decision quality** — does it state decisions, or only vague aspirations?
   "Fast and modern" is not a decision; "mobile-first, max content width 1120px,
   neutral palette with one accent" is.
3. **Human ownership** — are product scope, business rules, thresholds,
   design direction, data meaning, privacy policy, and acceptance bars written
   as human decisions rather than unmarked AI guesses?
4. **Traceability** — can a feature or test be traced to a line in one of
   these documents?
5. **Consistency** — does the document agree with the code, the other
   documents, and the conversation?
6. **Freshness** — does it still describe the current behavior, or has the
   code moved on?
7. **Marking** — is anything draft, TODO, or unresolved still open?

Report findings as file + section + what is missing. Do not silently rewrite a
human's document.

## What you may draft

You may draft:

- technical structure: file layout, API shapes, data flow, error handling,
  test plans, migration and rollback notes;
- restating a decision the human already made, in clearer form;
- options with trade-offs and a recommendation, clearly labeled as proposals;
- a reversible default choice for a gap the human has not decided — stack,
  storage, roles, naming, layout pattern — labeled `AI RECOMMENDED` with its
  assumptions (`AGENTS.md` section 4.2);
- missing sections built only from code, existing documents, and conversation
  decisions.

Always label unapproved content:

```markdown
> DRAFT - awaiting human approval. Not an approved requirement until confirmed.
```

You may not draft: product scope, business rules or thresholds, the permanent
visual identity of a project that needs one, entity/retention/deletion
decisions, privacy policy, security or authorization policy, financial policy,
or acceptance bar. Those are `HUMAN REQUIRED`: stop and ask. A reversible draft
of design direction is allowed only when it stays a draft and the identity
choice is still marked as the human's.

## Draft workflow

1. Confirm the gap is technical, not a human decision.
2. Draft only the affected section; do not restructure the whole document.
3. Mark it `DRAFT - awaiting human approval`.
4. Continue with reversible work while asking for confirmation.
5. After approval, remove the draft marker and record the decision so the next
   session inherits it.

## Bootstrap drafting (empty or idea-only project)

Use this when a project has no context documents yet, or only a one-line idea.
An empty directory is a discovery state, not a missing requirement. The flow
(`AGENTS.md` section 4.7) is:

```text
IDEA → DISCOVERY → AI RECOMMENDATION → DRAFT CONTEXT → HUMAN REVIEW
     → FINAL CONTEXT → ARCHITECTURE / DATA MODEL → SCAFFOLD → IMPLEMENTATION
```

What the AI may do, in order:

1. **Discover** — read what exists (README, config, code, git history) and say
   what the idea implies about users, constraints, and stack. Do not invent
   scope to fill the silence.
2. **Recommend** — one compact block (`AGENTS.md` section 4.4) covering the
   stack, the smallest useful first slice, and the assumptions. Then keep
   going on the reversible part instead of running an interview.
3. **Draft context** — only what the project plausibly needs. A small project
   often needs just `PRD.md` + `AGENTS.md`; add `UI-DESIGN.md`,
   `DOMAIN-RULES.md`, `DATA-MODEL.md`, `SECURITY-REQUIREMENTS.md`, or
   `ACCEPTANCE-CRITERIA.md` only when the idea or the code actually implies that
   concern. Every drafted decision is `PROPOSED` and carries the draft marker.
4. **Name the human's decisions** — list what stays the human's (scope,
   business rules, security/privacy policy, visual identity, data meaning,
   acceptance bar) so the review is short and specific.
5. **Hand over for review** — stop at the boundary, ask the human to confirm or
   amend the drafts, and only then scaffold or implement.

Rules for bootstrap drafts:

- Never draft product scope, business rules, thresholds, security or privacy
  policy, retention, authorization, financial policy, acceptance bar, or the
  permanent visual identity. Those stay `HUMAN REQUIRED` even in a greenfield
  project — the absence of a project makes them *more* human-owned, not less.
- Do not scaffold structure that presumes an undecided decision. A reversible
  skeleton is fine; a data model that assumes an unapproved entity lifecycle is
  not.
- A project that needs no document is a legitimate outcome. Do not produce the
  full six-document set for completeness.
- If the human never reviews, the drafts stay `PROPOSED` forever — that is the
  correct state, not a failure to keep fixing.

## Anti-bureaucracy rules

- Do not create a document set for its own sake.
- Do not split one decision across several documents.
- Prefer one paragraph of decisions over ten paragraphs of process.
- Small projects may keep everything in `PRD.md` plus `AGENTS.md`.
- Never block a mechanical task on missing context documents.

## Precedence between sources

When sources disagree, the order is: the human's explicit instruction in the
current conversation → the project's human decisions (these documents and
`AGENTS.md`) → the global workbench rules → the code and tests → general
convention.

- A document contradicting the code is a **finding**: report file + section +
  the code it contradicts, and ask which one is stale. Do not silently update
  either side.
- Two documents contradicting each other, or the conversation contradicting a
  document, are human decisions: present both readings and ask.
- Never make a global rule "win" over an explicit project or human decision.

## Project-memory write policy

Decisions you learn in conversation are memory only once they are written
down. Apply this when you record or update a decision:

- **`PROPOSED`** — content you drafted or the human stated but has not yet
  approved in the document. Every `AI RECOMMENDED` choice starts here. Mark it
  visibly: `> DRAFT - awaiting human approval`.
- **`ACCEPTED`** — approved by the human, in conversation or by editing the
  document. This is what later sessions treat as authoritative. Code that
  happens to match a proposal is **not** approval: keep it `PROPOSED
  (adopted in code)` until the human confirms it.
- **`SUPERSEDED`** — a newer decision replaces it. Keep the old text visible
  with a pointer to what replaced it; do not erase history.
- **`REJECTED`** — proposed and refused. Keep it recorded so it is not
  silently re-proposed in the next session.

Recommendation lifecycle: `AI RECOMMENDED` → written as `PROPOSED` →
`ACCEPTED` on explicit human confirmation, `REJECTED` when the human refuses,
`SUPERSEDED` when a later choice replaces it. A recommendation that was never
written down is not memory, and one that was never confirmed is never
`ACCEPTED`.

Write rules:

- Record decisions where the next session will look: the affected document,
  in the section that owns that topic — never only in chat.
- One decision, one home. Cross-reference instead of copying text between
  documents.
- Never rewrite or delete human-authored content to record a decision; edit
  additively or ask first.
- Never record a recommendation as if the human had approved it, and never
  drop a `REJECTED` proposal so it quietly returns next session.
- When you promote a `PROPOSED` item to `ACCEPTED`, remove the draft marker in
  the same edit.

## Memory types and drift

Type every memory with source, scope, confidence, freshness, status:
`FACT` (repo: code, config, schema) | `DECISION` (choice + owner +
reversibility + impact; record ID, context, source, status, owner,
confidence H/M/L, impact L/M/H/C, reversibility, scope, history) |
`CONVENTION` | `PATTERN` (with recurrence evidence) | `LESSON`
(result + evidence + what changes) | `RISK` (blast radius + trigger) |
`OPEN QUESTION` (owner + boundary) | `VERIFICATION EVIDENCE` (check +
result + observed + no_evidence/fresh/reusable/stale/invalid + scope). Never store a bare
assumption: `OPEN QUESTION` or `PROPOSED`-with-confidence only.

Two distinctions this vocabulary previously blurred, both now explicit:

- **`FACT` means "recorded from the repository"**, which is a *read*. It does
  not mean "true at runtime". A `FACT` about code is `OBSERVED` as to content
  and `INFERRED` as to behavior, and a memory entry that needs the second part
  says so.
- **`STABLE` means accepted, not verified.** An accepted decision whose code has
  since changed is the most authoritative-looking object in the store and the
  easiest to trust by accident. Accepted is a human fact; current is an
  evidence question, and only a check answers the second.
- A memory record that reports a check also records **how it was verified** —
  the command or inspection, not merely the word "verified".
`PROPOSED` stays `PROPOSED` until human-confirmed; never resurrect
`REJECTED` without a new written reason; supersede, never erase.

Cheap active checks: context rot (memory older than its code — compare the
recorded date against the surface it describes, and on a mismatch either
re-check or downgrade it to `UNVERIFIED`; "cheap" means the cheapest sufficient
check, not "the file still exists"),
repeats (merge), stale HIGH-confidence assumptions (re-grade),
contradictory human sources (the HUMAN decides), doc conflicts
(`FACT CONFLICT` / `DECISION CONFLICT` / `DOCUMENT DRIFT` /
`IMPLEMENTATION DRIFT` — report, never silently pick a side),
missing source of truth (name the owning section-4.1 document).
Read `STABLE` first, `WORKING` second, `HISTORICAL` never as current.
`GLOBAL` owns capability, principles, reusable patterns, routing,
safety; `PROJECT` owns business rules, architecture, local decisions,
schema, UI direction. A project fact becomes a promotion candidate at
most — never silent global truth.
