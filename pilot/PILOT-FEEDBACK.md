# PILOT FEEDBACK

Two separate things go in this file. Please keep them apart — they lead to
different kinds of work.

**USER FEEDBACK** = what you experienced. One person's preference does not
automatically become a product rule; it becomes an input to a decision.

**ENGINEERING OBSERVATION** = what we measured. Filled in by the release
engineer with evidence.

---

## PART 1 — USER FEEDBACK (fill this in)

**Name / role** (optional):

**Date**:

**Machine** (Windows version):

### 1. What did you try to do?

### 2. Did the install work on the first try? If not, where did you get stuck?

### 3. Was `diagnose` understandable? Quote any line that was confusing.

### 4. Did anything happen that you did not expect or agree to?

### 5. Was there a moment where you did not know what the tool was about to do?

### 6. Did anything fail? What exactly did you see?

### 7. Did you need help from a human to get unstuck? Where?

### 8. Installation experience: how did the steps feel? Too long? Missing?

### 9. Overall friction: what was the single most annoying part?

### 10. Would you keep using this after the pilot? Why / why not?

---

## PART 2 — ENGINEERING OBSERVATION (release engineer fills this in)

### Verified mechanically before release

| area | evidence |
| --- | --- |
| package integrity | pilot package harness 24/24, archive + manifest + per-file hashes |
| install lifecycle | real lifecycle 45/45 (install, idempotency, update, rollback, uninstall) |
| snapshot chain (D-02) | snapshot chain harness 27/27 including tamper and forgery cases |
| diagnostic surface | product-core 71/71, product-track 25/25 |
| decision rules | decision UI validator 19/19; global regression 443/443, 204/204 |

### Observed pilot rehearsal (agent-run, disposable target)

- Install from the extracted package: `INSTALLED`, registration stamped 1.1.0.
- `wb diagnose` from the **shipped runtime**: `HEALTHY`.
- Repair authority: HUMAN classes refused, AUTO classes bounded.
- Rollback: refused without `-Confirm`; chain intact at rollback time.
- Uninstall: manifest-scoped, no unrelated file touched.

### Known gaps observed and NOT worked around

1. The shipped `wb` originally lost its `core\` folder in packaging and
   silently fell back to a lab path. Fixed; the harness now fails if the
   runtime layout is wrong, because a false "it works" is worse than a failure.
2. Windows-only evidence.
3. Package checksum is unsigned.
4. Removing the newest restore point is indistinguishable from retention.
5. This payload ships doctrine + diagnostics; it does not yet install a full
   assistant runtime.

### Classified findings from this rehearsal

| # | finding | class | action |
| --- | --- | --- | --- |
| 1 | payload shipped stale doctrine (pre-routing orchestrator) | BUG | fixed; build now guards it |
| 2 | `Copy-Item -LiteralPath 'dir\*'` packaged an empty archive | BUG | fixed; staged-count guard added |
| 3 | runtime `core\` folder flattened in packaging | DISTRIBUTION ISSUE | fixed; layout check added |
| 4 | `wb` had no install/repair/rollback/uninstall verbs | UX ISSUE | added as thin CLI over proven functions |
| 5 | package was doctrine-only but README documents `wb` | DOCUMENTATION ISSUE | runtime now ships as separate component |

---

## PART 3 — HOW FINDINGS ARE CLASSIFIED

- **BUG** — something is wrong; root cause known and fixed.
- **UX ISSUE** — works, but confusing or tedious.
- **DOCUMENTATION ISSUE** — the docs, not the tool, are wrong.
- **ENVIRONMENT ISSUE** — the machine, not the product.
- **EXPECTED BEHAVIOR** — correct behavior a pilot user did not expect.
- **POLICY / HUMAN DECISION** — needs a human choice, not engineering.
- **EVIDENCE GAP** — we cannot claim something we have not proven.
- **DISTRIBUTION ISSUE** — packaging, channel, or delivery problem.

We do not build features straight from feedback. Root cause first, then a
decision.