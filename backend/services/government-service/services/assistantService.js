const aiClient = require('../integrations/aiClient');
const serviceCatalogService = require('./serviceCatalogService');

const getConfidenceThreshold = () => {
  const configured = Number(process.env.AI_CONFIDENCE_THRESHOLD);
  return Number.isFinite(configured) && configured >= 0 && configured <= 1 ? configured : 0.55;
};

const classifyAndFetch = async (message) => {
  const { serviceId, confidence } = await aiClient.classify(message);
  if (serviceId === 'out-of-domain') return { matched: false };
  if (confidence < getConfidenceThreshold()) return { matched: false };

  const service = await serviceCatalogService.getServiceById(serviceId);
  return { matched: true, serviceId, confidence, service };
};

module.exports = { classifyAndFetch };
