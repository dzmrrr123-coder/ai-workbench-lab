# HANDOFF.md — working with a remote agent

How work moves between this machine, a remote cloud agent, and a human — through git,
with evidence. Written for this repo; applies to any agent platform that can clone,
branch, commit, and open a PR.

## 0. The rule everything else follows

**Chat is not transferable. The repo is.** A remote agent cannot read a conversation;
it can read files, branches, commits, PRs, and CI results. So every handover is three
artifacts: a branch, a checkpoint, and a PR that carries proof.

## 0.1 When not to use this

This protocol costs a checkpoint and a branch. That is a good trade when work crosses a
session, an agent, or a human decision — and a waste when it does not.

| Situation | Use it? |
|---|---|
| Task finishes in this session, one agent | No. Do the work, verify, report. |
| Work outlives the session or the context window | Yes — checkpoint is mandatory |
| Work crosses agents (local ↔ remote) | Yes — checkpoint + branch + PR |
| A human decision or merge is needed | Yes — the PR is the record |
| Parallel agents | Yes — scope lists are what prevent conflicts |

The minimum viable handoff is three things: `CHECKPOINT.md`, a branch, and CI. The brief
and PR templates are writing aids, not extra gates.

## 1. Roles

| Role | Does | Cannot |
|---|---|---|
| Local agent (orchestrator) | discovery, planning, verified changes, review of returned work, **merge after verification when the human delegates it** | approve a trust boundary, spend money |
| Remote agent | long execution, large reads, parallel tasks, work while the laptop is off | merge, approve a trust boundary, spend money |
| Human | account access and auth, secrets, money, product direction, accept risk, merge **unless delegated** | — these stay yours by design |

The laptop being off changes *who executes*, never *who is accountable*. Merge authority is
the one right the human can hand over: it is delegated to the local agent only after the
review and the re-run in step 6, and the delegation is recorded (§2.1).

## 2. The loop

```
LOCAL                  REMOTE                      GITHUB
  │
  ├─ 1 handoff branch ───────────────────────────▶ branch handoff/<slug>
  │    + CHECKPOINT.md                             (pushed, visible)
  │
  │                      2 pickup ◀─────────────── clone, read AGENTS.md →
  │                                                HANDOFF.md → CHECKPOINT.md
  │                      3 work + commits ────────▶ same branch
  │                      4 PR + evidence ─────────▶ pull request
  │
  │ ◀──────────────────── 5 CI runs ────────────── status checks
  │
  ├─ 6 review + re-run the load-bearing check
  └─ 7 merge (human, or the local agent when delegated) ─▶ main
```

1. **Handoff (local).** Commit the files **in scope** — *uncommitted work does not
   exist remotely*. Unrelated dirty files are fine and stay local; they simply will not
   appear in the remote clone. Write `CHECKPOINT.md`, commit, push `handoff/<slug>`.
   Never push to `main`.
2. **Pickup (remote).** Read `AGENTS.md` → `HANDOFF.md` → `CHECKPOINT.md` → task docs.
   If `CHECKPOINT.md` is missing, say so and start from the task docs; never invent state.
3. **Work (remote).** Small commits, Conventional Commits. Stay inside the scope list.
4. **Proof (remote).** The PR body is claims plus evidence: every command and its actual
   output, plus what was **not** verified.
5. **Gate (CI).** Red = stop, no exceptions. Green is not a merge.
6. **Review (local).** Re-run the check the completion claim depends on. A checkpoint and
   a PR are claims, not sources (AGENTS.md §7.2).
7. **Merge (human, or the local agent when delegated).** By default only the human merges.
   If the human delegates it (§2.1), the local agent merges **only after** step 6 passed on
   fresh evidence. Then delete the branch and update or delete `CHECKPOINT.md`.

## 2.1 Merge authority

Default: the human merges. A standing instruction such as "otomatis aja" delegates the
merge to the local agent, under three conditions that never move:

1. **Step 6 ran fresh.** The check the completion claim depends on was re-run by the local
   agent after the last commit. No green PR body, no CI badge, and no specialist report
   substitutes for that run.
2. **The merge is recorded.** Merge commit hash, the checks that justified it, and the
   branch deleted afterwards.
3. **The platform's own auto-merge stays off.** Delegation is a human decision applied by
   the orchestrator after review — not GitHub merging on a green check. A red or missing CI
   run still stops the merge.

What delegation never covers: account access and browser approval, secrets, money, product
direction, security or data boundaries, and any irreversible operation. Those stay
`HUMAN REQUIRED` regardless of how the merge is handled.

## 3. The checkpoint contract

Fields (AGENTS.md §6): `OBJECTIVE`, `COMPLETED` (each with evidence), `ACTIVE`,
`CHANGED`, `DECISIONS`, `ASSUMPTIONS` (A-IDs), `BLOCKERS` (human only, else `NONE`),
`EVIDENCE` (with freshness), `RESUME`.

Template: [`CHECKPOINT.template.md`](CHECKPOINT.template.md).

Two rules make it useful:

- It is written for the **next** agent, not for the writer.
- Every `COMPLETED` item carries the check that proves it. An item with no check is
  `EXECUTED`, not `VERIFIED`.

## 4. Parallel work

