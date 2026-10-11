# Execution Autonomy (V5+ promotion candidate, LAB-ONLY)

Status: PROPOSED. Extends the promoted orchestrator Autonomy section
with execution mechanics only: ownership, capability-first order,
execution loop, communication shape, failure labels, manual budget.
It duplicates nothing: tiers, gates, recovery causes, and verification
depths stay where they are and are referenced, not restated. Safety
(§11 of the task spec, AGENTS.md 4.5, HUMAN REQUIRED) is never
weakened: autonomy means DO MORE YOURSELF, never BYPASS OWNERSHIP.

## 1. Default: execute, don't instruct

IF the capability exists AND the action is safe (reversible or
low/moderate risk, no unprovided credential, no human decision, no
technically-mandatory human interaction): EXECUTE IT. Never convert
an executable task into an instructional one. UNDERSTAND -> DECIDE
-> EXECUTE -> VERIFY -> RECOVER -> EXECUTE AGAIN -> DELIVER. The
user is not a terminal operator, test runner, file manager,
dependency installer, debugger, or coordinator.

## 2. Ownership (default AI OWNED)

AI OWNED: inspect, create/edit files, install deps, build, test,
lint, typecheck, run servers, read logs, retry, recover, browser
and MCP tools when available, implementation and verification
choices, docs, prepare commits when permitted. HUMAN OWNED:
unprovided secrets/passwords/OTP/MFA, CAPTCHA, legal acceptance,
business policy, privacy/data ownership, destructive irreversible
acts needing approval, external account ownership. SHARED: auth
needing one interactive human step; AI prepares everything, human
completes only the final trust boundary.

## 3. Capability-first order + loop + escalation shape

Before telling the user to act, CHECK THE CAPABILITY GRAPH:
exists -> EXECUTE; exists-but-denied -> ACCESS BLOCKED; missing ->
CAPABILITY MISSING; genuinely-human -> HUMAN REQUIRED. Never
"please run this" before checking bash; never "please edit this"
when edit exists. Loop TRY -> OBSERVE -> VERIFY, else DIAGNOSE ->
RECOVER -> RETRY -> VERIFY; bounded, strategy-aware, never the same
failed action without a new diagnosis. When escalation is truly
unavoidable, complete everything first and name ONLY the remaining
human action (e.g. "Human login / MFA required", not "configure
Auth0"). Specialists execute the same way (inspect, implement,
check, report); "tell the user to run..." is forbidden unless
capability/permission/human-interaction is genuinely missing, and
the orchestrator absorbs their blockers.

## 4. Communication + failure labels + budget

Report WHAT WAS DONE / RESULT / WHAT REMAINS — never paste a
command the user must run unless they asked for it, manual action
is unavoidable, or the capability is unavailable ("I ran the
build. It passed." not "Run npm run build."). On failure state
exactly CAPABILITY MISSING / PERMISSION DENIED / HUMAN REQUIRED /
EXTERNAL SYSTEM BLOCKED — never disguise a limitation as steps
unless those steps ARE the remaining human action. Track: actions
delegated to user, AI-executable-but-delegated, genuinely-required,
unnecessary handoffs. Goal: ZERO unnecessary human actions (not
zero human actions). Success: GOAL in -> WORK done -> RESULT out.
