# Product / Developer Boundary (LAB-ONLY design)

Status: PROPOSED lab prototype. Does not change global allow-all.
Global allow-all (human decision 2026-09-29) stays untouched as the
developer-mode posture. Product mode is simulated ONLY on mock installs
under temp dirs.

## 1. Two modes

DEVELOPER MODE (current global, reference only):

- Flexible engineering environment. allow-all. Operator understands config.
- No installation state. No version gate. No doctor. Recovery = manual
  (hash check + rollback-* copy-back). This is what the lab uses today.

PRODUCT MODE (this prototype, mock installs only):

- Explicit environment profile (JSON): name, version, expected files,
  required tools, default posture (product-safe, not allow-all).
- Predictable defaults: destructive / secret / commit actions REQUIRE
  approval metadata (never executed by installer/repair; recorded as
  needs-approval). This does NOT change global behavior — it governs ONLY
  what the lab installer/repair are willing to do to a mock target.
- Installation state file (`install-manifest.json`): identity, version,
  profile, files+hashes, health, timestamps. Single source of truth for
  that target.
- Health state: HEALTHY / DEGRADED / BROKEN (doctor-owned vocabulary).
- Capability discovery: doctor probes required tools (powershell, node
  optional, python optional) and records AVAILABLE / UNAVAILABLE / UNKNOWN
  per target — never assumes.
- Permission awareness: doctor REPORTS permission problems (read-only,
  unwritable target) but never routes around them.

## 2. What is what (no hidden coupling)

- Runtime behavior: what installer/doctor/repair DO (copy, check, fix).
  Lives in `src/*.ps1`. Testable.
- Product configuration: profile JSON + manifest schema. Data, not code.
- Installation state: `install-manifest.json` + `health.json` (doctor cache)
  + `snapshots/` (rollback points) — ALL inside the target dir. No registry,
  no global file, no user project file.
- Project state: user application files. PROTOTYPE NEVER TOUCHES THEM.
  Guard: target root must be under allowed temp root AND contain a manifest
  with matching installation identity. Otherwise refuse.
- Global state: `~/.config/opencode/*`. PROTOTYPE NEVER WRITES THERE.
  Guard: no function takes a global path; harness asserts global hash
  identical before/after.

## 3. Hidden dependency hunt (this prototype)

Declared and handled:

- PowerShell 5.1 (ASCII scripts, no BOM-sensitive chars, no `&&`).
- .NET file APIs via PowerShell cmdlets only (no Invoke-Expression, no
  dynamic code, no archive extraction — installer copies files, never
  expands untrusted archives).
- Target paths may contain spaces (always quoted / LiteralPath).
- Deletion is restricted in some environments — prototype uses Move-Item
  aside for rollback points where delete is denied, same as lab convention.
- No assumption of npm/node/python for core flow. They are OPTIONAL
  capabilities probed by doctor, never required for install/verify/repair
  of the mock source.

## 4. What this boundary deliberately does NOT do

- Does not enforce permissions globally. Product-safe defaults apply ONLY
  inside the prototype's own actions.
- Does not add an agent/skill/engine. Reuses AGENTS 7/8 vocabulary
  (DELIVERY, FRESH/REUSABLE/STALE/INVALID, BLOCKED/NOT VERIFIED).
- Does not touch secrets. Mock source contains no secrets; doctor redacts
  key-like values if ever seen.
