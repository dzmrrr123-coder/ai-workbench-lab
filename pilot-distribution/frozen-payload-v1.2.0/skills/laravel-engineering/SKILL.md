---
name: laravel-engineering
description: Use when working in a Laravel application and choosing conventions for routes, middleware, controllers, FormRequests, policies, services, models, migrations, or tests.
---

# Laravel Engineering

Use this skill only after confirming the repository is Laravel. Follow its
installed major version, existing conventions, and current official
 documentation rather than assuming a skeleton version.

## Application boundaries

Keep the normal path understandable:

```text
Request → Route → Middleware → Controller/Handler → FormRequest
        → Policy/Authorization → Service when justified → Model → Database
```

- Keep controllers thin and move complex business logic to an appropriate
  service or domain layer.
- Use FormRequests for non-trivial validation and policies/gates for
  authorization.
- Preserve existing naming, casts, relationships, mass-assignment boundaries,
  and exception/redirect behavior.
- Use migrations as the schema source of truth. Do not edit a live database
  manually to bypass a migration.
- Use transactions for atomic state and history changes.
- Never weaken server-side authorization because a UI hides a control.
- Keep secrets out of config committed to source and use hashed passwords.

## Verification

Add focused feature/unit tests for the changed contract and run the project's
relevant test, route, static-analysis, and build commands. Do not introduce a
new table, migration, repository layer, event system, or abstraction without a
concrete requirement.
