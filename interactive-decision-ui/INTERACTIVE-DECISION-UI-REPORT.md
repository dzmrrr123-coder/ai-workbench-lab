# INTERACTIVE DECISION UI — INTEGRATION REPORT (LAB-FIRST, PROMOTED MICRO-UNIT)

Date 2026-10-01. Scope: integrate structured interactive decisions into the
existing communication/orchestrator path. No new orchestrator, no new
communication engine, no per-feature UI, no new subsystem.
Global change: 1 file (`agents/orchestrator.md`, +17 lines inside the existing
`## Human communication` section).

## 1. Current UX Problem

A genuine HUMAN REQUIRED decision stopped the workbench in plain prose: the
user had to read a paragraph, then type a number or restate a choice. The
interaction had no selection affordance, no visible recommendation, no
cancel semantics, and no decision record - all of which made a small decision
feel heavier than it was and made cancellation ambiguous.

## 2. Existing Architecture (what already existed, reused)

- Decision authority: AGENTS.md 4.2-4.5 hierarchy
  (`HUMAN REQUIRED` > `AI RECOMMENDED` > `AI INFERRED`).
- Gate + batched checkpoint: AGENTS.md 4.3/4.4, orchestrator Autonomy.
- Output shapes: orchestrator Human communication (DONE / IN PROGRESS /
  PROBLEM / HUMAN REQUIRED).
- Host capability: the runtime's interactive selection tool (keyboard
  select, Enter confirm, Esc cancel) already available in interactive
  sessions; denied by design in non-interactive runs.
- Memory: existing project/session state mechanisms (no new memory engine).

## 3. Integration Design

One routing rule inside the existing Human communication section:

| decision class | surface |
| --- | --- |
| AI_INFERRED | none - decide and act |
| AI_RECOMMENDED | none by default - decide + record assumption; surface only if genuinely human-owned |
| HUMAN_REQUIRED + bounded | interactive select (fallback: numbered text) |
| HUMAN_REQUIRED + unbounded | plain text input |

Every human decision source (gate verdicts, product/policy, security or
risky-operation approval, repair authority, install/update/rollback,
pilot/release) routes through this single surface: no per-feature menu.

## 4. Decision Model

`id, title, context, class, bounded, options[{label, explain, consequence,
recommended}], customAllowed, recommendIdx, selected, customValue, scope,
resumeState` (LAB spec: `DECISION-MODEL.md`; LAB reference:
`decision-router.ps1`). Invariants: 2-4 options when bounded, at most one
recommended, Custom only when allowed, CANCELLED is a distinct state,
AI_INFERRED never carries a selection.

## 5. Interactive UI

Shape: title, one short context block, 2-4 options with the recommendation
first and marked, optional Custom/Other, keyboard select/Enter/Esc. Host
capability renders it; the workbench only supplies content and the recorded
result. No raw logs or dumps in the decision surface.

## 6. Human-required Routing

Bounded -> selector; unbounded -> text. Verified live with D-01 (pilot scope)
in this interactive session: the selector appeared, the choice was recorded,
and the orchestrator continued without a second confirmation.

## 7. AI-recommended Routing

No menu by default; the workbench decides and records the assumption. Only a
genuinely human-owned choice surfaces. Verified in LAB (validator K) and in
live non-interactive runs (numerated fallback, not a menu).

## 8. AI-inferred Routing

Never a menu. Verified in LAB (validator J) and live (control probe: zero
selection calls, direct execution).

## 9. Custom Input

Custom appears only when values outside the list are genuinely possible; after
selection, plain text input, validated (empty rejected, disallowed rejected)
and recorded. LAB validator: H (3 checks).

## 10. Cancel Behavior

Cancel = `USER_CANCELLED`, never approval; the orchestrator then resumes on a
safe default, defers, or stops, and says which. LAB validator: G (2 checks).
Esc could not be exercised programmatically in this session; the semantics are
doctrine + validator level and the host behavior is the platform's.

## 11. Fallback

