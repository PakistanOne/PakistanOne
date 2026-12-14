const service = require('../services/officeFeedbackService');

class OfficeFeedbackController {
  constructor(feedbackService = service) { this.service = feedbackService; }

  async handle(res, action) {
    try { return res.json({ success: true, data: await action() }); }
    catch (error) {
      return res.status(error instanceof this.service.FeedbackError ? error.status : 500)
        .json({ success: false, message: error instanceof this.service.FeedbackError
          ? error.message : 'Unable to process office feedback.' });
    }
  }

  submit(req, res) {
    return this.handle(res, () => this.service.submit(req.user.userId, req.params.officeId, req.body));
  }

  summary(req, res) {
    return this.handle(res, () => this.service.summary(req.params.officeId, req.query.serviceId));
  }
}

const officeFeedbackController = new OfficeFeedbackController();
module.exports = {
  OfficeFeedbackController,
  officeFeedbackController,
  submit: officeFeedbackController.submit.bind(officeFeedbackController),
  summary: officeFeedbackController.summary.bind(officeFeedbackController),
};
