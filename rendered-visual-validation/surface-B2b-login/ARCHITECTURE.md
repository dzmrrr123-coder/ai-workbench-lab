# Architecture

Plain ESM module. No framework. Chosen to keep the demo dependency-free.

## Files

| File | Role |
| --- | --- |
| `src.js` | Domain logic. `validateCredentials` returns field error **codes**, not wording. |
| `auth.js` | The only module that talks to a server. Maps responses to safe codes. |
| `login.html` / `login.css` | Markup and draft design tokens. |
| `login.js` | Presentation only: renders codes as Indonesian wording, owns form state. |
| `serve.mjs` | Dependency-free static server; ES modules need a real origin. |
| `test.mjs` | `node test.mjs`. No runner, no framework. |

The split is deliberate: wording can change without touching a rule, and a rule
can change without touching the DOM. `src.js` and `auth.js` are importable in
Node, so the tests never need a browser.

## Open seam

`ENDPOINT` in `auth.js` points at `POST /api/login`, which does not exist yet.
Until it does, every path returns a failure code and the form says so plainly
instead of pretending to log in. See the notes on `login()` for the two rules
that seam must keep: one indistinguishable message for wrong user and wrong
password, and no credentials over plain HTTP off localhost.
