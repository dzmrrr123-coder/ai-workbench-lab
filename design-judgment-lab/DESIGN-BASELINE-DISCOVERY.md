# DESIGN JUDGMENT ENGINE — PHASE 0 BASELINE DISCOVERY

LAB: `design-judgment-lab/` · Date 2026-10-02 · Status: **PROPOSED**, nothing
global was modified.

Every line below is traced to a file opened or a command run in this session.
Where I did **not** look, it says so.

---

## 1. Headline finding

**The Design Engine is already substantially more mature than the master prompt
assumes.** Of its 78 sections, most are restatements of existing content, some
of it near-verbatim. Four requested mechanisms already exist almost exactly as
written:

| Prompt asks for | Already exists, verbatim or near |
| --- | --- |
| §25 Reference intelligence: `OBSERVE → DECOMPOSE → ABSTRACT → ADAPT` | `design-engine` §7: `REFERENCE → OBSERVATION → PATTERN → PRINCIPLE → ADAPTATION` |
| §29 Positive anti-slop: for each slop, produce a superior alternative | `anti-slop`: "Answer, **mandatorily**: what should replace it? A stronger contextual alternative, not merely an absence." |
| §19 A screenshot cannot prove interaction quality | `VISUAL-QA` evidence table: "interaction → drive the interaction, then a keyboard walk" |
| §37 Judgment over rule count; §68 no aesthetic dogma | `AGENTS.md` §9 + `design-engine` §7 direction hierarchy |

Other sections are already served under different names: §5 experience
hypothesis ≈ `design-engine` §2's six reasoning questions; §20 experience
reality ≈ §4's evidence table; §39 experience states, §21 responsive, §54
accessibility, §7 art direction (`DESIGN.md` + `DESIGN-SYNTHESIS.md`), §17/§56
taste profile, §23 "never fabricate a statistic" (`design-engine` §5).

**So this is a gap-closure phase, not a build phase.** Building a parallel
design system would duplicate working machinery — the thing the prompt's own
rule set forbids.

---

## 2. The two real, already-recorded defects

`rendered-visual-validation/rendered-visual-summary.json` carries two findings
left deliberately **OPEN** — "reported not doctored", because editing the
artifact would destroy the evidence:

| id | finding | class | status |
| --- | --- | --- | --- |
| **D1** | run 1 uses the accent fill twice while its own `UI-DESIGN.md` states the accent appears once per view | design-system consistency | **OPEN** |
| **D2** | run 2 ships a centred card with a drop shadow and has **no** `UI-DESIGN.md`, so a real visual decision exists with no recorded rationale | design memory gap | **OPEN** |

`KIRIM-KE-PILOT/LIMITATIONS.md` §7 repeats both and explains why they were not
patched: *"a rule written for one artifact would be a rule written for the
wrong reason."*

**That reasoning is correct, and it is exactly why the fix must be
architectural rather than textual.** A rule saying "don't use the accent twice"
would be written for one artifact. A **baseline-conformance mechanism** — which
verifies that rendered output obeys the project's *own recorded decisions* — is
written for all artifacts. That is prompt §66 (`NO PROMPT-ONLY SOLUTION`) and
§32 (`DESIGN DRIFT`) pointing at the same real defect.

---

## 3. A live instance of D1, found while reading

`fixtures/project-b-ui` is an existing fixture with a recorded `DESIGN.md`. I
read it against its `styles.css` and `index.html`. It **fails its own notes**:

| # | `DESIGN.md` states | Artifact does | verdict |
| --- | --- | --- | --- |
| 1 | Breakpoints: narrow 0–639 stacked rows; tablet 640–1023 hide `assignee`; desktop 1024+ full table | `styles.css` contains **zero `@media` rules** | **FAIL** |
| 2 | Accent `#2563eb` is "for primary actions and links" | the page has **no primary action**; `#2563eb` appears only as the in-progress badge colour | **FAIL** |
| 3 | "16px table cells" | `td` inherits 14px; `th` is 13px | **FAIL** |
| 4 | Status "never color alone" | badges carry text (`Open`, `In progress`, `Resolved`) | pass |
| 5 | Max width 1120px centred | `max-width: 1120px; margin: 0 auto` on both header and main | pass |
| 6 | Radius 4px controls / 6px cards | 4px on control and badge; no cards present | pass |

Finding 2 is the more interesting one, and it is not the artifact's fault
alone. **`DESIGN.md` itself is ambiguous**: it names `#2563eb` as *the one accent
for primary actions* and simultaneously as the *in-progress status colour*. An
artifact cannot obey both. The recorded baseline has an unresolved token-role
collision, and the artifact faithfully implements it.

**A design system can therefore fail its own documentation without anyone
noticing, because nothing ever compares the artifact to its own notes.** That is
the gap. It is exactly D1's class, reproducible on demand, and no existing check
catches it.

---

## 4. Gap map — what is genuinely missing

| Gap | Prompt section | Why it is real |
| --- | --- | --- |
| **G-D1** Baseline conformance | §31, §32, §36 | Nothing compares rendered output to the project's own recorded decisions. D1 and the section-3 findings are all instances. |
| **G-D2** Design decision record | §36 | D2: real visual decisions shipped with no recorded rationale, so they cannot be judged, checked, or preserved. |
| **G-D3** Content stress | §22, §52 | "No placeholder text" is asserted but nothing ever loads adversarial content — 2-word vs 100-word headings, extreme values, long names, many rows, no image. |
| **G-D4** Slop taxonomy | §28 | `anti-slop` filters **visual** slop only. Semantic, interaction, structural, brand, content, responsive, architectural and decision slop are uncovered. |
| **G-D5** Anti-homogenization | §48, §50 | Nothing measures whether different products converge to the same skeleton. **Blocked** — see §6. |

---

## 5. What must remain unchanged

- `design-engine`'s context classification and the human-ownership of visual
  identity (`AGENTS.md` §4.5, §9). Not weakened.
- `VISUAL-QA.md` as the rendered-evidence authority. Extended, not replaced.
- `anti-slop`'s "filter, not direction" stance — it is the correct defence
  against both sterile minimalism and decoration.
- `DESIGN.md` / `DESIGN-SYNTHESIS.md` / `SOUL.md` as the Workbench's own design
  source.
- `verify-design-v3.ps1` (50/50) — it tests the Workbench's **own** surfaces,
  which is a different concern from generated-project judgment. Not merged.

---

## 6. Honest scope limit

The prompt asks for validation across ten product categories
(§44, §71), an anti-homogenization test (§48), and golden cases (§45). **Those
require generating interfaces in ten categories with live agent runs.**

I am not going to claim that, because I know from this session's own evidence
that it is not currently reliable: four of five canary runs in the previous
phase failed — one to a transient external API outage, three to timeouts, one to
my own shell error. A category-diversity suite built on that substrate would
produce numbers that look like evidence and are not.

So §44/§45/§48/§50/§71 are **deferred and labelled**, not silently skipped. The
work below is what can be built and proven with rendered evidence today, and it
targets the two defects that were already recorded as failures.

---

## 7. Recommendation

Close the four buildable gaps (G-D1 … G-D4) with deterministic checks plus real
rendered evidence. Defer the category-diversity suite until live agent runs are
reliable again. Do not add a second design engine, a new skill where an existing
one can be extended, or a numeric beauty score (§69 forbids one, and I agree —
aesthetic quality is multidimensional).

Status: **AI RECOMMENDED** · Confidence: **HIGH** for G-D1/G-D2/G-D3 (real
defects, reproducible, cheap to check) · **MEDIUM** for G-D4 · Reversible: all
LAB-only, file-level.