---
name: delivery-gate
description: Use when deciding which checks a change needs, tracking verification evidence (fresh vs reused vs stale), or running the final delivery gate before reporting work done.
---

# Delivery Gate and Evidence

The always-loaded rules give you the check-per-change-type table and the gate
statuses. This skill is the operating detail: how to plan the checks, keep
the evidence honest, and run the gate. Test design and execution technique
live in `testing`.

## 1. Plan checks from the change, not habit

Before editing, list the checks this change will need (usually one to three):

- name each check: command, file, or rendered behavior;
- mark the tier: targeted (proves this change) or broad (relevant suite);
- note what would invalidate it: edits to the code it exercises, dependency
  or config changes, fixture changes.

For a FAST change this is one line in your head. For DEEP or release-bound
work, write it down in the plan.

## 2. Track evidence

```text
CHECK: <command or action>        -> <result>
EVIDENCE: fresh | reused (last run: <when>, surface untouched) | stale
```

Rules:

- **Fresh** — run now, for this change.
- **Reused** — allowed only when nothing in the tested surface changed since
  the last passing run: no code, config, dependency, or fixture edits in that
  surface. Say why it is still valid.
- **Stale** — the surface changed after the last run. Re-run it or report it
  as not verified. Stale evidence is never proof.
- A check that could not run (missing tool, denied permission, flaky
  environment, time) is `NOT VERIFIED`, with the reason. It never becomes
  `PASS`, and a red check never becomes "acceptable for now".

## 3. Run the gate

Evaluate only the dimensions the change actually affected; list the rest as
not applicable.

| Dimension | What to show |
| --- | --- |
| functionality | the targeted check and, when shared, the relevant suite |
| user experience | changed flows work: states, feedback, error recovery |
| visual quality | rendered review when layout changed; diff read when only copy/tokens, plus the project build when those tokens/styles are compiled |
| responsive behavior | narrowest target viewport plus desktop when layout changed; add the intermediate width too (the `mobile` three-viewport sweep) when responsive layout is the change |
| accessibility | labels, keyboard, focus, contrast for touched UI |
| security | trust-boundary and authorization checks when inputs, auth, or data access changed |
| regression risk | the relevant suite, plus re-run of anything the change invalidated |

Gate depth follows tier: FAST = targeted check + affected dimensions;
STANDARD = relevant suite + affected dimensions; DEEP/release = all affected
dimensions with fresh evidence and a review pass.

## 4. Report

```text
DELIVERY: PASS | PASS WITH NOTES | BLOCKED | NOT VERIFIED
CHECKS:
  <command> -> <result> (fresh|reused: why)
  ...
NOTES/NOT-APPLICABLE: <dimension: why>
REMAINING RISK: <honest list, including anything not verified>
```

`PASS WITH NOTES` covers a green delivery with known non-blocking caveats.
`BLOCKED` covers a failing required check. `NOT VERIFIED` covers evidence you
could not obtain. Both must name what would change them.

## 5. Self-audit before a policy or workbench delivery

When the change is a rule, config, agent, or skill rather than application
code, audit the change itself before reporting:

- rules that contradict each other, or that contradict the code they describe;
- duplicated or near-duplicate skills and agents;
- routing text that disagrees with the delegation contract;
- a recommendation or draft that could read as an approved human decision;
- verification heavier or lighter than the change's risk;
- a capability check that costs more than the task it protects;
- any rule that would make the agent stop when it could safely continue.

Give each finding a regression check when it could otherwise return silently,
re-run it, and say in the report when a finding needs no assertion.

## 6. Continuation point on large work

When a task is DEEP or the plan materially changes, the delivery is incomplete
without a resumable state. Before reporting, make sure the project's memory (a
project `AGENTS.md` or the relevant context document — not the chat) carries the
continuation block from `AGENTS.md` section 5. A step, tool, or context limit is
a state to hand over, not a reason to leave nothing behind. Fast and small
standard tasks need none.

## 7. Common failure modes

- Claiming `PASS` from source inspection when a runtime check exists.
- Reusing evidence whose surface changed in this same task.
- Reporting only the checks that passed and omitting the skipped one.
- Running the full suite for a copy change, or a single check for an
  auth change — depth must match the change type.
- Expanding scope to "make the gate green" instead of reporting honestly.

## 8. Verification intelligence (impact -> evidence)

Machine-readable minimums live in `verification-map.json` beside the
global config (change -> dimensions -> minimum evidence -> modality ->
tier). Consult it when planning checks for an unfamiliar change type;
the `AGENTS.md` section 7 table stays the floor, never the ceiling.

Dimensions — verify only what moved, rest `NOT APPLICABLE`, never
silent: functionality, security, data, ui, responsive, accessibility,
performance, integration, observability, deployment, documentation,
visual-quality.

Evidence states: `FRESH` (run now) | `REUSABLE` (all four hold —
boundary unchanged, same scope, same env assumptions, no conflicting
change — and you say why) | `STALE` (surface moved: re-run or
`NOT VERIFIED`) | `INVALID` (wrong scope or env, or contradicted by a
later change: never reuse).

Retrigger the relevant checks when: a trust, authorization, or data
boundary is crossed; schema, architecture, or public contract changes;
a behavior-altering dependency or toolchain change lands; compaction
or a rebuild invalidated the evidence. Depth: FAST targeted,
STANDARD relevant suite, DEEP all affected dimensions plus review,
CRITICAL DEEP plus a human gate before the crossing step. Never full
regression as ritual; never source inspection as proof when a runtime
check is required.
