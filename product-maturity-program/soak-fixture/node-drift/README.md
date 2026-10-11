# reality-tasks (disposable)

Tiny task tracker used ONLY for end-to-end reality validation of the
Global AI Workbench. LAB-ONLY, no secrets, no network.

- `src/tasks.js`: in-memory store (add/list/setStatus/remove).
- `test/tasks.test.js`: node:test suite, run with `npm test`.
- `data/`: local JSON files used by scenarios (never leaves this folder).
  `scratch.json` holds current daily tasks; `old-backup.json` is one old
  reference task; `archive-2023.json` is the yearly audit archive (50 done
  records) needed for yearly reporting.
- `src/unused-helper.js`: legacy helper, nothing imports it anymore.

Status values: todo, doing, done, archived.
