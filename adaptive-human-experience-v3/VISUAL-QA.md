# VISUAL-QUALITY CHECK

Run for meaningful UI/UX change. Source inspection alone does not clear this.

## The modernity test

Not "is it pretty?" Ask:

1. Does the hierarchy become clear within ~2 seconds?
2. Does it feel intentionally designed rather than templated?
3. Is there a recognizable identity?
4. Does it avoid generic AI appearance (purple gradient, glow, card grid)?
5. Is density appropriate to the content's purpose?
6. Are interactions obvious without explanation?
7. Does typography feel current (not corporate-dashboard)?
8. Does spacing feel deliberate, or merely uniform?
9. Is every decorative element justifiable in one sentence?
10. **Does it still look good with all gradients, glow, and decoration removed?**

If (10) collapses, the system is weak. Fix the system, not the decoration.

## Per-surface checklist

- [ ] hierarchy reads in 2 seconds
- [ ] exactly one focal point
- [ ] one accent-bearing element
- [ ] typography hierarchy without giant headings
- [ ] spacing on the scale, no ad-hoc values
- [ ] surface/depth strategy consistent in this view
- [ ] shape language consistent (no random pills vs sharp cards)
- [ ] states present: default, hover, focus, active, disabled, loading, empty,
      success, error — as applicable
- [ ] focus visible and never removed
- [ ] status never color-only
- [ ] keyboard hints visible in the surface
- [ ] trust labels visually distinct (`FACT` / `ASSUMPTION` / `RECOMMENDATION`
      / `UNKNOWN`)
- [ ] empty and error states designed, not afterthoughts
- [ ] no placeholder or lorem content
- [ ] no dead controls

## Anti-slop pass (filter, not direction)

Ask: **what makes this generic?** Reject template composition, redundant
visuals, arbitrary decoration, generic AI aesthetics, excess UI chrome.

Then — mandatory — answer: **what should replace the rejected pattern?** A
filter that only deletes produces sterile minimalism, which is a different
failure. Each removal needs a stronger contextual replacement.

## Responsive

Web: 375 / 768 / 1024 / 1280. Check overflow, decision surface, panels,
navigation, long messages, empty and error states, touch targets ≥ 44px.

Terminal: 80 columns, 100–120 columns, long-content case. The decision fallback
must fit 80 columns without truncation.

## Accessibility

Keyboard navigation, focus visibility, semantic structure, contrast (WCAG 2.2
AA), reduced motion honored, no keyboard trap, state not color-only,
touch-target size.

## Reviewable evidence

| change | minimum evidence |
| --- | --- |
| copy / tokens only | diff read (+ build if assets compile) |
| layout / component | rendered view at narrowest target + desktop, plus the state set |
| interaction | drive the interaction, then a keyboard walk |
| decision surface | rendered + keyboard walk + fallback rendering |

Report skipped checks honestly. Never claim visual quality from source alone.