# REFERENCE CONTRACT — editorial-longform

Structured reference state for `design-lab-corpus/editorial-longform`.
One principle per line, fixed field order. This is **state, not prose**: it is
compact enough to survive context compression, and every field is machine
readable so a coverage check can consume it.

Format: `ID | LAYER | STATUS | PRINCIPLE | EVIDENCE | CONFIDENCE`

- `STATUS` — one of `OBSERVED` (visible in the reference), `INFERRED` (read
  from context, not directly visible), `AMBIGUOUS` (reference is unclear),
  `ASSUMED` (chosen to proceed). Never silently upgrade these.
- `CONFIDENCE` — `high` / `medium` / `low`.
- `EVIDENCE` — which region or feature of the reference supports it.

---

## MUST PRESERVE

These carry the reference's identity. Losing one is dilution, not adaptation.

```
R01 | TYPOGRAPHY   | OBSERVED | serif throughout, no sans fallback in body | heading + body both Georgia | high
R02 | COMPOSITION  | OBSERVED | single column, 680px reading measure        | all content in one 680px column | high
R03 | SHAPE        | OBSERVED | flat: zero radius, rules not shadows       | no border-radius anywhere | high
R04 | COLOR        | OBSERVED | paper ground, ink text, no accent surfaces  | #faf8f3 field, #1a1a1a text | high
R05 | COLOR        | OBSERVED | accent reserved for links only             | #7a2e2e appears on <a> only | high
R06 | DENSITY      | INFERRED | generous vertical rhythm, paragraph-led    | 24px paragraph spacing | medium
R07 | UX           | INFERRED | no application chrome, reading is the task | no buttons, nav, or panels | medium
```

## MAY ADAPT

Adaptation is legitimate here. Fidelity is to *principle*, not to pixels.

```
R08 | SPACING      | OBSERVED | spacing scale 8/16/24/32/48               | stated scale | high
R09 | RESPONSIVE   | OBSERVED | gutters narrow at the breakpoint          | 24px under 767px | high
R10 | IMAGERY      | ASSUMED  | product photography, product-led           | no reference image supplied | low
```

## MUST NOT COPY

The reference's identity belongs to its author. Copying it is not fidelity.

```
R11 | BRAND        | OBSERVED | do not reproduce the source's wordmark or logotype | reference brand | high
R12 | BRAND        | OBSERVED | do not lift distinctive proprietary artwork        | reference imagery | high
R13 | STRUCTURE    | INFERRED | do not import page-for-page section ordering       | reference layout | medium
```

## NEGATIVE SPACE

What the reference does **not** do. A build that adds these is diluting even
if every MUST PRESERVE rule passes. This is the anti-slop half of the contract.

```
N01 | no drop shadows
N02 | no rounded corners
N03 | no cards or panels
N04 | no pills or badges
N05 | no gradients
N06 | no background images or decoration
N07 | no application chrome
```

## AI-DEFAULT RISK

Patterns a language model reaches for by default. Presence of any is a
dilution candidate regardless of the MUST PRESERVE rules.

```
D01 | card grid
D02 | pill / badge chrome
D03 | gradient or glass surface
D04 | drop shadow for hierarchy
D05 | oversized display heading
D06 | generic hero section
D07 | invented trust signals (counts, testimonials, ratings)
```

---

## PROVENANCE

```
source          : fixtures + DESIGN.md of design-lab-corpus/editorial-longform
analysed        : 2026-10-02, deterministic static analysis
evidence gap    : no pixel specimen supplied. This contract was derived from a
                  recorded design note, NOT from a visual reference. Every
                  status above is therefore relative to the note. No claim is
                  made about fidelity to an unseen image.
verified_by     : reference-coverage.ps1 (static layer) + rendered pass (manual)
```