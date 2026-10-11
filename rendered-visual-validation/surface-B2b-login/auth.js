/**
 * The one place this page talks to a server.
 *
 * The demo has no backend, so every failure path is mapped to a short, safe
 * message and the raw response body is never shown. Two rules matter here:
 *
 * 1. "no such user" and "wrong password" produce the SAME message, so the
 *    response cannot be used to discover which accounts exist.
 * 2. Credentials are refused over plain HTTP on a non-local host, because a
 *    password sent over an unencrypted connection is a password on the wire.
 *
 * Return shape is { ok, code?, fieldErrors?, user? }. `code` is a stable key
 * for the UI to map to wording; login.js owns that wording.
 */

/** SEAM: point this at the real endpoint when the backend exists. */
const ENDPOINT = '/api/login'

const LOCAL_HOSTS = new Set(['localhost', '127.0.0.1', '::1', '[::1]'])

/**
 * @param {{ identifier: string, password: string, remember?: boolean }} credentials
 */
export async function login({ identifier, password, remember = false }) {
  const insecure = isInsecureOrigin()
  if (insecure) return { ok: false, code: 'insecure_origin' }

  let response
  try {
    response = await fetch(ENDPOINT, {
      method: 'POST',
      headers: { 'content-type': 'application/json', accept: 'application/json' },
      body: JSON.stringify({ identifier, password, remember }),
    })
  } catch {
    return { ok: false, code: 'unavailable' }
  }

  const payload = await readJson(response)

  if (response.ok && payload?.ok) {
    return { ok: true, user: { name: payload.user?.name ?? null } }
  }
  if (response.status === 401 || response.status === 403) {
    return { ok: false, code: 'invalid_credentials' }
  }
  if (response.status === 422 && isRecord(payload?.fieldErrors)) {
    return { ok: false, code: 'invalid_input', fieldErrors: payload.fieldErrors }
  }
  return { ok: false, code: 'server_error' }
}

function isInsecureOrigin() {
  if (typeof location === 'undefined') return false
  return location.protocol === 'http:' && !LOCAL_HOSTS.has(location.hostname)
}

// A body that is missing, empty, or not JSON is treated as "no information",
// which is what the generic server error path needs.
async function readJson(response) {
  try {
    const payload = await response.json()
    return isRecord(payload) ? payload : null
  } catch {
    return null
  }
}

function isRecord(value) {
  return typeof value === 'object' && value !== null && !Array.isArray(value)
}
