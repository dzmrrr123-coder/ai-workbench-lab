# Strategy Engine (V4 promotion candidate, LAB-ONLY)

Status: PROPOSED. Extends AGENTS.md section 5 tiers; adds CRITICAL and the
confidence x reversibility x impact matrix. AGENTS.md itself is untouched.

## 1. Inputs (weighed before editing)

complexity, risk, ambiguity, reversibility, blast radius, external deps,
domain count, data/security/visual/deployment impact, capability availability.

## 2. Modes

- FAST: simple, local, reversible, low risk, one domain. Minimal discovery,
  zero delegation, direct tools, targeted check, reused fresh evidence, concise
  delivery. Example: "ganti text tombol". FAST never means unsafe.
- STANDARD: medium, several files, moderate deps. Short inline plan, one or
  two specialists max, relevant suite (+ frontend build when UI changed).
- DEEP: cross-domain, high risk, security-sensitive, irreversible, large
  architecture, production wiring. Written plan, human confirmation on open
  decisions, full relevant suite + review.
- CRITICAL: security / identity / data / compliance / irreversible
  high-impact work. DEEP plus: explicit human gate before the crossing step,
  migration + rollback plan, release boundary named. Small task + high risk
  still lands here; large task + low risk does not.

Depth follows risk x reversibility x blast radius, never file count alone.

## 3. Decision matrix (extends 4.2 with confidence/reversibility/impact)

Classify every depended-on decision as AI INFERRED / AI RECOMMENDED /
HUMAN REQUIRED, then attach:

- CONFIDENCE: HIGH (evidence to act now) / MEDIUM (act with written
  assumptions) / LOW (investigate before coding).
- REVERSIBILITY: REVERSIBLE / PARTIALLY REVERSIBLE / IRREVERSIBLE.
- IMPACT: LOW / MEDIUM / HIGH / CRITICAL.

Rules:

- HIGH + REVERSIBLE + LOW impact -> execute.
- MEDIUM + REVERSIBLE -> recommend + execute when safe.
- LOW -> recommend or ask, scaled by impact.
- HIGH/CRITICAL impact -> human gate, regardless of confidence.
- Never ask the user to decide trivia; never recommend around a human gate.

## 4. Agent economy (agents are resources)

Delegate only on required capability + expected value + risk +
specialization + isolation + parallelism. Orchestrator working directly is
the default. Parallelize independent specialists. Never call a specialist
that would merely repeat the orchestrator's work. No recursive delegation
beyond subagent_depth 1.

## 5. Tool economy (tools are resources)

One verifiable tool beats five speculative ones:

- source question -> filesystem/read.
- runtime bug -> execute the program.
- UI issue -> browser/screenshot when rendered proof matters.
- 3D -> Blender path when relevant.
- migration -> actual schema inspection.
- visual design -> visual analysis of reference + render.

Never simulate evidence a real tool can produce.

## 6. Performance rule

Optimize away redundant discovery, repeated skill loads, needless
delegation, repeated verification, re-scans, duplicate tool calls, and
oversized reports. Keep full capability, full security, the deep path, the
human gates, and evidence integrity. Less unnecessary work, never less
capability.
