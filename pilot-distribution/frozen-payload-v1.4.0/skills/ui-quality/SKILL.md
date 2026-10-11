---
name: ui-quality
description: Use when creating or changing UI, views, components, styling, layout, or visual design; applies a coherent design system, responsive behavior, semantic markup, and polished states.
---

# UI Quality

Use the repository's existing visual language and component system first. Load
framework-specific guidance only after detecting the stack; Blade, Tailwind,
daisyUI, React, Vue, and other examples are conditional, not universal.

## Design and layout

- Use one coherent hierarchy: page title, section, then content.
- Prefer existing components and tokens before introducing new patterns.
- Use mobile-first layouts and deliberate tablet/desktop enhancements.
- Keep spacing, radius, typography, and status treatments consistent.
- Avoid generic dashboard decoration, gratuitous gradients, excessive cards,
  arbitrary colors, and animation without a user benefit.
- Do not use placeholder or lorem ipsum content in finished work.

## Components and states

- Prefer semantic HTML and the repository's component library.
- Provide one clear primary action per region; use neutral secondary actions.
- Give forms associated labels, clear instructions, and inline error recovery.
- Represent status with text and/or iconography, not color alone.
- Consider default, hover, focus, disabled, loading, empty, success, and error
  states where the interaction can produce them.

## Verification

- Check the narrowest common viewport and a normal desktop viewport.
- Inspect rendered output when behavior, layout, or accessibility matters.
- Use the repository's build and test commands after changing frontend assets.
- Report any browser limitations instead of claiming an unperformed check.

For the surrounding workflow — reading design context, reasoning about a
screen before editing, and reviewing what rendered — load `design-engine`.
For which checks the change requires and the final delivery gate, load
`delivery-gate`.
