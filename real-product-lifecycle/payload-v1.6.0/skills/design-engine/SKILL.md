---
name: design-engine
description: Use when planning or reviewing non-trivial UI/UX work â€” reading design context, reasoning about a screen or interaction before editing, reviewing rendered output, or choosing and placing assets.
---

# Design Engine

The always-loaded rules give you the pipeline: context â†’ UX reasoning â†’
implement against the existing system â†’ review what rendered. This skill is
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
  as one short `AI RECOMMENDED` block â€” palette, typography, information
  architecture, interaction direction, confidence, assumptions â€” build against
  it, and mark the permanent visual identity as `HUMAN REQUIRED` for the human
  to confirm before it becomes the project's identity. When the identity
  choice itself cannot be undone cheaply, or the project has already recorded
  a conflicting direction, stop and ask: it is a human decision, never
  something to invent silently.
- A behavior-preserving fix to an existing layout is not a design decision;
  just follow the existing system.

## 2. Reason about the UI/UX before editing

### 2a. If there is no design system to match, write the direction FIRST

`DESIGN DECISION NEEDED` on a **new or unstyled surface** means one thing before
any markup is written: produce `DESIGN-DIRECTION.md` using the commitments below.

This is not a nicety. Asked bare â€” *"buatkan aplikasi track belajar"* â€” twenty
people produced the same generic result: template layout, badge spam,
oversized hero, no signature. The shared cause was that nothing ever asked for a
decision while a decision was still cheap. `anti-slop` cannot fix that; it can
only reject output, and a model told only what to avoid resolves the gap with
the mean of its training data.

Ordering is the point: **direction, then markup.** Not direction afterwards, as
a rationalisation of code that already exists.

Do not ask the user to pick a style. The choice is technical and reversible; the
human reviews the first screen, not a questionnaire.

If the project already has a coherent system, match it and report
`DISCOVERABLE` instead â€” overwriting a working system to apply a document is the
failure the document exists to prevent.

### Direction before pixels — the concrete content

**Trigger: before writing any markup, CSS or component for a NEW or unstyled
surface** — "build/make a … app|site|dashboard|page", greenfield UI, or anything
with no existing design system to match.

#### Why this exists

Anti-slop is a **filter**. It can say "not a card grid" and cannot say "this
instead". A model told only what to avoid resolves the gap by producing the mean
of its training data â€” which is exactly the purple gradient, the glassmorphic
card, the oversized hero. Rejecting slop does not produce good design; it only
removes the obvious.

Observed at scale: 20 people asked the same bare prompt, and all 20 shipped the
same generic result. The shared cause was not missing taste â€” it was that
nothing ever asked for a decision before the pixels existed.

**So: the direction is decided first, in writing, with numbers.**

#### When this fires

| Situation | Action |
| --- | --- |
| No existing design system to match, new surface | **Run this.** Produce the direction. |
| Project already has a real, coherent design system | Match it. Report `DISCOVERABLE` and stop. |
| Minor change to an existing surface | Not this. Use `ui-quality` / `accessibility` / `mobile`. |
| A reference was supplied and analysed | Not this. Reference fidelity already covers it. |

Bootstrap case ("build me X with nothing given"): **run this, do not ask the
user for a style.** The choice is technical and reversible; the human reviews
the first screen, not a questionnaire.

#### The seven required commitments

Write these to `DESIGN-DIRECTION.md` before implementation. Seven items, no
essay. If an item cannot be filled with a concrete value, that is the finding.

### 1. Task shape

Classify the primary job. It determines archetype, density and type scale, and
it is the one thing that cannot be decided by taste.

| shape | the user is doing | density | typical archetype |
| --- | --- | --- | --- |
| `list-at-volume` | scanning many comparable items | dense | grouped rows, single column |
| `record-at-entry` | capturing fast, reviewing later | airy at entry, dense in review | one focused form, review list |
| `monitor-over-time` | watching something change | medium | chart-led with table fallback |
| `compare-side-by-side` | weighing two or more options | medium | aligned columns, shared baseline |
| `single-focus` | doing one thing repeatedly | medium | one dominant surface, no nav sprawl |
| `browse-hierarchy` | finding one thing in a large set | dense | filter rail + result list |

### 2. Layout skeleton

Name the archetype in one line and state what is *not* on screen. A skeleton is
a list of regions in order. "Nav, hero, 3-up feature grid, pricing, footer" is a
template, not a skeleton â€” reject it.

### 3. Concrete scales

Numbers, not adjectives. Copy these ranges; they are documented conventions,
**not** a live scrape of any product, and are a starting point the direction may
override with a reason.

**Type** â€” base 15â€“16px desktop / 16px mobile. Ratio 1.2 (dense) to 1.333
(airy). Real scale: `12 Â· 14 Â· 16 Â· 20 Â· 25 Â· 33 Â· 44`. Weights 400 / 500 / 600.
**Never** a display size above 44px in a product UI.

**Spacing** â€” 4px base. Scale `4 Â· 8 Â· 12 Â· 16 Â· 24 Â· 32 Â· 48 Â· 64`. Two
adjacent sizes max, or the rhythm breaks.

**Radius** â€” `0` (sharp/technical) Â· `2â€“4` (dense/serious) Â· `6â€“8` (friendly)
Â· `999` (only for a real pill control). Pick one value family and hold it.

**Line length** â€” 60â€“75ch for prose, unlimited for tables.

**Density** â€” dense: 32â€“36px row height. medium: 40â€“44px. airy: 48px+.

### 4. Palette by role, not by hex

