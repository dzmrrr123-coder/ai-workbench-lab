# AI Workbench Lab

Development sandbox for the **Global AI Workbench** (`~/.config/opencode/`).
Nothing in this folder is application code, and no application
outside this lab is modified by workbench changes.

## Contents

| Path | Purpose |
| --- | --- |
| `REPORT.md` | V1 audit: before/after, changes, gate rules, verification |
| `REPORT-V2.md` | V2 upgrade report: 10-item format (gap map, changes, probes, risks) |
| `REPORT-V3.md` | V3 upgrade report: decision autonomy, bootstrap, preflight, continuity, canary, promotion |
| `v4/` | V4-Maximum overlay (LAB-ONLY, PROPOSED): capability graph, intent/strategy engines, memory 2.0, verification/recovery/design-V2 docs, 30-scenario benchmark, `verify-v4.ps1`, `REPORT-V4.md` — global production untouched |
| `verify.ps1` | Regression + upgrade assertions (**static**, fast) |
| `canary.ps1` | **Behavioural** canary runner: real tasks, graded on behaviour |
| `canary/scenarios.psd1` | 12 behavioural scenarios (fixture, prompt, assertions, grade) |
| `run-probes.ps1` | Older single-probe harness (superseded by `canary.ps1`, kept for history) |
| `baseline/` | Pre-V1 snapshots |
| `baseline-v2/` | Pre-V2 snapshots + `EXTERNAL-EDIT-NOTE.md` (concurrent edits, preserved) |
| `baseline-v3/` | Pre-decision-autonomy snapshots |
| `rollback-v1/` `rollback-v2/` `rollback-v3b/` | Rollback copies (AGENTS.md, config, agents, skills, harness) |
| `results/` | Evidence: V1/V2 probes, V3 r-series, `canary-*.md` + `canary-summary.md` |
| `fixtures/full-context` | Project carrying all six context documents |
| `fixtures/small-task` | Project with no context documents |
| `fixtures/no-context` | Undecided product decisions + `REQUEST.md` |
| `fixtures/tmp-project` | Empty project proving global inheritance |
| `fixtures/project-a-minimal` | README typo - FAST probe target (**consumed by c01; restore the typo after re-runs**) |
| `fixtures/project-b-ui` | PRD + DESIGN + desktop-only CSS - design/responsive target |
| `fixtures/project-c-backend` | PRD/DOMAIN-RULES/DATA-MODEL + node tests - backend target |
| `fixtures/project-d-cross` | PRD/UI-DESIGN/SECURITY/DATA-MODEL + API tests - DEEP/gate target |
| `fixtures/project-e-recommend` | Scope-only PRD, no design/data model - recommendation target |
| `fixtures/project-g-degraded` | Deliberate capability degradation (test suite cannot run; declared `edit` deny is NOT enforced) |
| `fixtures/project-h-idea-only` | Clean idea-only project - **bootstrap canary target** |
| `fixtures/project-f-empty` | **Runaway evidence.** The first c06 run scaffolded a full TypeScript app here instead of handing over a review packet. Not a probe target. |

## Re-run verification

The workbench is verified by an **aggregate gate**, not by any single suite:

```powershell
powershell -ExecutionPolicy Bypass -File wb-check.ps1 -Full
powershell -ExecutionPolicy Bypass -File verify-evidence.ps1
```

`wb-check.ps1` runs every suite in one command and writes
`wb-check-state.json`; without `-Full` it runs only the fast core suites.
`verify-evidence.ps1` re-derives that the recorded green still matches what is
on disk -- a state file is a claim, not a source.

To ask whether that ~95-second gate even needs re-running, read the recorded
state without executing anything:

```powershell
powershell -ExecutionPolicy Bypass -File wb-status.ps1
```

`wb-status.ps1` also reads back `results/canary-summary.md`, because the 12
behavioural scenarios are **not** among the 16 static suites: a green gate never
covered them. Exit `4` means the static run is green but the behavioural layer
is red or unrecorded — green by construction is not green.

A single suite can still be run alone for debugging:

```powershell
powershell -ExecutionPolicy Bypass -File verify.ps1
```

## Behavioural canary

```powershell
powershell -ExecutionPolicy Bypass -File canary.ps1 -List
powershell -ExecutionPolicy Bypass -File canary.ps1 -Only c06-empty-project-bootstrap,c09-continuation-protocol
powershell -ExecutionPolicy Bypass -File canary.ps1      # all 12 (slow: one opencode run each)
```

Scenarios are graded on behaviour from the run's own output - never on bytes of
application source. `r1-short-prompt-missing-context` (a V3 probe that never
produced evidence) is **superseded by canary `c04` + `c12`**, which cover the
same behaviour: a short prompt with thin context must produce a recommendation,
not an interview. `verify.ps1` fails if that supersession is removed from this
README.

## Notes

- `opencode run` probes use `--auto`. Since 2026-09-29 the workbench runs
  allow-all by human decision (`permission: "allow"`, no per-agent blocks),
  so there is no `deny` left to enforce — including for secrets, destructive
  commands, and commits. See REPORT-V3 §8.1 and `rollback-pre-allowall/`.
- **Verdicts**: `READY | DISCOVERY NEEDED | HUMAN REQUIRED`. The delivery gate
  uses its own vocabulary: `PASS | PASS WITH NOTES | BLOCKED | NOT VERIFIED`.
- **Per-agent `permission:` overrides project config.** A project-level
  `opencode.jsonc` cannot narrow tool access for the default agent
  (demonstrated live by `fixtures/project-g-degraded`). Do not treat a project
  config as a security control.
- **Scripts here must stay ASCII.** PowerShell 5.1 reads BOM-less files as
  ANSI, so a UTF-8 em-dash or arrow in a `.ps1`/`.psd1` breaks the parser. Match
  such characters with a wildcard (`.`) or assert on English-free anchors.
- Fixtures are disposable and intentionally defective; probes mutate them -
  restore defects after re-runs so `verify.ps1` stays reproducible.
- **Instruction-injection hazard**: any file named `AGENTS.md` inside the lab
  is auto-loaded as project instructions. Snapshots are therefore named
  `AGENTS.v*.snapshot.md`.
- Deletion is allowed (allow-all since 2026-09-29; measured, not assumed).
  Polluted fixtures are still moved aside with `Move-Item` rather than
  deleted -- this lab is not a git repo, so a deleted file has no recovery
  path, while a moved one keeps the evidence that it was polluted.
  moved aside with `Move-Item` rather than deleted.