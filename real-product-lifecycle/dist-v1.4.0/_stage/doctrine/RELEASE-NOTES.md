# RELEASE NOTES - Global AI Workbench 1.4.0

## The short version

This release makes it much harder for the assistant to claim something it did
not actually check, and no easier for it to refuse work.

Version 1.3.0 made installing one command. This version attacks a different
problem: the assistant sometimes reported results, tests, and files as facts
when it had not actually observed them. Those claims were mostly *plausible*,
which is what made them dangerous.

## What was actually wrong

Real pilot feedback showed hallucination. Inspecting the rules found concrete
holes rather than a general unease:

- **The honesty vocabulary was in the wrong place.** `FACT / ASSUMPTION /
  RECOMMENDATION / UNKNOWN` existed only in the orchestrator prompt, a
  character file, and a UI checklist. A session routed to the `general` agent —
  which can *be* the primary agent — had no honesty vocabulary at all.
- **There was no word for "I did not check".** The evidence vocabulary was
  `fresh | reused | stale` and `FRESH | REUSABLE | STALE | INVALID`. Every one
  of those presupposes a check ran, so the most common fabrication — asserting
  something with nothing behind it — had nowhere legal to go and drifted into
  `PASS`.
- **Reading the output was required for failures only.** `AGENTS.md` said
  "detect (read the real error...)". Nothing required reading a *successful*
  result, and a plausible-looking success is the easiest thing to assume.
- **A standing instruction pointed at a file that did not exist.**
  `delivery-gate` told the agent to consult `verification-map.json`. That file
  was never created. An instruction to read an absent file is a direct
  hallucination generator.
- **The strongest visual rule was unreachable.** `VISUAL-QA.md` said "never
  claim visual quality from source alone" — correctly — and was referenced from
  nowhere an agent would load.
- **The best anti-hallucination rule existed in one file.** `security.md` said
  "distinguish supported findings from speculation". It was security-only.
- **A test command that ran nothing could report green.** Nothing required
  reporting the executed count or the tests a run filtered out.
- **A checkpoint was treated as a source.** `AGENTS.md` said "verify the
  claimed state cheaply", which invites a low-cost proxy such as "the file still
  exists" in place of re-running the check.

## What changed

**A claim-state ladder in the always-loaded rules** (`AGENTS.md` 7.0):
`OBSERVED`, `VERIFIED`, `EXECUTED`, `INFERRED`, `ASSUMED`, `RECOMMENDED`,
`UNVERIFIED`, `CONTRADICTED`, `UNKNOWN`, each with the evidence it requires.
With it, explicit non-collapse rules — INFERRED is not OBSERVED, EXECUTED is not
VERIFIED, a named file is not an existing file, expected is not actual.

**Read the result, not the intention**, now applied to successes as well as
failures. A call stays `ATTEMPTED` until its output is read.

**A no-evidence state.** `NO_EVIDENCE` joins the evidence vocabulary, so a claim
with nothing behind it is expressible instead of defaulting to a pass.

**Outcome words are bound to preconditions.** `FIXED`, `PASS`, `VERIFIED`,
`TESTED`, `SAFE`, `SECURE`, `COMPLETE`, `WORKS`, `RESOLVES` each state what
evidence they require.

**Delegation preserves uncertainty.** A specialist's `likely` stays likely, `I
could not verify` stays unverified, `I recommend` stays a recommendation, and a
load-bearing claim is confirmed by re-executing the check rather than by reading
a plausible diff.

**Stale-context defense.** Prior observations, checkpoints, and memory records
are re-checked when the surface may have moved. A checkpoint is a claim, not a
source.

**Invented identifiers are prohibited.** Table, column, migration, route, model,
and config-key names that were never read cannot be reported as existing.

**Visual claims need rendering.** Spacing, contrast, focus order, overflow, and
responsive behavior are `UNVERIFIED` when the UI was not rendered.
`VISUAL-QA.md` is now named in `AGENTS.md` so it can actually be loaded.

**Capability registry is a cache.** `capability-graph.json` gained a validity
window and a rule that an `AVAILABLE` entry never discharges an evidence
requirement.

**Every agent prompt carries an evidence section**, including `general.md`,
which can be primary.

**Competing vocabularies removed.** `SOUL.md` no longer defines a second set of
labels; it defers to `AGENTS.md` 7.0 and states only how honesty should sound.

## The deliberate non-change

A truthfulness layer that makes the assistant refuse or ask instead of act is a
failure, not a win. So:

- Low-risk reversible work **stays autonomous** when the evidence is sufficient.
- Uncertainty about a detail is a reason to **look**, not a reason to stop.
- `general.md` carries an explicit autonomy clause, and the regression suite
  fails if the autonomy anchors are removed.

This is enforced as a test, not as a promise — see `truthfulness-hardening`.

## Verification

| Suite | Result |
| --- | --- |
| `verify-truthfulness.ps1` | 84/84 |
| `verify-product-core.ps1` | 71/71 |
| `verify-snapshot-chain.ps1` | 27/27 |
| `verify-relpath.ps1` | 9/9 |
| `verify-real-lifecycle.ps1` | 45/45 |
| `verify-product-track.ps1` | 25/25 |
| `verify-pilot-package.ps1` | 24/24 |
| `verify-simple-install.ps1` | 32/32 |
| `verify-pilot-smoke.ps1` | 29/29 |
| `verify-design-v3.ps1` | 50/50 |
| `verify-decision-ui.ps1` | 19/19 |

## Residual risk — stated, not hidden

No text can make a model prove it read something. Two limits of prompt-level
enforcement remain, both recorded in `truthfulness-hardening/attempts/SELF-ATTACK.md`:

1. An agent can report a plausible number it never observed. Mitigation is
   behavioural — prefer running a cheap probe over predicting.
2. A state label can be technically present while the headline sentence stays
   confident. Mitigation is the claim-keyed report block and the SOUL tone
   rule; it is not airtight.

Structural checks prove a rule is **present**, never that the model obeys it.

## Still true

- Windows only.
- Not digitally signed. The checksum proves the file is unchanged, not who
  published it.
- This is a pilot. Instructions plus diagnostics, not a complete runtime.
- Nothing is sent anywhere. No telemetry, no auto-update.