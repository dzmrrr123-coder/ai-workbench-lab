# DESIGN SYNTHESIS — Global AI Workbench

Written **before** implementation, as required. Sources are external DESIGN.md
analyses and documented product characteristics, not a live UI scrape — noted
as an evidence gap in the report.

## 1. Reference study

Format: `REFERENCE → OBSERVATION → PRINCIPLE → ADOPT / NOT ADOPT → ADAPTATION`

### A. LINEAR — **PRIMARY DIRECTION**

| | |
| --- | --- |
| **Observation** | Near-black native canvas (`#08090a` / `#0f1011`); structure from white-opacity hairlines rather than shadow; one chromatic accent (`#5e6ad2`) used sparingly; single variable UI typeface; intermediate weight (510) as the signature emphasis; small radius 2–8px; extreme information density; purposeful micro-motion (~150 animations, all functional). |
| **Principle** | Darkness is the native medium, not a dark theme. Hierarchy comes from *white opacity gradation*, not from color variety. Restraint is what reads as premium. |
| **Adopt** | Achromatic-first palette; single accent with a strict budget; hairline borders over shadows; dense-but-not-cramped layout; one UI family + one mono family. |
| **Not adopt** | Its exact palette, indigo-violet accent, 510 weight, negative display tracking, pill/circle icon geometry, and 150-animation budget. Those are Linear's identity, and borrowing them is how a product ends up looking like a Linear reskin. |
| **Adaptation** | Workbench uses a near-black canvas with a cool-neutral ladder, one accent reserved for the single actionable element, hairlines for containment, and small radii. Accent hue is deliberately **not** indigo — see signature below. |

### B. RAYCAST — keyboard-first interaction language

| | |
| --- | --- |
| **Observation** | The command surface *is* the product; nearly every interaction routes through it. Keyboard hints are visible inline, not hidden in tooltips. Deep greys (`#07080a`) with low-alpha white borders. Brand accent used to punctuate, never to dominate. Icon set governed by strict stroke-width and corner-radius rules. A "compact mode" exists purely to reduce chrome. |
| **Principle** | Make the interaction model visible in the interface. Discoverability is a design concern, not documentation. |
| **Adopt** | **Visible keyboard hints on every decision surface** (the flagship adoption from this reference). Discoverable shortcuts. Geometry rules stated once and applied strictly. |
| **Not adopt** | Its warm red accent, physical keycap glass treatment, macOS vibrancy, confetti/personality layer. |
| **Adaptation** | The Workbench decision surface renders its own key hints inline, always — including the numbered-text fallback, which gains the same hint line. This closes a real gap: the current fallback is a bare numbered list. |

### C. CLAUDE — editorial rhythm and human warmth

| | |
| --- | --- |
| **Observation** | Generous line-height, clear conversational paragraphs, editorial pacing with breathing room, warmth without informality, restraint in UI chrome so prose carries the experience. |
| **Principle** | Space is a communication tool. Prose can carry the interface if given room. |
| **Adopt** | A bounded reading measure and deliberate vertical rhythm for *explanations*; explanation surfaces get more air than diagnostics. |
| **Not adopt** | Markdown-prose styling as the primary interface. A workbench is an instrument, not a document. |
| **Adaptation** | Two explicit density modes by content type: **explanatory** (airy, editorial) and **diagnostic** (dense, monospace-forward). Mode is chosen by content purpose, never by user whim. |

### D. VERCEL — restraint and subtraction

| | |
| --- | --- |
| **Observation** | Visual subtraction as identity; hairline borders; neutral scale; motion strictly purposeful; no decorative shadow; typography carries the brand. |
| **Principle** | If you cannot say what an element does, delete it. |
| **Adopt** | Negative constraints as first-class rules; every decoration must be justified in one sentence. |
| **Not adopt** | Pure greyscale-only identity — the Workbench needs status color to communicate health honestly. |
| **Adaptation** | Workbench keeps a restrained status palette (success/warning/danger/info) because honest state reporting is a product requirement, not decoration. |

### E. OPENCODE — terminal-native language

