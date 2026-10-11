# Productization Core — Phase 1 (LAB-ONLY prototype)

Scope: LAB-ONLY. No global mutation. No promotion. No install to real env.

Reference (read-only): global workbench at `~/.config/opencode/`
(AGENTS.md 674, orchestrator 367, capability-graph 29, verification-map
15x12, opencode.jsonc allow-all). This prototype never writes there.

What lives here:

- `docs/PRODUCT-BOUNDARY.md` — product vs developer mode boundary.
- `docs/STATE-MODEL.md` — install identity, state machine, manifest schema,
  lifecycle foundation (INSTALL/UPDATE/VERIFY/REPAIR/ROLLBACK/UNINSTALL).
- `docs/C2-OWNERSHIP.md` — recommendation-block / execution ownership rule.
- `src/ProductCore.ps1` — shared helpers: paths guard, manifest read/write,
  hashing, redaction, result shapes. Dot-sourced by others. No side effects
  on load.
- `src/Installer.ps1` — DISCOVER -> PRECHECK -> INSTALL -> VERIFY ->
  REGISTER -> HEALTH. Idempotent, bounded, rollback on failure.
- `src/Doctor.ps1` — structured diagnostics: HEALTHY / DEGRADED / BROKEN.
  Result-first plain output + technical detail. No secrets in output.
- `src/Repair.ps1` — DETECT -> CLASSIFY -> REPAIR SAFELY -> VERIFY -> REPORT.
  Auto-safe vs needs-approval vs unrepairable. Idempotent, bounded,
  reversible (backup), never touches global or user projects.
- `src/C2Ownership.ps1` — classify work items + detect handoff wording.
- `fixtures/mock-source/` — fake workbench source installed ONLY to temp
  targets. No secrets inside.
- `tests/verify-product-core.ps1` — real behavioral harness. Runs installer,
  breaks installs, runs doctor/repair, checks lifecycle, boundary, secrets,
  C2, and no-global-mutation. Outputs PASS/FAIL counts + evidence dir.

Run (from this folder, PowerShell 5.1):

  powershell -ExecutionPolicy Bypass -File tests/verify-product-core.ps1

All test targets live under the OS temp dir
(`$env:TEMP\wbcore-lab-<timestamp>\`) plus `tests/.tmp/` for logs.
Nothing outside those roots is written. Global hash is checked before and
after (must be identical).

Design principles (from audit):

- INTERNAL COMPLEXITY MAY GROW. USER COMPLEXITY MUST NOT.
- Reuse existing workbench mechanics (delivery gate vocabulary, evidence
  states FRESH/REUSABLE/STALE/INVALID, cause taxonomy) — no second
  orchestrator, no new agent, no new engine.
- Every new check must justify cost with safety/autonomy/reliability/
  portability/maintainability/diagnosability/user value.
