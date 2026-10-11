# RELEASE GATE — which suites must be green before packaging

Added 2026-10-02 after finding **R1**: the anti-bloat guard in `verify.ps1`
was RED (`812 lines` vs a `675` bound) and v1.4.0 shipped anyway.

## Why this file exists

`truthfulness-hardening/REPORT.md` §6 listed 12 green suites totalling
475/475. `verify.ps1` was **not** one of them, and `verify-release-v14.ps1`
does not invoke it. The suite holding the bloat guard was never run before the
release was declared verified — so a guard that nobody executes shipped as a
green release. **A guard no release runs is a decoration.**

This is the same class of failure the Truth Engine exists to prevent: a
well-formatted claim whose evidence set was incomplete.

## The rule

Before a release is declared verified, these must be run **and read**, and
their results recorded in the release report:

| Suite | Holds | Must be green |
| --- | --- | --- |
| `verify.ps1` | **floor bloat guard**, agent anti-fabrication anchors, duplicate headings, canary manifest integrity | yes |
| `verify-reality.ps1` | the rendered-reality detectors (composited contrast, overflow, breakpoint reality) — validates the instrument, not a product | yes |
| `verify-truthfulness.ps1` | the 84 claim-ladder / autonomy / dangling-reference checks | yes |
| `verify-outcome.ps1` | this phase's overlay checks + anti-bloat headroom + autonomy counterweight | yes |
| `verify-product-core.ps1` | product boundary, install/repair identity | yes |
| `verify-release-vN.ps1` | the release's own packaging/install/rollback | yes |

## Rules for the evidence itself

1. **A suite that was not run is `NOT VERIFIED`, never omitted.** Listing 12
   green suites and leaving the one that holds the guard out is a
   misrepresentation by selection, even when every listed suite passed.
2. **The floor guard must have headroom.** `verify.ps1` asserts 20 lines of
   required headroom between the bound and the floor. A bound equal to the
   current file size cannot fail, so it would not be a guard.
   **History:** this rule and the code contradicted each other from the moment
   the rule was written — `verify.ps1` carried the opposite instruction
   ("slack is deliberately NOT required") and the floor sat exactly on its
   bound (834 = 834, zero headroom). Resolved by human decision D2 on
   2026-10-02: the floor was compressed 834 → 828 (whitespace only, zero
   characters removed), the bound raised to 850, and the headroom assertion
   added in **both** `verify.ps1` and `verify-outcome.ps1`. The guard was then
   proved to bite: at floor 832 (headroom 18) the headroom checks go red in
   both suites while the bound check stays green — so it is not a copy of the
   bound check.
3. **Re-baselining a bound is a one-time, documented, human-approved event**,
   done downward-first: compress duplication before raising the number, and
   record the root cause. The 2026-10-02 re-baseline is documented inline at
   `verify.ps1:208`.
4. **Never mutate an immutable release to make it pass.** v1.4.0 is frozen and
   carries the red guard; the correction belongs to the next release. Editing
   v1.4.0's verifier to go green would be rewriting published history.

## Current status against this gate

Two passes are recorded below, because they are not the same claim.

**Pass A — 2026-10-02, after the R1 compression and the Blender telemetry
correction.** Every result was produced by running the suite and reading its
output.

**Pass B — 2026-10-02, after human decision D2 changed the floor** (828 lines).
D2 edits `AGENTS.md`, so any suite that reads the floor had its Pass A evidence
invalidated by §7.2 and had to be re-run. Those are marked *re-run after D2*.

| Suite | Result | Freshness |
| --- | --- | --- |
| `verify.ps1` | **480 / 0 failed** | **re-run after D2** (Pass A: 445; +35 from the design-conformance and reference-fidelity sections, +1 headroom assertion) |
| `verify-truthfulness.ps1` | **84 / 84** | **re-run after D2** |
| `verify-outcome.ps1` | **77 / 0 failed, 4 resolved, 0 pending** | **re-run after D2** (Pass A: 66 / 4 pending) |
| `verify-design-v3.ps1` | **50 / 50** | **re-run after D2** — reads `AGENTS.md`, so Pass A was stale |
| `verify-decision-ui.ps1` | **19 / 19** | **re-run after D2** |
| `verify-lifecycle-drills.ps1` | **14 / 14** | **re-run after D2** |
| **SUBTOTAL re-run after D2** | **724 checks, 0 failures, 6 suites** | fresh |
| `verify-product-core.ps1` | 71 / 71 | Pass A only — does not read the floor |
| `verify-product-track.ps1` | 25 / 25 | Pass A only |
| `verify-relpath.ps1` | 9 / 9 | Pass A only |
| `verify-snapshot-chain.ps1` | 27 / 27 | Pass A only |
| `verify-real-lifecycle.ps1` | 45 / 45 | Pass A only |
| `verify-pilot-package.ps1` | 24 / 24 | Pass A only |
| `verify-simple-install.ps1` | 32 / 32 | Pass A only |
| `verify-release-v14.ps1` | 46 / 46 | Pass A only — reads the frozen 1.4.0 payload, not the live floor |
| `verify-pilot-smoke.ps1` | 29 / 29 | Pass A only |
| `verify-release-v15.ps1` | 64 / 64 | Pass A only — includes the v1.5.0 install, rollback, immutability and reproducibility checks |
| `experiment-drill.ps1` | 13 / 13 | Pass A only — G4 live behaviour: MAIN never written in place, REJECTED restores byte-identical, no VCS machinery |
| **TOTAL (Pass A)** | 1045 checks → superseded in part by the 6 re-runs above | mixed |

