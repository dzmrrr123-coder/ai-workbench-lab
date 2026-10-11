import { greet } from './src.js'
import { MIN_PASSWORD_LENGTH, describeResult, validateCredentials } from './auth.js'

if (greet('a') !== 'hello a') { throw new Error('bad') }

const ok = { email: 'sam@example.com', password: 'correct-horse' }

const cases = [
  ['valid credentials pass', validateCredentials(ok), { valid: true, firstField: null }],
  ['email is required', validateCredentials({ email: '', password: ok.password }), { valid: false, firstField: 'email' }],
  ['email shape is checked', validateCredentials({ email: 'sam@', password: ok.password }), { valid: false, firstField: 'email' }],
  ['password is required', validateCredentials({ email: ok.email, password: '' }), { valid: false, firstField: 'password' }],
  ['password length is checked', validateCredentials({ email: ok.email, password: 'short' }), { valid: false, firstField: 'password' }],
  ['email wins the focus order', validateCredentials({ email: '', password: '' }), { firstField: 'email' }],
  ['surrounding whitespace is trimmed', validateCredentials({ ...ok, email: '  sam@example.com  ' }), { valid: true }],
]

for (const [label, actual, expected] of cases) {
  for (const [key, want] of Object.entries(expected)) {
    if (actual[key] !== want) {
      throw new Error(`${label}: expected ${key}=${String(want)}, got ${String(actual[key])}`)
    }
  }
}

if (typeof validateCredentials(ok).errors.password !== 'undefined') {
  throw new Error('valid credentials must not carry field errors')
}

if (MIN_PASSWORD_LENGTH !== 8) { throw new Error('password minimum drifted') }

const outcomes = [
  ['ok true becomes success', describeResult({ ok: true, user: { id: 1 } }), 'success'],
  ['rejected maps to a message', describeResult({ ok: false, reason: 'rejected' }), 'rejected'],
  ['disconnected maps to a message', describeResult({ ok: false, reason: 'disconnected' }), 'disconnected'],
  ['unknown failure falls back to unavailable', describeResult({ ok: false, reason: 'boom' }), 'unavailable'],
  ['a null result never claims success', describeResult(null), 'unavailable'],
]

for (const [label, outcome, status] of outcomes) {
  if (outcome.status !== status) {
    throw new Error(`${label}: expected ${status}, got ${outcome.status}`)
  }
  if (status !== 'success' && !outcome.message) {
    throw new Error(`${label}: needs a human-readable message`)
  }
}

console.log('ok')
