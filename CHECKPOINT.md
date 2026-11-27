# CHECKPOINT

OBJECTIVE: Add `checkpoint-check.ps1`, a validator that enforces the AGENTS.md §6 field contract on a CHECKPOINT.md file.

COMPLETED:
- Added `checkpoint-check.ps1` — evidence: all four definition-of-done runs below; the valid fixture and the template print `PASS` and exit 0, the two failing fixtures exit 1 and name the defect
- Added `fixtures/checkpoint/valid.md` — evidence: `checkpoint-check.ps1 -Path .\fixtures\checkpoint\valid.md` → `PASS: .\fixtures\checkpoint\valid.md`, exit 0 (fresh)
- Added `fixtures/checkpoint/missing-resume.md` — evidence: validator → `FAIL: missing required field: RESUME`, exit 1 (fresh)
- Added `fixtures/checkpoint/missing-evidence.md` — evidence: validator → `FAIL: COMPLETED bullet without 'evidence:' (line 7): - Wrote the failing fixtures ...`, exit 1 (fresh)
- Probed the edges — evidence: missing file → `FAIL: checkpoint file not found`, exit 1; empty file → nine field failures, exit 1; empty `RESUME:` → named failure, exit 1; uppercase `EVIDENCE:` → PASS; evidence-less bullet outside COMPLETED → PASS (fresh)
- Committed the validator and fixtures — evidence: `git show --stat 8e03be1` → 4 files changed, 180 insertions
- Independent verification round (fresh agent, pwsh 7.4.6 on Linux, no trust of prior claims) — evidence: all four DoD commands rerun, same outputs and exit codes as above
- Adversarial round found three defects in the bullet check — evidence: `fixtures/checkpoint/indented-bullet.md` printed `PASS` exit 0 before the fix (indented bullet escaped the check); `fixtures/checkpoint/empty-evidence.md` printed `PASS` exit 0 before the fix (bare `evidence:` counted as proof); `fixtures/checkpoint/continuation-evidence.md` printed `FAIL` exit 1 before the fix (evidence on a wrapped continuation line rejected)
- Fixed the bullet rule — evidence: post-fix runs below; the fix treats any indented `- ` line as a bullet, scans the whole bullet block including continuation lines, and requires non-whitespace after `evidence:`
- Fixed the empty-COMPLETED-block crash introduced by that bullet rewrite (PR #1 review) — evidence: `fixtures/checkpoint/completed-last.md` threw `InvalidOperation: ... You cannot call a method on a null-valued expression.` at line 105, exit 1 before the fix; after the fix it prints seven `FAIL: missing required field: ...` lines and exits 1 with no exception
- Added `fixtures/checkpoint/completed-last.md` — evidence: pre-fix run above (raw exception, exit 1) and post-fix run in EVIDENCE; COMPLETED is the literal last line, so the field block is empty
- Reran all fixtures plus template and the project CHECKPOINT — evidence: six pre-existing fixtures unchanged (2 PASS / 4 FAIL with the same messages as before), `completed-last.md` and `CHECKPOINT.md` and `CHECKPOINT.template.md` PASS or fail cleanly, no exception anywhere
- Merged PR #1 into `handoff/checkpoint-validator` after the local agent re-verified the fix — evidence: merge commit `acdd382` (`gh pr view 1 --json state,mergeCommit` → `MERGED`), PR branch `mini-code/checkpoint-validator-fixes` deleted
- Re-ran all eight fixtures and the template on the merged tree under Windows PowerShell 5.1 — evidence: `valid` PASS/0, `missing-resume` FAIL/1, `missing-evidence` FAIL/1, `indented-bullet` FAIL/1, `empty-evidence` FAIL/1, `continuation-evidence` PASS/0, `completed-last` seven field FAILs/1, `CHECKPOINT.template.md` PASS/0; no exception

ACTIVE: none - merged and verified

CHANGED:
- `checkpoint-check.ps1` - new validator (root script, no dependencies, PowerShell 5.1); bullet rule rewritten in the verification round: indented `- ` lines are bullets, bullet blocks include wrapped continuation lines, `evidence:` must have non-whitespace after the colon
- `checkpoint-check.ps1` - COMPLETED block loop changed from `foreach ($i in ($start..($end - 1)))` to `for ($i = $start; $i -lt $end; $i++)`; when COMPLETED was the last field, `$start` equalled `$end`, PowerShell iterated the *descending* range `$start..($end - 1)`, `$lines[$i]` went past the end and was `$null`, and `$line.TrimStart()` threw under `$ErrorActionPreference = "Stop"`
- `fixtures/checkpoint/valid.md`, `fixtures/checkpoint/missing-resume.md`, `fixtures/checkpoint/missing-evidence.md` - new fixtures
- `fixtures/checkpoint/indented-bullet.md`, `fixtures/checkpoint/empty-evidence.md`, `fixtures/checkpoint/continuation-evidence.md` - fixtures added by the verification round, one per defect, each recorded failing before the fix
- `fixtures/checkpoint/completed-last.md` - new fixture for the empty-COMPLETED-block crash, recorded failing before the fix
- `CHECKPOINT.md` - this update

DECISIONS:
- D-001 -> accepted - standalone root script, matching existing root scripts (`wb-check.ps1`, `verify.ps1`)
- D-002 -> accepted - required field list comes from AGENTS.md §6; do not invent fields
- D-003 -> accepted - fixtures were force-added (`git add -f`) because `.gitignore` ignores `fixtures/` wholesale; three small markdown files at exact paths, reversible with `git rm --cached`
- D-004 -> accepted - field lines match the uppercase contract names case-sensitively at column 0, with optional whitespace before `:`; `evidence:` inside COMPLETED is case-insensitive as specified
- D-005 -> accepted - fix the loop bound rather than guarding `$line` against `$null`: an ascending `for` loop expresses "from the line after the field to the boundary" directly, and a null guard would have hidden any future index mistake

ASSUMPTIONS:
- A-001 | target Windows PowerShell 5.1 | original round and the post-merge re-run ran under 5.1.26100.9818; the remote verification round ran pwsh 7.4.6 only, because no Windows host exists in that clone | HIGH | low | yes | proceed
- A-002 | fixtures live under `fixtures/checkpoint/` | that directory did not exist in the remote worktree (`fixtures/` is gitignored and not copied); created it | HIGH | low | yes | proceed
- A-003 | field contract is the nine fields in AGENTS.md §6 | AGENTS.md is now tracked (commit `bf9cb02`), so a clone carries the contract; the remote round had only the injected project instructions and the task brief, which agree | HIGH | low | yes | proceed

BLOCKERS: NONE

EVIDENCE:
- `checkpoint-check.ps1 -Path .\fixtures\checkpoint\valid.md` - fresh (run now) - `PASS: ./fixtures/checkpoint/valid.md`, exit 0
- `checkpoint-check.ps1 -Path .\fixtures\checkpoint\missing-resume.md` - fresh (run now) - `FAIL: missing required field: RESUME`, exit 1
- `checkpoint-check.ps1 -Path .\fixtures\checkpoint\missing-evidence.md` - fresh (run now) - `FAIL: COMPLETED bullet without 'evidence:' (line 7)`, exit 1
- `checkpoint-check.ps1 -Path .\fixtures\checkpoint\empty-evidence.md` - fresh (run now) - `FAIL: COMPLETED bullet without 'evidence:' (line 6)`, exit 1
- `checkpoint-check.ps1 -Path .\fixtures\checkpoint\indented-bullet.md` - fresh (run now) - `FAIL: COMPLETED bullet without 'evidence:' (line 7)`, exit 1
- `checkpoint-check.ps1 -Path .\fixtures\checkpoint\continuation-evidence.md` - fresh (run now) - `PASS`, exit 0
- `checkpoint-check.ps1 -Path .\fixtures\checkpoint\completed-last.md` - fresh (run now, post-fix) - seven `FAIL: missing required field:` lines (ACTIVE, CHANGED, DECISIONS, ASSUMPTIONS, BLOCKERS, EVIDENCE, RESUME), exit 1; pre-fix it threw `You cannot call a method on a null-valued expression.` at line 105, exit 1
- `checkpoint-check.ps1 -Path .\CHECKPOINT.template.md` and `-Path .\CHECKPOINT.md` - fresh (run now) - `PASS`, exit 0
- neighbouring edge probes post-fix - fresh (run now) - `COMPLETED:` only → eight field failures, exit 1; CRLF `COMPLETED:` last → seven field failures, exit 1; bullet with evidence and no trailing newline → field failures only, exit 1; empty block followed by `ACTIVE:` → six field failures, exit 1; trailing blank lines after `COMPLETED:` → seven field failures, exit 1; no exception in any case
- environment difference - the prior rounds ran Windows PowerShell 5.1; this round ran pwsh 7.4.6 on Linux with identical results on the pre-existing fixtures
- merged-tree re-run - fresh (run now, after merge `acdd382`) - all eight fixtures and the template behave as listed above under Windows PowerShell 5.1, exit codes 0/1, no exception

RESUME: none - task merged. Optional next step: push `main` once the GitHub token has the `workflow` scope (`gh auth refresh -h github.com -s workflow`), then set the default branch back to `main`.
