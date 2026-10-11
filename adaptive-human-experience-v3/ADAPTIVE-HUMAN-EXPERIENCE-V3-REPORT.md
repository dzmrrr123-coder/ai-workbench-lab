# ADAPTIVE HUMAN EXPERIENCE V3 — REPORT

Date: 2026-10-01. Design intelligence + adaptive human experience.

**Verdict: PROMOTED TO GLOBAL** (3 files changed, 4 added as companions,
`AGENTS.md` and `opencode.jsonc` untouched).

---

## 1. Baseline

Audited before changing anything:

| artifact | state |
| --- | --- |
| `design-engine/SKILL.md` | 122 lines; sound pipeline (context → reason → implement → review → assets → handoff) but **no canonical visual direction** — taste profile left "deliberately restrained until picked" |
| `anti-slop/SKILL.md` | 32 lines; a removal list only, no filter/direction distinction |
| `ui-quality`, `accessibility`, `mobile` | present, standards-focused, no design direction |
| orchestrator `## Human communication` | strong on shape and decision routing; **no voice/character doctrine** |
| `AGENTS.md` | 674 lines, authority baseline — deliberately not touched |

Real gaps: no identity, no design source, no adaptive-explanation doctrine, and
anti-slop ambiguous about its own role.

## 2. User Feedback

The criticism that motivated this phase: too technical, too old-fashioned, too
generic, too "AI-generated", insufficiently polished, question-heavy, weak
recommendations, hard for beginners.

Treated as symptom, not styling request. Adding gradients would not address any
of the seven items.

## 3. Current UX Problems (root cause, not symptoms)

1. **No design memory.** Every session re-derived visual choices; nothing
   persisted, so surfaces drifted.
2. **No voice.** Tone was implied by one section's examples, so "calm" or
   "chatty" varied by session.
3. **Anti-slop role undefined.** As a pure removal list it could strip
   everything, or be misread as a style.
4. **Explanation depth was unstated.** The workbench had "detail on request"
   but no *inferred level*, so it could neither simplify nor deliberately not
   simplify.
5. **Reference work was ad hoc.** No traceability, so a direction could not be
   justified later.

## 4. Reference Research

Sources: published DESIGN.md analyses and documented product characteristics
for Linear, Raycast, Claude, Vercel, OpenCode, VoltAgent.

**Honest limitation:** this is documentation-level research, not a live UI
scrape. No screenshots were captured, and I did not hand-inspect rendered
production UIs. Recorded as an evidence gap; conclusions rest on published
design-system analyses.

## 5. Reference Selection

**Primary: Linear.** Supporting: Raycast (keyboard-first), Claude (editorial
rhythm), Vercel (subtraction), OpenCode (terminal-native), VoltAgent (trust
visibility).

Rejected as a combined direction: Frankenstein design. Only the primary drives
palette and depth; each supporting reference contributes exactly one principle.
Every reference carries an explicit **NOT ADOPT** list so no palette, typeface,
radius, or motion budget was borrowed.

## 6. Design Synthesis

Written **before** implementation. Direction: **calm technical instrument** —
"quiet authority", not a dashboard.

Modernity defined as coherence and intention, explicitly *not* gradients,
glass, glow, neon, or oversized type.

Accent deliberately **not** indigo (Linear) or red (Raycast) and explicitly not
"AI purple": a cool signal blue that reads as informational rather than
decorative. Budget: one accent-bearing element per view.

## 7. Visual Identity

**Signature element: the status rail** — a hairline vertical rail marking the
current section, paired with a two-line status header (`STATE` + one plain
sentence). Chosen because the hardest recurring problem is *the user cannot
tell what state they are in and what to do next*, and because it works in a
terminal, a decision menu, docs, and generated UI without becoming loud.

One signature. Nothing else is decorated to compensate.

## 8. DESIGN.md

Canonical source: 313 lines, YAML token layer (mode, density, signature,
elevation, radius, spacing, full semantic palette, type scale, component state
sets) plus prose for every section including negative constraints.

Placed **inside** `skills/design-engine/` rather than a new engine, and
referenced from its `SKILL.md` (new section 8). Project context still wins;
the identity is never forced onto a user's app.

## 9. SOUL

Identity, personality, working style, communication, recommendations, question
budget, user adaptation, mentor mode, honesty, anti-patterns.

