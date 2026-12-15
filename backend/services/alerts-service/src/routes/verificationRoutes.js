const express = require('express');
const action = require('../middleware/accountAction');
const network = require('../services/verificationNetwork');

class VerificationRoutes {
  action = action;
  network = network;
  router = express.Router();

  constructor() {
    this.router.get('/verification-network', this.action(this.getNetwork.bind(this)));
    this.router.post('/verification-network/members', this.action(this.addMember.bind(this)));
    this.router.delete('/verification-network/members/:accountId', this.action(this.removeMember.bind(this)));
    this.router.get('/verification-network/inbox', this.action(this.getReviewInbox.bind(this)));
    this.router.put('/announcements/:id/verification', this.action(this.vote.bind(this)));
  }

  async getNetwork(_req, account) {
    return ({
      data: await this.network.get(account.id),
    });
  }

  async addMember(req, account) {
    return ({
      data: await this.network.add(account.id, req.body ?? {}),
    });
  }

  async removeMember(req, account) {
    return ({
      data: await this.network.remove(account.id, req.params.accountId),
    });
  }

  getReviewInbox(req, account) {
    return this.network.inbox(account.id, req.query);
  }

  async vote(req, account) {
    return ({
      data: await this.network.vote(req.params.id, account.id, req.body?.vote),
    });
  }
}

const instance = new VerificationRoutes();

module.exports = instance.router;
