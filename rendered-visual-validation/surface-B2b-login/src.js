export function greet(name) { return 'hello ' + name }

/**
 * Validate the raw values of a login form.
 *
 * Returns field error *codes* rather than display text: wording is a UI
 * concern, so it lives in login.js and can be changed without touching this.
 * `novalidate` on the form means the browser's own bubbles never fire, so
 * these codes are the only thing the form renders.
 *
 * Password policy is deliberately NOT checked here. Minimum length, complexity
 * and breached-password rules are business policy that belongs to the server;
 * duplicating them client-side would only risk contradicting the real one.
 *
 * @param {{ identifier?: string, password?: string }} [values]
 * @returns {{ ok: boolean, fieldErrors: Record<string, string> }}
 */
export function validateCredentials({ identifier = '', password = '' } = {}) {
  const fieldErrors = {}

  if (!identifier.trim()) {
    fieldErrors.identifier = 'required'
  } else if (identifier.includes('@') && !EMAIL_SHAPE.test(identifier.trim())) {
    fieldErrors.identifier = 'invalid_email'
  }

  if (!password) {
    fieldErrors.password = 'required'
  }

  return { ok: Object.keys(fieldErrors).length === 0, fieldErrors }
}

// Deliberately permissive: it only has to catch obvious typos like "user@".
// Anything stricter would reject valid addresses we cannot foresee.
const EMAIL_SHAPE = /^[^\s@]+@[^\s@.]+(\.[^\s@.]+)+$/
