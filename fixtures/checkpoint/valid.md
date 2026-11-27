# CHECKPOINT

OBJECTIVE: Validate a CHECKPOINT.md against the field contract in AGENTS.md section 6.

COMPLETED:
- Wrote the validator - evidence: checkpoint-check.ps1 -Path .\fixtures\checkpoint\valid.md printed PASS and exited 0
- Wrote the failing fixtures - evidence: missing-resume.md and missing-evidence.md each exited 1 with the expected reason

ACTIVE: none - fixture only

CHANGED:
- fixtures/checkpoint/valid.md - created as a conforming sample

DECISIONS:
- D-001 -> accepted - keep every field so a pass proves the checker, not the sample

ASSUMPTIONS:
- A-001 | the nine field names are fixed by the contract | AGENTS.md section 6 | HIGH | low | yes | proceed

BLOCKERS: NONE

EVIDENCE:
- valid.md passes the validator - fresh (run now) - exit 0

RESUME: none - fixture only
