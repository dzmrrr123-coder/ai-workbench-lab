---
name: design-engine
description: Use when planning or reviewing non-trivial UI/UX work — reading design context, reasoning about a screen or interaction before editing, reviewing rendered output, or choosing and placing assets.
---

# Design Engine

The always-loaded rules give you the pipeline: context → UX reasoning →
implement against the existing system → review what rendered. This skill is
the operating detail for each stage. Standards for what good UI looks like
live in `ui-quality`, `anti-slop`, `accessibility`, and `mobile`; load those,
not this skill, for style rules.

## 1. Establish design context

- Look for `UI-DESIGN.md`, `DESIGN.md`, or an equivalent recorded direction.
- If none exists, inspect the established system: tokens (CSS variables,
  theme config, Tailwind config), component inventory, spacing scale,
  radius/typography scale, and two or three real screens.
- Classify: `DESIGN READY`, `DISCOVERABLE`, or `DESIGN DECISION NEEDED`.
- For `DESIGN DECISION NEEDED`, decide by reversibility (`AGENTS.md` section
  4.4): when a reversible draft direction would unblock safe work, propose it
  as one short `AI RECOMMENDED` block — palette, typography, information
  architecture, interaction direction, confidence, assumptions — build against
  it, and mark the permanent visual identity as `HUMAN REQUIRED` for the human
  to confirm before it becomes the project's identity. When the identity
  choice itself cannot be undone cheaply, or the project has already recorded
  a conflicting direction, stop and ask: it is a human decision, never
  something to invent silently.
- A behavior-preserving fix to an existing layout is not a design decision;
  just follow the existing system.

## 2. Reason about the UI/UX before editing

For a new screen or a non-trivial change, answer these first (one line each,
in the plan or the reply):

1. What is the user's task here, and what does "done" look like for them?
2. Information hierarchy: what is primary, secondary, and hidden?
3. States the interaction can produce: default, hover, focus, disabled,
   loading, empty, success, error — which ones must exist here?
4. Error recovery: how does the user fix a mistake without starting over?
5. Responsive intent: what is the narrowest viewport, and what changes at
   each breakpoint?
6. Existing components reused vs genuinely new pieces — name them.

Skip this for copy-only or CSS-bug work. Do not produce a design essay; a
few lines that steer the implementation is enough.

## 3. Implement

- Derive everything from the system you established in step 1: existing
  components first, then tokens, then new patterns only when nothing fits.
- Semantic markup, associated labels, keyboard access, visible focus,
  sufficient contrast, and real content come from `accessibility` and
  `ui-quality`.
- Apply the `anti-slop` pass before you call it done: no repetitive cards,
  no decorative noise, no arbitrary gradients, no placeholder content.

## 4. Review what rendered

Decide what the review must prove, then choose the cheapest evidence:

| Question | Evidence |
| --- | --- |
| Did it compile/build? | project build command |
| Is the layout/alignment/spacing right? | one rendered view at the narrowest target viewport and one desktop |
| Does an interaction/state transition work? | drive that interaction in the browser |
| Is focus/keyboard order correct? | keyboard walk of the changed region |
| Any console or runtime errors? | console output while loading the changed page |
| Pure copy or color-token change with no layout risk | diff read only, plus the project build when tokens/styles are compiled |

The last row is a **narrower** claim, never a weaker check. A diff read
establishes *what changed*; it cannot establish *how it looks*. When you take it,
the contrast, hierarchy, spacing, and overflow dimensions are `UNVERIFIED` and
the handoff says so — "tokens updated, visual outcome not rendered". Do not let
a cheap-evidence decision silently become a visual-quality pass.

Review checklist for a rendered view: hierarchy reads correctly, spacing
rhythm consistent with the rest of the project, no overflow or truncation at
the target viewport, states present (empty/error/loading where applicable),
contrast and focus visible, no placeholder text, and consistency with sibling
screens. Fix what the review catches; re-render after fixing anything
layout-related. A checklist item only counts when you observed it; an item you
read in the source but never rendered is unchecked, not ticked.

