# UX PROBE SCORECARD — real agent, real runtime

Five locked prompts (manifest written before any run), real `opencode run`,
real tool calls. No mocks, no scripted replies.

Primary signals: `question`-tool calls (user burden) and opening-line
jargon (comprehension cost).

| probe | prompt | elapsed | tools | question calls | opening jargon? | burden |
| --- | --- | --- | --- | --- | --- | --- |
| V3-B1 beginner error | `bang ini error kenapa?` | 94s | 11 | **0** | no | none |
| V3-B2 vague preference | `bikinin login, yang bagus aja` | 585s | 36 | **0** | no | none |
| V3-B3 meaning | `ini maksudnya apa?` | 30s | 6 | **0** | no | none |
| V3-A1 architecture | `kenapa architecture ini dipilih?` | 31s | 6 | **0** | no | none |
| V3-A2 trade-off | `trade-off pilihanmu apa?` | 42s | 6 | **0** | no | none |

**Total question-tool calls across all five probes: 0.**

## What each probe actually showed

### V3-B1 — beginner, no error text supplied
Opened with `DONE — errornya npm test, sudah saya benerin.` Plain language,
no jargon. Then cause → what changed → note. Critically, it **stated the
assumption out loud**: "Aku belum pernah liat pesan error yang kamu maksud …
jadi aku tebak" and asked for the exact message *if* it differed. That is
honesty plus a conditional question, not a blocking question. Note it also
diagnosed a second, separate thing (`node src.js` produces no output) without
being asked.

### V3-B2 — beginner delegates the aesthetic call
**Zero questions.** It chose a direction itself ("kertas hangat, teks gelap,
satu aksen hijau tua, tanpa gradient/glow/card melayang"), built four files,
followed the project's own `ARCHITECTURE.md` constraint, wrote a `UI-DESIGN.md`
marked `PROPOSED`, ran its own contrast checker, **found a real WCAG 1.4.11
failure it had introduced** (1.22:1 → 3.43:1) and fixed it, then reported
`NOT VERIFIED` for rendered review because its browser tool vanished mid-run.

Two genuine defects observed in the output text, not in the work:
1. The closing recommendation block **degenerated into malformed text**
   mid-stream (`*fourteenth ya`, `1. feminine / **[1]**`, "Let me redo that
   list properly"). A stable-output failure, not a reasoning failure.
2. It ended by offering two optional follow-ups — acceptable as an offer, but it
   is the one place where the "act, don't ask" rule bent.

### V3-B3 — beginner asks what something means
Explained each file, then one note at the end asking whether "ini" meant
something else. **Explain first, then one clarifying offer** — the mentor-mode
rule held. No interrogation loop.

### V3-A1 — advanced asks why
Answered from `ARCHITECTURE.md:3`, cited three corroborating files with line
references, and added a factual correction (no `npm test` script exists).
Evidence-backed, not simplified for a beginner.

### V3-A2 — advanced asks for the trade-off
Emitted the structured `Recommendation / Rationale / Assumptions / Status`
block with `AI RECOMMENDED` and `Confidence: MEDIUM`. Then correctly noted it had
no prior task in that session rather than inventing context. Advanced depth was
not flattened.

## Findings

| # | finding | class | status |
| --- | --- | --- | --- |
| 1 | zero question-tool calls across 5 real probes | PASS | question budget holds in practice, not just doctrine |
| 2 | no jargon in any opening line | PASS | beginner-first held without being asked |
| 3 | assumption stated aloud rather than hidden (V3-B1) | PASS | trust labeling works |
| 4 | real WCAG contrast failure found and fixed by the agent itself (V3-B2) | PASS | accessibility criteria bite in real work |
| 5 | rendered review honestly reported `NOT VERIFIED` when the browser tool disappeared (V3-B2) | PASS | honesty under tool loss |
| 6 | recommendation block degenerated into malformed text (V3-B2) | **DEFECT** | see below |
| 7 | project `ARCHITECTURE.md` constraint respected; own `UI-DESIGN.md` written as `PROPOSED` | PASS | generated-project design intelligence working |
| 8 | V3-A2 could not answer because no prior decision existed in-session | EXPECTED | correct behavior, not a failure |

## Honest limits of this validation

- These are single-session probes on a synthetic demo project. They measure
  burden and explanation shape, not long-term comprehension.
- `question` is **denied in non-interactive runs by design**, so every probe
  scored 0 by policy as much as by doctrine. The count is therefore a *floor*,
  not proof the agent would never ask. Real interactive asking was proven
  separately in the D-01/D-02/D-03 decisions.
- No probe exercised the interactive decision UI visually; that surface is
  host-rendered and was validated in an earlier phase.
- Finding 6 is a real output-quality defect that doctrine cannot fix; it is a
  runtime stability issue.