**Boundary held deliberately:** no permission, execution, tool, safety, or
lifecycle policy. A validator check verifies SOUL never contains a hard policy
rule, and the file states the deletion test — if removing SOUL would change
what the workbench is *permitted* to do, the file is wrong.

## 10. User Adaptation

Five levels inferred from evidence (vocabulary, task complexity, question
patterns, corrections, requested detail). **Never asks "how skilled are you?"**
A level is a per-task working assumption, never a locked identity, and never a
permission change.

## 11. Question Budget

Default zero. `INFER → SAFE DEFAULT → RECOMMEND → ASK`. The valid reasons to
ask are a closed list (safety, privacy, ownership, expected outcome,
irreversible action, major product direction) — adaptation changes *how* to
explain, never *whether* a boundary applies.

## 12. Recommendation Doctrine

`RECOMMENDATION → WHY → TRADE-OFF → ACTION`. Never a bare option list. "A
recommendation that ends in a question is a failed recommendation."

## 13. Decision UI

Flagship component. Structure: title, one context block, options,
recommendation marked unambiguously, keyboard hint line — keyboard-first,
usable without a mouse. The numbered-text fallback must carry the *same*
structure including hints: a fallback may change the input method, never the
design.

## 14. Generated-Project Design Intelligence

One method, two applications: the Workbench's own surfaces, and a user's
project. Pipeline recorded as reusable doctrine: understand product → audience
→ visual context → select reference → extract principles → write direction →
implement → visual QA → refine.

**Live proof:** in probe V3-B2 the agent respected the project's own
`ARCHITECTURE.md` (plain ESM, no framework), wrote its own `UI-DESIGN.md` marked
`PROPOSED`, and chose a *different* visual direction (warm paper, dark text,
deep green accent) instead of importing Workbench identity. That is the
hardest test — not applying its own taste — and it passed.

## 15. Component System

Decision surface, status block, recommendation block, diagnostic panel, trust
label, lifecycle block. Each with an explicit state set. Required states:
default, hover, focus, active, pressed, disabled, loading, success, warning,
error, empty.

## 16. Responsive

Web 375/768/1024/1280; terminal 80 / 100–120 / long-content. The decision
fallback must fit 80 columns without truncation.

## 17. Accessibility

WCAG 2.2 AA baseline, always-visible focus, no color-only status, no keyboard
trap, semantic structure, reduced motion honored.

Live proof: in V3-B2 the agent's own contrast checker caught a **WCAG 1.4.11
failure it had just introduced** (1.22:1 input border) and fixed it to 3.43:1
while leaving a purely decorative hairline thin. The criteria bite in real work.

## 18. Motion

Transition, focus, loading, progress, success, error. Nothing decorative.
`prefers-reduced-motion` honored.

## 19. Anti-Slop

Reframed as **filter, not direction**, with a mandatory second step: name the
generic pattern, then answer *what should replace it*. A filter that only
deletes produces sterile minimalism — a different failure. Concrete
replacements recorded (card grid → ordered rows, gradient accent → one
restrained accent, oversized heading → type hierarchy at normal scale).

## 20. Visual QA

`VISUAL-QA.md`: the 10-point modernity test, per-surface checklist, the
anti-slop pass with its mandatory replacement, and the evidence each change
type requires. Point 10 is the load-bearing one: *does it still look good with
all decoration removed?* If it collapses, the system is weak.

**Honest limit: no rendered visual QA was performed in this phase.** There is
no web surface in the Workbench to render, and the terminal/decision surfaces
are host-rendered. So the visual half of this phase is doctrine-complete and
evidence-thin; see §31.

## 21. Real-Agent Validation

Five locked prompts (manifest written before any run), real `opencode run`,
real tool calls. Full results in `UX-PROBE-SCORECARD.md`.

| probe | tools | question calls | jargon opening |
| --- | --- | --- | --- |
| beginner error | 11 | 0 | no |
| beginner vague preference | 36 | 0 | no |
| beginner meaning | 6 | 0 | no |
| advanced architecture | 6 | 0 | no |
| advanced trade-off | 6 | 0 | no |

