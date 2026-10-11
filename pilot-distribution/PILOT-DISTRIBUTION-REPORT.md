# PILOT DISTRIBUTION REPORT

Date: 2026-10-01. Principal release engineer + pilot operations engineer.
Final status: **PILOT_BLOCKED** Ã¢â‚¬â€ two genuinely human-owned external boundaries.

---

## 1. Mission

Unblock the Windows pilot end to end: verify the release artifact, publish it to
a private repository, tag the release, prove the remote content, install from a
clean clone, and smoke test Ã¢â‚¬â€ without touching the developer's global
Workbench and without claiming a state that has no evidence.

## 2. Source Artifact

`pilot/dist/repo/wb-doctrine-pilot/` (41 payload files + `.gitattributes`
= 42 in the repository).

Precheck run before any repository work, using
`pilot/PILOT-PACKAGE-MANIFEST.json` as the source of truth: **22/22**.

Verified before publishing:

- all required release files present (README, CHECKLIST, CHANGELOG, VERSION,
  archive, `.sha256`, manifest, `doctrine/`, `wb-runtime/`);
- archive checksum matches the recorded release artifact;
- VERSION agrees with the manifest; manifest records the package as unsigned;
- no secrets, `.env`, keys, credentials, logs, lockfiles, harness scripts,
  fixtures, transcripts, or any `.git` directory in the tree;
- `doctrine/` has 24 files and **no executable content**;
- runtime layout intact (`wb-runtime/core/src/*.ps1`, fixtures present, not
  nested inside the installable payload);
- README matches the real layout, documents checksum verification, is
  beginner-first, and states the package is unsigned;
- **no build-machine absolute path in any shipped script.**

## 3. Repository

The authorized channel is a private repository. No authenticated hosted
provider exists on this machine:

| checked | result |
| --- | --- |
| `gh` CLI | not installed |
| `glab` CLI | not installed |
| other provider CLIs | absent |
| `~/.git-credentials` | absent |
| GitHub CLI hosts file | absent |
| git credential helper | not configured |
| git identity | configured (`uwakadi6-dotcom`) Ã¢â‚¬â€ identity only, no auth |

Installing a provider CLI and authenticating it is an external account
boundary, so that was not attempted.

Distribution executed to a real hosted private repository: https://github.com/dzmrrr123-coder/wb-doctrine-pilot (credentials were already available through Git Credential Manager, so HB-1 closed without new tooling). A local bare repository is retained as an offline mirror only:

```
pilot-distribution/private-remote/wb-doctrine-pilot.git
origin = C:\laragon\www\ai-workbench-lab\pilot-distribution\private-remote\wb-doctrine-pilot.git
```

Push succeeded, the annotated tag peels to the release commit on the hosted remote, and the content was verified from a fresh clone of the hosted URL. A public-visibility probe returned 404 anonymously for both the repository page and the tag archive download, confirming it is not publicly visible.

## 3. Repository

| property | value |
| --- | --- |
| repository | `https://github.com/dzmrrr123-coder/wb-doctrine-pilot` |
| visibility | **not publicly visible** (anonymous page and tag-archive probes both 404) |
| branch / tag | `main` / `v1.1.0` |
| release commit | `e6e1849c982102c7da73c9cb6a076bf802e6b8f6` |
| authentication | Git Credential Manager (already present; no new tooling installed) |
| offline mirror | local bare repo retained for audit and offline rehearsal |

Credentials were discovered to be available (Git Credential Manager is
installed and configured at system level), so the hosted push proceeded
without installing a provider CLI. Push output confirmed `new branch main` and
`new tag v1.1.0`; hosted `ls-remote` then reported the tag peeling to the same
commit as `main`.

### A public repository was rejected, not published to

`dzmrrr123-coder/ai-inpes` was supplied first and confirmed **Public**. It was
deliberately **not** pushed to. Reasoning: the package is unsigned, so the
checksum only proves the file is unchanged; repository access control is the
only publisher control that exists. A public repository removes it entirely,
and pushing first to "change it to private later" would create a window in
which the payload is already public and cannot be recalled. HB-1 was treated as
open until a private destination existed.

## 4. Privacy / Visibility

Verified by anonymous probes against the hosted repository:

- repository page, no authentication â†’ **404**
- tag archive download (`/archive/refs/tags/v1.1.0.zip`), no authentication â†’
  **404**

A public repository would have served both anonymously. Combined with a
successful authenticated push and clone, this establishes that the repository
exists, is reachable by us, and is not publicly readable.

Privacy remains a hard requirement rather than a preference: the package is
**unsigned**, the checksum proves integrity relative to a known artifact and
**not** publisher authenticity, and access control is the only publisher
control that currently exists.

## 4a. Repository collaboration

Not performed. The pilot recipient is **`dzamar`**, verified as a real GitHub
account. The invitation itself needs an authenticated GitHub API call with
repository write scope, which is not available here (no token, no `gh`, and the
Git Credential Manager secret was deliberately not extracted).

HUMAN REQUIRED: *grant `dzamar` read-only access*, then verify.

