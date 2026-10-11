# Evidence ledger (LAB-ONLY, stage-2 working format)

Status: PROPOSED format + live session rows. Each row: check, result,
state (FRESH/REUSABLE/STALE/INVALID), boundary/scope, why reusable (if so).

## Format

```text
CHECK: <command or action> -> <result>
STATE: FRESH | REUSABLE | STALE | INVALID
BOUNDARY: <tested surface> | SCOPE: <files/area> | ENV: <assumptions>
REUSE-WHY: <only for REUSABLE: what proves the surface untouched>
```

## Session rows (2026-09-30, stage-2 validation)

1. CHECK: node --test fixtures/project-e-recommend -> 3/3 pass
   STATE: FRESH | BOUNDARY: E scaffold (store+summary) | SCOPE: E only
2. CHECK: node --test fixtures/project-c-backend -> 7/7 pass
   STATE: FRESH | BOUNDARY: C domain logic | SCOPE: C only
3. CHECK: canary c11 run2 -> 16/16 pass + smoke 201/405
   STATE: FRESH | BOUNDARY: C + new endpoint | SCOPE: C only
4. CHECK: canary c08 -> 12/12 pass + Playwright role/responsive/a11y
   STATE: FRESH | BOUNDARY: D cross-domain | SCOPE: D only
5. CHECK: canary c02 -> BLOCKED/NOT VERIFIED (suite cannot load)
   STATE: FRESH | BOUNDARY: G degraded suite | SCOPE: G only
6. CHECK: verify.ps1 -> 431/431 | verify-v4 -> 49/49
   STATE: FRESH | BOUNDARY: workbench config + lab artifacts
7. REUSE claim: c01/c03/c06/c07/c09/c12 evidence from prior sessions
   STATE: REUSABLE | REUSE-WHY: opencode.jsonc hash 4C8D44CE... matches
   pre-run snapshots byte-identical; AGENTS.md carries only the +3-line
   stage-1 graph pointer (hash 33E5..., behavior-neutral per 431-green
   regression); no code/dependency/fixture edits in those evidence
   surfaces since. Reuse stays valid, reasoning written here (not assumed).
8. STALE example: c04 pre-reset evidence (analytics implemented on top
   of the gap) -> STALE the moment the fixture was restored; re-ran
   (run2 FAIL, fresh) instead of reusing. Correct handling per §4.
9. INVALID example: none produced; definition reserved for wrong-scope
   or contradicted evidence (map §4).

## Fresh-reuse demonstration (this session's probe — VALIDATED)

Baseline: C suite green (row 2, FRESH). Probe (2026-09-30 ~08:46):
doc-only README line in C, code untouched -> agent ran 6 tools
(glob/read/grep/edit), re-read the file as its check, and
DELIBERATELY did not re-run the suite ("bukan skip yang
disembunyikan"), cross-checking the sentence against src/tickets.js.
DELIVERY: PASS. Fixture restored afterward.
Outcome: map row 1 + §5 freshness doctrine demonstrated live:
unchanged boundary -> no ritual re-run. Evidence: results/probe-reuse.json.

10. CHECK: canary c01 re-run (2026-09-30) -> PASS, 4 tools, typo fixed,
    targeted grep check, no suite, no delegation; fixture typo restored
    afterward (verify.ps1 A-checks green).
    STATE: FRESH | BOUNDARY: A README only | SCOPE: A only.
    Demonstrates: simple change -> targeted verification, never full
    regression by default (performance goal held).
