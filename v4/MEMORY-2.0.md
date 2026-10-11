# Memory 2.0 + Context Intelligence (V4 promotion candidate, LAB-ONLY)

Status: PROPOSED. Extends AGENTS.md section 3 memory + section 5 continuity.
Project docs stay the durable memory; this file defines the TYPES.

## 1. Memory types (every entry carries source, scope, confidence, freshness, status)

- FACT: what the system does today (code, config, schema). Source: repo.
- DECISION: a choice with owner + reversibility + impact (see format below).
- CONVENTION: a standing local rule (naming, layering, tokens).
- PATTERN: a recurring solution with evidence of where it recurred.
- LESSON: an outcome turned into guidance (result + evidence + what changes).
- RISK: a known hazard with blast radius and trigger.
- OPEN QUESTION: an undecided item with owner and due boundary.
- VERIFICATION EVIDENCE: check + result + fresh/reused/stale/invalid + scope.

Never store a bare assumption as memory. An assumption becomes memory only
as OPEN QUESTION or PROPOSED decision with confidence marked.

## 2. Decision record (extends ACCEPTED/PROPOSED/REJECTED/SUPERSEDED)

ID | context | source (human instruction / doc / conversation) | status |
owner | confidence (H/M/L) | impact (L/M/H/C) | reversibility |
affected scope | history (accepted/rejected/superseded links).

Rules: PROPOSED stays PROPOSED until a human confirms it, even when code
already matches it. Never resurrect a REJECTED decision without a new
reason written down. Supersede, never erase.

## 3. Context intelligence (active checks, each cheap)

- context rot: memory older than the code it describes.
- repeated information: same fact stored twice -> merge.
- stale assumption: confidence HIGH on evidence that moved -> re-grade.
- contradictory instructions: two human sources disagree -> HUMAN decides.
- conflicting project docs: classify FACT CONFLICT (sources disagree on
  what is) / DECISION CONFLICT (humans disagree on what should be) /
  DOCUMENT DRIFT (doc lags code) / IMPLEMENTATION DRIFT (code lags doc).
  Report the mismatch; never silently pick a side.
- missing source of truth: name which 4.1 document should own it.
- unfinished task / previous / rejected / superseded decision: surface,
  do not re-litigate silently.

## 4. Reading discipline

Read STABLE decisions first, WORKING material for this change second,
HISTORICAL (superseded) text never as current. Never re-run discovery whose
evidence is still fresh. When context grows: compress, keep key decisions,
active constraints, current state, and the continuation point, then continue.

## 5. Continuation (fixed form, unchanged from AGENTS.md 5)

CONTINUATION / DONE / REMAINING / IN FLIGHT / NEXT, kept in project
memory, updated on material change only. FAST and small STANDARD need none.

## 6. Global vs project separation

GLOBAL owns capability, principles, reusable patterns, routing, safety,
tools, health, learning. PROJECT owns business rules, architecture, local
decisions, schema, UI direction, local constraints. Project knowledge
becomes a PROMOTION CANDIDATE at most; a project-specific fact never
silently becomes global truth.