For comparison, the state this gate was written to prevent:
`442 passed, 1 failed`, with the failing check being the bloat guard.

## The rendered-reality layer (human decision D1, 2026-10-02)

`verify-reality.ps1` in `reality-gate/` is now part of this gate. It exists
because three findings in `design-judgment-lab/EXPERIENCE-REALITY.md` existed
**only** in a rendered page and were never a repeatable check:

| finding | static layer | reality layer |
| --- | --- | --- |
| accent badge composited at 4.24:1, 12px, fails AA | impossible | measured |
| primary signal off-screen at phone width | impossible | measured |
| content stress masked by a structural overflow | impossible | measured |

`capture.ps1` recorded why it had never been automated: `--screenshot` cannot
return computed styles. `reality-gate/reality-probe.mjs` drives the **installed**
Edge through Playwright (`channel: msedge`, no browser download) and measures
real values.

### What it proves, stated precisely

**It validates the DETECTOR, not any product.** `verify-reality.ps1` runs the
probe against two purpose-built fixtures and asserts the checks go **red** on the
known-bad one and **green** on the conformant one. A detector that only ever
passes is decoration, so a check id passing on both fixtures is itself a
failure.

Proven, 2026-10-02: **32 checks, 0 failed.** Specifically measured red on
bad / green on good for composited contrast, horizontal overflow, and
declared-breakpoint reality. Two further proofs that it is not theatre:

- **Generality** — injecting a defect the bad fixture does not contain (a wide
  `<pre>` block) turned the overflow check red at 360/375/639/640. The detector
  is not keyed to pre-planted failures.
- **Specificity** — the known-bad fixture is behaviourally sound (keyboard focus
  reaches `#search`, focus indicator visible, no console or page errors) and the
  suite asserts that too. A fixture that fails everything would only prove the
  detectors are hostile.

### What it does NOT prove — do not read it as UI sign-off

- It says nothing about **any real project's UI**. It exercises its own
  fixtures. Running it on real work means pointing `probe.<fixture>.json` at a
  real page; that wiring does not exist yet.
- Structural contrast only. Gradients, background images, canvas and stacked
  shadows are reported **`UNVERIFIED`** rather than given an invented ratio.
- No visual-regression baseline, no assistive technology driven, no
  `prefers-reduced-motion` / `forced-colors` pass.

It also caught two defects **in its own conformant fixture** during authoring —
a `box-sizing` overflow of exactly the padding, and a CSS specificity loss where
`.complaints td` (0,1,1) beat `.assignee` (0,1,0). Both are invisible to source
reading and would have shipped.

---

## How to run the gate: `wb-check.ps1` (2026-10-02)

```powershell
powershell -ExecutionPolicy Bypass -File wb-check.ps1         # the 6 core suites
powershell -ExecutionPolicy Bypass -File wb-check.ps1 -Full   # adds the slow packaging suites
```

**Run this rather than invoking suites by hand.** Rule 1 below says a suite that
was not run is `NOT VERIFIED`; the failure it prevented is real, but a rule that
depends on remembering five paths across five directories is a rule that gets
skipped. This already nearly bit during the D2 change: editing `AGENTS.md`
invalidated every suite that reads it, and working out which ones those were was
manual. It is now automatic.

What it does beyond calling the suites:

1. **Fails on any red suite**, with one exit code. Suite omission can no longer
   be a silent way to reach green.
2. **Detects floor-dependency by reading the scripts**, not from a hand-kept
   list. Verified live: it names `verify, truthfulness, outcome, design-v3` as
   floor-dependent and marks their prior result `STALE` when the floor sha moves.
3. **Records wall-clock per suite** — the first latency figure this workbench has
   produced. Measured: `verify` 63.5 s, `reality` 19.1 s, the rest under 1 s each,
   **total ~85 s**. `verify` dominates because it spawns 11 child PowerShell
   processes; that is recorded as a known cost, not fixed, because refactoring a
   480-check suite to save 40 s of *developer* time is a worse trade than it looks.
