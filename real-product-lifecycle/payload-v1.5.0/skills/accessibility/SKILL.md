---
name: accessibility
description: Use when implementing or verifying accessible HTML, forms, navigation, keyboard interaction, focus states, announcements, or color contrast.
---

# Accessibility

Treat accessibility as an interaction and content requirement, not a final
checkbox. Follow the target standard and repository conventions when known;
otherwise target WCAG 2.2 AA as a practical baseline.

## Structure and content

- Use landmarks, headings, lists, labels, and native controls in a logical
  order.
- Give every form control a programmatic label and clear instructions.
- Associate errors with fields and provide a useful summary when the form has
  multiple failures.
- Use meaningful link and button text. Do not use placeholder text as a label.
- Describe meaningful images with concise alternative text; mark decorative
  images as decorative.

## Keyboard and focus

- Keep all interactive elements reachable and operable by keyboard.
- Use native semantics before custom widgets and ARIA.
- Provide a visible focus indicator with sufficient contrast.
- Do not use positive tabindex except where a documented focus order requires
  it. Manage modals, menus, and dynamic errors deliberately.
- Respect reduced-motion and zoom/text-size needs where applicable.

## Visual and dynamic behavior

- Meet contrast requirements for text, controls, focus indicators, and state
  indicators. Never communicate status by color alone.
- Announce meaningful asynchronous updates with an appropriate live region.
- Avoid timeouts that remove user input or make tasks impossible.
- Verify with keyboard navigation and a rendered accessibility snapshot when
  the surface supports them.

Report the standard, checks performed, and unresolved barriers.
