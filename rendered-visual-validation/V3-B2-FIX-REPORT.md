# V3-B2 FIX REPORT — output-integrity degeneration

Date: 2026-10-01. Status: **doctrine guard + detector promoted. Root cause is
outside this repository.**

## 1. The observed defect

UX probe V3-B2 run 1 ended with a corrupted recommendation block:

```
1. ** feminine / **[1]** — hmm, let me write this properly.

Let me redo that list properly in the final message.
```

Plus `*fourteenth ya —*[1]`, a second list restarting at `1.`, and stray words
unrelated to the task.

## 2. Reproduction

Same locked prompt, same manifest, real agent:

| run | tools | elapsed | malformed tail |
| --- | --- | --- | --- |
| run 1 | 36 | 585s | **yes** |
| run 2 | 71 | 799s | **no** |

**Not reproduced.** During this phase, four further probes (A3, B4, plus
re-reads) also came back clean of the original signature — but two of them
showed a *milder* variant of the same family (§6).

## 3. Root cause — a negative finding

I searched for a Workbench-side renderer and there is none:

- the Workbench does not compose the recommendation block; the model emits the
  final message directly;
- no output template, transform hook, formatter, or post-processor exists in
  `opencode.jsonc`, the agents, or the skills;
- nothing reparses, rewrites, or re-wraps final text.

Therefore the corruption is **model-side generation degeneracy at the tail of a
long stream**, not transport, buffering, or rendering. Characteristic shape:
self-referential drafting notes, invented citation markers, restarted list
numbering — all appearing *after* the task is already complete, which is where
long-tail sampling loses structural control.

Confidence, stated honestly: not reproducing on run 2 is consistent with a
stochastic tail fault. **One clean run does not prove the mechanism.** What is
fact, not inference: no Workbench component owns that text, so no Workbench
component can be the cause, and no change here can fix the inference layer.

## 4. Fix: why not post-processing

String repair of malformed output was rejected: it is brittle, silently
discards meaning, hides the fault it pretends to fix, and would need to guess
which garbled token the author meant. That is suppression, not a fix.

Two changes instead:

**(a) Doctrine guard — `skills/design-engine/SOUL.md`, new "Output integrity"
subsection.** The user-facing reply is the product surface:

- **close short** — end on a decision, result, or at most two clearly marked
  optional follow-ups; a long trailing offer list is where replies go wrong;
- **never think aloud** — no self-referential drafting notes, no "let me
  rewrite this" commentary;
- **never invent references** — no footnote or citation markers the user did
  not supply;
- **one numbered list per reply** — never restarted, never interleaved;
- when a long reply risks drifting, ship the shorter complete answer.

This is a correctness rule about output shape. It grants no authority and
relaxes no gate; the harness asserts that.

**(b) Detector — `verify-v3b2.ps1`.** Scans every captured probe reply for the
observed signatures and **self-tests against a seeded corruption**, so a passing
result means "scanned and clean" rather than "never ran".

## 5. Regression

| check | result |
| --- | --- |
| detector self-test (catches seeded corruption) | PASS |
| doctrine guard present (4 checks) | PASS |
| no permission/gate language in the guard | PASS |
| orchestrator still 21 sections, jsonc frozen | PASS |
| design-v3 doctrine validator | 50/50 |
| global regression | 443/443, 204/204 |

## 6. Second finding: the same family, milder

While widening the detector I found stray underscore escapes where punctuation
belonged — `_failednewline` (probe A3, inside "Bukti yang_failednewline
supporting") and `_andai` (probe A2, "Test:_andai butuh runner"). Same
signature: an escape emitted mid-sentence, past the point of usefulness.

Same root cause, same classification. The detector now includes this family, so
A2 and A3 currently **fail** the cleanliness check. That is intentional: it is
real corruption in evidence, and hiding it to make the number green would be
dishonest. Both probes remain useful as behavioural evidence — question burden
was 0 in each — they just are not clean output samples.

## 7. What this fix does not claim

- It does not claim the underlying tail degeneracy is eliminated.
- It reduces the conditions that produce it (unbounded closing lists) and makes
  recurrence **visible** instead of silent.
- A complete fix belongs to the inference/streaming layer, which is outside this
  repository's authority. This is the honest boundary.
- Cleanliness is currently 5 of 7 probes, not 7 of 7. Sustained evidence would
  require many more runs; the detector is in place to accumulate it.