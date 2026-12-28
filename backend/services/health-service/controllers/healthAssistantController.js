const { answerQuestion } = require('../services/healthAssistantService');

class HealthAssistantController {
  answerQuestion = answerQuestion;

  async askHealthAssistant(req, res) {
    try {
      const acceptLanguage = req.get?.('Accept-Language') ?? req.headers?.['accept-language'];
      const preferredLanguage = req.body?.language ?? acceptLanguage;
      const language = /^(en|ur)(?:[-,;]|$)/i.exec(String(preferredLanguage ?? ''))?.[1].toLowerCase();
      const data = await this.answerQuestion(req.body?.question, { preferredLanguage: language });
      return res.json({ success: true, data });
    }
    catch (error) {
      const status = error.status || (error.response?.status === 429 ? 429 : 502);
      const message = error.status ? error.message : status === 429 ? 'Assistant usage limit reached. Please try later.' : 'Health Assistant is temporarily unavailable. Please try again.';
      return res.status(status).json({ success: false, message });
    }
  }
}

const instance = new HealthAssistantController();

module.exports = {
  askHealthAssistant: instance.askHealthAssistant.bind(instance),
};
