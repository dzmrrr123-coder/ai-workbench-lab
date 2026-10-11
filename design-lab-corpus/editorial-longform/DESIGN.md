# DESIGN.md — Longform (editorial)

Recorded design direction. Human-approved for this corpus fixture.

## Direction

Long-form editorial reading. Serif headings, generous measure, quiet page. No
application chrome, no primary button — this is a reading surface, not a tool.

## Tokens

- Palette: paper `#faf8f3`, ink `#1a1a1a`, rule `#d8d2c4`
- Accent: `#7a2e2e`, for links only — this surface has no primary action
- Type: Georgia for headings and body, 18px base
- Spacing scale: 8 / 16 / 24 / 32 / 48px. Radius: 0px, flat rules only
- Max content width: 680px measure

## Breakpoints

- Narrow: 0–767px — single column, 24px gutters
- Wide: 768px and up — single column, 32px gutters

## Components

- Article header: title, standfirst, byline.
- Blockquote: indented, rule on the left, no background.
- Links carry the accent and are underlined.

## States to support

Default, link visited, blockquote, narrow and wide measure.