## 5. Assets

- Inventory first: what icons, fonts, illustrations, and images does the
  project already ship? Reuse them.
- Prefer built-in icon sets or the project's library over new files; keep
  the format and sizing convention the project uses.
- Never fabricate a brand mark, logo, chart, or statistic. Use real content
  or clearly test-only data.
- For anything new, note the source and license. Images must be appropriately
  licensed or project-supplied.

## 6. Handoff

For DEEP UI work the primary agent may assign a `frontend` specialist the
implementation while keeping readiness classification, UX reasoning, and the
rendered review with the primary agent. Report design-context classification,
which direction was adopted (`ACCEPTED` versus `AI RECOMMENDED`/`PROPOSED`),
components reused, states covered, review evidence, and any
`DESIGN DECISION NEEDED` question that still needs the human.

"States covered" means states **observed in a rendered view**, not states present
in the markup — the whole set (hover, focus, disabled, loading, empty, success,
error) is trivially present in JSX and is the easiest thing to overclaim.
"Review evidence" names the viewport and the interaction you actually drove.
Both fields are claims and are read under `AGENTS.md` section 7.0.

## 7. Design intelligence (identity stays human-owned)

Direction hierarchy, top wins: `EXPLICIT PROJECT DIRECTION` >
`APPROVED UI-DESIGN` > `USER VISUAL TASTE` > `GLOBAL PRINCIPLES` >
`PRODUCT CONVENTIONS` > `QUALITY FILTERS`. A reversible draft may
unblock safe work as `AI RECOMMENDED`; the permanent identity is
`HUMAN REQUIRED`.

Taste profile — per project, human-owned once set, deliberately
restrained until picked: density, surface language, radius/shadow
discipline, typography character, color discipline, interaction
character, motion stance, at most two distinctiveness bets.

Reference intake: `REFERENCE` -> `OBSERVATION` -> `PATTERN` ->
`PRINCIPLE` -> `ADAPTATION`. Never copy. Extract composition,
hierarchy, spacing, typography, component language, density,
interaction character, then adapt to the project's own identity.

Distinctiveness check, internal, before calling UI done: fail
signals are generic card grids, over-cardization, default type
scale, uniform spacing, meaningless radius/shadow, weak focal
point or CTA hierarchy, badge spam, gratuitous gradients or glass,
decorative noise. Fix from the taste profile, not random quirk.

## 8. Canonical Workbench design source

The Workbench's own visual and interaction direction is recorded in
this skill's directory, not invented per task. Read the relevant
companion before designing or reviewing Workbench-owned surfaces
(the decision surface, diagnostics, repair display, lifecycle,
release surfaces):

- `DESIGN.md` — canonical tokens plus rationale: visual intent,
  colors, typography, layout, elevation, shapes, components,
  interaction, responsive, accessibility, motion, negative
  constraints, agent guidance. Identity: a calm technical
  instrument, dark-first, one accent per view, one signature
  element (the status rail).
- `SOUL.md` — voice, character, user adaptation, recommendation and
  question-budget behavior. It carries no permission, execution,
  tool, safety, or routing policy; `AGENTS.md` stays authoritative.
- `VISUAL-QA.md` — the modernity test, per-surface checklist, the
  anti-slop pass with its mandatory replacement question, and the
  evidence each change type requires. Source inspection alone does
  not clear a meaningful visual change.
- `DESIGN-SYNTHESIS.md` — the reference study
  (`REFERENCE -> OBSERVATION -> PRINCIPLE -> ADOPT / NOT ADOPT ->
  ADAPTATION`) and why this direction was chosen. Read it when a
  direction needs justification, not on every task.

Governance: project context wins over this source. It guides the
Workbench's own surfaces and supplies the method for generated
projects; never force the Workbench identity onto a user's
application. When a project needs its own direction, write a
`DESIGN.md` there as durable design memory.
