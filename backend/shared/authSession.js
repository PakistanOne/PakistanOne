class ServiceError extends Error {
  constructor(status, code, message) {
    super(message);
    this.status = status;
    this.code = code;
  }
}

async function readSession(authorization) {
  const invalidSession = () =>
    new ServiceError(401, 'SESSION_REQUIRED', 'Sign in again to continue.');
  if (!/^Bearer \S+$/.test(authorization || '')) throw invalidSession();

  const unavailable = () =>
    new ServiceError(503, 'AUTH_UNAVAILABLE', 'Account verification is temporarily unavailable.');
  try {
    const base = process.env.AUTH_SERVICE_URL || 'http://localhost:5000';
    const response = await fetch(new URL('/api/auth/internal/session', base), {
      headers: { Authorization: authorization },
      signal: AbortSignal.timeout(5000),
      redirect: 'error',
    });
    if (response.status === 401) throw invalidSession();
    if (!response.ok) throw unavailable();
    const account = await response.json();
    if (typeof account.id !== 'string' || !account.id || typeof account.role !== 'string') {
      throw unavailable();
    }
    return account;
  } catch (error) {
    if (error instanceof ServiceError) throw error;
    throw unavailable();
  }
}

function sendAccessError(res, error) {
  if (!(error instanceof ServiceError)) throw error;
  return res.status(error.status).json({
    success: false,
    code: error.code,
    message: error.message,
  });
}

module.exports = { ServiceError, readSession, sendAccessError };
