# SNAPSHOT CHAIN (D-02: hash-chain) — IMPLEMENTATION & VERIFICATION

Date 2026-10-01. LAB product tooling. **No global baseline change** in this
phase: `AGENTS.md`, `opencode.jsonc`, `agents/orchestrator.md` are byte-identical
to the end of the interactive-UI phase (`33E5...`, `4C8D...`, `0BFA9C88...`).

## 1. Decision applied

D-02 chose **hash-chain**, not signing. Consequences accepted by the human:
tamper evidence without certificates, keys, or a trust root; no claim of
publisher authenticity.

## 2. Mechanism

Each snapshot carries `chain.json`:

```
{ schema: wbcore-snapshot-chain/1, seq, prev, contentHash, createdAt }
```

- `contentHash` = SHA256 over the snapshot's own `path=hash` lines, sorted,
  `chain.json` excluded.
- `prev` = the previous snapshot's `contentHash` (first is `GENESIS`).
- Links are enforced head-forward; a `seq` must increment by one.

## 3. Where it is enforced

| surface | behavior |
| --- | --- |
| `New-WbCoreSnapshot` | writes the chain record after copying content |
| `Test-WbCoreSnapshotChain` | verifies links + recomputes every content hash |
| `Invoke-WbCoreRollbackToSnapshot` | **refuses** rollback when the chain is broken (fail closed) |
| `Invoke-WbCoreDoctor` | chain break = `error` + `needs-approval`, plain-language message |
| `Invoke-WbCoreRepair` | never auto-repairs a chain break (integrity is a human question) |

## 4. Verified behavior (27/27, fresh)

`productization-core/tests/verify-snapshot-chain.ps1`

- genesis, incrementing `seq`, `prev` linkage, intact chain after update;
- content tampering detected;
- doctor surfaces it as an error with a human route, and beginner-safe wording
  (no `chain.json` / `sha256` in the user-facing message);
- repair does **not** silently "fix" a tampered snapshot;
- rollback **refused** while broken, and allowed again after a byte-exact
  restore;
- a **self-consistent forgery** — attacker edits snapshot content *and*
  rewrites its own record — is still caught, because the next snapshot's
  `prev` no longer matches;
- retention pruning is treated as truncated history, not tampering;
- tampering inside the retained window is still detected after pruning.

## 5. Three defects found while proving it

1. **Phantom "content changed" on every rollback** — the hash was computed
   over `Substring()` of a possibly 8.3-short `$env:TEMP` path while
   `Get-ChildItem` returns long-path `FullName`, so the same snapshot hashed
   differently on two runs. Fixed by canonicalizing the base path. Caught by
   the pre-existing rollback checks (H6/H7, L6) rather than by inspection.
2. **Retention pruning reported as tampering** — pruning moves the oldest
   snapshot to `_retired-*`, so the surviving head legitimately pointed at a
   pruned predecessor. My first verifier called that a break, which made
   lifecycle drill D4 fail and would have blocked all future rollbacks.
   Fixed by treating a non-genesis head as truncated history. This was a real
   design flaw, not a test artifact.
3. **Two harness defects of my own**: asserting `seq` increments by exactly 1
   (update takes its own snapshot, so it is +2), and restoring "honest" content
   without the original CRLF bytes (correctly detected as changed). Fixed the
   expectations; the byte-exactness behavior is the feature, not a bug.

## 6. Known limits (documented, not hidden)

- The chain head lives in the target's own `snapshots` dir. It detects
  tampering by anyone who does not control the whole directory; it is not
  publisher authenticity.
- **Deleting the newest snapshot is indistinguishable from retention
  truncation** — both only shorten history. Content tampering and middle-link
  removal are still caught. Harness C8b pins this behavior.
- An attacker who controls the whole target directory could rewrite the entire
  chain consistently. That is exactly what D-02 declined to solve (signing).

## 7. Checks

| suite | result |
| --- | --- |
| snapshot chain (new) | 27/27 |
| product-core | 71/71 |
| product-track | 25/25 |
| lifecycle drills | 14/14 |
| real lifecycle | 45/45 |
| pilot package | 17/17 |
| verify / verify-v4 / decision UI | 443/443 · 204/204 · 19/19 |

All fresh. No assertion weakened. No global file changed.

## 8. Status

The trust question D-02 opened is now closed in code, with its limits stated.
A Windows pilot can rely on: an install that cannot be silently rolled back
onto a tampered history, and a diagnosis that names the problem in plain
language instead of hiding it.

Still open, and still human-owned: how the archive reaches pilot machines
(channel), and any move beyond a single-OS pilot.