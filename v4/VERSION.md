# Workbench V4-Maximum (LAB-ONLY) — Version + Canary Discipline

Version: 4.0.0-lab (2026-09-29). Baseline: global AGENTS.md 671 lines
(hash C1578129EF8B9F6ECAA68DF92FBF3DD63A82122DF6B5A2AE123F5EC656FE7C03),
opencode.jsonc allow-all posture, 7 agents / 12 skills. Snapshots in
v4/baseline-v4/. NOTHING global was modified; promotion needs explicit
human approval.

## Contents

| Artifact | Spec sections | Status |
| --- | --- | --- |
| CAPABILITY-GRAPH.json | 1, 2, 10, 11, 12, 25 | PROPOSED |
| INTENT-ENGINE.md | 3, 35, 36, 44 | PROPOSED |
| STRATEGY-ENGINE.md | 7, 8, 9, 16, 34 | PROPOSED |
| MEMORY-2.0.md | 4, 5, 17, 18, 37, 38 | PROPOSED |
| VERIFICATION-INTELLIGENCE.md | 10, 11, 21, 22, 30 | PROPOSED (+ self-audit 23) |
| RECOVERY-ENGINE.md | 12, 24, 25, 31, 32 | PROPOSED |
| DESIGN-ENGINE-V2.md | 13, 14, 15 | PROPOSED |
| LEARNING-LOOP.md | 2, 6, 19, 20, 26, 27, 28, 29, 39 | PROPOSED |
| BENCHMARK-V2.psd1 | 33 | PROPOSED |
| verify-v4.ps1 | 40, 41 | lab harness |

Sections 0/42/43/45/46/47 are satisfied by process: audit-first,
extend-not-rebuild, lab-only, no commit, this report.

## UX contract (43)

Senior engineer partner, not form wizard: infer what is inferable,
recommend the reversible, ask only the human-owned. No internal-mechanism
lectures, no progress spam, no approval theater on trivia.

## Canary-first discipline (41)

AUDIT -> DESIGN -> IMPLEMENT (lab) -> UNIT VALIDATION (verify-v4) ->
BENCHMARK (reuse canary evidence + static checks) -> SELF-AUDIT -> CANARY
subset -> REGRESSION (verify.ps1) -> REVIEW -> PROMOTE (human approval).
Rollback: v4/baseline-v4/ + git-untracked lab files removable with
Move-Item (deletion denied at permission layer); global config untouched
so no global rollback needed.

## Changelog

- 4.0.0-lab: initial V4 overlay (9 docs + graph + benchmark + harness).
