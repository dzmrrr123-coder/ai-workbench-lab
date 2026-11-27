# CHECKPOINT

OBJECTIVE: Add `checkpoint-check.ps1`, a validator that enforces the AGENTS.md §6 field contract on a CHECKPOINT.md file.

COMPLETED:
- Added `checkpoint-check.ps1` — evidence: all four definition-of-done runs below; the valid fixture and the template print `PASS` and exit 0, the two failing fixtures exit 1 and name the defect
- Added `fixtures/checkpoint/valid.md` — evidence: `checkpoint-check.ps1 -Path .\fixtures\checkpoint\valid.md` → `PASS: .\fixtures\checkpoint\valid.md`, exit 0 (fresh)
- Added `fixtures/checkpoint/missing-resume.md` — evidence: validator → `FAIL: missing required field: RESUME`, exit 1 (fresh)
- Added `fixtures/checkpoint/missing-evidence.md` — evidence: validator → `FAIL: COMPLETED bullet without 'evidence:' (line 7): - Wrote the failing fixtures ...`, exit 1 (fresh)
- Probed the edges — evidence: missing file → `FAIL: checkpoint file not found`, exit 1; empty file → nine field failures, exit 1; empty `RESUME:` → named failure, exit 1; uppercase `EVIDENCE:` → PASS; evidence-less bullet outside COMPLETED → PASS (fresh)
- Committed the validator and fixtures — evidence: `git show --stat 8e03be1` → 4 files changed, 180 insertions

ACTIVE: none - task complete

CHANGED:
- `checkpoint-check.ps1` - new validator (root script, no dependencies, PowerShell 5.1)
- `fixtures/checkpoint/valid.md`, `fixtures/checkpoint/missing-resume.md`, `fixtures/checkpoint/missing-evidence.md` - new fixtures
- `CHECKPOINT.md` - this update

DECISIONS:
- D-001 -> accepted - standalone root script, matching existing root scripts (`wb-check.ps1`, `verify.ps1`)
- D-002 -> accepted - required field list comes from AGENTS.md §6; do not invent fields
- D-003 -> accepted - fixtures were force-added (`git add -f`) because `.gitignore` ignores `fixtures/` wholesale; three small markdown files at exact paths, reversible with `git rm --cached`
- D-004 -> accepted - field lines match the uppercase contract names case-sensitively at column 0, with optional whitespace before `:`; `evidence:` inside COMPLETED is case-insensitive as specified

ASSUMPTIONS:
- A-001 | target Windows PowerShell 5.1 | ran under 5.1.26100.9818 | HIGH | low | yes | proceed
- A-002 | fixtures live under `fixtures/checkpoint/` | that directory did not exist in this worktree (`fixtures/` is gitignored and not copied); created it | HIGH | low | yes | proceed
- A-003 | field contract is the nine fields in AGENTS.md §6 | AGENTS.md is not tracked in this worktree; the contract text came from the project instructions injected into the session and the task brief, which agree | HIGH | low | yes | proceed

BLOCKERS: NONE

EVIDENCE:
- `checkpoint-check.ps1 -Path .\fixtures\checkpoint\valid.md` - fresh (run now) - `PASS: .\fixtures\checkpoint\valid.md`, exit 0
- `checkpoint-check.ps1 -Path .\fixtures\checkpoint\missing-resume.md` - fresh (run now) - `FAIL: missing required field: RESUME`, exit 1
- `checkpoint-check.ps1 -Path .\fixtures\checkpoint\missing-evidence.md` - fresh (run now) - `FAIL: COMPLETED bullet without 'evidence:' (line 7)`, exit 1
- `checkpoint-check.ps1 -Path .\CHECKPOINT.template.md` - fresh (run now) - `PASS: .\CHECKPOINT.template.md`, exit 0
- edge probes: missing file, empty file, empty RESUME, uppercase EVIDENCE, evidence-less bullet outside COMPLETED - fresh (run now) - each behaved as specified

RESUME: none - task complete
