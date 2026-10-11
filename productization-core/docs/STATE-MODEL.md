# State Model + Lifecycle Foundation (LAB-ONLY)

## 1. Installation identity

Every mock install carries `install-manifest.json` at target root:

  {
    "schema": "wbcore-manifest/1",
    "installationId": "<guid>",
    "profile": "mock-workbench/1.0.0",
    "version": "1.0.0",
    "installedAt": "<iso>",
    "updatedAt": "<iso>",
    "sourceHash": "<sha of source version file>",
    "files": [ { "path": "AGENTS.sample.md", "sha256": "<hex>" } ],
    "lifecycle": "INSTALLED",
    "health": "UNKNOWN"
  }

Identity = installationId + target path. Repair/installer refuse when a
target manifest identity does not match the operation (prevents cross-target
repair abuse).

## 2. Lifecycle states (single field `lifecycle`)

NOT_INSTALLED -> INSTALLING -> INSTALLED -> VERIFIED
  -> UPDATING -> VERIFIED
  -> REPAIRING -> VERIFIED
  -> UNINSTALLED (terminal; dir removed or marker only)

PARTIAL (interrupted/failed install, manifest incomplete or marker
`install-in-progress.lock` present) and CORRUPT (manifest unreadable or hash
mismatch on manifest itself) are DETECTED states, not steady states —
doctor reports them, repair resolves them to INSTALLED/VERIFIED or
UNINSTALLED.

Transition rules:

- INSTALL only from NOT_INSTALLED or PARTIAL (resume) or EMPTY dir.
  Never over a VERIFIED different version without UPDATE path.
- UPDATE only from VERIFIED/INSTALLED with same installationId and a
  recorded rollback snapshot. Always snapshot before overwrite.
- REPAIR only from DEGRADED/BROKEN/PARTIAL/CORRUPT with matching identity.
  Auto-safe repairs only (missing file restore, manifest rewrite from
  source, lock cleanup, snapshot restore). Anything destructive or
  cross-boundary = needs-approval (reported, not executed).
- ROLLBACK = restore newest snapshot, then VERIFY. Bounded (one snapshot
  by default, max 3 kept).
- UNINSTALL = remove installed files per manifest + write
  `uninstalled.json` marker (what was removed, when, version). Never touches
  files not listed in manifest. Never touches parent dirs.

## 3. Health states (doctor-owned, cached in manifest + health.json)

HEALTHY: all required files present + hashes match + config parses +
  profile tools required are AVAILABLE.
DEGRADED: usable but something non-blocking is off (optional tool missing,
  extra unknown file present, version drift minor). AI may continue with
  NOT VERIFIED note.
BROKEN: cannot run (missing required file, hash mismatch on required file,
  config unparsable, manifest corrupt, install lock stale + partial).
  AI must stop normal work and repair or escalate.

## 4. Compatibility + migration

Profile carries `minCompatible` (this prototype: same major). UPDATE across
major without migration note = needs-approval (not executed). Mock source
versions are `1.0.0` and `1.1.0` (minor, compatible) plus `2.0.0`
(major, needs-approval path exercised in tests).

## 5. Rollback points

`snapshots/<timestamp>/` inside target: full copy of manifest + installed
files (small mock source, so full copy is cheap and honest). Max 3 kept.
Rollback restores files + manifest, deletes lock, re-verifies. Rollback
abuse guard: only snapshots under the SAME target with matching
installationId are restorable; traversal outside target is refused.

## 6. What is NOT built (deliberately)

- No auto-update from network. No download, no signature check (would need
  trust infrastructure — human decision, out of scope).
- No multi-target orchestration. One target per operation.
- No database. State = files in target. Portable by construction.
