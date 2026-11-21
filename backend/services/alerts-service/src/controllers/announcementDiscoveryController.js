const discovery = require('../services/announcementDiscovery');
const action = require('../middleware/accountAction');
const { sendAccessError } = require('../../../../shared/authSession');
const { invalid } = require('../services/announcementRules');

function ownerScope(req, account) {
  if (req.query.scope === undefined) return undefined;
  if (req.query.scope !== 'mine') throw invalid('Unknown announcement scope.');
  return account.id;
}

const list = view => action(req => discovery.discover(req.query, view));
const detail = action(async (req, account) => ({
  data: await discovery.detail(req.params.id, req.query, ownerScope(req, account)),
}));
const media = action(async (req, account) => ({
  data: await discovery.media(req.params.id, req.params.index, req.query, ownerScope(req, account)),
}));
const share = async (req, res) => {
  res.set('Cache-Control', 'no-store');
  try {
    return res.json({ success: true, data: await discovery.share(req.params.id) });
  } catch (error) {
    return sendAccessError(res, error);
  }
};

module.exports = { list, detail, media, share };
