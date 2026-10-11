> Relationship to `antislop`: this workbench also carries the fuller
> `antislop` skill (38 numbered rules R-01..R-38, Delivery Gate, Liveliness
> Toolkit) plus `antislop-ui`, `antislop-copywriting`, `antislop-human`,
> `antislop-layoutmobile`, and `antislop-code`. Prefer those for rule-level
> audits and any work that cites R-XX rules; keep this skill as the quick
> checklist. `antislop` owns the direction; this file stays a filter.

## Filter, not direction

Anti-slop answers one question: **what makes this design generic?** It is never
the style a project should adopt. Running it as a direction produces sterile
minimalism, which is a different failure.

Apply it in this order:

1. Name the generic pattern being removed.
2. **Answer, mandatorily: what should replace it?** A stronger contextual
   alternative, not merely an absence.
3. Reject: template composition, visual redundancy, arbitrary decoration,
   generic AI aesthetics (purple/indigo gradient, glow, glassmorphism, card
   grids, oversized headings, badge spam, fake metrics), and excess UI chrome.

Common replacements: card grid -> one ordered list or grouped rows; gradient
accent -> one restrained accent used once; oversized heading -> strong type
hierarchy at a normal scale; missing empty state -> designed empty state that
teaches the next action.

## Keep

- A small set of intentional layout and hierarchy choices.
- Consistent component, spacing, typography, radius, and color decisions.
- Content hierarchy that reflects the user's task and available actions.
- Useful feedback, status, and recovery paths.

## Remove

- Repeated identical cards with arbitrary icons or gradients.
- Decorative shapes, glass effects, and animation that do not aid scanning.
- Tiny text, cramped controls, low-contrast colors, and arbitrary spacing.
- Placeholder copy, fake metrics, and controls that do nothing.
- Duplicated patterns that should be one reusable component.

## Review questions

1. Does every visual element help the user understand or complete a task?
2. Is the primary action obvious at the relevant viewport?
3. Are status, error, and empty states useful and understandable?
4. Does the result match the repository's existing design language?
5. Can unnecessary CSS, markup, JavaScript, and dependencies be removed?
