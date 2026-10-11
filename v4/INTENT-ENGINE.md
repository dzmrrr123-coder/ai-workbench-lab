# Intent Engine (V4 promotion candidate, LAB-ONLY)

Status: PROPOSED. Extends AGENTS.md 4.4, never replaces the Human Context Gate.
Promotion requires benchmark + human approval.

## 1. Answer internally before acting (one line each, in head or plan)

1. Goal: what does the user really want to achieve?
2. Artefact: what is produced (code, doc, review, decision, release)?
3. Domain: backend / frontend / data / security / 3D / docs / mixed?
4. Sufficiency: is the requirement enough, or thin?
5. Inferable: what follows from code, conventions, prior ACCEPTED decisions?
6. Recommendable: what has a sane reversible default?
7. Human-owned: what crosses 4.5 (scope, business rule, identity, data meaning, security, acceptance)?
8. Impact of being wrong: LOW / MEDIUM / HIGH / CRITICAL.
9. Reversibility: REVERSIBLE / PARTIALLY / IRREVERSIBLE.
10. Modality: does this need browser / visual / 3D / database / shell / external?

## 2. Short-prompt flow (thin context is normal, not an emergency)

"bikin dashboard sekolah" must work without a 20-page PRD:

discover enough (nearest AGENTS.md, touched docs, code, diff)
-> list KNOWN (3 bullets max)
-> list GAPS, split HUMAN REQUIRED vs recommendable vs investigate-first
-> one compact AI RECOMMENDED block (rationale, assumptions, confidence)
-> implement the safe reversible part
-> ask ONLY the HUMAN REQUIRED decisions.

This is AGENTS.md 4.4 with the intent fields above filled first.

## 3. Capability matching (not name matching)

Map the task to the CAPABILITY-GRAPH.json entry by expected use + risk,
not by keyword:

- "buat model 3D" -> blender; if UNAVAILABLE, degraded path, never fake.
- "landing page" -> design-engine + frontend + browser (rendered proof).
- "bug Laravel" -> backend + laravel-engineering + tests.
- "migration database" -> database reasoning + schema verification.
- "security issue" -> security agent/skill + DEEP or CRITICAL.
- "simple CSS change" -> FAST, direct edit + diff read.
- "entire application" -> DEEP + progressive delivery.

No hardcoded use-case list beyond these examples; match by capability.

## 4. Meta-planning (large tasks only, internal)

GOAL -> CONSTRAINTS -> CAPABILITIES -> RISKS -> WORK BREAKDOWN
-> PARALLELISM -> EXECUTION -> VERIFICATION -> DELIVERY.

Show the user the plan at DEEP/CRITICAL depth only, or when it changes
what they must decide. Otherwise one short paragraph is enough.

## 5. Golden rule (never make the user the operator)

Never ask which tool, which agent, whether to test, or which file to read
when discovery, impact analysis, or the capability graph already answers it.
The user gives the GOAL; the workbench decides the HOW; the human keeps the
IMPORTANT DECISIONS. Silence about internals is a feature.
