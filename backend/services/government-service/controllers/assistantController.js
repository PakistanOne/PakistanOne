const assistantService = require('../services/assistantService');
const serviceCatalogService = require('../services/serviceCatalogService');
const { AiServiceUnavailableError } = require('../integrations/aiClient');

const query = async (req, res) => {
  const message = typeof req.body?.message === 'string' ? req.body.message.trim() : '';
  if (!message) {
    return res.status(400).json({ success: false, message: 'message is required.' });
  }
  if (message.length > 500) {
    return res.status(400).json({ success: false, message: 'message must not exceed 500 characters.' });
  }

  try {
    const result = await assistantService.classifyAndFetch(message);
    return res.json({ success: true, data: result });
  } catch (error) {
    if (error instanceof AiServiceUnavailableError) {
      return res.status(503).json({ success: false, message: error.message });
    }
    if (error instanceof serviceCatalogService.ServiceNotFoundError) {
      return res.status(404).json({ success: false, message: error.message });
    }
    console.error('Assistant query failed:', error.message);
    return res.status(500).json({ success: false, message: 'Unable to process assistant query.' });
  }
};

module.exports = { query };
