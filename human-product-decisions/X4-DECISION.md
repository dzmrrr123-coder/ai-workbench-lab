# X4 DECISION — Repair Authority

Decision: **Option B — BALANCED**
Decided by: human (product owner), 2026-10-01, this session.
Status: ACCEPTED (human). Implementation: LAB product track.

## Rationale
The safe-repair machinery is already proven: classification first, bounded
steps, backup before overwrite, identity-checked rollback, verify last, and
honest outcomes (drills 14/14 plus the 71-check harness). Conservative
option A would leave verified capability unused; the risk is not in the
repair mechanics, it is in the classes of action, so the line is drawn by
class, not by shrinking the tool.

## Chosen authority

### AUTO-REPAIR SCOPE (may execute without asking)
- Restore a missing or mismatched file when the source copy exists and the
  path is inside the target and allowlisted.
- Restore a corrupt config from the shipped template (backup first).
- Remove a stale install lock left by an interrupted run.
- Rebuild derived state from the manifest (hashes, health fields) when the
  identity itself is intact.
- Bounded rollback to the newest valid in-target snapshot (identity-checked).
- Non-destructive cleanup inside the target that the tool itself created
  (its own temporary files, its own retired snapshot directories).

### HUMAN-REQUIRED SCOPE (stop, explain, offer options)
- Anything involving user data semantics (which records are old, retention,
  archive value) - the tool never decides data value.
- Permission or credential material.
- Corrupt or unreadable installation identity: never silently rebuild it.
- Unsafe or escaping paths, tampered manifests, foreign snapshots.
- Version-major changes or migrations.
- Anything outside the installation target or the disposable self-test root.
- Irreversible or high blast-radius actions.

## Consequences
- The tool uses the capability it has proven, and stops exactly where blast
  radius becomes real.
- Every auto repair is reversible (backup or snapshot) and verified after.
- Human decisions stay batched and explained in plain language.

## Explicitly rejected
- Conservative (option A): leaves proven rollback/migration capability idle
  and pushes work to the user.
- Custom (option C): the balanced split matches the evidence exactly.

## Implementation implications
- Encode the two scopes as an explicit, testable classification the repair
  path consults; every class must have a drill.
- `--repair` may only run classes from the AUTO scope.
- No global baseline change required.