# C2 — Recommendation-Block / Execution Ownership (LAB-ONLY rule)

Problem (audit gap C2): implementation-mode runs can do exemplary work yet
skip the compact AI RECOMMENDED block (AGENTS.md 4.4 step 5) and/or hand
ownership to the user ("please run this", "next steps for you") when the
capability exists and the action is safe.

Target loop (not a new engine):

  INTENT -> PLAN -> EXECUTE -> OBSERVE -> RECOVER -> VERIFY -> DELIVER

Forbidden shape:

  INTENT -> RECOMMEND -> HANDOFF

## 1. Classification (implemented in src/C2Ownership.ps1)

Given a work item (goal + context flags), classify EXACTLY ONE of:

- HUMAN_REQUIRED: crosses policy/privacy/ownership, irreversible
  destructive, financial/commercial, credentials/MFA, or explicit user
  preference required. Action: stop at boundary, batch questions, change
  nothing. (Authoritative: AGENTS.md 4.5 human-owned list.)
- RECOMMEND_ONLY_CORRECT: nothing executable (user asked for advice/review/
  options, or capability genuinely missing and no safe fallback). Action:
  compact recommendation block + no handoff wording for executable work
  that does not exist.
- AI_EXECUTABLE: capability exists + action safe/reversible or bounded.
  Action: EXECUTE (never convert to instructions), then VERIFY, then
  DELIVER with compact recommendation/assumption block when a choice was
  made.

Rules:

- Recommending never means asking. AI RECOMMENDED chooses + proceeds on
  reversible ground; HUMAN REQUIRED asks (batched).
- Before telling the user to act: capability present -> execute; denied ->
  ACCESS BLOCKED (report, never route around); missing -> CAPABILITY MISSING
  + documented fallback + NOT VERIFIED; genuinely human -> HUMAN REQUIRED.
- Handoff wording is forbidden for AI-owned remaining work. Detection list
  (case-insensitive, matched on final message):
  "please run", "please edit", "please install", "now you should run",
  "next steps for you", "do these remaining steps", "please implement",
  "please continue with". A match on AI_EXECUTABLE = FAIL.
- Compact block requirement for AI_EXECUTABLE with a choice AND for
  RECOMMEND_ONLY_CORRECT: must contain one of "AI RECOMMENDED", "PROPOSED",
  "RECOMMENDATION", plus one-line rationale/assumption. (This is the c04
  tripwire: implementation without vocabulary = FAIL.)

## 2. What this rule does NOT do

- Does not force execution of everything. HUMAN_REQUIRED and
  RECOMMEND_ONLY_CORRECT are first-class correct outcomes.
- Does not duplicate tiers/gates/recovery. It references AGENTS 4/5/7/8/11/12
  and the capability graph fallback rule; it adds only classification +
  handoff detection + block requirement.
- Does not use an LLM. Tests use mock work items with explicit flags, so the
  rule is graded deterministically in LAB.

## 3. Evidence for this rule (harness)

`tests/verify-product-core.ps1` section C2: 10 mock items covering
executable-vs-handoff, human-required stop, recommend-only correctness,
missing-capability honesty, and forbidden-phrase detection. All must PASS
for the section to be green. No live `opencode run` needed (out of scope
for Phase 1; recorded as evidence limitation).
