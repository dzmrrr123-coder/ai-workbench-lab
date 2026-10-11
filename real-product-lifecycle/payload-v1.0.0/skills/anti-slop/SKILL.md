---
name: anti-slop
description: Use when designing or reviewing interfaces to remove generic AI-looking layouts, repetitive cards, decorative noise, and inconsistent visual decisions.
---

# Anti-Slop Review

Use this skill for UI design and review when the goal is coherent, calm,
user-centered output rather than a showcase of visual tricks.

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
