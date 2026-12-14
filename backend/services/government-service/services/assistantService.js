const aiClient = require('../integrations/aiClient');
const serviceCatalogService = require('./serviceCatalogService');

class AssistantService {
  constructor(ai = aiClient, catalog = serviceCatalogService, environment = process.env) {
    this.aiClient = ai;
    this.serviceCatalogService = catalog;
    this.environment = environment;
  }

  getConfidenceThreshold() {
    const configured = Number(this.environment.AI_CONFIDENCE_THRESHOLD);
    return Number.isFinite(configured) && configured >= 0 && configured <= 1 ? configured : 0.55;
  }

  async classifyAndFetch(message) {
    const { serviceId, confidence } = await this.aiClient.classify(message);
    if (serviceId === 'out-of-domain') return { matched: false };
    if (confidence < this.getConfidenceThreshold()) return { matched: false };

    const service = await this.serviceCatalogService.getServiceById(serviceId);
    return { matched: true, serviceId, confidence, service };
  }
}

const assistantService = new AssistantService();
module.exports = {
  AssistantService,
  assistantService,
  getConfidenceThreshold: assistantService.getConfidenceThreshold.bind(assistantService),
  classifyAndFetch: assistantService.classifyAndFetch.bind(assistantService),
};
