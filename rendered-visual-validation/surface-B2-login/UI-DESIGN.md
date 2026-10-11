# UI Direction — draft

Status: `PROPOSED` — AI RECOMMENDED, not yet human-approved.
Nothing here is the project's permanent visual identity.

## Context

The repository had no UI at all before this: one plain ESM module, one test
script, no HTML, no CSS, no framework (`ARCHITECTURE.md`). So the sign-in screen
is a new surface, and its visual language is a draft rather than a recorded
decision.

## Draft direction

Warm paper surface, ink text, one restrained accent. Type hierarchy at a normal
scale instead of an oversized display heading. Hairline rules separate regions
instead of boxes, shadows, or floating cards.

| Token | Value | Role |
| --- | --- | --- |
| `--paper` | `#f7f5f1` | page surface |
| `--paper-raised` | `#fdfcfa` | control surfaces |
| `--ink` | `#1a1917` | primary text |
| `--muted` | `#6b6660` | secondary text |
| `--hairline` | `#e3dfd7` | decorative dividers only |
| `--control-line` | `#8d8880` | form-control boundary (needs 3:1) |
| `--accent` | `#175c4c` | single accent: primary action, links, focus |
| `--danger` | `#9b2c2c` | error text and marks |

Constraint carried forward: the accent appears once per view (the primary
button). Focus rings reuse it. `--control-line` is deliberately darker than
`--hairline` because WCAG 2.2 SC 1.4.11 needs 3:1 for a control boundary and a
decorative divider does not.

Type: system sans for UI, system monospace for the eyebrow label only. No
webfont is fetched, matching the dependency-free constraint.

## Deliberately absent

- No gradient, glow, glass, or decorative shape.
- No floating centred card — the form column sits directly on the paper.
- No icon set, logo, or invented wordmark. The eyebrow reads "Sign in to demo",
  which is the real `package.json` name.
- No purple/indigo default palette.

## Still human-owned

- The permanent palette, typeface, and product wordmark.
- Whether the app needs a "forgot password" and "create account" route. Both are
  omitted rather than shipped as links that go nowhere.
- Where the authenticated session lives.

## Related files

`login.html`, `styles.css`, `login.js`, `auth.js` — all dependency-free ESM.