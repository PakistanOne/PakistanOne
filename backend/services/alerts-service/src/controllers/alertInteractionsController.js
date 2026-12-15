const service = require('../services/alertInteractions');
const Preferences = require('../models/AlertPreferences');
const action = require('../middleware/accountAction');

class AlertInteractionsController {
  service = service;
  Preferences = Preferences;
  action = action;
  history = this.action(async (req, account) => {
    const prefs = await this.Preferences.findById(account.id).select('historyHiddenBefore');
    return this.service.list({
      actorId: account.id,
      ...(prefs?.historyHiddenBefore && { createdAt: { $gt: prefs.historyHiddenBefore } }),
    }, req.query);
  });
  comments = this.action((req, account) => this.service.comments(req.params.id, req.query, account.id));
  reports = this.action(req => this.service.reportQueue(req.query), true);
  decide = this.action(async (req, account) =>
    ({ data: await this.service.decide(req.params.id, account, req.body ?? {}) }), true);
  systemActivity = this.action(req => this.service.systemActivity(req.query), true);

  create(kind) {
    return this.action((req, account) =>
      this.service.create(account.id, kind, req.body ?? {}, req.params.id, req.query));
  }

  responses(admin) {
    return this.action((req, account) =>
      this.service.responses(req.params.id, req.query, account, admin), admin);
  }
}

const instance = new AlertInteractionsController();

module.exports = {
  create: instance.create.bind(instance),
  history: instance.history,
  comments: instance.comments,
  responses: instance.responses.bind(instance),
  reports: instance.reports,
  decide: instance.decide,
  systemActivity: instance.systemActivity,
};
