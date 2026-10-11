# N1 DECISION — Product / Privacy / OS Posture

Decision: **Option A — LOCAL-FIRST / WINDOWS-FIRST / NO TELEMETRY**
Decided by: human (product owner), 2026-10-01, this session.
Status: ACCEPTED (human). Implementation: LAB product track.

## Rationale
The evidence is Windows-only (PowerShell 5.1 host; Node, PHP, and static web
all proven live there; pwsh 7 / Linux / macOS unavailable and therefore
unproven). Declaring multi-OS support now would promise coverage we cannot
show. Telemetry does not exist today, so "no telemetry" keeps the status quo
instead of removing a capability.

## Chosen posture

A. OS support
- Supported: Windows (first-class). Everything else: best-effort, never
  claimed as supported until proven on that OS.
- No cross-OS support promise is made by this decision.

B. Privacy
- No telemetry, ever, in any mode. Not opt-in, not sampled, not crash
  reporting. Nothing about usage leaves the machine by default.
- Local diagnostic logs only: created by the diagnostic surface, redacted,
  bounded in size, and deletable by the user.
- No hidden data transmission. External services are used only when the user
  or the project explicitly enables them (e.g., MCP servers, documentation
  lookup), and never to carry user source, secrets, or customer data.

C. Trust
- Local-first: state lives as plain files inside the installation target.
- Trust boundary is explicit: the product tool may only touch its own target
  plus a disposable self-test root.

D. Developer vs product
- Developer mode (current global baseline): unchanged, allow-all, operator-
  driven. Not a product surface.
- Product mode: a separate distribution component with its own manifest,
  diagnosis, and repair authority (see X1/X4). Never merged into the
  developer baseline.

## Consequences
- Windows-only support claims are truthful; cross-OS work becomes evidence
  work, not support work.
- No telemetry removes a category of privacy risk and a category of future
  work.
- The product surface must live in the product track (LAB), not in the
  developer baseline.

## Explicitly rejected
- Multi-OS target commitment (option B): unsupported by evidence.
- Opt-in telemetry: rejected because telemetry itself is not wanted.
- Custom policy (option C): the two bundled options covered the need.

## Implementation implications
- Product tooling documents and CLI state: Windows-first, no telemetry.
- Diagnostics: local + redacted only.
- No global baseline change is required by this decision (it is a product
  posture, not a developer-doctrine rule). The developer baseline stays as is.
- Cross-OS claims must not appear in product docs until proven.