import { validateCredentials } from './src.js'
import { login } from './auth.js'

/**
 * Presentation only. Every rule decision lives in src.js, every network
 * decision in auth.js, and every piece of user-facing wording in this file.
 */

const MESSAGES = {
  required: 'Kolom ini wajib diisi.',
  invalid_email: 'Format email belum benar, contoh: nama@contoh.id',
  invalid_credentials: 'Email atau kata sandi salah.',
  invalid_input: 'Ada isian yang belum sesuai.',
  unavailable: 'Server belum terhubung, jadi login belum bisa diproses.',
  insecure_origin: 'Halaman ini dibuka lewat HTTP. Demi keamanan, data login tidak dikirim. Buka lewat HTTPS.',
  server_error: 'Ada masalah di server. Coba lagi sebentar lagi.',
  generic: 'Input tidak valid.',
  summary: 'Periksa kembali isianmu di bawah.',
}

const FIELD_LABELS = {
  identifier: 'Email atau nama pengguna',
  password: 'Kata sandi',
}

const form = document.querySelector('#login-form')
const status = document.querySelector('#form-status')
const submitButton = document.querySelector('#submit')
const toggleButton = document.querySelector('#toggle-password')
const forgotButton = document.querySelector('#forgot')
const forgotNote = document.querySelector('#forgot-note')
const rememberInput = form.elements.remember

const inputs = {
  identifier: form.elements.identifier,
  password: form.elements.password,
}

let submitting = false

form.addEventListener('submit', async (event) => {
  event.preventDefault()
  if (submitting) return

  const { ok, fieldErrors } = validateCredentials({
    identifier: inputs.identifier.value,
    password: inputs.password.value,
  })

  clearStatus()
  paintFieldErrors(fieldErrors)

  if (!ok) {
    setStatus({
      tone: 'error',
      heading: MESSAGES.summary,
      body: 'Ada ' + Object.keys(fieldErrors).length + ' kolom yang perlu diperbaiki.',
      links: Object.keys(fieldErrors).map((name) => ({ id: name, label: FIELD_LABELS[name] })),
    })
    inputs[Object.keys(fieldErrors)[0]].focus()
    return
  }

  submitting = true
  setBusy(true)

  const result = await login({
    identifier: inputs.identifier.value,
    password: inputs.password.value,
    remember: rememberInput.checked,
  })

  submitting = false
  setBusy(false)

  if (result.ok) {
    lock()
    setStatus({ tone: 'success', heading: 'Berhasil masuk', body: 'Sesi login sudah dibuat.' })
    status.focus()
    return
  }

  paintFieldErrors(result.fieldErrors)
  setStatus({
    tone: 'error',
    heading: 'Gagal masuk',
    body: MESSAGES[result.code] ?? MESSAGES.generic,
  })
  status.focus()
})

// Clear a field's complaint as soon as the user starts fixing it, so nobody has
// to guess that the message is stale.
for (const input of Object.values(inputs)) {
  input.addEventListener('input', () => {
    if (!form.querySelector('[aria-invalid="true"]')) return
    const { fieldErrors } = validateCredentials({
      identifier: inputs.identifier.value,
      password: inputs.password.value,
    })
    paintFieldErrors(fieldErrors)
    if (Object.keys(fieldErrors).length === 0) clearStatus()
  })
}

toggleButton.addEventListener('click', () => {
  const reveal = inputs.password.type === 'password'
  inputs.password.type = reveal ? 'text' : 'password'
  toggleButton.textContent = reveal ? 'Sembunyikan' : 'Lihat'
  inputs.password.focus()
})

forgotButton.addEventListener('click', () => {
  const open = forgotNote.hidden
  forgotNote.hidden = !open
  forgotButton.setAttribute('aria-expanded', String(open))
})

function setBusy(busy) {
  submitButton.disabled = busy
  submitButton.textContent = busy ? 'Memproses…' : 'Masuk'
  for (const input of Object.values(inputs)) input.disabled = busy
  rememberInput.disabled = busy
  toggleButton.disabled = busy
}

// Terminal state after a successful login: nothing left to submit, no pretend
// destination to redirect to, and password recovery no longer makes sense.
function lock() {
  for (const input of Object.values(inputs)) input.disabled = true
  rememberInput.disabled = true
  toggleButton.disabled = true
  submitButton.disabled = true
  submitButton.textContent = 'Berhasil masuk'
  document.querySelector('#forgot-row').hidden = true
  forgotNote.hidden = true
}

function paintFieldErrors(fieldErrors = {}) {
  for (const [name, input] of Object.entries(inputs)) {
    const slot = document.querySelector('#' + name + '-error')
    const code = fieldErrors[name]
    if (code) {
      input.setAttribute('aria-invalid', 'true')
      slot.textContent = MESSAGES[code] ?? MESSAGES.generic
      slot.hidden = false
    } else {
      input.removeAttribute('aria-invalid')
      slot.textContent = ''
      slot.hidden = true
    }
  }
}

function setStatus({ tone, heading, body, links }) {
  status.replaceChildren()

  const strong = document.createElement('strong')
  strong.textContent = heading
  const paragraph = document.createElement('span')
  paragraph.textContent = body
  status.append(strong, paragraph)

  if (links?.length) {
    const list = document.createElement('ul')
    for (const { id, label } of links) {
      const item = document.createElement('li')
      const link = document.createElement('a')
      link.href = '#' + id
      link.textContent = label
      link.addEventListener('click', (event) => {
        event.preventDefault()
        inputs[id].focus()
      })
      item.append(link)
      list.append(item)
    }
    status.append(list)
  }

  status.dataset.tone = tone
  status.hidden = false
}

function clearStatus() {
  status.replaceChildren()
  status.removeAttribute('data-tone')
  status.hidden = true
}
