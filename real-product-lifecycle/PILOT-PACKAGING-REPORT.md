# PILOT PACKAGING + DISTRIBUTION READINESS (D-01 Windows-first)

Date 2026-10-01. LAB-only engineering work. Nothing promoted into the global
baseline by this step; the only global change in this phase remains the
orchestrator decision-routing paragraph.

## 1. Problem found before packaging

The payload that would have shipped to a pilot was **stale**: `payload-v1.1.0`
carried `agents/orchestrator.md` at the pre-promotion hash
`11E1FE4F...`, i.e. the doctrine *without* the decision-routing rule promoted
in this session. Packaging it as-is would have shipped the old behavior and
made the pilot validate the wrong thing.

This was a real defect in the build path, not a hypothetical.

## 2. Fix

`build-payload.ps1` now distinguishes two payloads with different intents:

- `payload-v1.0.0` — **frozen fixture**. Never rebuilt. It must keep
  pre-promotion content so the update/rollback proof is a real content change
  rather than a rebuilt no-op.
- `payload-v1.1.0` — **pilot payload**. Always rebuilt from the current global
  config, so it can never ship a stale doctrine.

A hard guard (build fails if violated) proves both invariants at build time:

```
PAYLOAD-GUARD OK: pilot payload current, fixture frozen
orchestrator global=0BFA9C884E...
orchestrator v1.1.0=0BFA9C884E...
orchestrator v1.0.0=11E1FE4F2F...
```

Release notes for 1.1.0 were updated to state the routing rule and decision
D-01 instead of the old suite counts.

## 3. Package

`package-pilot.ps1` produces a self-describing archive:

```
dist/wb-doctrine-pilot-1.1.0.zip          24 files, 57855 bytes
dist/wb-doctrine-pilot-1.1.0.zip.sha256   sha256sum-compatible
dist/PACKAGE-MANIFEST.txt                 per-file SHA256 + scope/exclusions
```

The manifest ships **inside** the archive too, so a pilot can inspect contents
before unpacking. Checksum is written in `sha256sum` format so the user can
verify with one familiar command instead of trusting the tooling:

```
Get-FileHash wb-doctrine-pilot-1.1.0.zip -Algorithm SHA256
# or: certutil -hashfile wb-doctrine-pilot-1.1.0.zip SHA256
```

## 4. What a pilot can verify before unpacking

1. Archive SHA256 equals the `.sha256` file (P1).
2. Manifest is inside the archive (P3).
3. No `opencode.jsonc`, no `.env`, no keys, no lockfiles, no `node_modules`
   (P4) — the permission model stays developer-owned per N1.

## 5. End-to-end pilot rehearsal

`verify-pilot-package.ps1` (17 checks, all green) does what a pilot machine
would, **without access to the build source**:

- verify checksum, then extract to a clean target (P1, P2, P5);
- verify every manifest hash against extracted content (P6);
- confirm the promoted routing actually ships, in the package and in the
  release notes (P7);
- install with the real `Invoke-WbCoreInstall`, diagnose HEALTHY, registration
  stamped 1.1.0 (P8);
- confirm the installed copy carries the promoted doctrine (P9);
- provenance: installed == package == current promoted global (P10).

The install target lives under the OS temp root, because product-core's
caller-trust guard requires the work root to be a temp path. That guard
correctly refused the first attempt at a LAB-local install dir — the failure
was the security control working, not a bug to work around.

## 6. Two harness bugs found and fixed while building this

1. `Copy-Item -LiteralPath '<dir>\*'` silently copied nothing: `-LiteralPath`
   treats `*` as a literal filename. The package would have been an empty
   archive. Fixed with `-Path` plus a staged-file-count guard that fails the
   build if the stage is incomplete.
2. File-count assertion in the rehearsal counted 24 against 25 extracted
   files (the manifest is extra). Fixed the expectation, not the evidence.

Both were caught by assertions rather than by inspection, which is the
intended behavior of the harness.

## 7. Still human-owned

- **Snapshot trust.** Snapshots are hash-recorded but unsigned: an attacker
  with disk write can tamper a rollback point. This is a trust-boundary
  decision (hash-chained vs signed manifests) and belongs to the human.
- **Distribution channel.** The archive exists and is verifiable; how it
  reaches pilot machines (USB, shared drive, repository, release page) is an
  operator choice, not engineering.

## 8. Checks

| suite | result |
| --- | --- |
| pilot package rehearsal | 17/17 |
| real lifecycle | 45/45 |
| verify / verify-v4 / product-core / product-track / lifecycle drills | 443/443 · 204/204 · 71/71 · 25/25 · 14/14 |

All fresh. No test was weakened; no global file changed in this phase.

## 9. Status

Packaging and delivery mechanics are ready for a Windows pilot. The remaining
blocker before inviting an external pilot user is the snapshot-trust decision.