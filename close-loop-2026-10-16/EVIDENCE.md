# CLOSE-LOOP 2026-10-16 — the 2026-10-11/13 batch is gated for the first time

Status: gate GREEN, evidence re-derived, committed. The human approved the
commit in this session: one commit for the global batch (58956f1, pushed to
origin/main, which also carried the three earlier unpushed commits), and one
commit for this repo carrying the guard re-baseline, the green-run record, the
regenerated artefacts and this file.

## Why this pass existed

Two changes had landed in the global workbench without the aggregate gate ever
being re-run against them:

1. commit 943d178 (2026-10-12 03:08, "cut 24 duplicated lines from the
   always-loaded rules"). The gate was last green at 02:53; the commit landed at
   03:08 and nothing re-ran the suites afterwards. Four literal-phrase checks in
   verify.ps1 had asserted the pre-compression wording.
2. the uncommitted 2026-10-12/13 batch: 4 agents (debugger, designer,
   skill-router, visual-qa), 6 commands, 8 skills (incl. figma), 4 scripts,
   templates/, AGENTS.md +~30 lines (Figma/designer rules), capability-graph
   +299 lines, .gitignore, .bak retirements.

Found on 2026-10-16 by running wb-check.ps1 -Full: RED, 4 suites — verify 16
failed, truthfulness 3, outcome 4, release-v15 failed inside the aggregate run
while passing 64/64 when run alone.

## Findings -> action

| # | Finding | Evidence | Action |
|---|---------|----------|--------|
| 1 | 3 of the 4 new agents carried `permission:` blocks (debugger allow/allow, skill-router deny/ask, visual-qa allow/allow) | their frontmatter; contradicts the 2026-09-29 allow-all human decision and verify.ps1's "no permission block (no exceptions)" | blocks removed; all 11 agents now carry none |
| 2 | debugger.md used "Human decision needed" as a failure-class label | verify.ps1's old-verdict scan matched it (PowerShell -match is case-insensitive) | relabelled "Human decision blocker", the AGENTS.md section 12 vocabulary |
| 3 | figma/SKILL.md cited Figma's upstream `references/gotchas.md` inside backticks, which truthfulness T11b reads as a local path | T11b: "figma -> references/gotchas.md" | citation reworded to name the upstream file in prose; the guard keeps its teeth, the ambiguity is gone |
| 4 | agent count 7 -> 11 and skill count 70 -> 71 were exact tripwires in three suites | verify.ps1 (count + V3b), verify-truthfulness T16, verify-outcome (3 sites) | re-baselined with dated comments; the historical baselines (baseline-v2/agents.txt, baseline-v3b/*.sha256) were left untouched and the four additions are pinned beside them |
| 5 | 4 literal-phrase checks went stale from the 2026-10-12 compression reflow | verify.ps1 475-477 and 808 | regexes re-pointed at the same rules in their current wording; each pattern was tested against the live AGENTS.md text before the gate run |
| 6 | bloat headroom 713 - 695 = 18, below the approved 20 | verify.ps1 bloat guard | floor compressed 695 -> 693 by deleting a restatement of the rule inside the same Figma paragraph; bound unchanged at 713; the reversal path (+2 lines, bound 715) is recorded in the suite comment |
| 7 | service.json (plaintext service password) and cli.json were untracked but not ignored | .gitignore / git status | both ignored, with the reason |
| 8 | wb-check context labels had gone stale by hand (they said 7 agents, 51 skills) | wb-check.ps1 labels | labels now read the counts from disk |
| 9 | verify-evidence printed a permanent NOTVERIFIED for wb-audit ("no script path is known for this suite") | verify-evidence.ps1 section 3 | wb-audit added to the suite->script map as an absolute global path; the resolver now accepts both forms |

## Decisions

- HUMAN (this session, 2026-10-16): direction = close the loop and re-baseline
  the guards. That ratifies 11 agents / 71 skills as the declared baseline and a
  2-line floor trim.
- HUMAN (2026-10-16): commit approved once the gate was green — the global batch
  as one commit, this repo including the regenerated run artefacts, then push to
  origin/main.
- AI RECOMMENDED, reversible: the trim instead of a bound raise (reversal
  recorded in verify.ps1); ignoring service.json/cli.json; completing the
  verify-evidence suite map.

## Verification (fresh, this pass)

- wb-check.ps1 -Full -> TOTAL GREEN, 17/17 suites, 120,636 ms; state written.
- verify-evidence.ps1 -> 39 passed, 0 failed, 0 not-verified, exit 0.
- The five re-pointed regexes each matched the live AGENTS.md text before the
  gate run (printed True for all five).
- Post-fix greps: `permission:` blocks in agents = 0; "HUMAN DECISION NEEDED"
  across agents/skills/commands = 0.
- Parse check on every edited script: 0 errors.

## Not done, named

- Canary c07 and c12 remain FAIL: both show 0 tool calls, an empty final message
  and a timeout. That is a runner-stall signature, not behavioural evidence for
  or against the workbench; the cause was not verified here.
- release-v15 failed inside the earlier aggregate run while passing alone. It
  passed inside the aggregate in this run; the earlier stall stays unexplained
  and is recorded as a flake, not as fixed.
- Three agents pin `model: anthropic/claude-sonnet-4-6`; no other agent pins a
  model. Left as found (a behaviour difference, not a guard failure) and named.
- v4/verify-v4.ps1 is pinned to the 2026-09-30 promotion state (7 agents, 12
  skills, that era's floor hash). It is a historical harness, not part of the
  aggregate gate, and updating it would rewrite history instead of recording it.
