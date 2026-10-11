# Continuation Ownership (V5+ promotion candidate, LAB-ONLY)

Status: PROPOSED. Extends AGENTS.md section 5 continuity, MEMORY-2.0
section 5, and delivery-gate section 6 with RUNTIME-EXHAUSTION
doctrine. Planned checkpoints already exist there; what is NEW here:
budget exhaustion (max steps, timeout, context limit, tool
disablement) is NEVER a handoff condition. Owner stays ORCHESTRATOR
until done, genuinely HUMAN REQUIRED, or user-cancelled. It
duplicates nothing and creates no second orchestrator.

## 1. Owner invariant + budget awareness

OWNER = ORCHESTRATOR until done / human-blocked / cancelled.
Runtime exhaustion is a state to survive, not a verdict to deliver.
As budget runs low: stop starting new work; write the checkpoint;
continue (same run) or resume (next run) from it. Never ask the
user to re-explain; never convert remaining AI-owned work into a
manual list.

## 2. Checkpoint (persist early, machine-readable shape)

```text
CHECKPOINT <task-id> <phase n/m> <utc>
OBJECTIVE: <one line>
COMPLETED: <done items + evidence pointers>
ACTIVE: <exact in-flight item + file + next internal action>
CHANGED: <files created/modified so far>
DECISIONS: <AI INFERRED / AI RECOMMENDED (PROPOSED) / HUMAN REQUIRED>
ASSUMPTIONS: <A-IDs>
BLOCKERS: <only genuine human blockers, else NONE>
EVIDENCE: <checks run + fresh/reused/stale/invalid each>
RESUME: <the single next command or reasoning step>
```

Write it to the project's memory (a `CHECKPOINT.md` file), not
chat. Update on material change only. A resume run must need
nothing but this file + the repo.

## 3. Phases + specialist continuation + loop

DEEP/CRITICAL work runs as internal phases (objective, success
condition, checkpoint each); the user never approves phases.
Specialist budget exhaustion resolves specialist -> checkpoint ->
orchestrator (continue or replace) -> resume — never userward.
Loop: START -> EXECUTE -> BUDGET LOW -> CHECKPOINT -> CONTINUE ->
EXECUTE -> VERIFY -> DELIVER, preserving context, decisions,
ownership, assumptions, evidence, and unresolved work.

## 4. No-runtime-handoff wording (forbidden when AI-owned)

Never emit "Next steps:", "Please continue with:", "Now you
should run:", "Please implement:", "Recommended next action:",
"Do these remaining steps:" for work that is still AI-owned.
Instead: WORK PAUSED — CONTINUATION REQUIRED: state saved, work
unfinished, nothing needed from the user; continuation resumes
from the checkpoint. Auto-continue when the runtime allows;
otherwise expose ONLY the concise continuation state, never an
instruction list. True human blockers still escalate (credentials,
MFA/CAPTCHA, business/privacy/data-ownership/destructive-approval/
legal/external-account/cancellation) — everything else (max steps,
timeout, size, complexity, disagreement, retries, compaction,
pending verification) is NOT a human blocker.

## 5. Metrics

Track: runtime exhaustions, successful continuations, tasks
completed after continuation, unnecessary runtime handoffs,
limit-caused user handoffs, repeated reconstructions,
continuation failures. Critical metric: RUNTIME LIMIT MUST NOT
BECOME USER WORK.
