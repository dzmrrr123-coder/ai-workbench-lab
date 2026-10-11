---
name: Global AI Workbench
description: Canonical visual and interaction design source for the Workbench's own surfaces and for design intelligence applied to generated projects.
mode: dark-first, dual-theme-capable
density: adaptive-by-purpose (explanatory | diagnostic)
signature: status-rail
elevation: tonal-surfaces + hairline-borders
radius: { xs: 2px, sm: 4px, md: 6px, lg: 8px, pill: reserved-for-status-only }
spacing: { base: 4px, scale: [2px, 4px, 8px, 12px, 16px, 24px, 32px, 48px] }
colors:
  canvas: "#0b0c0e"
  surface: "#101113"
  surface-raised: "#16181b"
  surface-overlay: "#1b1e21"
  surface-active: "#22262a"
  text: "#e8eaed"
  text-secondary: "#b6bcc2"
  text-muted: "#8a9198"
  border: "#25292d"
  border-strong: "#333940"
  accent: "#4dd4e8"
  accent-soft: "#1d3a40"
  focus: "#4dd4e8"
  success: "#5cc98a"
  warning: "#e0b341"
  danger: "#e2685f"
  info: "#5aa9e6"
typography:
  ui: "Inter Variable, Inter, -apple-system, Segoe UI, Roboto, sans-serif"
  mono: "Berkeley Mono, ui-monospace, SFMono-Regular, Menlo, Consolas, monospace"
  display: { size: 40px, weight: 590, tracking: "-0.8px" }
  heading-xl: { size: 28px, weight: 590, tracking: "-0.4px" }
  heading-lg: { size: 22px, weight: 590, tracking: "-0.2px" }
  heading-md: { size: 17px, weight: 510, tracking: "normal" }
  body-lg: { size: 16px, weight: 400, lineHeight: 1.6 }
  body-md: { size: 15px, weight: 400, lineHeight: 1.6 }
  body-sm: { size: 14px, weight: 400, lineHeight: 1.5 }
  label: { size: 13px, weight: 510, tracking: "0.01em" }
  caption: { size: 13px, weight: 400, color: text-muted }
  code: { family: mono, size: 13px }
  technical-output: { family: mono, size: 13px, lineHeight: 1.5 }
components:
  decision-surface: { keyboard: first, states: [default, focus, selected, confirmed, cancelled] }
  status-block: { states: [healthy, degraded, broken, unknown] }
  recommendation: { structure: [recommendation, why, tradeoff, action] }
  diagnostic-panel: { structure: [plain-result, action, technical-detail] }
  trust-label: { states: [fact, assumption, recommendation, unknown] }
---

# DESIGN.md — Global AI Workbench

Machine-readable tokens above; rationale below. Tokens define **what**; prose
explains **why**, **when**, and **what to avoid**. Where the two disagree, the
prose is the reason and the token is the current decision — change the token and
say why.

This extends the existing `design-engine` skill. It is not a second design
engine, and it does not replace `ui-quality`, `accessibility`, or `mobile`.

---

## Overview

The Workbench is a **calm technical instrument**: it looks like precision
equipment, not like a dashboard. Its user is frequently reading a failure
mid-task, so it optimizes for legibility under pressure rather than for
impression.

Identity in one line: **quiet authority.** Restraint is the primary signal of
competence here — anything decorative competes with the single actionable thing
on screen, and therefore is a defect.

---

## Visual Intent

- **Quiet when idle, dense when useful.** The interface recedes until something
  needs attention.
- **One focal point per view.** If two things look equally important, the
  hierarchy is broken, not the palette.
- **Hierarchy from type and space**, not from color, cards, or ornament.
- **Honest states.** `FACT`, `ASSUMPTION`, `RECOMMENDATION`, and `UNKNOWN` look
  different from each other. An assumption must never be styled as a verified
  fact.

### Reference principles (see DESIGN-SYNTHESIS.md for the full study)