When the capability is unavailable (non-interactive/CI, where it is denied by
design) the same content renders as result-first numbered text with the
recommendation marked and a "Pilih angka:" prompt. Verified live in
automation runs (bounded-decision probe used exactly this path).

## 12. Pilot Validation

D-01 Pilot scope was asked through the interactive selector (options: Pilot
Windows-first (Recommended) / Defer pilot / Custom-Other). Answer: **Pilot
Windows-first**. Recorded in `DECISION-RECORD-D01.md`; the orchestrator
continued automatically into distribution readiness work
(`DISTRIBUTION-READINESS-AFTER-D01.md`). No re-ask, no second confirmation.

## 13. Real Runtime Validation

- REAL HUMAN REQUIRED + bounded: D-01 in this interactive session (selector
  shown, answered, recorded, auto-resumed).
- REAL AI INFERRED: control probe in automation (0 selection calls, direct
  execution, fresh suite).
- REAL AI RECOMMENDED with a human-owned choice: automation probe produced
  the recommendation + bounded choices as numbered fallback (selector denied
  in that runtime), zero mutations before the answer.
- REAL free-form: automation probes asking for policy wording used plain text
  (no menu) - consistent with the routing rule.
- REAL continuation after selection: this session continued from D-01 into
  readiness work without asking again.
- REAL cancellation: not machine-verifiable here (PARTIAL).

## 14. Regression

verify 443/443; verify-v4 204/204; product-core 71/71; product-track 25/25;
lifecycle drills 14/14; real lifecycle 45/45; LAB decision validator 19/19.
Assertions were only added; none weakened.

## 15. Accessibility / Beginner UX

Keyboard-first, no mouse requirement. Short options, plain Indonesian,
recommendation marked in text (not color-only), 2-4 items, detail
progressive (never dumped), explicit cancel, result-first fallback. Advanced
users keep depth via `--detail` or a follow-up question, unchanged.

## 16. Security

The UI only presents decisions already classified HUMAN REQUIRED. It cannot
bypass the gate, auto-approve, suppress risk, modify permissions, override
policy, or reveal secrets; the selector carries option labels and short
explanations only, never raw logs or environment values. Cancel is not
approval. All prior security findings (injection resistance, secret-exposure
gate, traversal refusal) are unchanged and still regression-held.

## 17. Global Change Scope

Snapshot: `evidence/snap-orchestrator-pre-ui2.md`. Change: one paragraph
routing addition inside `## Human communication` (no new section; 20
sections unchanged). Unchanged: AGENTS.md (33E5...), opencode.jsonc (4C8D...,
permission), agents, skills, MCP, every harness except additive assertions.

## 18. Verified

Decision model invariants; routing per class; bounded vs free-form; fallback
content; selection record; auto-resume; custom input rules; cancel semantics;
single recommendation; option-count guards; live D-01 interactive flow;
live automation fallback and control; full regression.

## 19. Partial

Cancel at the UI level (Esc) is validated by doctrine + validator, not by
pressing Esc. Menu rendering/navigation/Enter are host capabilities proven in
the interactive session, not reproducible in automation.

## 20. Unknown

Whether every future HUMAN REQUIRED site actually offers bounded options
(drift risk exists, reduced by the one-surface rule); multi-question batching
inside a single selector is not specified; long-tail framing quality of
options.

## 21. Promotion Decision

PROMOTED (micro-unit, additive): the routing + decision-record paragraph in
the orchestrator's Human communication section. Evidence: LAB validator
19/19 + live D-01 + automation fallback + full regression green. Blast
radius: one file, text only, no authority change, revert = one edit. Not
promoted (deliberately): the LAB spec, router script, validator, fixtures,
transcripts, and all product tooling.

## 22. Remaining Risks

1. Framing drift: a poorly framed bounded question is still possible; the
   rule guides, cannot enforce.
2. In automation the selector is denied, so bounded decisions degrade to
   numbered text (acceptable, documented, but not selectable).
3. Multi-question batching in one selector is undefined.
4. Single-OS pilot (by decision D-01).

Next single step: packaging + delivery of the payload to a pilot machine
(engineering), then the snapshot-trust decision (human, trust question).