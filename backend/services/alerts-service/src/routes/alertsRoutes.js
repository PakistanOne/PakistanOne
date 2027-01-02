const express = require('express');
const mongoose = require('mongoose');
const action = require('../middleware/accountAction');
const announcements = require('../controllers/announcementController');
const discovery = require('../controllers/announcementDiscoveryController');
const interactions = require('../controllers/alertInteractionsController');
const safetyRoutes = require('./safetyRoutes');
const Announcement = require('../models/Announcement');
const { registerModeration } = require('../../../../shared/adminModeration');

const router = express.Router();
router.post('/assistant', require('../controllers/assistantController'));

router.get('/health', (_req, res) => {
  const ready = mongoose.connection.readyState === 1;
  res.status(ready ? 200 : 503).json({ status: ready ? 'ready' : 'unavailable' });
});

router.get('/access', action(() => ({ status: 'allowed' })));

router.post('/announcements', announcements.create);
router.get('/announcements/mine', announcements.history);
router.get('/map', discovery.list('map'));
router.get('/nearby', discovery.list('nearby'));
router.get('/announcements', discovery.list('feed'));
router.get('/announcements/:id', discovery.detail);
router.delete('/announcements/:id', announcements.remove);
router.get('/announcements/:id/media/:index', discovery.media);
router.get('/announcements/:id/share', discovery.share);
router.patch('/announcements/:id/status', announcements.transition);
router.get('/announcements/:id/evidence', announcements.evidence);
router.get('/admin/announcements/pending', announcements.pending);
router.patch('/admin/announcements/:id/review', announcements.review);
router.get('/admin/announcements/:id/evidence', announcements.adminEvidence);
registerModeration(router, '/admin/announcements', {
  model: Announcement,
  filter: { status: { $in: ['pending', 'published', 'resolved', 'rejected'] } },
  fields: 'title description kind category status createdAt publishedAt',
  update: (actorId, at) => ({
    $set: { status: 'archived', adminRemovedAt: at },
    $unset: { pushAfter: 1 },
    $push: { audit: { status: 'archived', actorId, at } },
  }),
});

router.get('/activity/mine', interactions.history);
router.post('/feedback', interactions.create('feedback'));
router.get('/announcements/:id/comments', interactions.comments);
router.patch('/announcements/:id/comments/:commentId/reply', interactions.replyToComment);
router.delete('/announcements/:id/comments/:commentId', interactions.deleteComment);
router.get('/announcements/:id/responses', interactions.responses(false));
for (const [path, kind, method] of [
  ['acknowledgment', 'acknowledgment', 'put'],
  ['tips', 'tip', 'post'],
  ['sightings', 'sighting', 'post'],
  ['helpful', 'helpful', 'put'],
  ['comments', 'comment', 'post'],
  ['reports', 'report', 'post'],
  ['feedback', 'feedback', 'post'],
]) {
  router[method](`/announcements/:id/${path}`, interactions.create(kind));
}
router.get('/admin/announcements/:id/responses', interactions.responses(true));
router.get('/admin/reports', interactions.reports);
router.patch('/admin/reports/:id', interactions.decide);
router.delete('/admin/reports/:id', interactions.removeReport);
router.get('/admin/activity', interactions.systemActivity);
router.use(require('./bloodRoutes'));
router.use(safetyRoutes);
router.use(require('./verificationRoutes'));
router.use(require('./preferencesRoutes'));

module.exports = router;
