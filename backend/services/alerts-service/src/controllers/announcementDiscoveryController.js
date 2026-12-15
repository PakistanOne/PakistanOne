const discovery = require('../services/announcementDiscovery');
const action = require('../middleware/accountAction');
const { sendAccessError } = require('../../../../shared/authSession');
const { invalid } = require('../services/announcementRules');

class AnnouncementDiscoveryController {
  discovery = discovery;
  action = action;
  detail = this.action(async (req, account) => ({
    data: await this.discovery.detail(req.params.id, req.query, this.ownerScope(req, account),
      req.query.scope === 'review' ? account.id : undefined, account.id),
  }));
  media = this.action(async (req, account) => ({
    data: await this.discovery.media(req.params.id, req.params.index, req.query, this.ownerScope(req, account),
      req.query.scope === 'review' ? account.id : undefined),
  }));

  ownerScope(req, account) {
    if (req.query.scope === undefined || req.query.scope === 'review') return undefined;
    if (req.query.scope !== 'mine') throw invalid('Unknown announcement scope.');
    return account.id;
  }

  list(view) {
    return this.action((req, account) =>
      this.discovery.discover(req.query, view, req.query.includeOwn === 'true' ? account.id : undefined));
  }

  async share(req, res) {
    res.set('Cache-Control', 'no-store');
    try {
      return res.json({ success: true, data: await this.discovery.share(req.params.id) });
    } catch (error) {
      return sendAccessError(res, error);
    }
  }
}

const instance = new AnnouncementDiscoveryController();

module.exports = {
  list: instance.list.bind(instance),
  detail: instance.detail,
  media: instance.media,
  share: instance.share.bind(instance),
};
