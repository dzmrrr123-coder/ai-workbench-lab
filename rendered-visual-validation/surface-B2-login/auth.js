const EMAIL_PATTERN = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/;

export const MIN_PASSWORD_LENGTH = 8;

const MESSAGES = {
  emailRequired: 'Enter your email address.',
  emailInvalid: 'That does not look like an email address.',
  passwordRequired: 'Enter your password.',
  passwordShort: `Use at least ${MIN_PASSWORD_LENGTH} characters.`,
  credentialsRejected: 'That email and password combination did not match.',
  serviceDown: 'Sign-in is unavailable right now. Try again in a moment.',
  disconnected: 'Authentication is not connected yet — this screen is the client half of the login flow.',
};

export function validateCredentials(values) {
  const errors = {};
  const email = (values.email ?? '').trim();
  const password = values.password ?? '';

  if (email === '') {
    errors.email = MESSAGES.emailRequired;
  } else if (!EMAIL_PATTERN.test(email)) {
    errors.email = MESSAGES.emailInvalid;
  }

  if (password === '') {
    errors.password = MESSAGES.passwordRequired;
  } else if (password.length < MIN_PASSWORD_LENGTH) {
    errors.password = MESSAGES.passwordShort;
  }

  const fields = Object.keys(errors);
  return {
    valid: fields.length === 0,
    errors,
    firstField: fields[0] ?? null,
  };
}

/**
 * Normalises whatever the auth transport returns into one outcome shape:
 *   { status: 'success', user }
 *   { status: 'rejected' | 'unavailable' | 'disconnected', message }
 */
export function describeResult(result) {
  if (result == null || result.ok !== true) {
    const reason = result?.reason ?? 'unavailable';
    if (reason === 'rejected') {
      return { status: 'rejected', message: MESSAGES.credentialsRejected };
    }
    if (reason === 'disconnected') {
      return { status: 'disconnected', message: MESSAGES.disconnected };
    }
    return { status: 'unavailable', message: MESSAGES.serviceDown };
  }
  return { status: 'success', user: result.user ?? null };
}

export { MESSAGES };