| reference | principle adopted |
| --- | --- |
| Linear (primary) | achromatic-first surfaces, one accent, hairlines over shadows |
| Raycast | interaction model visible in the interface; keyboard hints always shown |
| Claude | space as a communication tool; prose carries explanation |
| Vercel | subtraction as identity; every decoration justified in one sentence |
| OpenCode | the terminal is a designed surface, not a fallback |
| VoltAgent | agent decisions stay legible; trust labeling is a component state |

Never copy palettes, logos, typefaces, component compositions, or motion
budgets from a reference. Extract principles.

---

## Colors

Semantic roles, theme-independent names. Color communicates **hierarchy,
action, focus, and state** — never decoration.

- `canvas` is the ground; not pure black (pure black flattens elevation).
- Structure comes from `border` / `border-strong` hairlines, not from shadow.
- `accent` has a strict budget: **one accent-bearing element per view.**
- Status colors always appear with a word or symbol. Never color alone.
- `danger` is never a background wash across a surface.

Token values in the header are the dark-first baseline. Semantic *names* are the
contract; a light theme remaps values, never names.

---

## Typography

Hierarchy comes from weight and spacing, not from size escalation.

- Two families maximum: one UI sans, one mono. Never more.
- Weight ladder: 400 reading, 510 UI/emphasis, 590 strong. Three, not five.
- Display sizes tighten tracking slightly (`-0.8px` at display). This is
  adapted from a reference, deliberately reduced: Workbench display type is
  rare, and never oversized to manufacture importance.
- Mono is used **semantically**: identifiers, paths, commands, terminal
  output, keyboard hints. Not for prose.
- `technical-output` is a real token, not an accident of monospace: terminal and
  diagnostic output is a designed surface with its own rhythm.
- Reading measure is bounded (roughly 60–80 characters).

**Do not** make the product look like "everything is terminal text." A beginner
must be able to see plain-language structure, and mono everywhere destroys that.

---

## Layout

- Spacing scale is 2 / 4 / 8 / 12 / 16 / 24 / 32 / 48. No ad-hoc values.
- Vertical rhythm: tight within a group, clearly looser between groups.
- Two density modes, chosen by content purpose:
  - **explanatory** — airy, bounded measure, editorial rhythm (Claude-derived).
  - **diagnostic** — dense, mono-forward, stable columns (OpenCode-derived).
- Grouping is achieved by proximity and alignment before adding containers.
- Widths: content max ~72ch for prose, ~88ch for technical output, narrow
  panels for decisions. Full-bleed lines are never used for reading text.

---

## Elevation & Depth

**Chosen language: tonal surfaces + hairline borders.** One strategy, applied
consistently.

```
canvas → surface → surface-raised → surface-overlay
```

Shadows appear **only** where a surface genuinely floats (overlay/dialog) and
stay subtle. Never mix hairline elevation with heavy shadow, glassmorphism, or
glow in the same view.

---

## Shapes

Small, consistent, calm geometry.

- Radius family: `sm 4px` controls, `md 6px` buttons/inputs, `lg 8px` panels.
- `pill` is **reserved for status and tags only** where the shape carries
  meaning — never as a default button.
- No giant rounded containers, no mixing sharp cards with pill buttons in one
  view.
- Selector geometry (the decision surface) uses `md 6px` with a visible
  selected state, deliberately *not* a card grid.

---

## Components

Every interactive component defines its states. Missing states are defects, not
future work.

Required state set: `default hover focus active pressed disabled loading
success warning error empty`.

### Decision surface (flagship)

Structure, in order: title, one short context block, the options, the
recommendation marked unambiguously, keyboard hint line. Keyboard-first;
usable without a mouse; compact; readable in one glance. The numbered-text
fallback carries the *same* structure including hints — a fallback must not
degrade the design, only the input method.

### Status block

