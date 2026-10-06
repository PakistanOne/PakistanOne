const service = require('../services/officeFeedbackService');
const handle = action => async (req, res) => {
  try { res.json({ success: true, data: await action(req) }); }
  catch (error) { res.status(error instanceof service.FeedbackError ? error.status : 500)
    .json({ success: false, message: error instanceof service.FeedbackError ? error.message : 'Unable to process office feedback.' }); }
};
exports.submit = handle(req => service.submit(req.user.userId, req.params.officeId, req.body));
exports.summary = handle(req => service.summary(req.params.officeId, req.query.serviceId));