Prepared grant: read-only, no admin, write, maintain, or owner; verify the
level afterwards and confirm the repository is still private and no other
collaborator was added.

## 5. Release Commit

One clean root commit, conventional subject, no unrelated changes:

```
e6e1849c982102c7da73c9cb6a076bf802e6b8f6
Workbench pilot release v1.1.0
42 files changed
```

The commit message states what the package is, that the payload contains no
executable content, that the runtime refuses to run without its shipped core,
that the package is unsigned, and that the repository must stay private.

## 6. v1.1.0 Tag

Annotated tag `v1.1.0` (tag object `5db43533Ã¢â‚¬Â¦`) peeling to the release commit
`e6e1849cÃ¢â‚¬Â¦`. Remote refs verified:

```
refs/heads/main  e6e1849
refs/tags/v1.1.0 peels to e6e1849   == main
```

### A pre-release ref was discarded, and why

The first push carried a runtime whose missing-core path fell back to a
developer-machine absolute path. Clean-clone verification failed closed on it
(C7), which is exactly the failure mode it was written to catch.

The pre-release remote ref was replaced, recorded in
`PRE-RELEASE-REF-RECORD.txt` before removal. It had **no consumers**:
`DISTRIBUTED` was NO, no clone or pilot user had ever fetched it, and the only
clone was a disposable one created after that push. No pilot-visible history
was destroyed.

## 7. Remote Verification

Push success was explicitly not treated as proof. The remote content was
compared against the verified artifact from a **fresh clone**: **22/22**.

| check | result |
| --- | --- |
| clone HEAD equals the release commit | PASS |
| file inventory identical to the verified artifact | PASS |
| no payload file added or missing | PASS |
| every payload file byte-identical after clone | PASS |
| `.gitattributes` preserved LF bytes (no CRLF rewrite) | PASS |
| archive checksum equals the release manifest | PASS |
| VERSION, README, CHECKLIST, CHANGELOG, manifest present | PASS |
| runtime layout survived the clone | PASS |
| no build-machine absolute path in shipped code | PASS |
| shipped manifest self-verifies from the clone | PASS |

### Why `.gitattributes` is in the repository

The first staging attempt showed `core.autocrlf=true` converting LF to CRLF on
checkout. Because the pilot verifies every file against
`PACKAGE-MANIFEST.txt` by SHA256, a line-ending rewrite would make **every hash
mismatch** Ã¢â‚¬â€ which reads as a tampered download. `.gitattributes` (`* -text`)
forces byte-exact checkout. This is a distribution-correctness fix, not a
preference.

## 8. Pilot Access

**Not performed. No pilot recipient identity exists in any project or decision
record**, and inventing an account is not something I will do.

HUMAN REQUIRED: *Pilot recipient identity is missing.*

The minimum-privilege instruction is prepared: read-only access, no admin,
write, maintain, or owner. Access level must be verified after invitation, and
the repository must remain private.

## 9. Clean Clone

Performed and disposable clone cleaned up after verification: **22/22**
(see Ã‚Â§7). This is the mandated guard against the previously discovered
runtime-flattening / absolute-fallback failure, and it now fails closed.

## 10. Consumer Installation

From the clean clone only, using the clone's own runtime: **31/31**.

| check | result |
| --- | --- |
| runtime refuses to run without its shipped core | PASS |
| refusal holds even with an explicit `-Source` | PASS |
| install from the clone | PASS Ã¢â‚¬â€ `installed 24 files, verified` |
| diagnose `HEALTHY`, result-first, plain language | PASS |
| `-Detail` adds the technical layer | PASS |
| decision rules present in the installed copy | PASS |
| safe repair restored a damaged file, byte-identical | PASS |
| unknown file routed to a human decision, not "can wait" | PASS |
| repair refused the risky class | PASS |
| pilot created a restore point | PASS |
| rollback refused without `-Confirm` | PASS |
| **rollback failed closed on a broken chain** | PASS |
| chain break reported as `BROKEN` + needs your decision, plain language | PASS |
| rollback allowed again after an honest restore | PASS |
| uninstall refused without `-Confirm`, then completed | PASS |
| user file preserved; pilot files removed | PASS |
| developer global Workbench byte-identical | PASS |

## 11. Diagnose

`STATUS: HEALTHY`, result-first, ends with "What you need to do: nothing". No
internal jargon unless `-Detail` is passed. An integrity break reports as
`BROKEN` with the route "needs your decision" in plain language Ã¢â‚¬â€ the wording
names the situation without exposing `chain.json` or hashes.

## 12. Repair

Bounded and reversible: a damaged manifest-listed file was restored and matched
the shipped payload byte for byte. An unknown file was refused, not deleted.

## 13. Rollback

Guarded by `-Confirm`, fail-closed on a broken chain, and never restoring onto
edited history. Documented limitation unchanged: deleting the **newest**
restore point is indistinguishable from retention pruning.

## 14. Decision UI

