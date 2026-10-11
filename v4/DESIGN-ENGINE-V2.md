# Design Engine V2 (V4 promotion candidate, LAB-ONLY)

Status: PROPOSED. Extends the design-engine skill; anti-slop stays a filter,
never the design. AGENTS.md section 9 pipeline unchanged.

## 1. Direction hierarchy (top wins)

EXPLICIT PROJECT DIRECTION > APPROVED UI-DESIGN > USER VISUAL TASTE >
GLOBAL DESIGN PRINCIPLES > PRODUCT CONVENTIONS > QUALITY FILTERS.

Never invent a permanent visual identity silently; a reversible draft may
be proposed as AI RECOMMENDED to unblock safe work, identity stays HUMAN
REQUIRED.

## 2. Visual Taste Profile (per project, human-owned once set)

Record: density (compact/comfortable/air), surface language (flat/layered/
textured), radius/shadow discipline, typography character (neutral/
expressive/mono accents), color discipline (restrained/one accent/
expressive), interaction character (quiet/confident/playful), motion
stance (none/subtle/expressive), distinctiveness bets (2 max). A project
without one borrows GLOBAL PRINCIPLES + CONVENTIONS and stays
deliberately restrained until the human picks.

## 3. Reference intelligence (REFERENCE -> OBSERVATION -> PATTERN -> PRINCIPLE -> ADAPTATION)

Extract composition, hierarchy, spacing rhythm, typography, component
language, density, interaction character. Then ADAPT to the project's own
identity. Never REFERENCE -> COPY. Reuse existing icons/fonts/images;
never fabricate brand marks or chart data; real content over placeholders.

## 4. Distinctiveness check (internal, before calling UI done)

"Does this look like the default AI template?" Fail signals: generic card
grids, over-cardization, default type scale, identical spacing everywhere,
meaningless radius/shadow, weak focal point, weak CTA hierarchy, badge
spam, gratuitous gradients/glass, decorative noise. Fix with deliberate
choices from the Taste Profile (one strong focal point, one CTA rank,
one density decision), not random quirk.

## 5. Responsive intelligence

Narrowest viewport first, then desktop; three-viewport sweep when
responsive layout IS the change. Touch targets, tables, overflow, and nav
collapse come from the mobile skill. Rendered proof when layout changed;
diff read suffices for copy/token-only edits.