- One task = one branch = one PR = one **non-overlapping** file scope.
- Shared files (`package.json`, lockfiles, `AGENTS.md`, root config, shared components)
  are serialized: one owner at a time.
- Two PRs touching one file → merge one, rebase the other. Never resolve a conflict by
  guessing which side is right.
- Start with one remote agent. Add a second only when the file scopes are provably
  disjoint. Parallel agents without disjoint scopes produce conflicts, not speed.

## 5. Set up on the remote platform

Checklist — verify the exact menu names in that platform's own docs; the principles do
not change:

1. **GitHub access scoped to this repo only**, not the whole account.
2. **Branch protection on `main`**: require a PR, require status checks, no force push.
   This is what makes "checked via GitHub" real.
3. **Secrets: start with zero.** If a task genuinely needs one, use a scoped, expiring
   token. Never paste `.env` contents into the agent or a prompt.
4. **Environment**: confirm the cloud VM can run the checks the PR will claim. This
   repo's CI runs on `windows-latest`; a Linux VM may not run `wb-check.ps1` identically.
   If it cannot, the claim is `UNVERIFIED`, not `PASS`.
5. **Connectors / MCP (400+): enable none initially.** Add one only when a task needs it.
   Each connector is both a data-exfiltration surface and a permission you grant.
6. **Start with one concurrent agent, platform auto-merge off.** Merge authority may be
   delegated to the local agent (§2.1); that is a reviewed merge, not auto-merge on green.

## 6. What to send — the brief

Two things travel: **access** (repo + branch) and the **brief text**. The brief must be
self-contained, because the remote agent starts with zero context.

Copy-paste block, fill the `<...>`:

```markdown
# Handover task — <title>

You are taking over work from another agent. This repo has its own rules and they bind
you. Read, in order, before writing any code:
1. AGENTS.md (root)
2. HANDOFF.md (root)
3. CHECKPOINT.md (if present; if absent, say so and start from the task docs)
4. <task docs, e.g. PLAN.md / PRD.md / DESIGN-DIRECTION.md in the project folder>

## Task
<desired outcome in 1–3 sentences — the result, not the steps>

## Boundaries
- Branch: handoff/<slug>. Never commit or push to main.
- May change: <paths>
- Must not change: <paths, or "anything outside the list above">
- Non-goals: <what is deliberately not being done>

## Definition of done
<checkable conditions, e.g. "npm run build exits 0", "test X passes", "page renders at
390px">

## How to report
The PR body must contain:
- summary of the change (not a file list)
- every command run + its actual result (paste output; never summarize to "passed")
- what was NOT verified, and why
- risks / items needing a human decision
- gate status: PASS | PASS WITH NOTES | BLOCKED | NOT VERIFIED

## Prohibitions
- Do not merge.
- Do not write PASS for a check you did not run.
- Do not read, print, or commit secrets or .env contents. If you need one, stop and ask
  in the PR.
- Do not refactor outside scope, even if it looks cleaner.
```

Why each part earns its place:

| Part | Prevents |
|---|---|
| outcome, not steps | the agent inventing scope |
| May / Must-not lists | unrelated files rewritten, merge conflicts |
| checkable definition of done | "done" becoming a feeling |
| report format | "all tests pass" with no output |
| prohibitions | fake PASS, secret leakage, drive-by refactors |

## 7. What never travels

- `.env`, credentials, API keys, tokens, private keys
- production database access
- org-wide repository access
- customer or personal data
- "just improve it" with no scope — that is a blank cheque for scope creep

## 8. Who proves what

| Claim | Proved by | Not proved by |
|---|---|---|
| "build passes" | CI log or pasted command output | the agent saying so |
| "tests pass" | runner output with counts | a green check you did not open |
| "UI works" | rendered screenshot or browser run | reading the source |
| "safe / secure" | explicit threat review | a passing build |
| "done" | mergeable PR + a re-run of the key check | a long summary |

**This repo's CI gap, stated plainly:** `delivery-gate.yml` runs `wb-check.ps1` and
`verify-evidence.ps1`, which audit the *workbench itself*, not arbitrary sub-projects.
A handover touching, say, `aruna-resort-landing/` gets a green check that says nothing
about that folder. Until a per-project workflow exists, the PR must paste that project's
own check commands and output, and the human must read them.

**Remote clones only contain committed files.** Checks that depend on gitignored paths
(e.g. `fixtures/`) cannot run there; mark them `UNVERIFIED` remotely and run them locally
after merge.

## 9. Failure modes

| Symptom | Cause | Fix |
|---|---|---|
| Remote agent "can't find" recent work | local changes uncommitted | commit and push the handoff branch |
| PR conflicts everywhere | two agents on one scope | serialize, or split by file |
| "All tests pass" but `main` breaks | check not run, or run in the wrong env | demand raw output and the CI log |
| Agent rewrote unrelated files | brief had no scope list | add May / Must-not lists |
| Agent invented product decisions | task written as steps with no non-goals | restate outcome + non-goals; humans decide |
| Context ran out mid-task | huge reads, no checkpoint | write `CHECKPOINT.md` before the run, not after |
| Remote agent ignores the project rules | `AGENTS.md` is untracked — a clone only contains committed files | run `git ls-files AGENTS.md` before the handoff; commit it |

## 10. One rule

If it is not in the repo, it did not happen. If it is not in the CI log or a pasted
command output, it is not verified.
