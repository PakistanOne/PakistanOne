const express = require('express');
const action = require('../middleware/accountAction');
const network = require('../services/verificationNetwork');

const router = express.Router();
router.get('/verification-network', action(async (_req, account) => ({
  data: await network.get(account.id),
})));
router.post('/verification-network/members', action(async (req, account) => ({
  data: await network.add(account.id, req.body ?? {}),
})));
router.patch('/verification-network/members/:accountId', action(async (req, account) => ({
  data: await network.rename(account.id, req.params.accountId, req.body?.name),
})));
router.delete('/verification-network/members/:accountId', action(async (req, account) => ({
  data: await network.remove(account.id, req.params.accountId),
})));
router.get('/verification-network/inbox', action((req, account) => network.inbox(account.id, req.query)));
router.put('/announcements/:id/verification', action(async (req, account) => ({
  data: await network.vote(req.params.id, account.id, req.body?.vote),
})));

module.exports = router;
