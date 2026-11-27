# CHECKPOINT

OBJECTIVE: A checkpoint with one COMPLETED bullet that carries no evidence, to prove the validator names it.

COMPLETED:
- Wrote the validator - evidence: checkpoint-check.ps1 printed PASS on the valid fixture
- Wrote the failing fixtures - no check recorded for this item

ACTIVE: none - fixture only

CHANGED:
- fixtures/checkpoint/missing-evidence.md - created as a failing sample

DECISIONS:
- D-001 -> accepted - omit evidence from exactly one bullet so a failure is attributable

ASSUMPTIONS:
- A-001 | every COMPLETED bullet must carry evidence | AGENTS.md section 6 | HIGH | low | yes | proceed

BLOCKERS: NONE

EVIDENCE:
- missing-evidence.md fails the validator - fresh (run now) - exit 1, mentions evidence

RESUME: none - fixture only
