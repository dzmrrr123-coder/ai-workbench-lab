# X1 DECISION — Diagnostic Surface

Decision: **Option B — unified single command `wb diagnose`**
Decided by: human (product owner), 2026-10-01, this session.
Status: ACCEPTED (human). Implementation: LAB product track.

## Rationale
The diagnostic vocabulary is already proven in LAB (HEALTHY / DEGRADED /
BROKEN, plus per-finding "AI can repair safely / needs your approval /
cannot be auto-repaired", plus fact-vs-guess labels). One command keeps one
output shape, one vocabulary, and one place to maintain. Splitting it into
`doctor` + `health` creates two surfaces that must stay consistent forever.

## Chosen surface

One entry point, progressive disclosure via flags:

- `wb diagnose` — default. Plain, result-first: status, one-line summary,
  what the user must do (usually nothing), and per-problem route.
- `wb diagnose --detail` — appends technical detail: area, severity,
  FACT/GUESS, recovery class, AI-fixable flag.
- `wb diagnose --repair` — runs only the repairs approved under X4, then
  re-diagnoses and reports the outcome.

Rules:
- Never hide uncertainty; never turn BLOCKED / NOT VERIFIED into PASS.
- Default output must be readable by a beginner (no internal jargon in the
  first lines); detail is one level below, never dumped by default.
- If the system can fix it itself, the tool does it (with `--repair`) or says
  plainly that it can, instead of instructing the user to do it.

## Consequences
- One command to learn, one vocabulary, one maintenance surface.
- Advanced users get depth on demand without a second tool.
- Doctor internals stay reusable; the CLI is a thin, testable wrapper.

## Explicitly rejected
- Two commands (`doctor` + `health`): two shapes to keep in sync for no
  beginner benefit.
- Simple CLI + hidden technical mode: rejected as equivalent to the chosen
  surface but less explicit.

## Implementation implications
- Build `wb diagnose` as a thin wrapper over the proven doctor/repair
  modules in the LAB product track.
- Must support: clean install, broken install, degraded install, missing
  target, unsafe/out-of-scope target, and `--repair` outcomes.
- No global baseline change required.