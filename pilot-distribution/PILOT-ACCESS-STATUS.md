# PILOT ACCESS STATUS — Global AI Workbench 1.2.0

Date: 2026-10-01. Pilot: `uwakadi6-svg`.

## Repository

| property | value |
| --- | --- |
| repository | `https://github.com/dzmrrr123-coder/wb-doctrine-pilot` |
| visibility | **PRIVATE** — verified by anonymous probe (page 404, tag archive 404) |
| release branch | `release/v1.2.0` (commit `f24ea41`) |
| release tag | `v1.2.0` (peels to `f24ea41`) |
| default branch | `main` — deliberately left at the v1.1.0 commit |
| v1.1.0 tag | `5db43533` — unchanged, immutability holds |
| signed release | **no** — the checksum proves the file is unchanged, not publisher authenticity |

Verified from a clean clone of the **hosted** repository: 48 files, `VERSION`
1.2.0, archive checksum `ba3f013a…` matches its `.sha256`, zero build-machine
paths.

## Access granted to the pilot

| field | value |
| --- | --- |
| pilot user | **`uwakadi6-svg`** |
| account exists | yes (verified) |
| access level required | **read** |
| invitation performed | **NO — blocked, see below** |

No collaborator has been added yet. No identity was guessed: the account name
came from the human owner.

## Why the invitation was not automated

Adding a collaborator requires an authenticated GitHub API call with
repository write scope.

| capability | state |
| --- | --- |
| push / clone over HTTPS | works (Git Credential Manager is signed in as `dzmrrr123-coder`) |
| `GITHUB_TOKEN` / `GH_TOKEN` | absent |
| `gh` CLI | not installed |
| Git Credential Manager secret | **not extracted, deliberately** |

The credential that made the push work is stored as a protected secret.
Extracting it to paste into an API call would mean pulling a credential out of
secure storage and exposing it in this session, which is exactly what must not
happen. Installing `gh` does not remove the boundary either: it still needs an
interactive login.

## Exact step for the repository owner

Repository: `https://github.com/dzmrrr123-coder/wb-doctrine-pilot`
→ **Settings → Collaborators → Add people → `uwakadi6-svg`** → permission: **Read**

Read-only means no admin, no write, no maintain, no owner. The pilot only needs
to read and clone.

### Verify after granting

1. The repository is still private — both of these must still return 404 while
   signed out:
   - `https://github.com/dzmrrr123-coder/wb-doctrine-pilot`
   - `https://github.com/dzmrrr123-coder/wb-doctrine-pilot/archive/refs/tags/v1.2.0.zip`
2. `uwakadi6-svg` appears with **Read** only.
3. No other collaborator was added.

## What the pilot receives

- `release/v1.2.0` and tag `v1.2.0`: the verified release.
- `README.md` — install, check, diagnose, repair, rollback, uninstall, feedback.
- `CHECKLIST.md` — a tickable checklist plus a section for their own notes.
- `LIMITATIONS.md` — what is still unfinished, stated plainly.
- `RELEASE-CHECKSUMS.txt` — a hash for every shipped file.
- No telemetry, no analytics, no auto-update, no credentials in the repository.