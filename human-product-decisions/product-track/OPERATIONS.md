# PRODUCT TRACK — OPERATIONS GUIDE (post N1/X1/X4)

LAB-ONLY prototype of the product surface. The developer baseline (global
config) is untouched by anything in this folder.

## What this is

A thin command over the already-proven installer/doctor/repair modules, in
three parts:

- `wb.ps1` — the diagnostic surface (X1) and repair authority (X4).
- `verify-product-track.ps1` — 25 checks proving the surface behaves.
- Decisions: `../N1-DECISION.md`, `../X1-DECISION.md`, `../X4-DECISION.md`.

## For beginners

Check whether everything is fine:

  powershell -ExecutionPolicy Bypass -File wb.ps1 diagnose

Read the first two lines. That is the whole answer:

  STATUS: HEALTHY     -> nothing to do
  STATUS: DEGRADED    -> still usable, see the warnings
  STATUS: BROKEN      -> something must be fixed before use

If it says it can fix something safely, let it fix it:

  powershell -ExecutionPolicy Bypass -File wb.ps1 diagnose --repair

If something says "needs your decision", the tool refuses to guess. That is
intentional: data value, permissions, and anything irreversible are yours to
decide, not the tool's.

## For advanced users

  ... wb.ps1 diagnose --detail

adds the technical layer: area, severity, FACT or GUESS, recovery class, and
the X4 authority map (AUTO vs HUMAN for each finding).

## Boundaries (from the human decisions)

- N1: local-first, Windows-first, no telemetry ever, no hidden data
  transmission, no cross-OS support claim until proven.
- X1: one command, plain by default, detail on demand, never hides
  uncertainty, never converts BLOCKED into PASS.
- X4: balanced authority. AUTO = missing/mismatched file, corrupt config,
  stale lock, derived state rebuild, bounded in-target rollback, own-temp
  cleanup. HUMAN = user data semantics, permissions, corrupt identity,
  unsafe/tampered paths, version-major changes, anything outside target.

## What it will never do

- Touch the global workbench configuration.
- Touch files outside the installation target and its disposable self-test
  root.
- Rebuild a corrupt installation identity silently.
- Delete user files.
- Send anything anywhere.

Verified by: `verify-product-track.ps1` (25/25), plus the untouched
product-core harness (71/71) and the global regression suites (435/435,
186/186).