4. **Refuses to fake green**: a suite whose summary line has no parsable
   pass/fail count is reported `UNKNOWN`, never `PASS`.
5. **Only writes its state file on an all-green run**, so a later run cannot
   mistake a red one for a baseline.

### Latency and the cost of a rule — now measured

| part | bytes | when |
| --- | --- | --- |
| `AGENTS.md` (floor) | 44,200 | every turn |
| `agents/orchestrator.md` | 27,383 | every turn |
| **always-loaded total** | **71,583** (~17.9k token proxy) | **every turn** |
| `skills/` (16 files) | 87,954 | on demand |
| `capability-graph.json` | 12,610 | on demand |
| `verification-map.json` | 6,455 | on demand |

The floor alone is **62 % of everything loaded on every turn**. That is the real
price of a rule, and until this was measured it was invisible — which is why the
floor grew to 812 lines across four promotions before anyone could see the cost.
`verify-outcome.ps1` and `verify.ps1` now both hold a 20-line headroom assertion
for exactly this reason.

`MEASURED` is bytes on disk. `NOT MEASURED`: real tokenisation, cache hits, and
what the host actually injects. Treat the token figure as an indicator.

---

## v1.5.0 shipped through this gate (2026-10-02)

```
wb-workbench-pilot-1.5.0.zip
sha256  3b60880ce5b894704588d22ab42f0a68a585bc7f8f575b6b4a1eb613ab1c24e4
bytes   117439   ·  28 doctrine + 10 runtime + manifest
```

Proven, not asserted:

- **Reproducible** — two builds of identical content produced a byte-identical
  archive (`R17`).
- **v1.4.0 untouched** — the frozen snapshot was proven byte-identical to the
  published 1.4.0 archive (28 doctrine entries, 0 differences) *before* being
  used as a restore source, its payload was restored rather than rebuilt, and
  its archive checksum is still `9d2cf9cf…` (`R16`).
- **The promoted rules travelled** — the shipped floor carries observe-after-act,
  outcome status, scope governor, the claim ladder, the stale-context rule and
  the autonomy anchor, and is within its bound (`R14`).
- **The corrected registry travelled** and carries no false `UNAVAILABLE` entry
  (`R15`).
- **Install / repair / rollback / uninstall** exercised from a clean extraction
  into a scratch target, with the developer global proven unwritten (`R1`-`R13`).

New build guards added so this class of hole cannot recur: the build now
asserts the promoted floor **content** ships, not just the orchestrator hash,
which is precisely what v1.4.0's build failed to check.

## KNOWN DRIFT — the pilot package is now one rule behind (2026-10-02)

G4 (experiments) was promoted to the developer global **after** v1.5.0 was
packaged, because it needed a live drill before promotion and the drill ran
after the release. So:

| Where | State |
| --- | --- |
| Developer global `AGENTS.md` | 828 lines, includes G4 |
| Shipped v1.5.0 payload | 826 lines, **no G4** |

This is the same class of drift that existed between 1.4.0 and 1.5.0, in the
opposite direction, and it is named here rather than left to be discovered
later. The release ordering was wrong: G4 should have been promoted *before*
v1.5.0 was packaged, so the release would have carried it.

Consequence: a pilot running v1.5.0 has three of the four overlay rules, not
four. It is missing only the experiments rule — no regression, no broken
guard.

A v1.6.0 carrying G4 is a mechanical follow-up (build, package, verify through
this gate). It was **not** built automatically, because release cadence is a
human-owned call and shipping a second archive minutes after the first for ten
lines of doctrine is poor hygiene.

## Deletion-alarm proof (adversarial test, 2026-10-02)

A green structural suite proves the rule is **present**, never that a model
**obeys** it. So the promoted G1-G3 rules were each removed from the floor in
turn and the suite re-run, to prove the guards actually bite:

| Test | Removed | Outcome suite | Named failures |
| --- | --- | --- | --- |
| 1 | G1 observe-after-act | 60 / **6 failed** | 4 G1 checks red |
| 2 | G3 scope governor | 55 / **11 failed** | 5 G3 checks red |
| 3 | G2 outcome status | 52 / **14 failed** | 3 G2 checks red |

Each rule's own checks fail independently, so they are not passing on each
other. The floor was restored from
`rollback-outcome-pre/AGENTS.pre-deletion-test.md` and the suite re-run green
(66 / 0) afterwards.

Note the cascade: removing a rule also trips the line-count checks, because
those compare the floor against the approved 826. That is intentional — an
unexpected content change should turn the suite red — but it means the count
checks are coupled to the current floor size and will need updating whenever
the floor legitimately moves.

**A v1.5.0 release may not be packaged until all of the above are green and
read.** No v1.5.0 is built by this phase — the doctrine changed under v1.4.0,
so v1.5.0 becomes possible only after a release owner packages it against this
gate.