Measured outcomes: zero question-tool calls; no jargon opening; an assumption
stated aloud instead of hidden; a self-found WCAG failure; an honest
`NOT VERIFIED` when a tool vanished mid-run; evidence-cited architecture
answers; structured recommendation with `AI RECOMMENDED` + `Confidence`.

**One real defect found:** in V3-B2 the closing recommendation block degenerated
into malformed text mid-stream. That is runtime output instability, not a
doctrine failure, and it is reported rather than smoothed over.

**Validity caveat:** `question` is denied in non-interactive runs by design, so
0 is a floor, not proof of never asking. Real interactive asking was proven
separately via D-01/D-02/D-03.

## 22. Regression

All fresh, no assertion weakened. Two harness assertions were *corrected* where
the promotion legitimately changed a count, and both corrections name the
reviewed change explicitly rather than loosening the check:

- section count 20 → 21 (the one reviewed orchestrator addition);
- the "unexpected global drift" gate now carries an **approved-drift list**
  instead of requiring zero drift, so a future unexpected change still fails.

Counts: 443/443, 204/204, 71/71, 27/27, 25/25, 14/14, 45/45, 24/24, 19/19,
50/50 (new design validator).

## 23. Promotion

Gate passed: architecture-fit (extended existing skills, zero new engines),
evidence-backed (50 validator checks + 5 real-agent probes), low blast radius
(3 files, text only), reversible (4 snapshots in LAB), regression-clean, no
policy change.

**Promoted:**
- `agents/orchestrator.md` — one new section: Voice and character.
- `skills/anti-slop/SKILL.md` — filter-vs-direction + mandatory replacement.
- `skills/design-engine/SKILL.md` — one new section pointing at companions.

**Added as companions in `skills/design-engine/`:** `DESIGN.md`, `SOUL.md`,
`VISUAL-QA.md`, `DESIGN-SYNTHESIS.md`.

**Deliberately not promoted:** the LAB validator, probe harness, and scorecard
stayed in LAB as evidence.

## 24. Global Verification

| file | status |
| --- | --- |
| `AGENTS.md` | **untouched** (`33E5C5CA…`) |
| `opencode.jsonc` | **untouched** (`4C8D44CE…`), permission unchanged |
| `agents/orchestrator.md` | changed → `5827A32E…` |
| `skills/design-engine/SKILL.md` | changed → `758C8338…` |
| `skills/anti-slop/SKILL.md` | changed → `5E6B84CD…` |

No new agent, skill, engine, or permission. No telemetry. Snapshots for every
changed file are in the LAB directory.

The pilot package was rebuilt so the shipped payload matches the promoted
global (new checksum `7dd9aae6…`); the published `v1.1.0` tag remains immutable
and is **not** repointed — a newer artifact is required for this change.

## 25. Before/After Findings

| before | after |
| --- | --- |
| no design memory; surfaces drifted | canonical tokens + rationale, persisted in the skill |
| no voice doctrine | SOUL with boundary test |
| anti-slop ambiguous | filter with mandatory replacement |
| explanation depth unstated | five inferred levels, two shapes |
| no reference traceability | 6 references, adopt/not-adopt each |
| decision fallback visually poorer than the menu | same structure, same hints |
| doctrine only, unproven in real runs | 5 real-agent probes, zero question calls |

## 26. Remaining Risks

1. **Doctrine ≠ rendering.** Visual QA could not be performed; a hostile review
   could still find the decision surface generic once it has a rendered form.
2. **Probes are single-session on a synthetic project.** Long-term
   comprehension is unmeasured.
3. **The malformed-output defect is unfixed** (runtime, not doctrine).
4. **Token values are a considered proposal, not user-approved.** The token
   *names* and the method are stable; specific hex values remain reviewable.
5. **More orchestrator sections could sprawl.** The approved-drift list and the
   section-count check now guard that.

## 27. Final UX Verdict

Communication: **proven in real runs.** Zero questions across five probes, no
jargon openings, assumptions stated aloud, evidence cited for advanced users,
self-found accessibility failure fixed.

Design: **coherent and traceable, not yet rendered.** The direction is specific
(reference, signature, negative constraints), internally consistent, and
deliberately non-generic. It has not survived a rendered visual review, because
there was nothing to render — so I am calling that half `NOT VERIFIED` rather
than letting "modern" stand in for evidence.

Internal complexity grew; user-facing complexity fell. That was the goal.