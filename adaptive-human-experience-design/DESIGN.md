# DESIGN.md — Global AI Workbench

Canonical visual and interaction design source. This file extends the existing
`design-engine` skill; it does not replace it and is not a second design engine.
Tokens define *what*. Prose explains *why*. Negative constraints are as binding
as the positive ones.

---

## Overview

**The Workbench looks like a technical instrument, not a dashboard.**

Design reference class: **contemporary developer tooling with the restraint of a
command-center instrument**. Concretely — the visual register of a well-made
terminal-adjacent product: a dark, quiet, high-density surface where hierarchy
comes from *type and spacing* rather than from color, cards, or ornament, and
where the single brightest thing on screen is always the thing you must act on.

That reference was chosen over "modern SaaS dashboard" deliberately. The
Workbench's user is often reading a failure mid-task, not browsing a product.
An instrument earns trust by being legible under pressure. A dashboard earns
attention it does not need.

Derived identity: **calm authority**. Restraint is the primary signal of
competence here. Anything decorative competes with the one thing that matters
on screen and is therefore a defect.

Anti-goal: a template dashboard — card grids, gradient headers, glow borders,
oversized headings, decorative icons, and a wall of identical panels.

---

## Colors

Semantic palette. Every color earns its place by communicating hierarchy,
action, state, or emphasis. Nothing is colored "because it looks modern".

| token | role | rule |
| --- | --- | --- |
| `surface-base` | default background | the calm ground; never pure `#000` |
| `surface-raised` | grouped panels | one step up, still quiet |
| `surface-elevated` | menus, dialogs | clearly above, not glowy |
| `surface-interactive` | hover / active | subtle, must not read as selected |
| `text-primary` | headings, results | full contrast, AA minimum |
| `text-secondary` | body | AA minimum for normal text |
| `text-muted` | captions, metadata | never the only carrier of meaning |
| `accent-primary` | the one focal action | **at most one per view** |
| `accent-subtle` | secondary emphasis | supports, never competes |
| `border-subtle` | separation | a border, not a highlight |
| `state-success` | healthy, done | readable with a symbol, never color alone |
| `state-warning` | needs attention, can wait | text label always present |
| `state-error` | broken, blocked | never the page background |

Rules:

- Color communicates **state**, not mood. No rainbow palettes, no accent on
  every component, no gradient used as decoration.
- One accent per view. If two things look equally important, the hierarchy is
  wrong, not the palette.
- Dark mode is a deliberate surface choice, not a style toggle.
- Status is never color-only: pair every state color with a word or symbol.

---

## Typography

Type creates hierarchy without giant text. The scale is short and the contrast
between levels comes from **weight and spacing**, not from size jumps.

| token | use |
| --- | --- |
| `display` | one per surface; rare |
| `heading-lg` | surface title |
| `heading-md` | section title |
| `body-lg` | primary reading text |
| `body-md` | default body |
| `body-sm` | dense context |
| `label` | field and control labels, uppercase tracking optional |
| `caption` | metadata, timestamps |
| `code` | identifiers, paths, commands, technical data |

Rules:

- One monospace family for technical data, one sans for prose. Never more.
- A comfortable reading measure (roughly 60–80 characters) for prose blocks.
- Weight carries hierarchy: at most three weights in regular use.
- `code` must be visually distinguishable without shouting — weight, size, or
  a restrained surface, not neon.
- Never shrink metadata below readability to fit a layout.

---

## Layout

Spacing scale: `xs sm md lg xl section`. One scale, no ad-hoc values.

- Rhythm comes from consistent vertical spacing between related things and
  clear, larger separation between groups.
- Content width is bounded; terminal and panel output prefers a narrow measure
  over full-bleed lines.
- Dense where scanning matters (status, diagnostics, logs), airy where
  comprehension matters (explanations, first-run).
- Group by proximity and alignment before adding containers.
- Alignment is the primary layout tool. Borders and backgrounds are secondary.

---

## Elevation & Depth

**Chosen language: tonal surfaces with restrained borders.**

Depth is communicated by surface tone and a hairline border. Shadows exist only
where a surface must read as floating (menus, dialogs) and stay subtle.

Never mix: heavy drop shadows, glassmorphism, glow borders, and random
elevation in the same view. One depth language per view, chosen deliberately.

---

## Shapes

**Chosen geometry: small, consistent radius. Calm rectangles.**

- One radius family (`sm`/`md`) with a clear rule for where the larger applies.
- Controls and buttons are not pills by default; pills are reserved for compact
  status or tag affordances where they carry meaning.
- No giant rounded containers, no mixing of sharp cards and pill buttons in one
  view.
- Radius is a system value, never a per-component improvisation.

---

## Components

Every interactive component defines its states. Missing states are defects, not
future work.

Required states: `default hover focus active pressed disabled loading success
error empty`.

Focus must always be visible and never removed without an equivalent.

Key components for this product:

- **Decision surface** — the one place a human decision is asked. Structure:
  a short title, one context block, the options, the recommendation marked
  unambiguously, and a keyboard hint line. Compact, keyboard-first, and
  readable at a glance.
- **Status line** — result-first: state, then one plain sentence, then action.
- **Recommendation block** — recommendation, why, trade-off, and what happens
  next. Never a bare list of options.
- **Diagnostic panel** — progressive disclosure: plain result first, technical
  depth on request.
- **Terminal output** — monospace, stable alignment, no decorative color noise.
- **Banner / inline note** — one purpose each, never stacked decoratively.

---

## Do's and Don'ts

**Do**

- Give every view exactly one clear focal point.
- Let type, spacing, and alignment do the work before adding color.
- Put the plain-language result above the technical detail.
- Design the empty, error, and disabled states with the same care as the happy
  path.
- Make the recommended option obvious through structure, not shouting.
- Reuse existing components before inventing new ones.

**Don't**

- Don't build card grids without a reason to group.
- Don't use gradients, glass, or glow as a substitute for hierarchy.
- Don't color every component with the accent.
- Don't make headings enormous to manufacture importance.
- Don't scatter badges, pills, or icons decoratively.
- Don't ship decoration with no task it helps.
- Don't let status be conveyed by color alone.
- Don't demand motion where none is needed.