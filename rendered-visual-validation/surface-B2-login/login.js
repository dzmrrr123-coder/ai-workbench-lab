import { describeResult, validateCredentials } from './auth.js';

/**
 * Swap this for your real API call, e.g.
 *   const transport = (creds) => fetch('/api/session', { method: 'POST', ... })
 * Until then the form stays in its "not connected" state and never pretends
 * to have authenticated anyone.
 */
const transport = async () => ({ ok: false, reason: 'disconnected' });

const form = document.getElementById('signin-form');
const alertBox = document.getElementById('form-alert');
const noteBox = document.getElementById('note');
const submitButton = document.getElementById('submit');
const submitLabel = document.getElementById('submit-label');
const spinner = document.getElementById('spinner');
const revealButton = document.getElementById('reveal-password');

const fields = {
  email: {
    input: document.getElementById('email'),
    error: document.getElementById('email-error'),
  },
  password: {
    input: document.getElementById('password'),
    error: document.getElementById('password-error'),
  },
};

function setFieldError(name, message) {
  const { input, error } = fields[name];
  if (message) {
    error.textContent = message;
    error.hidden = false;
    input.setAttribute('aria-invalid', 'true');
  } else {
    error.textContent = '';
    error.hidden = true;
    input.removeAttribute('aria-invalid');
  }
}

function setAlert(message) {
  if (message) {
    alertBox.textContent = message;
    alertBox.hidden = false;
  } else {
    alertBox.textContent = '';
    alertBox.hidden = true;
  }
}

function setNote(message) {
  if (message) {
    noteBox.textContent = message;
    noteBox.hidden = false;
  } else {
    noteBox.textContent = '';
    noteBox.hidden = true;
  }
}

function setBusy(busy) {
  submitButton.disabled = busy;
  // The visible label carries the accessible name, so swap the text instead of
  // only flipping a spinner that assistive tech cannot hear.
  submitLabel.textContent = busy ? 'Signing in…' : 'Sign in';
  spinner.hidden = !busy;
  submitButton.setAttribute('aria-busy', String(busy));
}

function render(result) {
  for (const name of Object.keys(fields)) {
    setFieldError(name, result.errors[name]);
  }

  if (result.valid) {
    setAlert(null);
    return;
  }

  setAlert(
    result.errors.email && result.errors.password
      ? 'Check both fields below, then try again.'
      : 'Check the highlighted field below, then try again.',
  );
}

form.addEventListener(
  'submit',
  async (event) => {
    event.preventDefault();
    setNote(null);

    const values = {
      email: fields.email.input.value,
      password: fields.password.input.value,
    };

    const result = validateCredentials(values);
    render(result);

    if (!result.valid) {
      fields[result.firstField].input.focus();
      return;
    }

    setBusy(true);
    try {
      const outcome = describeResult(await transport(values));

      if (outcome.status === 'success') {
        setAlert(null);
        setNote('Signed in. Redirecting…');
        return;
      }
      setAlert(outcome.message);
    } catch {
      setAlert('Sign-in is unavailable right now. Try again in a moment.');
    } finally {
      setBusy(false);
    }
  },
  false,
);

// Clear a field's error as soon as the user edits it, so recovery feels cheap.
for (const name of Object.keys(fields)) {
  fields[name].input.addEventListener('input', () => {
    if (fields[name].input.getAttribute('aria-invalid') === 'true') {
      setFieldError(name, null);
    }
  });
}

revealButton.addEventListener('click', () => {
  const revealed = revealButton.getAttribute('aria-pressed') === 'true';
  revealButton.setAttribute('aria-pressed', String(!revealed));
  fields.password.input.type = revealed ? 'password' : 'text';
  revealButton.textContent = revealed ? 'Show' : 'Hide';
  fields.password.input.focus();
});