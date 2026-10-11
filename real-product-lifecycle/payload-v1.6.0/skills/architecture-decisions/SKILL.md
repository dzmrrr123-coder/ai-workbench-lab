---
name: architecture-decisions
description: Use when designing or changing a data model or schema, adding or restructuring services/architecture, weighing technical trade-offs, or drafting DATA-MODEL.md and architecture decision records.
---

# Architecture and Data Model Decisions

Architecture work is where AI most often overreaches: it invents entities,
abstractions, and retention rules that no human approved. Separate the
decision types before you design anything.

## Decision split

**You decide** (technical, inside stated constraints):

- how to structure code to fit the existing architecture;
- which of two equivalent technical approaches to take, with trade-offs;
- internal naming, error wording, caching, indexing for read patterns;
- how to migrate safely and roll back.

**A human decides** (business meaning):

- which entities exist and what they mean;
- ownership, retention, deletion, archival, soft-delete policy;
- status lifecycles, monetary or scoring formulas, eligibility thresholds;
- whether a public contract may change and how compatibility is guaranteed.

If a schema change carries business meaning and no human has decided it, the
verdict is `HUMAN REQUIRED`: propose options, do not migrate. A reversible
technical choice with no business meaning is `AI RECOMMENDED` — decide it,
label it, and proceed.

## Process

1. Restate the requirement and the constraint (performance, compatibility,
   team convention, deadline).
2. Read the current data model and the relevant code paths first; prefer the
   smallest change that satisfies the requirement.
3. List at most three options with trade-offs — cost, risk, reversibility,
   operational burden. Recommend one; do not pretend neutrality.
4. Check reversibility: can it be rolled back with a migration and no data
   loss? If not, say so and get confirmation.
5. Only then implement, with tests covering the changed contract.

## Data model rules

- The migration (or the project's declared source of truth) defines the
  schema. Do not edit a live database to bypass it.
- Preserve existing relationships, delete rules, casts, and nullability
  unless the task explicitly changes them.
- Keep history append-only when the project treats it as an audit trail.
- Use transactions when a state change and its history must be atomic.
- Do not add a table, column, or abstraction for a hypothetical future need.
- Foreign keys, unique constraints, and indexes are decisions: name the
  invariant they enforce.
- When writing `DATA-MODEL.md`, record entities, fields, relationships,
  ownership, invariants, retention, and open questions — and mark anything a
  human has not approved as `DRAFT - awaiting human approval`.

## Verification

- Schema changed -> migration runs up and down cleanly on a scratch database,
  and the relevant tests pass. **When no scratch database is reachable, say
  so and report the migration `NOT VERIFIED` with that reason.** Reading the
  migration file proves its content, never that it runs; "the migration runs
  cleanly" is `OBSERVED` only from an actual up-and-down run.
- Public contract changed -> compatibility or versioning plan stated, and the
  consumers you actually traced are named. A contract you reasoned about but did
  not trace is `INFERRED`.
- Report what is still uncertain, typed: an unrun migration, an unverified
  consumer, and a decided-but-unimplemented model are three different states
  and are written differently. Never present an unapproved model as the decided
  one.
- Never invent an identifier. A table, column, migration filename, relation,
  index, or queue name that no human approved and you did not read does not
  exist for reporting purposes; name it as your proposal and label it
  `PROPOSED`.