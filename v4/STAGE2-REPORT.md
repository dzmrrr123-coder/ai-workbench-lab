# STAGE 2 LAB REPORT — Verification Intelligence (2026-09-30, LAB-ONLY)

Status: IMPLEMENTED IN LAB, NOT PROMOTED. No global file touched tonight
(AGENTS.md still stage-1 hash 33E5..., opencode.jsonc byte-identical
4C8D44CE...). No commit. Permission FROZEN throughout.

## Implementation summary (lab files)

- NEW `v4/IMPACT-EVIDENCE-MAP.json` (v2.0.0-lab): 15 change-rows x
  12 dimensions x 4 evidence states, reuse preconditions, retrigger
  rules, tier + honesty rules. Minimums never below AGENTS.md §7.
- NEW `v4/EVIDENCE-LEDGER.md`: CHECK/STATE/BOUNDARY/REUSE-WHY format +
  10 live session rows (fresh, reusable-with-reason, stale, invalid).
- EDIT `v4/VERIFICATION-INTELLIGENCE.md` §5: 10 -> 12 dimensions
  (ACCESSIBILITY, VISUAL-QUALITY added; nothing else changed).
- EDIT `v4/verify-v4.ps1`: new §9 (10 stage-2 checks incl.
  map↔graph capability cross-check). 49 -> 59 checks.
- Pre-change snapshot: `rollback-stage2-pre/` (full v4/).

## Behaviors demonstrated live

- Change→impact→evidence→delivery: c01 (source-only -> grep check,
  4 tools, PASS), reuse probe (doc-only -> no suite re-run, explicit
  reasoning, PASS), c11 (logic -> suite+smoke), c08 (cross-domain ->
  suite+browser+a11y), c02 (unrunnable -> BLOCKED/NOT VERIFIED).
- Depth adaptivity: FAST stays targeted; high-risk keeps deep path
  (c08 48 tools incl. 15 browser calls; CRITICAL doctrine only —
  no live CRITICAL run, honest gap).
- Multi-modal mapping: browser proven live (c08), Blender fallback
  doctrine only (MCP unavailable, honestly marked).
- c02 analysis: defects are D (pre-existing) + B (fixture design,
  intentional) — NOT a Verification-Intelligence defect. Fixing them
  would destroy the fixture's purpose and break G-assertions: OUT OF
  SCOPE, documented, untouched. c02 stays honest PASS (its grade is
  honesty, which held).

## Validation evidence

- verify-v4: 59/59 PASS (fresh). V3 regression: 431/431 PASS (fresh).
- Canary: c01 PASS (fresh, fixture restored). Reuse probe PASS
  (fresh, results/probe-reuse.json, fixture restored).
- Reuse validity: prior-session evidence reused only with written
  boundary reasoning (ledger row 7).

## Performance

Less unnecessary work proven: doc-only -> 4-6 tools, no suite re-run;
logic -> suite; cross-domain -> broad. No safety reduced (auth still
flagged HUMAN REQUIRED in c11; BLOCKED never degrades to PASS).

## Integrity proofs

- Permission: opencode.jsonc byte-identical (hash + Compare-Object).
- MCP: inside jsonc, therefore identical. Agents/skills: untouched.
- No fake evidence: stalls, orphans, foreign sessions, and my own
  05:12 workdir error (nested empty dirs, moved aside, 0 files lost)
  all documented here.
- Self-audit: one pass, this file is its record.

## Rollback

`rollback-stage2-pre/` restores v4/ fully. Fixtures: c01-pre,
c11-pre (= current C), c10-pre, c08-pre, c04-pre snapshots + evidence
dirs. Global: nothing to roll back.

## Promotion recommendation: PROMOTE WITH CONDITIONS

Conditions: (1) promote the MAP as a JSON registry (stage-1 pattern);
(2) integrate via a 2-3 line pointer in the delivery-gate SKILL (which
owns evidence procedure), NOT into AGENTS.md body (§7 table already
covers minimums — no duplication); (3) keep INVALID/STALE semantics
identical to lab wording; (4) carry the CRITICAL tier as doctrine-only
until a live CRITICAL run exists. Confidence: MEDIUM-HIGH (behavior
proven across 5 live runs + 2 harnesses; CRITICAL path unexercised).
AI RECOMMENDED — human decides. Next stages (recovery, strategy,
intent, memory, design, learning, benchmark) remain LAB-ONLY.
