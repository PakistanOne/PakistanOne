const service = require('../services/alertInteractions');
const Preferences = require('../models/AlertPreferences');
const action = require('../middleware/accountAction');

const create = kind => action((req, account) =>
  service.create(account.id, kind, req.body ?? {}, req.params.id, req.query));
const history = action(async (req, account) => {
  const prefs = await Preferences.findById(account.id).select('historyHiddenBefore');
  return service.citizenHistory({
    actorId: account.id,
    ...(prefs?.historyHiddenBefore && { createdAt: { $gt: prefs.historyHiddenBefore } }),
  }, req.query);
});
const comments = action((req, account) => service.comments(req.params.id, req.query, account.id));
const replyToComment = action((req, account) =>
  service.replyToComment(req.params.id, req.params.commentId, account.id, req.body ?? {}));
const deleteComment = action((req, account) =>
  service.deleteComment(req.params.id, req.params.commentId, account.id));
const responses = admin => action((req, account) =>
  service.responses(req.params.id, req.query, account, admin), admin);
const reports = action(req => service.reportQueue(req.query), true);
const decide = action(async (req, account) =>
  ({ data: await service.decide(req.params.id, account, req.body ?? {}) }), true);
const removeReport = action(async (req, account) =>
  ({ data: await service.removeReport(req.params.id, account.id) }), true);
const systemActivity = action(req => service.systemActivity(req.query), true);

module.exports = { create, history, comments, replyToComment, deleteComment, responses, reports, decide, removeReport, systemActivity };
