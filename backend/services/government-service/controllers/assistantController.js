const assistantService = require('../services/assistantService');
const serviceCatalogService = require('../services/serviceCatalogService');
const { AiServiceUnavailableError } = require('../integrations/aiClient');

class AssistantController {
  constructor(service = assistantService, catalog = serviceCatalogService) {
    this.assistantService = service;
    this.serviceCatalogService = catalog;
  }

  async query(req, res) {
    const message = typeof req.body?.message === 'string' ? req.body.message.trim() : '';
    if (!message) {
      return res.status(400).json({ success: false, message: 'message is required.' });
    }
    if (message.length > 500) {
      return res.status(400).json({ success: false, message: 'message must not exceed 500 characters.' });
    }
    try {
      const result = await this.assistantService.classifyAndFetch(message);
      return res.json({ success: true, data: result });
    } catch (error) {
      if (error instanceof AiServiceUnavailableError) {
        return res.status(503).json({ success: false, message: error.message });
      }
      if (error instanceof this.serviceCatalogService.ServiceNotFoundError) {
        return res.status(404).json({ success: false, message: error.message });
      }
      console.error('Assistant query failed:', error.message);
      return res.status(500).json({ success: false, message: 'Unable to process assistant query.' });
    }
  }
}

const assistantController = new AssistantController();
module.exports = {
  AssistantController,
  assistantController,
  query: assistantController.query.bind(assistantController),
};
