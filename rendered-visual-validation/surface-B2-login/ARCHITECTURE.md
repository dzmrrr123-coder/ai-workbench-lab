# Architecture

Plain ESM module. No framework. Chosen to keep the demo dependency-free.

The sign-in screen follows the same rule: static `login.html` plus `styles.css`,
with behaviour in plain ESM modules. `auth.js` holds the pure, testable part
(credential validation, result normalisation); `login.js` owns the DOM wiring.
The `transport` function in `login.js` is the single seam to swap in a real API
call — until it is replaced, submitting resolves to `disconnected` and the UI
says so instead of pretending anyone signed in.
