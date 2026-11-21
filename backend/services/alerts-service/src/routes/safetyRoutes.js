const express = require('express');
const action = require('../middleware/accountAction');
const network = require('../services/safetyNetwork');
const sos = require('../services/sosService');

const router = express.Router();
router.get('/safety-network', action(async (_req, account) => ({
  data: { ...await network.get(account.id), accountId: account.id },
})));
router.put('/safety-network', action(async (req, account) => ({ data: await network.replace(account.id, req.body ?? {}) })));
router.get('/safety-network/invitations', action((req, account) => network.invitations(account.id, req.query)));
router.patch('/safety-network/invitations/:id', action(async (req, account) =>
  ({ data: await network.changeLink(account.id, req.params.id, req.body?.status) })));

router.post('/sos', action((req, account) => sos.start(account.id, req.get('Idempotency-Key'), req.body ?? {})));
router.get('/sos/history', action((req, account) => sos.history(account.id, req.query)));
router.get('/sos/inbox', action((req, account) => sos.inbox(account.id, req.query)));
router.get('/sos/:id', action(async (req, account) => ({ data: await sos.detail(account.id, req.params.id) })));
router.patch('/sos/:id/location', action(async (req, account) =>
  ({ data: await sos.updateLocation(account.id, req.params.id, req.body ?? {}) })));
router.patch('/sos/:id/status', action(async (req, account) =>
  ({ data: await sos.end(account.id, req.params.id, req.body?.status) })));

module.exports = router;