| | |
| --- | --- |
| **Observation** | Dense terminal output, machine-readable structure, low ceremony, CLI-first, text as the interface. |
| **Principle** | The terminal is a first-class surface, not a fallback. |
| **Adopt** | Terminal output is designed, not merely emitted: stable alignment, deliberate section structure, no decorative color noise. Plain-text fallback is a *designed* surface. |
| **Not adopt** | Nothing structural; this reference is closest to the product's existing character. |
| **Adaptation** | `wb diagnose` output composition rules become part of the design system, so CLI output reads as a product surface. |

### F. VOLTAGENT — agent-product character

| | |
| --- | --- |
| **Observation** | Developer-first agent product; technical surfaces; explicit state visibility; agent activity made legible. |
| **Principle** | An agent product must show what it decided and why, or it is just magic. |
| **Adopt** | Visible trust labeling: `FACT` / `ASSUMPTION` / `RECOMMENDATION` / `UNKNOWN` are styled distinctly. An assumption must never look like a verified fact. |
| **Not adopt** | Neon/cyberpunk agent styling. |
| **Adaptation** | Trust labeling is a required component state in the Workbench design system. |

## 2. Synthesis — the Workbench identity

**Direction: calm technical instrument.**

Selected primary: **Linear** (surface and hierarchy discipline).
Supporting: **Raycast** (keyboard-first interaction), **Claude** (explanatory
rhythm), **Vercel** (restraint), **OpenCode** (terminal-native), **VoltAgent**
(trust visibility).

Explicitly rejected as a *combined* direction: "Frankenstein design" — mixing
several systems' accents, shapes, and motion grammars. Only the primary drives
palette and depth; supporting references contribute one principle each.

### Signature element

**The status rail.**

A single hairline vertical rail that marks the current section of any
explanatory or diagnostic surface, paired with a two-line status header
(`STATE` + one plain sentence). It appears consistently in terminal output, the
decision surface, and generated UI guidance.

Why this and not something more decorative: the Workbench's hardest recurring
problem is that a user cannot tell, at a glance, *what state they are in and
what to do next*. The rail solves that honestly, costs almost nothing in a
terminal, scales to any viewport, and is recognizable without being loud. It is
also cheap to keep coherent, which matters because this product has to hold
together across a terminal, a decision menu, docs, and generated UIs.

### Accent decision

Deliberately **not** Linear indigo, not Raycast red, not "AI purple". The
Workbench accent is a **cool cyan-leaning signal blue**, chosen because:

- it is distinct from the three references it learns from (no reskin risk);
- blue reads as *signal/informational* rather than *brand decorative*, which
  matches a tool whose job is to inform;
- it survives on both dark and light surfaces without shifting meaning.

Budget: **one accent-bearing element per view.** If two elements both need the
accent, the hierarchy is wrong.

### Dark or light?

**Dark-first, dual-theme capable.** The primary user context is a terminal and
an engineering session; the accent and status palette are designed on dark
first. A light theme is permitted but secondary, and semantic token *names*
(`surface-raised`, `text-muted`, `danger`) are theme-independent so generated
project UIs can map them to either mode.

## 3. Modernity definition

Modern is **not** gradients, glassmorphism, glow, neon, oversized headings, or
card grids. Modern is: clear hierarchy within two seconds, controlled density,
intentional typography, disciplined spacing, coherent surface relationships,
precise states, purposeful motion, and restraint.

The test: if removing all decoration makes the design collapse, the
underlying design is weak. Fix the system, not the decoration.

## 4. Two design targets

**Target A — Workbench product experience:** the decision surface, `wb
diagnose`, repair authority display, release/product surfaces.

**Target B — Design intelligence for generated projects:** the same design
*method* applied to whatever the user is building. Project context wins. The
Workbench identity is never forced onto a user's application — it guides how a
design direction is *derived and recorded*.

A single method, two applications. That is what prevents this from becoming a
second design engine: one pipeline (`understand product → understand audience →
identify visual context → select reference → extract principles → write design
direction → implement → visual QA → refine`), applied either to the Workbench's
own surfaces or to a generated project.