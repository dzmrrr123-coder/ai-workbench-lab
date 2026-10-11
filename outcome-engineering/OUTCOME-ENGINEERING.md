# OUTCOME ENGINEERING OVERLAY (LAB-ONLY, PROPOSED)

Extends four existing surfaces. **Zero new subsystems, agents, or skills.**
Each item below gives the exact target file and the exact proposed text, so
promotion is a mechanical copy with a verifier gate — never a redesign.

Status: `PROPOSED` · Global mutation this phase: **0 files** ·
Verified by: `verify-outcome.ps1` (see `outcome-evidence.txt`)

---

## G1 — OBSERVE-AFTER-ACT (highest value; the last large truthfulness seam)

### The gap, stated exactly

`verification-map.json` gives every change type a `modality`. Today the ladder
stops at *"read the diff is sufficient"*. Nothing requires that when a `run` or
`render` modality **was available**, the change be observed after it was
applied. So a change can be reported from source while the capability to
observe it at runtime sat unused and available.

That is precisely the seam that produces "it works" claims about code that was
never executed. §7 already forbids source-inspection for behavioral claims;
G1 closes the *reporting* side of the same rule.

### Extend, do not add

**`verification-map.json`** — add one field to each of the 11 change types:

```json
"observeAfterAct": "REQUIRED | OPTIONAL | NOT_APPLICABLE",
"observeAfterActNote": "<one line: what proves the change took effect>"
```

Bound to the existing `modality` — no new vocabulary, no new state:

| change type | observeAfterAct | the observation is |
| --- | --- | --- |
| `docs-wording` | NOT_APPLICABLE | a diff read is the whole surface |
| `copy-or-style-tokens` | REQUIRED when a build exists | build output + rendered check for layout claims |
| `backend-logic` | REQUIRED | the smallest relevant test, then the suite |
| `frontend-behavior` | REQUIRED | build + rendered interaction |
| `schema-migration` | REQUIRED | scratch-db migrate **and** the reverse |
| `routes-middleware-auth` | REQUIRED | authorized **and** denial path |
| `security-posture` | REQUIRED | the boundary itself exercised |
| `public-contract` | REQUIRED | consumer check |
| `workbench-policy` | REQUIRED | deletion alarm (rule removed → red) |
| `tooling-infrastructure` | REQUIRED | the real command from a clean directory |
| `destructive-or-data-mutation` | REQUIRED | observed pre-state **before**, state after |

**`AGENTS.md` §7** — three lines, appended to the existing evidence table
prose (not a new section, to protect the floor budget):

> **Observe after act.** When a change has a `run` or `render` modality, the
> report describes what happened *after* the change, not only that the change
> was written. "I edited it" and "it now does X" are different claims; only
> the second needs a check, and the check is the one the change type already
> names. A capability that was available and not used leaves the claim
> `UNVERIFIED` by omission.

### Why this is not a new engine

`run` and `render` already exist as modalities. G1 adds a **timing
requirement** (after, not just before-or-instead-of) to a field that already
exists. It creates no state, no vocabulary, and no second verification path.

---

## G2 — OUTCOME SCOREBOARD (replace count-progress with outcome-progress)

### The gap

§8 is correctly **claim-keyed** — but nothing stops *progress* from being
counted. "12 files, 3 agents, 40 tools" reads like progress and measures
nothing. Master prompt §12 is right that this is the wrong scoreboard.

### Extend `AGENTS.md` §8

Add a compact status block, permitted in addition to the claim-keyed report and
never instead of it:

```text
OUTCOME: <feature or mission> · <state>
  implemented: <n/N>   observed: <n/N>   verified: <n/N>   remaining: <what>
```

Rules that keep it honest:

- Each count is a **claim** and inherits §7.0's ladder. A component counted as
  verified carries the evidence that verified it; a component counted only as
  implemented says `implemented` and nothing more.
- **Never count** files changed, agents spawned, commands run, or tokens spent.
  Those are activity, not outcome, and reporting them as progress is the
  failure this replaces.