`STATE` + one plain sentence + one action. States: `HEALTHY`, `DEGRADED`,
`BROKEN`, `UNKNOWN`. Each visually distinct, each paired with a word.

### Recommendation block

`RECOMMENDATION → WHY → TRADE-OFF → ACTION`. Never a bare option list. When
authority is sufficient the action line states what is being done *now*, not a
question.

### Diagnostic panel

Plain result first, technical depth on request. Never a raw stack trace by
default.

### Trust label

`FACT` / `ASSUMPTION` / `RECOMMENDATION` / `UNKNOWN` styled distinctly. This is
a trust requirement, not a label preference.

### Lifecycle block

`DISCOVER → PRECHECK → INSTALLING → VERIFYING → HEALTHY → DEGRADED →
ROLLING BACK → REPAIRED → UNINSTALLING → COMPLETE`. Short, honest, never fake
progress.

---

## Interaction

- Keyboard-first. Shortcuts and hints are **visible in the surface**, never
  hidden in tooltips or docs.
- Focus is always visible and never removed without an equivalent.
- Selection and hover are visually distinct: selection is structural
  (rail/marker/accent border), hover is quiet.
- One primary action per region. Everything else is neutral or ghost.
- Transitions are short (~120–160ms) and only for state change, focus, loading,
  progress, success, or error.

---

## Responsive

Web surfaces: validate **375 / 768 / 1024 / 1280**. Checks: no horizontal
overflow, decision surface usable at 375px, touch targets ≥ 44px, text wraps
without truncation, empty and error states hold.

Terminal: validate **narrow (80 cols)**, normal (100–120), and long-content
cases. Decision surfaces must degrade to a numbered list that still fits 80
columns.

---

## Accessibility

- WCAG 2.2 AA baseline for contrast, focus visibility, and target size.
- No color-only status: every state carries a word or symbol.
- Full keyboard operability; no keyboard traps; logical focus order.
- Semantic markup and real controls before ARIA.
- `prefers-reduced-motion` respected: motion becomes instant state change.
- Asynchronous state changes announced via a live region where the surface
  supports it.

---

## Motion

Motion communicates **transition, focus, loading, progress, success, error**.
Nothing else. No decorative animation. No entrance animations that delay
content.

---

## Do's and Don'ts

These negative constraints are as binding as the positive rules.

**Do**

- Give every view exactly one focal point.
- Put the plain-language result above technical detail.
- Show keyboard hints in the surface.
- Design empty, error, disabled, and loading states with the same care as the
  happy path.
- Distinguish trust states visually.
- Derive a project's own design direction from its product and audience.

**Do NOT**

- Unnecessary gradients, glass, or glow used as hierarchy.
- Generic "AI" purple/indigo gradient accents.
- Excessive rounded cards, card soup, card grids without a grouping reason.
- Decorative metrics, fake dashboards, fake analytics.
- Giant hero text, oversized headings to manufacture importance.
- Meaningless badges, scattered icons, pills as decoration.
- Motion without purpose.
- Low-contrast text, or color as the only state signal.
- Forcing the Workbench identity onto a user's application.
- A fallback surface that looks like a lesser version of the primary.

---

## Agent Guidance

1. Classify design context first (`design-engine` step 1): `DESIGN READY`,
   `DISCOVERABLE`, or `DESIGN DECISION NEEDED`.
2. Project context wins over this file. This is Workbench identity and method,
   not a mandate for user applications.
3. When a project needs a direction and has none: propose a reversible draft as
   `AI RECOMMENDED`, keep the permanent identity `HUMAN REQUIRED`.
4. Run the anti-slop pass as a **filter** after choosing a direction, never as
   the direction itself. Then answer: *what should replace the rejected
   pattern?*
5. If you cannot state what a visual element does, remove it.
6. Before calling UI done, run the modernity test in VISUAL-QA.md.
7. When generating project UI, produce a `DESIGN.md` in that project as durable
   design memory so later sessions inherit the reasoning, not just the values.