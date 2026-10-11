# DESIGN.md — Tidepool (mobile-first consumer)

Recorded design direction. Human-approved for this corpus fixture.
Tokens are declared as key/value pairs.

## Direction

Single-column mobile-first task app for recording tide readings. Calm, high
contrast for outdoor glare, large touch targets for wet hands.

density: single column, generous
signature: the reading scale
elevation: flat with hairline rules
radius: { sm: 8px, md: 12px, pill: reserved-for-status-only }
spacing: { base: 8px, scale: [8px, 16px, 24px, 32px, 48px] }

colors:
  canvas: "#f7f9fa"
  surface: "#ffffff"
  border: "#c9d1d6"
  text: "#14212b"
  text-muted: "#4a5b68"
  accent: "#0b5d4f"
  focus: "#0b5d4f"
  success: "#1b6b3a"
  warning: "#8a5a00"
  danger: "#96261f"

typography:
  base: 18px
  table-cells: 18px

breakpoints:
  narrow: 0–767px, single column, 16px gutters
  wide: 768px and up, centred at 720px

components:
  primary-action: one filled accent button, minimum 48px tall
  status: text plus pill, never colour alone

states:
  default, focus, primary action pressed, empty list