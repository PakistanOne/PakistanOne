const express = require('express');
const mongoose = require('mongoose');
const action = require('../middleware/accountAction');
const announcements = require('../controllers/announcementController');
const discovery = require('../controllers/announcementDiscoveryController');
const interactions = require('../controllers/alertInteractionsController');
const safetyRoutes = require('./safetyRoutes');

class AlertsRoutes {
  action = action;
  announcements = announcements;
  discovery = discovery;
  interactions = interactions;
  safetyRoutes = safetyRoutes;
  router = express.Router();

  constructor() {
    this.router.post('/assistant', require('../controllers/assistantController'));
    this.router.get('/health', this.getHealth.bind(this));
    this.router.get('/access', this.action(this.getAccess.bind(this)));
    this.router.post('/announcements', this.announcements.create);
    this.router.get('/announcements/mine', this.announcements.history);
    this.router.get('/map', this.discovery.list('map'));
    this.router.get('/nearby', this.discovery.list('nearby'));
    this.router.get('/announcements', this.discovery.list('feed'));
    this.router.get('/announcements/:id', this.discovery.detail);
    this.router.get('/announcements/:id/media/:index', this.discovery.media);
    this.router.get('/announcements/:id/share', this.discovery.share);
    this.router.patch('/announcements/:id/status', this.announcements.transition);
    this.router.get('/announcements/:id/evidence', this.announcements.evidence);
    this.router.get('/admin/announcements/pending', this.announcements.pending);
    this.router.patch('/admin/announcements/:id/review', this.announcements.review);
    this.router.get('/admin/announcements/:id/evidence', this.announcements.adminEvidence);
    this.router.get('/activity/mine', this.interactions.history);
    this.router.post('/feedback', this.interactions.create('feedback'));
    this.router.get('/announcements/:id/comments', this.interactions.comments);
    this.router.get('/announcements/:id/responses', this.interactions.responses(false));
    for (const [path, kind, method] of [
      ['acknowledgment', 'acknowledgment', 'put'],
      ['tips', 'tip', 'post'],
      ['sightings', 'sighting', 'post'],
      ['helpful', 'helpful', 'put'],
      ['comments', 'comment', 'post'],
      ['reports', 'report', 'post'],
      ['feedback', 'feedback', 'post'],
    ]) {
      this.router[method](`/announcements/:id/${path}`, this.interactions.create(kind));
    }
    this.router.get('/admin/announcements/:id/responses', this.interactions.responses(true));
    this.router.get('/admin/reports', this.interactions.reports);
    this.router.patch('/admin/reports/:id', this.interactions.decide);
    this.router.get('/admin/activity', this.interactions.systemActivity);
    this.router.use(require('./bloodRoutes'));
    this.router.use(this.safetyRoutes);
    this.router.use(require('./verificationRoutes'));
    this.router.use(require('./preferencesRoutes'));
  }

  getHealth(_req, res) {
    const ready = mongoose.connection.readyState === 1;
    res.status(ready ? 200 : 503).json({ status: ready ? 'ready' : 'unavailable' });
  }

  getAccess() {
    return ({ status: 'allowed' });
  }
}

const instance = new AlertsRoutes();

module.exports = instance.router;
