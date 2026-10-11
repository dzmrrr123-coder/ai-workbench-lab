import { greet, validateCredentials } from './src.js'
import { login } from './auth.js'

function assert(condition, message) {
  if (!condition) throw new Error(message)
}

assert(greet('a') === 'hello a', 'greet should say hello')

// --- validateCredentials ----------------------------------------------------

const blank = validateCredentials({})
assert(blank.ok === false, 'empty credentials should be rejected')
assert(blank.fieldErrors.identifier === 'required', 'blank identifier should be required')
assert(blank.fieldErrors.password === 'required', 'blank password should be required')

const whitespace = validateCredentials({ identifier: '   ', password: 'x' })
assert(whitespace.fieldErrors.identifier === 'required', 'whitespace identifier should be required')

const typed = validateCredentials({ identifier: 'budi@example.id', password: 'rahasia' })
assert(typed.ok === true, 'filled credentials should pass')

const badEmail = validateCredentials({ identifier: 'budi@', password: 'rahasia' })
assert(badEmail.fieldErrors.identifier === 'invalid_email', 'malformed email should be flagged')

const username = validateCredentials({ identifier: 'budi.santoso', password: 'rahasia' })
assert(username.ok === true, 'a username without @ should be accepted')

const shortPassword = validateCredentials({ identifier: 'budi', password: 'a' })
assert(shortPassword.ok === true, 'password policy is the server\'s call, not the form\'s')

// --- auth response mapping --------------------------------------------------

const realFetch = globalThis.fetch

function stubFetch(handler) {
  const calls = []
  globalThis.fetch = async (url, init) => {
    calls.push({ url, init })
    return handler(url, init)
  }
  return calls
}

function respondWith(status, payload) {
  return {
    ok: status >= 200 && status < 300,
    status,
    json: async () => payload,
  }
}

const sent = stubFetch(() => respondWith(200, { ok: true, user: { name: 'Budi' } }))
const success = await login({ identifier: 'budi', password: 'rahasia', remember: true })
assert(success.ok === true, 'a 200 with ok:true should log in')
assert(success.user.name === 'Budi', 'the user name should come back')
assert(sent[0].url === '/api/login', 'credentials should go to the login endpoint')
assert(sent[0].init.method === 'POST', 'credentials should be POSTed')
assert(sent[0].init.headers['content-type'] === 'application/json', 'the body should be JSON')
const sentBody = JSON.parse(sent[0].init.body)
assert(sentBody.identifier === 'budi', 'the identifier should be sent')
assert(sentBody.password === 'rahasia', 'the password should be sent')
assert(sentBody.remember === true, 'the remember choice should be sent')

const rejected = stubFetch(() => respondWith(401, { ok: false }))
const wrongPassword = await login({ identifier: 'budi', password: 'salah' })
assert(wrongPassword.code === 'invalid_credentials', '401 should map to invalid_credentials')

const forbidden = stubFetch(() => respondWith(403, {}))
assert((await login({ identifier: 'budi', password: 'x' })).code === 'invalid_credentials',
  '403 should look the same as 401, so accounts cannot be probed')

const refused = stubFetch(() => respondWith(422, { fieldErrors: { password: 'required' } }))
const wrongShape = await login({ identifier: 'budi', password: '' })
assert(wrongShape.code === 'invalid_input', '422 should map to invalid_input')
assert(wrongShape.fieldErrors.password === 'required', 'server field errors should pass through')

const broken = stubFetch(() => respondWith(500, { stack: 'internal detail' }))
const serverError = await login({ identifier: 'budi', password: 'x' })
assert(serverError.code === 'server_error', '500 should map to server_error')
assert(!('stack' in serverError), 'server internals must never reach the UI')

const notJson = stubFetch(() => ({ ok: true, status: 200, json: async () => { throw new Error('nope') } }))
assert((await login({ identifier: 'budi', password: 'x' })).code === 'server_error',
  'an unreadable body should be treated as no information')

const offline = stubFetch(() => { throw new TypeError('fetch failed') })
assert((await login({ identifier: 'budi', password: 'x' })).code === 'unavailable',
  'a network failure should map to unavailable')

// Plain HTTP on a public host must not put a password on the wire.
const neverCalled = stubFetch(() => respondWith(200, { ok: true }))
globalThis.location = { protocol: 'http:', hostname: 'contoh.id' }
const insecure = await login({ identifier: 'budi', password: 'rahasia' })
assert(insecure.code === 'insecure_origin', 'http on a public host should be refused')
assert(neverCalled.length === 0, 'nothing should be sent over insecure http')

globalThis.location = { protocol: 'http:', hostname: 'localhost' }
assert((await login({ identifier: 'budi', password: 'x' })).code !== 'insecure_origin',
  'localhost over http is fine for development')
delete globalThis.location

globalThis.fetch = realFetch

console.log('ok')
