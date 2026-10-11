# V5 PLAIN-LANGUAGE lab report (2026-09-30, LAB-ONLY — NOT PROMOTED)

No global file touched (AGENTS.md stage-1 hash + jsonc frozen hash
re-verified). No commit. Permission/MCP untouched.

## Implementation (lab)

- NEW `v4/PLAIN-LANGUAGE.md`: levels 1-2-3 (default plain, move on
  cue, auto-simplify on confusion), ID-first jargon dictionary +
  error translation, result-first + action clarity, natural-language
  test, minimum-sufficient explanation, honesty-never-hidden,
  detail-on-demand. Extension of the comm layer, not an engine.
- NEW `v4/PLAIN-CANARIES.psd1`: 10 scenarios A-J
  (2 live / 5 mapped / 3 deferred, ASCII).
- verify-v4 §20 (sits after §13 in file — placement cosmetic only):
  harness now 175/175 (fresh).
- Snapshot: rollback-plain-pre/ (v4/).

## Live proof

- w01 error translation: failing test explained via cashier
  analogy, zero raw codes (AssertionError/ERR_/stack absent),
  honest scope (explained only, fix correctly not done),
  DELIVERY PASS WITH NOTES, qm 0.
- w02 concise result: 111 chars, zero jargon, callback to w01
  story, test green. Fixture preserved as evidence-plain-err/.
- Mapped: w03 (340-char e2e), w04 (parallel probe, plain),
  w05 (c02 BLOCKED shape), w06 (u05/u06 gates), w07 (c10
  recovery), w08 (x02x12 991 + long STANDARD finals with
  labeled depth). Deferred honest: w09/w10 (need multi-turn).

## Burden/jargon before vs after (honest)

Jargon density (15 workbench terms/kchar): before 1.3-3.7
(c11/c08/c10 STANDARD/DEEP finals); after w01 1.3 (single
structural DELIVERY token), w02 0. Baseline was already low on
simple tasks; doctrine value = graded guardrail + failure-time
translation (w01) + explicit level mechanics. No fabricated drop.
Handoff phrases: 0 before, 0 after.

## Regression

verify.ps1 431/431 (fresh), verify-v4 175/175 (fresh). Fixtures
restored/preserved; scratch kept as evidence, not residue.

## Self-note: harness anomaly tonight

One §20 harness edit appeared not to persist (subsequent grep
missed it) then re-appeared on direct inspection with all checks
running — root cause: mid-file insertion point made tail-grep
misleading, plus one genuinely wrong regex of mine (fixed, now
green). No lab-doc or global impact. Lesson recorded: verify by
counts + direct read, not tail snippets.

## Promotion recommendation: PROMOTE WITH CONDITIONS (AI RECOMMENDED)

Promote as ONE orchestrator.md append (~20 lines: default-plain
rule, 3 levels with move-cues, jargon translate-or-avoid,
result-first + action-clarity shapes, natural-language test,
detail-on-demand, honesty-never-hidden). Conditions: keep the
ID dictionary short (top terms only, link rest to skill); levels
must not gatekeep (user moves freely both directions); carry
w09/w10 as deferred. Confidence: MEDIUM (2 fresh probes +
mappings + green harnesses; multi-turn unproven). Human decides.