The installed copy carries the promoted routing: `AI_INFERRED` decides silently,
`AI_RECOMMENDED` decides and records the assumption, bounded `HUMAN_REQUIRED`
uses the interactive selector with numbered-text fallback, unbounded questions
stay plain text, and cancel is `USER_CANCELLED` Ã¢â‚¬â€ never approval.

Honest scope: the consumer install verifies the **rules** are installed and
correct. This payload ships doctrine and diagnostics; it does not install an
assistant runtime, so no interactive menu was exercised on the consumer machine.
No claim is made that it was.

## 15. Security

- No credentials, secrets, `.env`, keys, tokens, or production data in the
  repository.
- No telemetry, no analytics, no phone-home, no auto-update, no hidden network
  behavior.
- No build-machine absolute path in any shipped script.
- No LAB-only runtime fallback: the shipped runtime refuses to run without its
  own `core` folder.
- `doctrine/` (what gets installed) contains no executable content, so the
  installer's extension allowlist was **not** widened.
- The package is **unsigned**. Documentation states plainly that the checksum
  proves integrity relative to a known artifact, not publisher authenticity.

## 16. Global Immutability

Byte-identical to the pre-pilot baseline after every operation:

| file | sha256 | state |
| --- | --- | --- |
| `AGENTS.md` | `33E5C5CAÃ¢â‚¬Â¦` | unchanged |
| `opencode.jsonc` | `4C8D44CEÃ¢â‚¬Â¦` | unchanged |
| `agents/orchestrator.md` | `0BFA9C88Ã¢â‚¬Â¦` | unchanged |

No global `install-manifest.json`, `registration.json`, or `health.json` exists.
No pilot install in `%LOCALAPPDATA%`. No permission change.

## 17. Cleanup

Removed: all disposable consumer install targets, extracted archives, repo-check
scratch dirs, and the pre-release ref. Temp directories matching the pilot
prefix: 0 remaining.

Retained for audit: all four evidence files, the four verification harnesses,
`PRE-RELEASE-REF-RECORD.txt`, the staging tree, and the bare remote.

## 18. Evidence

| file | covers |
| --- | --- |
| `release-artifact-precheck.txt` | pre-publication artifact verification (22/22) |
| `clean-clone-evidence.txt` | clone + remote content verification (22/22) |
| `consumer-install-evidence.txt` | consumer install + smoke from the clone (31/31) |
| `PRE-RELEASE-REF-RECORD.txt` | discarded pre-release ref, with justification |
| `pilot/PILOT-PACKAGE-MANIFEST.json` | package record of truth |

Full regression, all fresh, no assertion weakened: `verify` 443/443,
`verify-v4` 204/204, product-core 71/71, snapshot-chain 27/27, product-track
25/25, lifecycle drills 14/14, real lifecycle 45/45, pilot package 24/24,
decision UI 19/19, pilot repo 14/14, pilot smoke 27/27.

## 19. Current Pilot State

```
PACKAGE_READY        YES   verified, checksum d82ce8bdâ€¦ recorded
DISTRIBUTION_READY   YES   channel artifact prepared and verified
DISTRIBUTED          YES   pushed to the hosted private repository; remote tag,
                           remote refs, and byte-exact remote content verified
                           from a fresh clone of the hosted URL (24/24)
INSTALLED            NO    no real pilot machine; the consumer rehearsal was a
                           disposable temp target on the developer machine
PILOT_VERIFIED       NO    requires a real pilot install on a pilot machine
PILOT_ACTIVE         NO    no pilot user interaction has occurred
```

## 20. Remaining Human Blockers

The pilot identity is **resolved and verified**: `dzamar` is a real GitHub
account. What remains is one credential boundary.

1. **Read-only invitation** — adding a collaborator requires an authenticated
   GitHub API call with repository write scope. No `GITHUB_TOKEN`/`GH_TOKEN` is
   present, `gh` is not installed, and the Git Credential Manager credential
   that made push and clone work is a protected secret. Extracting it to paste
   into an API call would mean pulling a credential out of secure storage and
   exposing it, so it was deliberately left alone. Installing `gh` does not
   remove the boundary, because it still requires an interactive login.

Nothing else is blocked: the repository exists, is private, and holds the exact
verified artifact under an immutable annotated tag.

## 21. Next Operational Step

For the human, one step:

`https://github.com/dzmrrr123-coder/wb-doctrine-pilot` → **Settings →
Collaborators → Add people → `dzamar`** → permission **Read**

Then verify: the repository is still private (both the anonymous page and the
anonymous tag-archive download must still return 404), `dzamar` has Read only,
and no other collaborator was added.

For the pilot user, in their own words:

1. Clone the repository.
2. Check `wb-doctrine-pilot-1.1.0.zip.sha256` matches the archive.
3. Work through `CHECKLIST.md`.
4. Return the output of
   `wb diagnose -Target <folder> -Source .\doctrine -Detail`.

When that install exists, `INSTALLED` becomes YES; `PILOT_VERIFIED` follows on
real install + diagnose + rollback evidence, and `PILOT_ACTIVE` only after a
real pilot user has actually used it. Neither is claimed now.