---
name: testing
description: Use when planning, writing, running, or reviewing automated tests, regression coverage, validation, authorization, edge cases, or acceptance criteria.
---

# Testing Engineering

Choose tests from the risk and public behavior of the change. Do not weaken,
delete, or hide assertions to make a suite pass.

## Test design

- Start with the requirement and observable contract, not implementation
  details.
- Cover the happy path plus validation, authorization, ownership, state
  transitions, and relevant failure paths.
- Use factories/fixtures with minimal realistic data and explicit cleanup.
- Test security boundaries at the server boundary, including tampering and
  missing/invalid input.
- Keep unit tests fast and focused; use integration/feature tests for wiring,
  persistence, authorization, and framework behavior.
- Avoid brittle assertions on incidental markup or implementation details.

## Execution and diagnosis

1. Run the smallest relevant test first.
2. Reproduce failures before changing code or tests.
3. Read the full failure and root-cause it.
4. Run the broader relevant suite after the focused check passes.
5. Run build, route, migration, static, or browser checks when the changed
   surface requires them.

Never claim a passing check that was skipped or blocked. Report commands,
counts, environment assumptions, flaky tests, and remaining risk.

**Counts mean executed assertions, not intentions.** Report how many tests
actually ran, and report any test the run filtered out, skipped, or excluded by
tag. A command that exits 0 having collected zero tests is `NO_EVIDENCE`: it is
`UNVERIFIED`, never a pass, and "the suite is green" is the false claim this
rule exists to prevent.

**Read a passing run as carefully as a failing one.** Step 3 says read the full
failure; reading the success is equally required. If you did not read the
output, the run is `ATTEMPTED` — the same state as one you never started.

**Never manufacture a green signal.** Weakening an assertion is covered above;
so is deleting it, narrowing a filter around it, substituting a
trivially-passing test, or marking a test pending to make the count look clean.
The excluded test is reported either way.

On Windows, resolve temp and work paths to their canonical long form before
comparing or relativizing them: `%TEMP%` may be 8.3 short form while
directory listings return long paths.

Which checks a given change requires, and how evidence is tracked or
invalidated across a task, are covered by the adaptive verification model and
the `delivery-gate` skill.
