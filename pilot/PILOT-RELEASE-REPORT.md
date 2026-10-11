# PILOT RELEASE REPORT — Global AI Workbench (Windows pilot)

Date: 2026-10-01. Release engineer / product engineer / pilot ops / orchestrator.
Distribution channel: **D-03 Private repository** (human decision, recorded).

Status model is used strictly. Nothing below claims a state without evidence.

---

## 1. Pilot Objective

Deliver something a real person can install, check, roll back, uninstall, and
tell us what was confusing — not a package that merely exists. Success is
evidence of real use, not a green build.

## 2. Exact Payload

| item | value |
| --- | --- |
| package id | `wb-doctrine-pilot-1.1.0` |
| archive | `wb-doctrine-pilot-1.1.0.zip`, 80 719 bytes |
| archive sha256 | `c451247afb63a411ffeb5641013538a27b93784cbcf91f0c6968b0fa6cfce9ba` |
| installed doctrine | 24 files (`.md`/`.json`/`.jsonc`/`.txt`) |
| shipped runtime | 10 files under `wb-runtime\` (not installed) |
| total package entries | 35 + manifest |
| baseline `AGENTS.md` | `33E5C5CA…` (byte-identical, unchanged) |
| baseline `opencode.jsonc` | `4C8D44CE…` (byte-identical, unchanged) |
| baseline orchestrator | `0BFA9C88…` (promoted routing, unchanged this phase) |

The installable payload and the runnable diagnostic tool are **separate
components on purpose**: the installer's extension allowlist refuses executable
content, and widening it would be a security-posture change rather than a
packaging fix.

## 3. Package Integrity

- Checksum is `sha256sum`-compatible and verifiable by the pilot with one
  command before unpacking.
- `PACKAGE-MANIFEST.txt` ships **inside** the archive and lists a SHA256 for
  every file in both components.
- No secrets, `.env`, keys, `opencode.jsonc`, `node_modules`, lockfiles,
  harness scripts, transcripts, fixtures, or dev logs.
- **Unsigned.** The checksum proves the file is unchanged, not that it is
  authentically from the publisher. Stated plainly in the README.

## 4. Distribution Channel

**D-03 Private repository** (recommended, selected).

Chosen because the pilot is a small technical group that benefits from version
tags, controlled access, and re-fetchable earlier packages — while not
needing the setup cost of a public release page. Access control is the *only*
thing establishing who received the package, so the repository must stay
private.

Prepared automatically:

- `pilot/dist/repo/wb-doctrine-pilot/` — the exact clone content.
- `DISTRIBUTION-CHANNEL.md` — layout, tag `v1.1.0`, publish steps, pilot
  verification command.
- `CHANGELOG.md`, `VERSION`, pilot-facing `README.md` + `CHECKLIST.md`.

Not done, and not claimed: nothing has left this machine. Publishing needs your
account access (HUMAN REQUIRED for credentials only).

## 5. Installation

`wb install -Source .\doctrine -Target <dir>` → `INSTALL: INSTALLED`, 24 files,
`install-manifest.json` + `registration.json` written, tree verified.

The pilot user never copies files by hand, and never runs a raw installer
script with hand-picked paths.

## 6. Diagnose

`wb diagnose` → `STATUS: HEALTHY`, result-first, plain language, ends with
"What you need to do: nothing". `-Detail` adds the technical layer, FACT/GUESS
and the authority map on request.

A pilot-facing UX defect was found and fixed here: without `-Source`, the tool
compared the install against its own test sample and reported a version drift
that did not exist. The README now shows `-Source .\doctrine`.

## 7. Smoke Test

27/27, run through the **shipped** `wb` command against the staged repository
copy:

| # | scenario | result |
| --- | --- | --- |
| A | install via shipped CLI | PASS |
| B | `AI_INFERRED` rule shipped (decides, does not ask) | PASS |
| C | `AI_RECOMMENDED` decides without a menu | PASS |
| D | `HUMAN_REQUIRED` asks the human; bounded → selector | PASS |
| E | decision UI doctrine shipped; cancel ≠ approval | PASS |
| F | diagnose HEALTHY, result-first, `-Detail` adds depth | PASS |
| G | safe repair restores a damaged file, byte-identical | PASS |
| H | risky class refused; restore point creatable; rollback refuses without `-Confirm`; **fails closed on a broken chain**; allowed again after an honest restore | PASS |
| I | uninstall refuses without `-Confirm`, then completes; user file preserved; pilot files removed | PASS |

Two additional UX fixes came out of the smoke test rather than from inspection:

1. An unknown extra file was filed under "Warnings (can wait)". It is now under
   **"Need your decision"**, because an unfamiliar file might be something the
   user added deliberately, and the tool will not delete it.
2. A pilot had no way to save a restore point before experimenting. `wb
   snapshot` now exists as a thin wrapper over the already-proven function.

## 8. Interactive Decision UI

Promoted globally in the previous phase and verified present in the installed
copy:

- `AI_INFERRED` silent; `AI_RECOMMENDED` decides and records the assumption;
  bounded `HUMAN_REQUIRED` uses the interactive selector with numbered-text
  fallback; unbounded stays plain text.
- One surface for every human decision source; no per-feature menu.
- Cancel is `USER_CANCELLED`, never approval.
- Validator 19/19; live decision D-01 answered through the real selector.

Honest limitation: this payload ships the *rules* as text. It does not install
an assistant runtime that would exercise a menu on the pilot's machine, so the
checklist asks the pilot to read the installed gate section and report whether
the wording is clear. We do not claim a menu was exercised on a pilot machine.

## 9. Repair

Repair is bounded by the accepted authority rules: safe classes are restored
automatically after a backup; ambiguous classes return `NEEDS_APPROVAL` and
change nothing. Verified by deliberately damaging a file (restored) and by
adding an unknown file (refused).

## 10. Rollback

- `wb rollback -Confirm` restores a prior verified state; without `-Confirm`
  it refuses.
- Version residue from a newer payload is moved aside, never silently deleted.
- Restore points are hash-chained (D-02). A chain break makes rollback **refuse**
  rather than restore onto edited history.
- **Deletion of the newest restore point is indistinguishable from retention
  pruning.** Content tampering and middle removal are caught; that specific
  case is documented, not hidden.

## 11. Uninstall

Manifest-scoped. Verified: refuses without `-Confirm`, completes with it, a
user-created file next to the install survived, and no pilot file was left
behind.

## 12. Security

- Global developer configuration byte-identical before and after the pilot
  rehearsal: `AGENTS.md` `33E5C5CA…`, `opencode.jsonc` `4C8D44CE…`. No global
  install artifact was created.
- Destructive verbs require `-Confirm`.
- Installer refuses paths that escape the target, non-allowlisted extensions,
  and installs outside the permitted work root (observed working: an initial
  LAB-local install path was refused by the caller-trust guard).
- No telemetry, no network calls, no auto-update, no credentials in the
  package.
- The permission model stays developer-owned and was not shipped (N1).

## 13. Snapshot Trust

Decision D-02 selected hash-chaining over signing. Implemented as
`chain.json { seq, prev, contentHash }`, enforced in rollback (fail closed),
diagnosis (error + human route, plain-language message), and never auto-repaired
by the repair tool.

Detected: content tampering, middle restore-point removal, and a locally
rewritten chain whose later links no longer match. Harness 27/27.

Deliberately **not** enabled during the pilot: signatures, external trust
anchors, certificates. That would be an undeclared change to the trust model.
Status: `TRUST EVENT: NONE` observed during rehearsal.

## 14. User Feedback

No pilot user feedback yet — the pilot has not been distributed. The capture
form (`PILOT-FEEDBACK.md`) separates user experience from engineering
measurement and states that one person's preference does not become a product
rule automatically.

## 15. Engineering Findings

| # | finding | class | resolution |
| --- | --- | --- | --- |
| 1 | payload shipped stale pre-routing doctrine | BUG | fixed; build guard fails the build |
| 2 | `Copy-Item -LiteralPath 'dir\*'` produced an empty archive | BUG | fixed; staged-count guard |
| 3 | `core\` folder flattened in packaging → `wb` silently fell back to a lab path | DISTRIBUTION ISSUE | fixed; layout check now fails loudly |
| 4 | `wb` lacked install/repair/rollback/uninstall verbs | UX ISSUE | thin CLI over proven functions |
| 5 | package was doctrine-only while the README documents `wb` | DOCUMENTATION ISSUE | runtime ships as a separate component |
| 6 | diagnose false version drift without `-Source` | UX ISSUE | README documents `-Source` |
| 7 | unknown extra file filed as "can wait" | UX ISSUE | now "Need your decision" |
| 8 | no way to save a restore point | UX ISSUE | `wb snapshot` added |
| 9 | archive rebuilt after README edits — stale repo copy risk | DISTRIBUTION ISSUE | repo verification cross-checks the release manifest checksum |

Two of these were **false-success traps** rather than crashes: the flattened
`core\` folder and the stale repo copy. Both would have looked like "it works"
on the build machine. The harnesses now fail loudly on each.

## 16. Verified

All fresh, no assertion weakened:

| suite | result |
| --- | --- |
| global regression `verify` | 443/443 |
| promoted surface `verify-v4` | 204/204 |
| product-core | 71/71 |
| snapshot chain (D-02) | 27/27 |
| product-track | 25/25 |
| lifecycle drills | 14/14 |
| real lifecycle | 45/45 |
| pilot package | 24/24 |
| decision UI | 19/19 |
| pilot repository handoff | 14/14 |
| pilot smoke test (A–I) | 27/27 |

## 17. Partial

- Cancel via the keyboard (Esc) is doctrine- and validator-level, not a
  machine-exercised keypress.
- Menu rendering and navigation are host capabilities, proven interactively,
  not reproducible in automation.
- Cross-OS: untested (by decision D-01).

## 18. Unknown

- Whether real pilot users find the plain-language diagnosis clear — the main
  open question of this pilot.
- Whether pilots understand when `-Source` is needed.
- Whether an unsigned package is acceptable to pilot users.
- Whether the payload's scope (doctrine + diagnostics) matches what a pilot
  expected a "Workbench" to be.

## 19. Policy / Human Decisions

| id | decision | status |
| --- | --- | --- |
| N1 | local-first, Windows-first, no telemetry; developer mode separate | ACCEPTED |
| X1 | `wb diagnose` / `-Detail` / `-Repair` as the surface | ACCEPTED |
| X4 | balanced bounded auto-repair; ambiguous stays human | ACCEPTED |
| D-01 | pilot scope Windows-first | ACCEPTED (interactive) |
| D-02 | snapshot trust via hash-chain, not signing | ACCEPTED (interactive) |
| D-03 | distribution channel: private repository | ACCEPTED (interactive) |

Still human-owned: repository credentials and the invite list for pilot users.

## 20. Final Pilot Status

```
PACKAGE_READY        ✔ verified, checksum recorded
DISTRIBUTION_READY   ✔ channel chosen, channel artifact prepared and verified
DISTRIBUTED          ✘ nothing has left this machine
INSTALLED            ✘ not on a pilot user's machine
PILOT_VERIFIED       ✘ only agent-run rehearsal (install/diagnose/repair/
                        rollback/uninstall all passed)
PILOT_ACTIVE         ✘ no real user yet
```

**Status: `PILOT_BLOCKED` on repository access only.** Everything technical is
done and evidenced. The single remaining action is a human one: create the
private repository, push `pilot/dist/repo/wb-doctrine-pilot`, tag `v1.1.0`,
and invite the pilot users. Then feedback collection begins.

Next action after distribution: pilot installs from the repo, runs
`PILOT-CHECKLIST.md`, returns `diagnose -Detail` output. First real feedback
decides whether the plain-language surface needs work before any wider pilot.