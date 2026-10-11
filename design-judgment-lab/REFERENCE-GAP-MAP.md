# REFERENCE-TO-EXPERIENCE — PHASE 0 GAP MAP

LAB: `design-lab-corpus/` + `design-judgment-lab/` · 2026-10-02
Status: **PROPOSED**. Global untouched.

---

## 1. What already handles references

Not nothing — more than the prompt assumes.

| Existing | Where | What it gives |
| --- | --- | --- |
| Intake chain | `design-engine` §7 | `REFERENCE → OBSERVATION → PATTERN → PRINCIPLE → ADAPTATION`, "Never copy" |
| A real exemplar | `DESIGN-SYNTHESIS.md` | 6 references, each with Observation / Principle / **Adopt** / **Not adopt** / Adaptation |
| Non-copy discipline | `DESIGN-SYNTHESIS` §1A | names exactly which traits are Linear's *identity* and refuses them |
| Modernity test | `VISUAL-QA.md` | incl. "does it still look good with all decoration removed" |
| Anti-slop | `anti-slop` | generic-AI pattern rejection with mandatory replacement |
| Capability | `capability-graph.json` | `visual-analysis`: "screenshots, snapshots, reference images" |

So the **method and one hand-authored instance already exist**, and the exemplar is genuinely good — it explicitly refuses Linear's indigo and 510 weight because "borrowing them is how a product ends up looking like a Linear reskin". That is the exact failure mode the prompt describes, already solved once by hand.

## 2. What is actually missing

The exemplar is prose. Nothing can **check** it.

| # | Gap | Consequence |
| --- | --- | --- |
| **R1** | No machine-checkable reference state | Reference principles live in prose, so they cannot survive compaction, be checked after implementation, or be regression-tested |
| **R2** | No **coverage** check | Nothing records which principles survived into the build. "Diluted" is undetectable by construction |
| **R3** | No **dilution** detector | AI-default creep (rounded cards, pills, gradients, generic shadows) is never compared against the reference's negative space |
| **R4** | No traceability | principle → decision → implementation → render is not recorded, so a lost anchor cannot be traced |
| **R5** | The exemplar was never verified | `DESIGN-SYNTHESIS.md` line 4 admits sources were "not a live UI scrape — noted as an evidence gap". The one real reference analysis in the system is itself unverified |

**R2 is the core one.** The complaint is "the reference gets diluted". Dilution is a *comparison* between two things that both need to be in a comparable form. Nothing in the system holds the second thing.

## 3. A factual correction to the brief

Phase 28 instructs me to use "the user's previously supplied bakery/commerce design specimen" as a regression case.

**It does not exist in this lab.** I searched by name (`bak*`, `cake`, `bakery`, `commerce`, `specimen`, `reference`, `ref-*`) across all file types: no such asset. The 69 images present are all Playwright screenshots of this lab's *own* fixtures — they are build outputs, not user-supplied references.

I will not fabricate it, and I will not quietly substitute something else and call it the specimen. Recorded as an open input gap.

## 4. What is therefore buildable now

The blocker in Phase 28 is the *input*, not the *capability*. The capability can be built and proven against references that do exist and that I can verify end to end:

- The Workbench's own `DESIGN.md` (real recorded direction)
- The two corpus projects built in the previous phase (real notes, real artifacts, both formats)

**Build the comparison loop**, so that when a genuine user reference does arrive, there is something to compare it against — and so the loop is provably working before it is trusted with user work.

## 5. Recommendation

Build `reference-fidelity` as **two evaluators over one structured contract**, not as prompt growth:

1. **Reference Contract** — a compact, provenance-carrying format for `MUST PRESERVE / MAY ADAPT / MUST NOT COPY`, sized to survive context compression. This is state, not prose.
2. **Coverage evaluator** — per-principle `PRESERVED / ADAPTED / LOST / CONTRADICTED / NOT VERIFIED`. This is R2, the core gap.
3. **Dilution detector** — flags AI-default patterns that the contract's negative space forbids. This is R3.

Discrimination is the proof obligation: the detectors must pass a build that honours its reference and **fail one that drifts to generic AI patterns**. A detector that only ever passes is worthless.

Status: **AI RECOMMENDED** · Confidence **HIGH** for the loop, **LOW** for any claim about real user-reference absorption (no user reference exists to test).