# FINAL HUMAN PRODUCT DECISIONS (N1 + X1 + X4)

Decided in one human session on 2026-10-01. All three accepted as
recommended. These are the first genuinely human-owned product decisions in
the workbench program; everything inside them is now orchestrator-owned.

| ID | Decision | Chosen | Owner of what follows |
| --- | --- | --- | --- |
| N1 | Product / privacy / OS posture | Local-first, Windows-first, no telemetry | Orchestrator implements in product track |
| X1 | Diagnostic surface | One command: `wb diagnose` (+ `--detail`, `--repair`) | Orchestrator builds + verifies |
| X4 | Repair authority | Balanced (auto-safe vs human-required classes) | Orchestrator encodes + drills |

Boundary after this session: the orchestrator no longer asks for approval on
implementation detail, file placement, test strategy, wording, rollback
strategy, specialist selection, or verification order, as long as work stays
inside these three policies. A new question is asked only if a genuinely
new human-owned boundary appears (privacy/data ownership, legal/compliance,
financial commitment, credentials, irreversible major product direction).

Unchanged by this session: the developer baseline (AGENTS.md, permission
model allow-all, agents, skills), the LAB product tooling, and every prior
promotion (U1, U2, PC2 gate).