- For a FAST task the block is omitted entirely. It appears when a mission has
  more than one observable component.

---

## G3 — SCOPE GOVERNOR (the cheapest defense against overbuilding)

### The gap

§1 says "smallest coherent change" and §4.5 splits decision ownership, but a
mission has no vocabulary for *this is adjacent, and I am choosing to leave it*.
Without it, adjacency gets silently absorbed — which is how an MVP becomes a
giant system.

### Extend `AGENTS.md` §5

> **Scope classes.** Before acting, place the work: `IN-SCOPE` (the request),
> `ADJACENT` (a small, clearly-beneficial improvement the request implies), or
> `OUT-OF-SCOPE` (everything else). An `ADJACENT` item may be done when it is
> low-risk, reversible, and architecture-fit, and it is **named in the report**
> so the human can reject it. A scope expansion beyond one adjacent item is a
> `HUMAN REQUIRED` decision with a bounded option set — never a silent one.
> Naming what you deliberately did *not* do is part of the delivery.

This raises autonomy rather than lowering it: the common case stays silent
(`IN-SCOPE` needs no declaration), and only expansion triggers a question.

---

## G4 — EXPERIMENTS (genuinely new concept; MEDIUM confidence; do last)

### The gap

"coba cara lain", "buat versi lain", "yang ini jelek, balik" — reversible
experimentation has **no first-class home**. Today it is improvised, and the
`rollback-*` directories in this lab are the fossil record of that: 25 ad-hoc
snapshot directories, each a hand-rolled checkpoint.

The concept is real and the user need is real. The risk is also real: it
touches git, and §13 forbids unasked commits.

### The five states

`MAIN → EXPERIMENT → CANDIDATE → MERGED` with `REJECTED` as the exit that
returns to `MAIN`.

### Constraints that make it safe

1. **A checkpoint is a snapshot, not a commit.** Reuse the existing
   snapshot/rollback mechanism that `productization-core` already proves
   (install/rollback/identity-safety drills). Do **not** introduce branch,
   stash, or commit machinery into the flow. §13 is unchanged.
2. **Experiments never touch `MAIN` in place.** The user's project is the
   thing at risk; the experiment happens in a reversible copy.
3. **At most one live experiment.** Two open branches is a merge problem the
   user did not ask for.
4. **Every experiment ends in a decision the user can see**: `MERGED`,
   `REJECTED` (revert to MAIN), or `KEPT AS CANDIDATE`. Never a dangling state.
5. **Not part of the first promotion.** Build, test on a fixture, and only
   then propose. Confidence MEDIUM: the need is proven, the mechanism is not.

### Why LAB already has 25 of these

`rollback-v1 … rollback-v3b`, `rollback-*-pre`, `rollback-canary` — the
mechanism is already used constantly and ad hoc. G4 is **codifying what
already happens**, not inventing behaviour. That is why it is low-risk to
document and high-risk to automate prematurely.

---

## 5. Anti-scope statement for this overlay

| Master prompt concept | Disposition here |
| --- | --- |
| Contract Engine | **already exists** as §4.1-4.4 + PRD; not rebuilt |
| Mission Runtime | **already exists** as control plane + `CONTINUATION` block; dependency graph not added |
| Truth Engine | **already promoted** as §7.0; not touched except the §7 three-liner |
| Reality Engine | modalities exist; G1 adds timing, not a new engine |
| Drift Engine | memory drift exists; intent/scope drift not added (no verified failure case yet) |
| Capability Mesh | exists; one entry corrected as cache data |
| Context OS | **not built** — 3 memory classes already prevent the target failure |
| Cost Intelligence | **not built** — no measured cost signal exists to optimize against |
| Vibe Profile | **not built** — prose adaptation in `SOUL.md` suffices; a durable profile adds a new memory surface with no observed failure to fix |
| Telemetry / hallucination rate | **not built** — forbidden by N1 and master-prompt rule 11 |

Nine of the prompt's named subsystems are declined on the evidence that they
duplicate working machinery. That is the "extend-not-rebuild" test, applied.
