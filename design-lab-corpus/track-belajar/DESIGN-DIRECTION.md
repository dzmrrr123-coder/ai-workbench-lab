# DESIGN-DIRECTION — study tracker

**Regression case.** This exists because 20 people wrote a bare prompt —
*"buatkan aplikasi track belajar"* — and all 20 shipped the same generic
result: template layout, badge spam, oversized hero, no signature.

The prompt gave no style direction. That is not a missing input; it is the
normal case. This file is what the workbench produces **instead of** defaulting.

Written before implementation. No user instruction about appearance was given or
needed — the choice is technical and reversible, and the human reviews the
first screen.

---

## 1. Task shape

**`monitor-over-time`**, with a `record-at-entry` fast path.

The doubt that brings someone back to a study tracker is not "what did I do
today" — that is one tap. It is *"am I actually keeping up?"*. So the page must
answer that question above every other question, and logging must cost almost
nothing but must not take over the page.

Density: **medium** in the review regions, **airy** at the entry point.

## 2. Layout skeleton

One column, three regions, no navigation rail and no hero:

1. **Thread strip** — the signature anchor (below), full width, always first.
2. **Due today** — one question, one session, one button. The only primary
   action on the page.
3. **Recent sessions** — dense rows, most recent first, each row scannable as a
   single sentence.

Deliberately absent: sidebar, top nav, stat cards, progress rings, calendar
grid, footer marketing block, secondary CTA competing with "start".

## 3. Concrete scales

| | value | why |
| --- | --- | --- |
| Base type | 16px | mobile-first; 15px only at desktop density |
| Ratio | 1.2 (dense) → 1.25 | this is a reviewing tool, not a reading one |
| Scale | `12 · 14 · 16 · 19 · 23 · 28 · 34` | stops well below display sizes |
| Weights | 400 / 500 / 600 | no 700+ — nothing here should shout |
| Spacing | 4px base, scale `4 · 8 · 12 · 16 · 24 · 32 · 48` | max two adjacent sizes per region |
| Radius | **4px**, flat everywhere | rounded-8+ reads as consumer-toy here |
| Row height | 40px (recent sessions), 48px (due today) | |
| Line length | 70ch for the one explanatory paragraph | |

## 4. Palette by role

Warm paper, not dark. A study tracker is opened in daylight between tasks; and
the default AI reach for "dark canvas + neon accent" is precisely the
generic-look this direction exists to avoid.

| role | value | intent |
| --- | --- | --- |
| canvas | `#faf9f7` | warm paper, not clinical white |
| surface | `#ffffff` | cards allowed only here, and only as the thread's segments |
| hairline | `#e6e2dc` | containment without shadow |
| text-primary | `#1c1917` | warm near-black |
| text-secondary | `#57534e` | AA on canvas: 7.0:1 |
| **accent (one purpose)** | `#9a3412` burnt orange | **only** on "start session" and the broken point of the thread |
| success / warning / danger | `#166534` / `#92400e` / `#9f1239` | status only, always with text |

Contrast intent: `text-secondary` on canvas ≥ 4.5:1; the accent on white ≥ 4.5:1
because it lands on a 16px label. **One accent, one meaning** — if it appears
twice on screen, one of them is wrong.

## 5. Signature anchor — streak continuity

> **The run of days is one unbroken horizontal thread that is visibly torn where
> a day was missed.**

Not a number in a card. Not a ring. A thread: 28 day-segments joined by a
continuous 2px line, where the line *stops* at the first missed day and the
segment after it sits detached with a visible gap.

This is the one thing a generic dashboard cannot do, because it requires
thinking about **sequence and rupture** rather than about a total. It is
implementable in the first screen. And it needs no card grid, no gradient, and
no icon to work.

Everything else on the page is smaller than the thread. The thread is the first
thing read and the only thing that is genuinely memorable.

## 6. Explicit not-ours

1. **Not** a 7×N calendar heat-grid of rounded coloured squares.
2. **Not** a donut/ring of progress arcs with a percentage in the middle.
3. **Not** saturated brand-green + heavy rounding + a mascot or badge cascade —
   that is the adjacent product everyone already knows, and copying it makes this
   one invisible.

## 7. Density mode per region

| region | mode | reason |
| --- | --- | --- |
| Thread strip | airy (48px) | it is a signal, not data — it must not read as a table row |
| Due today | airy (48px), single column | one decision; crowding would imply more choice |
| Recent sessions | dense (40px, 14px text) | scanning comparable records |

Explanation text (why a streak broke, what to revise) gets air and a 70ch
measure. It is the only prose on the page, and it is bounded.

---

## What the first screen must prove

- The thread reads as a run, and a missed day is visible **without hover**.
- "Start session" is the only saturated thing on the page.
- At 375px nothing is clipped and the thread stays fully visible — the anchor
  cannot be the thing that overflows.
- Nothing on the page is a card with an icon, a gradient, and a percentage.