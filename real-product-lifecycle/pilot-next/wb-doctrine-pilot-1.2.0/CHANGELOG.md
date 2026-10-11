# Release notes - Global AI Workbench 1.2.0

Built from the current global baseline. Includes Design Intelligence V3,
Workbench SOUL, adaptive user behaviour, and the decision-routing rule that
1.1.0 shipped an earlier revision of.

## Decision routing (Human communication)

- Every human decision routes by class through one surface: `AI_INFERRED`
  decides silently, `AI_RECOMMENDED` decides and records the assumption,
  bounded `HUMAN_REQUIRED` uses the interactive selector with a numbered-text
  fallback, unbounded `HUMAN_REQUIRED` asks in plain text.
- No per-feature decision menus.
- Cancelling is `USER_CANCELLED`, never approval.
- Each decision is carried as one record and answered once: no re-ask, no
  second confirmation.

## Voice and character

- The Workbench answers as a calm, practical, proactive senior engineer.
- Explains at the level the user is working at, inferred from evidence rather
  than a self-classification question.
- Recommendations carry a position, a reason, and a trade-off, then proceed.

## Design intelligence

- `design-engine/DESIGN.md` - canonical visual source: tokens plus rationale,
  negative constraints, one signature element, one accent per view.
- `design-engine/SOUL.md` - voice, user adaptation, question budget,
  recommendation doctrine, and output integrity.
- `design-engine/VISUAL-QA.md` - the modernity test, the per-surface
  checklist, and the evidence each change type requires.
- `design-engine/DESIGN-SYNTHESIS.md` - the reference study: what was adopted,
  what deliberately was not, and why.
- `anti-slop` is a filter with a mandatory replacement step, not a style to
  copy.

## Output integrity

- Replies close short, never expose drafting notes, never invent citations,
  and never restart a numbered list.
- This reduces the conditions behind a known tail-degeneration fault in long
  replies. It does not claim to eliminate it; the underlying cause sits in the
  inference layer.

## Product runtime

- `wb diagnose`, `wb install`, `wb repair`, `wb snapshot`, `wb rollback`,
  `wb uninstall`.
- Destructive verbs require `-Confirm`.
- Unknown files are routed to a human decision instead of being deleted.
- Snapshot restore points are hash-chained and rollback fails closed on a
  broken chain.

## Fixed in this release

- **Installer path corruption on short (8.3) paths.** Installing from a payload
  path in short form produced a nested layout - the whole payload landed one
  level too deep - while still reporting `INSTALLED` and `HEALTHY`. The cause
  was a relative-path calculation that mixed a short base path with the long
  path returned by directory enumeration. Both sides are now canonicalized
  through one helper, used everywhere that comparison happens. A regression
  test reproduces the original failure and proves the old calculation was
  wrong.

## Verified at packaging

verify 443/443, verify-v4 204/204, product-core 71/71, product-track 25/25,
lifecycle drills 14/14, real lifecycle 45/45, snapshot chain 27/27, decision
UI 19/19, design doctrine 50/50, release verification 46/46.

## Known limitations

- Windows only. Not tested on macOS or Linux.
- The package is unsigned: the checksum proves the file is unchanged, not that
  it is authentically from the publisher. Repository access control is the only
  publisher control.
- Removing the newest restore point cannot be distinguished from retention
  pruning.
- The Workbench has no native web surface, so the flagship decision surface has
  no rendered screenshot. Its behaviour is proven; its appearance is not.
- This payload ships doctrine and diagnostics. It does not install a full
  assistant runtime.