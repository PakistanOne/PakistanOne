const { answerQuestion } = require('../services/healthAssistantService');
async function askHealthAssistant(req, res) {
  try {
    const acceptLanguage = req.get?.('Accept-Language') ?? req.headers?.['accept-language'];
    const language = req.body?.language === 'ur' ||
      String(acceptLanguage || '').toLowerCase().startsWith('ur') ? 'ur' : 'en';
    return res.json({
      success: true,
      data: await answerQuestion(req.body?.question, { preferredLanguage: language }),
    });
  }
  catch (error) {
    const status = error.status || (error.response?.status === 429 ? 429 : 502);
    const message = error.status ? error.message : status === 429 ? 'Assistant usage limit reached. Please try later.' : 'Health Assistant is temporarily unavailable. Please try again.';
    return res.status(status).json({ success: false, message });
  }
}
module.exports = { askHealthAssistant };
