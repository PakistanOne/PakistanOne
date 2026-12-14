const axios = require('axios');

class AiServiceUnavailableError extends Error {
  constructor() {
    super('AI classification service is currently unavailable.');
    this.name = 'AiServiceUnavailableError';
  }
}

class AiClient {
  constructor(httpClient = axios, environment = process.env) {
    this.httpClient = httpClient;
    this.environment = environment;
    this.timeoutMs = 5000;
  }

  getBaseUrl() {
    return (this.environment.AI_SERVICE_URL || 'http://localhost:5004').replace(/\/+$/, '');
  }

  async classify(text) {
    try {
      const { data } = await this.httpClient.post(
        `${this.getBaseUrl()}/classify`, { text }, { timeout: this.timeoutMs },
      );
      if (typeof data?.serviceId !== 'string' || !Number.isFinite(data?.confidence)) {
        throw new Error('Invalid AI service response.');
      }
      return { serviceId: data.serviceId, confidence: data.confidence };
    } catch (error) {
      console.error('AI service request failed:', error.message);
      throw new AiServiceUnavailableError();
    }
  }
}

const aiClient = new AiClient();
module.exports = {
  AiClient,
  AiServiceUnavailableError,
  aiClient,
  classify: aiClient.classify.bind(aiClient),
};
