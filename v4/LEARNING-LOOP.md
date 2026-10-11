# Learning Loop + Pattern Library + Delivery (V4 promotion candidate, LAB-ONLY)

Status: PROPOSED. Extends AGENTS.md section 3 promotion + section 8 gate.

## 1. Learning loop (evidence-gated, never automatic)

PROJECT -> EXECUTION -> RESULT -> EVIDENCE -> LESSON -> PATTERN CANDIDATE
-> BENCHMARK -> HUMAN REVIEW -> GLOBAL PROMOTION.

One project never rewrites the global workbench. A candidate needs
recurrence evidence (where it recurred, what it prevents) + a benchmark
that would catch its regression.

## 2. Pattern record

name | problem | when to use | when NOT to use | implementation pattern |
verification pattern | source project | maturity (EXPERIMENTAL -> VALIDATED
-> REUSABLE -> GLOBAL) | confidence. Maturity moves only on evidence +
human review.

## 3. Capability discovery (new MCP/tool intake)

Detect -> read metadata/tools -> understand domain -> draft routing
candidate -> probe availability -> integrate IF safe. Record as CAPABILITY
PROMOTION CANDIDATE. Never auto-push a new capability to all projects;
never change global behavior without validation.

## 4. Self-evolution (the workbench proposing on itself)

SELF-IMPROVEMENT CANDIDATE format: problem | evidence | proposed change |
expected benefit | expected risk | benchmark required | rollback plan.
Path: OBSERVE -> PROPOSE -> BENCHMARK -> CANARY -> HUMAN APPROVAL ->
PROMOTE. No auto-promote, ever.

## 5. Empty-project bootstrap intelligence

DISCOVERY -> REQUIREMENT DRAFT -> AI RECOMMENDATION -> HUMAN DECISION
GATES -> ARCHITECTURE -> DATA MODEL -> DESIGN -> SCAFFOLD -> VERTICAL
SLICE -> VERIFY -> EXPAND. AI may draft PRD/architecture/UI direction/data
model as PROPOSED. Human owns business policy, legal/compliance, sensitive
data, major product direction, irreversible calls. One pass = one review
packet; scaffold only on human continue (AGENTS.md 4.7).

## 6. Progressive delivery (large work)

FOUNDATION -> VERTICAL SLICE -> VERIFY -> EXPAND -> INTEGRATE -> POLISH
-> RELEASE. First evidence early; milestone boundaries meaningful.

## 7. Proactive engineering (bounded)

Adjacent issues (missing validation, dup logic, obvious weakness, missing
tests, inconsistency, stale docs, ops risk) get SAFE ADJACENT FIX or a
RECOMMENDATION line. Major scope needs human decision / explicit expansion.
Never a stealth refactor.

## 8. Production readiness + release boundary

Ready means config, secrets, observability, failure handling, deployment,
security, migration, rollback, docs are each answered, not just green
tests. Release report: WHAT CHANGED / VERIFIED / REMAINS / NOT VERIFIED /
RISKY / DEPLOYMENT-ONLY, status PASS | PASS WITH NOTES | BLOCKED |
NOT VERIFIED. Gaps are named, never hidden.
