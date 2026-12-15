const express = require('express');
const action = require('../middleware/accountAction');
const network = require('../services/safetyNetwork');
const sos = require('../services/sosService');

class SafetyRoutes {
  action = action;
  network = network;
  sos = sos;
  router = express.Router();

  constructor() {
    this.router.get('/safety-network', this.action(this.getSafetyNetwork.bind(this)));
    this.router.put('/safety-network', this.action(this.replaceSafetyNetwork.bind(this)));
    this.router.get('/safety-network/invitations', this.action(this.listInvitations.bind(this)));
    this.router.patch('/safety-network/invitations/:id', this.action(this.updateInvitation.bind(this)));
    this.router.post('/sos', this.action(this.startSos.bind(this)));
    this.router.get('/sos/history', this.action(this.getSosHistory.bind(this)));
    this.router.get('/sos/inbox', this.action(this.getSosInbox.bind(this)));
    this.router.get('/sos/:id', this.action(this.getSosDetail.bind(this)));
    this.router.patch('/sos/:id/location', this.action(this.updateSosLocation.bind(this)));
    this.router.patch('/sos/:id/status', this.action(this.updateSosStatus.bind(this)));
  }

  async getSafetyNetwork(_req, account) {
    return ({
      data: { ...await this.network.get(account.id), accountId: account.id },
    });
  }

  async replaceSafetyNetwork(req, account) {
    return ({ data: await this.network.replace(account.id, req.body ?? {}) });
  }

  listInvitations(req, account) {
    return this.network.invitations(account.id, req.query);
  }

  async updateInvitation(req, account) {
    return ({ data: await this.network.changeLink(account.id, req.params.id, req.body?.status) });
  }

  startSos(req, account) {
    return this.sos.start(account.id, req.get('Idempotency-Key'), req.body ?? {});
  }

  getSosHistory(req, account) {
    return this.sos.history(account.id, req.query);
  }

  getSosInbox(req, account) {
    return this.sos.inbox(account.id, req.query);
  }

  async getSosDetail(req, account) {
    return ({ data: await this.sos.detail(account.id, req.params.id) });
  }

  async updateSosLocation(req, account) {
    return ({ data: await this.sos.updateLocation(account.id, req.params.id, req.body ?? {}) });
  }

  async updateSosStatus(req, account) {
    return ({ data: await this.sos.end(account.id, req.params.id, req.body?.status) });
  }
}

const instance = new SafetyRoutes();

module.exports = instance.router;
