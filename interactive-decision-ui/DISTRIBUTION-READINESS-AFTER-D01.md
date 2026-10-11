# DISTRIBUTION READINESS — after D-01 (Pilot Windows-first)

Decision applied: the first pilot is **Windows-first**. This document records
what that unblocks, what it does not, and what a pilot operator would need.
LAB documentation only; nothing promoted from here into the baseline.

## 1. What the pilot can do today (all proven, real payload)

- Install the doctrine payload (23-24 files) into a user-chosen directory,
  idempotently, with manifest + registration.
- Diagnose the installation with one command: healthy / degraded / broken,
  plain language, with technical detail on demand.
- Repair the proven safe classes; refuse the human classes (X4 balanced).
- Update minor versions with a snapshot, roll back identity-checked,
  uninstall manifest-scoped with user files preserved.
- Verify integrity by manifest hashes; detect tampered manifests, traversal
  entries, out-of-scope targets.

## 2. What a pilot operator still needs (engineering, not decisions)

1. Packaging + delivery: how the payload reaches a pilot machine (archive
   or repository), plus a checksum the user can verify before install.
2. Activation step for the developer permission config: documented as a
   human step on purpose (N1 - the permission model is the operator's).
3. Snapshot trust decision: hash-chained or signed manifests so a tampered
   rollback point is detectable (the one remaining lifecycle trust gap).
4. Cross-OS validation before any non-Windows claim (currently UNKNOWN).

## 3. What the pilot must not do

- Must not promise non-Windows support.
- Must not transmit telemetry (N1: never, any mode).
- Must not auto-activate or change the developer's permission model.
- Must not auto-repair beyond the X4 AUTO classes.
- Must not re-ask an answered decision, or ask for approval twice.

## 4. Support and diagnostics during a pilot

- The single `wb diagnose` surface is the support entry point; its output is
  already beginner-readable with per-problem routes, so a pilot user can
  report one command's output instead of a technical narrative.
- Escalation to a human is expected only for the X4 HUMAN classes and for
  product/policy questions; everything else is the tool's own work.

## 5. Pilot exit criteria (proposed, evidence-driven)

- A pilot machine completes install -> diagnose -> repair -> update ->
  rollback -> uninstall with no manual file copying and no unanswered
  questions.
- Zero global mutation during the pilot (hashes recorded before/after).
- No support request that requires reading a technical dump to understand.

These are engineering acceptance criteria, not new product decisions; a
human may amend them.