Name the **roles** first: canvas, surface, hairline, text-primary,
text-secondary, accent-single, plus honest state colours
(success / warning / danger / info). Then give each a value and its contrast
intent. Rules that matter more than the values:

- **One accent, one purpose.** A second accent is a bug unless it encodes state.
- Achromatic-first: the neutral ladder does the work, colour is punctuation.
- Status is never colour alone â€” pair with text or shape.
- Verify the composited pair against WCAG 2.2 AA (4.5:1 under 24px, 3:1 at or
  above). Compositing is where contrast actually fails.

### 5. The signature anchor â€” mandatory, and it is the whole point

> **Name the one thing this app does that a generic dashboard cannot.**

This is where innovation comes from. It cannot come from a style, because a
style is shared and therefore generic. It comes from noticing something about
*this* task that a template has no slot for.

State it as a concrete visual commitment, then make it the dominant element:

- *study tracker*: "**streak continuity** â€” the run of days is drawn as one
  unbroken horizontal thread that is visibly broken the moment a day is missed;
  the counter is a shape, not a number in a card."
- *support queue*: "**age of the oldest untouched item** is the largest
  element on the page; everything else is smaller than it."
- *invoice tracker*: "**what is owed, by whom, by when** is one scannable
  sentence per row, not four columns."

Rules:
- It must be **specific to this product**. If it would fit ten other apps, it is
  a template, not an anchor.
- It must be **implementable in the first screen**. Not a roadmap item.
- It must survive the filter: `anti-slop` then runs *against* this direction.
  If the anchor needs a card grid to work, the anchor is wrong.

### 6. Explicit not-ours

List three things this surface must **not** look like, chosen because they are
the tempting defaults for *this* task. Examples for a study tracker: not a
calendar grid of coloured squares, not a ring of coloured arcs, not a
duolingo-style mascot.

### 7. Density mode per region

State which regions are dense and which are airy, and why. Explanation and
onboarding get air. Tables, logs and settings get density. Mixed density with
no stated reason is how interfaces feel accidental.

#### Then implement against it

- Write the markup/CSS **after** this file exists.
- `anti-slop` filters the result against commitments 4â€“6.
- `ui-quality`, `accessibility`, `mobile` govern how it is built.
- Rendered verification: contrast, overflow and focus are the three that source
  reading cannot see.

#### If the surface already exists

Do not produce a direction. Match what is there and report `DISCOVERABLE`.
Overwriting a coherent existing system to apply this document is the failure this
document exists to prevent.

#### Honest limits

- These scales are **documented conventions**, not measured from live products.
  They are defensible defaults, not proof of industry standard.
- A direction proves a decision was made, not that the decision is good. The
  first screen is what a human judges â€” which is why it must be renderable.
- No test can prove a model *followed* the direction. Presence is verifiable;
  obedience is not.

### 2b. Then reason about the surface

For a new screen or a non-trivial change, answer these first (one line each,
in the plan or the reply):

1. What is the user's task here, and what does "done" look like for them?
2. Information hierarchy: what is primary, secondary, and hidden?
3. States the interaction can produce: default, hover, focus, disabled,
   loading, empty, success, error â€” which ones must exist here?
4. Error recovery: how does the user fix a mistake without starting over?
5. Responsive intent: what is the narrowest viewport, and what changes at
   each breakpoint?
6. Existing components reused vs genuinely new pieces â€” name them.
7. Which of the direction's commitments does this screen actually carry â€” and
   which region does the signature anchor live in?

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
the handoff says so â€” "tokens updated, visual outcome not rendered". Do not let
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
in the markup â€” the whole set (hover, focus, disabled, loading, empty, success,
error) is trivially present in JSX and is the easiest thing to overclaim.
"Review evidence" names the viewport and the interaction you actually drove.
Both fields are claims and are read under `AGENTS.md` section 7.0.

## 7. Design intelligence (identity stays human-owned)

Direction hierarchy, top wins: `EXPLICIT PROJECT DIRECTION` >
`APPROVED UI-DESIGN` > `USER VISUAL TASTE` > `GLOBAL PRINCIPLES` >
`PRODUCT CONVENTIONS` > `QUALITY FILTERS`. A reversible draft may
unblock safe work as `AI RECOMMENDED`; the permanent identity is
`HUMAN REQUIRED`.

Taste profile â€” per project, human-owned once set, deliberately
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

- `DESIGN.md` â€” canonical tokens plus rationale: visual intent,
  colors, typography, layout, elevation, shapes, components,
  interaction, responsive, accessibility, motion, negative
  constraints, agent guidance. Identity: a calm technical
  instrument, dark-first, one accent per view, one signature
  element (the status rail).
- `SOUL.md` â€” voice, character, user adaptation, recommendation and
  question-budget behavior. It carries no permission, execution,
  tool, safety, or routing policy; `AGENTS.md` stays authoritative.
- `VISUAL-QA.md` â€” the modernity test, per-surface checklist, the
  anti-slop pass with its mandatory replacement question, and the
  evidence each change type requires. Source inspection alone does
  not clear a meaningful visual change.
- `DESIGN-SYNTHESIS.md` â€” the reference study
  (`REFERENCE -> OBSERVATION -> PRINCIPLE -> ADOPT / NOT ADOPT ->
  ADAPTATION`) and why this direction was chosen. Read it when a
  direction needs justification, not on every task.

Governance: project context wins over this source. It guides the
Workbench's own surfaces and supplies the method for generated
projects; never force the Workbench identity onto a user's
application. When a project needs its own direction, write a
`DESIGN.md` there as durable design memory.
