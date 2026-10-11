---
name: mobile
description: Use when implementing or reviewing responsive layouts, mobile navigation, touch targets, forms, tables, overflow, or viewport behavior.
---

# Mobile-First Engineering

Design the narrow viewport first, then add enhancements only when they improve
the task. Test the smallest supported width and common tablet/desktop widths.

## Layout

- Prevent accidental horizontal overflow with deliberate wrapping, stacking,
  or scroll containers.
- Use responsive grids and flex layouts rather than fixed-width assumptions.
- Keep primary actions reachable without awkward horizontal scrolling.
- Adapt tables with a clear strategy: stack, hide secondary columns, or use a
  labelled scroll container.
- Respect safe areas and browser chrome when the application targets mobile.

## Interaction

- Make touch targets large enough for the platform and separate adjacent
  destructive actions.
- Keep form controls readable and usable without zoom.
- Do not hide essential content or actions behind hover-only behavior.
- Check keyboard, focus order, and touch behavior separately.

## Verification

Use the repository's responsive conventions and browser tooling. Check at
least one narrow mobile viewport, one intermediate viewport, and one desktop
viewport. When responsive layout is the change type, this three-viewport sweep
is the gate minimum; for other UI changes the `delivery-gate` baseline
(narrowest plus desktop) applies. Inspect console/runtime errors and report
any skipped viewport.
