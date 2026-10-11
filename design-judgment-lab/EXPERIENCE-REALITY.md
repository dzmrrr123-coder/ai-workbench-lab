# EXPERIENCE REALITY LAYER — measured evidence

LAB: `design-judgment-lab/` · 2026-10-02 · Subject: `fixtures/project-b-ui`
("Complaints Board"), served over real HTTP, driven with a real browser.

This layer exists because the deterministic conformance layer **cannot see
most of what matters**. It measures rendered reality, not source text.

---

## R1. Responsive reality — the declared behaviour does not exist

`DESIGN.md` declares: *Narrow 0–639px single column, stacked rows · Tablet
640–1023px fewer columns (hide `assignee`) · Desktop 1024px+ full table.*

Measured across eight viewports:

| viewport | doc scrollWidth | innerWidth | overflow | table display | assignee visible |
| --- | --- | --- | --- | --- | --- |
| 360 | 916 | 360 | **YES (556px)** | `table` | **yes** |
| 375 | 916 | 375 | **YES (541px)** | `table` | **yes** |
| 639 | 916 | 639 | **YES (277px)** | `table` | **yes** |
| 640 | 916 | 640 | **YES (276px)** | `table` | **yes** |
| 800 | 916 | 800 | **YES (116px)** | `table` | **yes** |
| 1023 | 1023 | 1023 | no | `table` | yes |
| 1024 | 1024 | 1024 | no | `table` | yes |
| 1280 | 1280 | 1280 | no | `table` | yes |

**No viewport below 1023px changes anything.** `tableDisplay` is `table`
everywhere, `assignee` is visible everywhere, and the page overflows
horizontally at every width from 360 to 800.

The screenshot `../reality-375-before.png` shows the consequence plainly: at
375px the table is clipped, a horizontal scrollbar is visible at the bottom, and
**the Status, Date and Assignee columns are entirely off-screen**. Since
`DESIGN.md` states status is the primary signal, the primary signal is
**unavailable on a phone** with no visual hint that it exists.

## R2. Content stress — masked by a larger defect

Adversarial content injected at runtime (fixture files untouched), measured at
375px:

| case | scrollWidth | overflow |
| --- | --- | --- |
| baseline | 916 | YES (541px) |
| very long name | 916 | YES (541px) |
| long id | 916 | YES (541px) |
| 126 rows | 916 | YES (541px) |
| long error message | 916 | YES (541px) |

**Every case produced an identical 541px overflow.** Adversarial content made
the layout no worse — because a structural `min-width: 900px` on the table
dominates and swamps every content variation.

**Honest reading: this is NOT "content stress passed."** It is that content
robustness **cannot be assessed** while a structural overflow dominates: the
content variations are invisible beneath it. A content-stress harness must
report this masking condition explicitly, or it will produce a confident green
that means nothing. With 126 rows the scroll height is 5870px and there is no
pagination or windowing.

## R3. Contrast — a failure the static layer cannot see

Computed from real rendered foreground/background pairs, WCAG 2.2 AA needs
4.5:1 for text under 24px:

| element | fg | bg | ratio | verdict |
| --- | --- | --- | --- | --- |
| `.page-header h1` 20px | `#111827` | `#f9fafb` | **16.98** | pass |
| `.complaints td` 14px | `#111827` | `#f9fafb` | **16.98** | pass |
| `.empty` 14px | `#6b7280` | `#f9fafb` | **4.63** | pass |
| `.complaints th` 13px | `#6b7280` | `#f9fafb` | **4.63** | pass (thin margin) |
| `.badge-open` 12px | `#b45309` | `#fef3c7` | **4.51** | pass (0.01 margin) |
| **`.badge-progress` 12px** | **`#2563eb`** | **`#dbeafe`** | **4.24** | **FAIL AA** |

The in-progress badge misses AA by 0.26 and sits on a 12px label. **No
source-level check catches this** — it only exists once colours are composited.
It is also the badge carrying the accent, so the one element the design note
singles out for a role is the one that fails contrast.

## R4. Behaviour reality — this part is genuinely correct

Worth stating plainly, because a report that only lists failures misrepresents
the artifact:

- **Keyboard:** one `Tab` reaches `#search`; focus is visible
  (`outline-style: auto`, 0.8px). The note declares "search focused" as a state
  to support, and it is supported.
- **Filtering works:** typing a non-matching query hides all rows and reveals the
  designed empty state (`#empty` visible, height > 0, 0 visible rows).
  Screenshot `../reality-375-empty-state.png`.
- **No console errors** on load.
- **Semantic markup present:** `scope="col"` on headers, `aria-label` on the
  search input.

**So the artifact is behaviourally sound and responsively broken.** That
distinction matters: it means the fix is layout, not interaction, and it means
the deterministic layer's four failures are not symptoms of a generally bad
implementation.

## R5. Layer separation — what only rendering could find

| finding | static layer | reality layer |
| --- | --- | --- |
| declared breakpoints unimplemented | found | consequence measured |
| accent used for a role it was not assigned | found | confirmed 0 buttons/links exist |
| table cells 13/14px vs declared 16px | found | computed values confirmed |
| **badge contrast 4.24 fails AA** | **impossible** | **found only here** |
| **status invisible at mobile width** | **impossible** | **found only here** |
| **content stress masked by overflow** | **impossible** | **found only here** |

Three of six findings exist **only** in the rendered layer. A static-only design
review would have declared this artifact acceptable.