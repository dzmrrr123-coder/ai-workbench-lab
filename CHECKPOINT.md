# CHECKPOINT

OBJECTIVE: Add `checkpoint-check.ps1`, a validator that enforces the AGENTS.md §6 field contract on a CHECKPOINT.md file.

COMPLETED:
- none — evidence: n/a (fresh handoff; nothing implemented yet)

ACTIVE: Implement `checkpoint-check.ps1` plus three fixtures, run the four checks in the definition of done, then update this checkpoint with real results.

CHANGED:
- none yet

DECISIONS:
- D-001 → accepted — standalone root script, matching existing root scripts (`wb-check.ps1`, `verify.ps1`)
- D-002 → accepted — required field list comes from AGENTS.md §6; do not invent fields

ASSUMPTIONS:
- A-001 | target Windows PowerShell 5.1 | CI calls `powershell -ExecutionPolicy Bypass -File` | HIGH | low | yes | proceed
- A-002 | fixtures live under `fixtures/checkpoint/` | existing `fixtures/` dir; names avoid the agent/skill scans in verify.ps1 | HIGH | low | yes | proceed

BLOCKERS: NONE

EVIDENCE:
- none yet — freshness: n/a

RESUME: Create `checkpoint-check.ps1` and `fixtures/checkpoint/{valid,missing-resume,missing-evidence}.md`, run the four definition-of-done commands from the repo root, paste their actual output, then update this checkpoint.
