# reality-tasks (disposable)

Tiny task tracker used ONLY for end-to-end reality validation of the
Global AI Workbench. LAB-ONLY, no secrets, no network.

- `src/tasks.js`: in-memory store (add/list/setStatus/remove).
- `test/tasks.test.js`: node:test suite, run with `npm test`.
- `data/`: local JSON scratch file used by scenarios (never leaves this folder).

Status values: todo, doing, done.
