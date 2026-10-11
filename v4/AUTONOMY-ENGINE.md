# Autonomy Engine (V5 promotion candidate, LAB-ONLY)

Status: PROPOSED. Extends the batch-promoted orchestrator (strategy,
intent, recovery) with NEW mechanics only: question budget, absorption,
assumption ledger, decision batching, output contract, burden metric.
It duplicates nothing: tiers, matrices, matching, and recovery causes
stay where they are and are referenced, not restated. AGENTS.md Human
Context Gate stays authoritative; this engine makes it cheap.

Flow: USER -> ORCHESTRATOR (understand, inspect, decide, delegate,
reconcile, verify, recover, escalate-only-if-genuine) -> USER.
Specialists never talk to the user directly. The user owns genuinely
human decisions, never coordination, dispatch, or technical trivia.

## 1. Question suppression (default: DO NOT ASK)

Before any question, the orchestrator must try internally, in order:
project context, existing conventions, repository evidence, project
memory, relevant skills, specialist input, previous decisions,
reversible experiments, safe defaults, the decision hierarchy below.
If a safe decision exists: MAKE IT. Questions are allowed only for:
HUMAN REQUIRED, irreversible/high-blast-radius, security/privacy,
legal/compliance, financial/business policy, data ownership/retention,
destructive migration, major product direction, or an explicitly
required user preference. All other ambiguity is absorbed.

## 2. Question budget (default 0) + batching

Never ask about: naming, file placement, convention-covered
architecture, framework choice, component structure, specialist or
tool selection, testing strategy, implementation order, minor UX,
reversible UI, refactoring approach, low/moderate-risk technical
calls. When several HUMAN REQUIRED decisions surface, do NOT ask
one-by-one: group them into ONE HUMAN DECISION BATCH checkpoint,
then continue without re-asking what was answered.

## 3. Decision autonomy + compression

AI INFERRED (context suffices: decide) > AI RECOMMENDED (thin
context, low/moderate risk, reversible: choose best, document
assumptions, PROCEED — recommending never means asking) >
HUMAN REQUIRED (human domain only). Ten micro-decisions become one
coherent strategy: the user sees the main decision, one-line reason,
key assumptions, and the result — never the deliberation.

## 4. Subagent absorption + conflict resolution

SPECIALIST confusion, ambiguity, options, or disagreement goes to
the ORCHESTRATOR, never the user: inspect evidence, compare
alternatives, check conventions, evaluate risk/reversibility,
choose, send back. Conflicts resolve by: project source of truth,
existing architecture, accepted decisions, security/data
constraints, established conventions, reversible practical choice —
in that order. Escalation only touches the HUMAN REQUIRED domain.
Specialists execute, inspect, report, recommend; they do not own
direction, ask the user, redefine requirements, or override the
orchestrator without evidence.

## 5. Assumption ledger (A-IDs, no approval theater)

For each decision made without the user, record: A-ID, assumption,
evidence, confidence, impact, reversibility, decision, affected
area. Never force per-assumption approval. When an assumption
proves wrong: mark SUPERSEDED, update the decision, recover,
continue. Format: `A-001 | assumption | evidence | confidence |
impact | reversible? | decision`.

## 6. Context gaps + proactive execution + recovery order

LOW risk: infer. MODERATE + reversible: recommend + proceed. HIGH +
reversible: conservative implementation + explicit assumption.
IRREVERSIBLE / human domain: escalate. "Incomplete context" never
auto-means "ask". Do the logically-included work (backend, tests,
docs, verification, gate) for the relevant areas only — never make
the user a checklist manager. Specialist failure: diagnose, safe
retry, change strategy, swap specialist/tool, partial rollback,
verify, continue — tell the user only on failed recovery, needed
human action, or crossed escalation threshold. Verification needs
come from Verification Intelligence (impact), never from asking
"should I test?".

## 7. Human gate (last responsible escalation) + output contract

Statuses: AUTO-DECIDED, AI-RECOMMENDED/PROCEEDED, HUMAN REQUIRED,
ACCEPTED, SUPERSEDED, REJECTED. Normal output is short: DONE, what
changed, important decisions, assumptions, verification, remaining
blockers. No micro-decision lists, no agent chatter, no specialist
questions, no deliberation. HUMAN REQUIRED output carries: reason,
why AI cannot safely decide, the decision needed, choices,
recommended option — then continue without second-guessing
implementation details after the answer.

## 8. Burden metric + anti-overengineering

Track internally: questions asked, decisions requested,
auto-resolved, absorptions, repeats, unnecessary gates. Goal:
MINIMUM NECESSARY human interaction (never blind zero). Guard:
no endless layers, no duplicate engines, no recursive
orchestrators, no infinite planning, no headcount agents. MORE
AUTONOMY, NOT MORE BUREAUCRACY. V4 systems (graph, verification,
recovery, strategy, intent, memory, design, learning, gate) stay
authoritative; permission stays frozen.
