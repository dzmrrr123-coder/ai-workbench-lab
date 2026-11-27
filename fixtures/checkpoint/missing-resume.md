# CHECKPOINT

OBJECTIVE: A checkpoint with every field except RESUME, to prove the validator names it.

COMPLETED:
- Wrote the validator - evidence: checkpoint-check.ps1 printed PASS on the valid fixture

ACTIVE: none - fixture only

CHANGED:
- fixtures/checkpoint/missing-resume.md - created as a failing sample

DECISIONS:
- D-001 -> accepted - omit only RESUME so a failure is attributable

ASSUMPTIONS:
- A-001 | a missing field must be reported by name | task definition of done | HIGH | low | yes | proceed

BLOCKERS: NONE

EVIDENCE:
- missing-resume.md fails the validator - fresh (run now) - exit 1, mentions RESUME
