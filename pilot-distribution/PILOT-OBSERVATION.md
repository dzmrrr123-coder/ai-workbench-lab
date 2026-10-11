# PILOT OBSERVATION — distribution phase

What we watch, what we record, and the line we will not cross.

## 1. Scope of observation

**No telemetry.** Observation during this pilot consists of:

- output of commands the **pilot** runs and chooses to share,
- what the pilot writes in `PILOT-FEEDBACK.md`,
- trust events observed in our own verification runs.

We do not watch pilot machines. We see only what is sent to us.

## 2. Separation of concerns

| source | leads to |
| --- | --- |
| USER FEEDBACK | a human decision about product or wording |
| ENGINEERING OBSERVATION | a root-cause fix or a documented limitation |

A single user's preference never becomes a product rule automatically. Root
cause first, then a decision.

## 3. State model

| state | meaning | current |
| --- | --- | --- |
| `PACKAGE_READY` | built and verified | YES |
| `DISTRIBUTION_READY` | channel prepared and verified | YES |
| `DISTRIBUTED` | reached a real pilot machine | PARTIAL (local remote only) |
| `INSTALLED` | installed on a pilot machine | NO |
| `PILOT_VERIFIED` | install, diagnose, rollback chain confirmed on a pilot | NO |
| `PILOT_ACTIVE` | a real user is using it | NO |
| `PILOT_BLOCKED` | waiting on a human decision or external access | YES |
| `PILOT_FAILED` | something genuinely broke | NO |

No state advances without evidence for that state.

## 4. Trust events

A **TRUST EVENT** is recorded whenever a restore-point chain check fails during
pilot operation.

Required record:

- date/time,
- operation (`diagnose` / `rollback` / `repair`),
- exact message from the tool,
- action taken afterwards,
- classification.

Expected behaviour when a chain break occurs — all three must hold:

1. `rollback` **refuses** to run;
2. `diagnose` reports it as a problem needing your decision;
3. `repair` does **not** silently rewrite history.

If a chain break ever produces a successful silent rollback, that is a critical
pilot finding and distribution stops.

Status this phase: `TRUST EVENT — NONE` in distribution operations. All chain
breaks exercised were injected faults, and each failed closed.

## 5. Observation during distribution verification

| event | observed | classification |
| --- | --- | --- |
| runtime missing its core folder | refused loudly, exit 3 | expected behaviour |
| checksum mismatch (tamper simulation) | would be reported; not triggered in a real run | guard verified |
| line-ending rewrite on clone | prevented by `.gitattributes` | bug found and fixed |
| absolute-path fallback | removed from shipped runtime | bug found and fixed |
| unknown file in install | routed to human decision, not deleted | expected behaviour |
| rollback without confirmation | refused | expected behaviour |

## 6. Hard limits observed

The pilot work has not modified, and will not modify:

- the developer machine's global Workbench configuration,
- the permission model,
- the auto-repair authority set,
- the gate that decides what needs a human,
- anything that would send data outward.

If the pilot appears to require one of those, the correct action is to stop and
classify — not to change it.