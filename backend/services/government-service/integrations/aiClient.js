const axios = require('axios');

class AiServiceUnavailableError extends Error {
  constructor() {
    super('AI classification service is currently unavailable.');
    this.name = 'AiServiceUnavailableError';
  }
}

const classify = async (text) => {
  const baseUrl = (process.env.AI_SERVICE_URL || 'http://localhost:5004').replace(/\/+$/, '');

  try {
    const { data } = await axios.post(`${baseUrl}/classify`, { text }, { timeout: 5000 });
    if (typeof data?.serviceId !== 'string' || !Number.isFinite(data?.confidence)) {
      throw new Error('Invalid AI service response.');
    }
    return { serviceId: data.serviceId, confidence: data.confidence };
  } catch (error) {
    console.error('AI service request failed:', error.message);
    throw new AiServiceUnavailableError();
  }
};

module.exports = { classify, AiServiceUnavailableError };
