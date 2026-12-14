class IdentityClient {
  constructor(fetchImplementation = fetch, environment = process.env) {
    this.fetch = fetchImplementation;
    this.environment = environment;
    this.timeoutMs = 8000;
  }

  getBaseUrl() {
    return this.environment.IDENTITY_SERVICE_URL || 'http://localhost:5002';
  }

  async validateDocumentConsent({ userId, serviceId, consentId, documentIds, authorization }) {
    let response;
    try {
      response = await this.fetch(
        `${this.getBaseUrl()}/internal/identity/${encodeURIComponent(userId)}/documents/validate`,
        {
          method: 'POST',
          headers: { 'Content-Type': 'application/json', Authorization: authorization },
          body: JSON.stringify({ serviceId, consentId, documentIds }),
          signal: AbortSignal.timeout(this.timeoutMs),
        },
      );
    } catch {
      const error = new Error('E-Identity is temporarily unavailable. Your application was not prepared.');
      error.code = 'IDENTITY_UNAVAILABLE';
      throw error;
    }
    const body = await response.json().catch(() => ({}));
    if (!response.ok) {
      const error = new Error(body.message || 'E-Identity document consent could not be verified.');
      error.code = response.status >= 500 ? 'IDENTITY_UNAVAILABLE' : 'IDENTITY_INVALID';
      throw error;
    }
    return body.data;
  }
}

const identityClient = new IdentityClient();
module.exports = {
  IdentityClient,
  identityClient,
  validateDocumentConsent: identityClient.validateDocumentConsent.bind(identityClient),
};
