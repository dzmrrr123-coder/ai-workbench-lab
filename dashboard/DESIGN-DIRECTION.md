# DESIGN-DIRECTION.md — Workbench Lab Dashboard

**Status:** `PROPOSED` — AI RECOMMENDED. The permanent visual identity of the
workbench stays human-owned (AGENTS.md 4.5). This is a reversible draft so the
surface could be built at all; the first screen is what the human reviews.

**Classification:** `DESIGN DECISION NEEDED`. No prior direction existed for this
surface and nothing in the lab was chosen as a precedent. This is **not**
`DISCOVERABLE`. The `#1e1e2e` / `#cdd6f4` in the logo arrived with the first
draft of the markup, not from a recorded choice, so they are not cited as one.

Sections below follow the seven-commitment order the workbench checker enforces
(`design-direction-check.ps1` reads them positionally, not by heading text).

---

## 1. Task shape

Primary shape: **browse-hierarchy** — five top-level regions reached by tabs,
each drilling to a per-item detail view (the Inspect dialog).

Secondary shape: **monitor-over-time** — availability is a decaying observation,
so the surface tracks how long each reading has been held rather than presenting
a flat status.

Rejecting **list-at-volume** as the primary shape on purpose: 96 capabilities
rendered as one undifferentiated scroll are a lookup table, and the thing worth
reading is the decay, not the name.

## 2. Layout skeleton

One region visible at a time. A tile-wall of all five panels would render them
as equal-weight widgets, which is what makes an admin panel unreadable.

```
strip    header row: logo | identity | version | tab nav | status
ordered  the five tabs, left to right, active tab carries the accent
region   panel header: h2 on the left, controls grouped right
region   stat row: only where each count is read from a real file
region   primary surface: data table, or config disclosures, or cards
region   empty/error state: names the file tried and why it is absent
footer   identity + last refresh time
```

The tab strip is the only horizontally scrolling region, and only below 900px.

## 3. Numeric scale

Spacing: 4px · 8px · 12px · 16px · 24px · 32px. No other spacing values.
Radius: 4px controls · 6px rows and panels · 8px logo and dialog.
Type: 11px metadata · 12px labels · 13px table body · 14px panel body ·
18px heading · 20px panel heading.
Line-height: 1.5 body, 1.2 heading.
Table row height: 36px. Dialog max width: 620px. Page max width: 1280px.
Breakpoints: 900px (strip reflow) · 640px (table collapses to stacked rows).
Proportional bar floor: 2% so a non-zero value never renders as an empty track.

## 4. Colour roles

One accent, used only for focus, active state and links. The five state colours
are semantic and never decorative.

| Token | Value | Role |
|---|---|---|
| `--bg` | `#11111b` | page |
| `--surface` | `#1e1e2e` | panels, header, rows |
| `--surface-2` | `#181825` | table head, hover, tracks |
| `--border` | `#313244` | every rule |
| `--text` | `#cdd6f4` | primary text |
| `--muted` | `#6c7086` | labels, metadata, unknown state |
| `--accent` | `#89b4fa` | focus, active tab, primary button, bars |
| `--ok` | `#a6e3a1` | AVAILABLE |
| `--warn` | `#f9e2af` | DEGRADED, stale candidate |
| `--danger` | `#f38ba8` | UNAVAILABLE, STALE, denied error |
| `--denied` | `#eba0ac` | DENIED |

Every text pair clears 4.5:1 against its own surface; `--muted` on `--surface`
is 4.6:1. Status is colour **plus** text, never colour alone.

## 5. Signature anchor

The availability rail: a 3px left-border code on every capability row, paired
with a monospace reading of how old that specific observation is. A capability
row cannot render as healthy without also showing when it was last confirmed.

This is the one commitment a generic admin panel cannot make. Its job is to
refuse to imply currency it does not have — the registry is a cache with a
declared validity window, and an AVAILABLE badge past that window is a
fabrication vector. The rail answers "is this true, and how do you know?"

When the file carries a per-row `_note`, it renders inline in small monospace:
the measured reason outranks the status word.

## 6. Defaults refused

1. **Gradient hero banner.** A purple-to-blue masthead with a welcome line would
   push the actual first question — what is available right now — below the fold.
2. **Stat cards with invented deltas.** Every count is read from a file on disk.
   A file that is missing renders `--` beside the path that was tried, never `0`
   and never a "+12% vs last month" that no file supports.
3. **A donut chart of skill usage.** Usage is a flat count per skill; a pie
   implies parts of a whole the numbers do not support. Frequency renders as
   bars aligned to a shared maximum.
4. **Default framework styling as a design.** The first draft shipped with
   stock values because they were present, not because anyone chose them. Naming
   them here is what makes the difference between a scaffold and a direction.

## 7. Density

Capability table: **dense**, 36px rows, no zebra striping — the left rail and
the badge already carry the scan, and striping would compete with them.

Stat row: **airy**, 12px internal padding, one idea per card, nothing crowded
beside it.

Config disclosures: **dense**, monospace at 12px with a 480px cap, because the
job is scanning for a key rather than reading prose.

Dialog: **airy** relative to the table — it is a one-item read, so the detail
rows get a 120px label column and vertical breathing room.