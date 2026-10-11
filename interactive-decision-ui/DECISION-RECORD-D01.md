# DECISION RECORD — D-01 Pilot scope

Recorded: 2026-10-01, interactive session (this session), LAB record only.

```
Decision
  id            D-01
  title         Pilot Windows-first
  context       Distribution lifecycle is proven only on Windows (N1).
                The first pilot scope is a human-owned release decision.
  class         HUMAN_REQUIRED
  bounded       true
  options       1. Pilot Windows-first (Recommended)
                2. Defer pilot
                3. Custom / Other
  customAllowed true
  recommendIdx  0
  selected      Pilot Windows-first
  scope         project / distribution release
  resumeState   resume -> distribution readiness, no second confirmation
```

Why this needed the human: pilot scope is a release/business commitment
(who uses it, on what platform, with what support expectation). It is not a
technical choice, so the orchestrator could not decide it under N1/X1/X4.

How it was asked: the interactive selector, one question, options labelled in
plain language with the recommendation marked first, no technical dump.

What happened after the answer: the orchestrator recorded the decision and
continued automatically (no re-ask, no second confirmation) into
distribution readiness work.

Consequence accepted: the first pilot is Windows-only. Cross-OS claims stay
unmade until proven on a second OS (single-OS evidence, by decision).