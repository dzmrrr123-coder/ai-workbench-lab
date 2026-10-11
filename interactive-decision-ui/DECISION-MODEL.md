# DECISION-MODEL.md — structured human decision representation (LAB-ONLY)

Purpose: one internal shape for any human decision, so a single UI path can
serve every HUMAN_REQUIRED source. This is a specification + a deterministic
LAB reference implementation, not a new engine: the orchestrator remains the
only decision maker and the only thing that talks to the user.

## 1. Decision record (the shape)

```
Decision
  id            stable identifier for this task/session (e.g. D-01)
  title         what is being decided (one line, plain language)
  context       why it needs the human (1-3 sentences)
  class         HUMAN_REQUIRED | AI_RECOMMENDED | AI_INFERRED
  bounded       true | false            (options exist?)
  options       [ { label, explain, consequence?, recommended } ]
  customAllowed true | false            (values outside the list possible?)
  recommendIdx  index of the single recommended option, or -1
  selected      chosen option label | null | "CANCELLED"
  customValue   text when selected is Custom
  scope         where the answer applies (project/session/file paths)
  resumeState   what the orchestrator does after the answer
```

Invariants (checked by the LAB validator):
- 2-4 options when bounded; never 10+.
- exactly one option may carry recommended=true (0 only if the AI has no
  honest preference; 2+ is a defect).
- Custom appears only when customAllowed=true; after Custom, plain text
  input, validated, then recorded.
- selected=CANCELLED is a distinct state, never equal to any option.
- class=AI_INFERRED never produces a decision record at all.

## 2. Routing (which surface, given the class)

| class | surface |
| --- | --- |
| AI_INFERRED | none: decide, act, record the assumption |
| AI_RECOMMENDED | none by default: decide + record assumption; surface ONLY when the choice is actually human-owned |
| HUMAN_REQUIRED + bounded | interactive select (host capability); fallback = numbered text |
| HUMAN_REQUIRED + unbounded | plain text input (no menu) |

Every HUMAN_REQUIRED source uses this one routing: gate verdicts, product /
policy choices, security or risky-operation approval, repair authority,
install/update/rollback choices, pilot/release choices. No per-feature UI.

## 3. Resume and cancel

- After selection: record, then the orchestrator resumes automatically
  (execute -> verify -> report). No second confirmation, no re-ask.
- Cancel (Esc): selected = CANCELLED. Never approval. Orchestrator then
  chooses safe resume on a safe default, defer, or stop, and says which.
- The answered decision stays available for the rest of the task/session so
  it is never asked twice (existing memory/state mechanisms, no new engine).