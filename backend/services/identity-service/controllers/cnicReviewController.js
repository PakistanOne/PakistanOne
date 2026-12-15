const mongoose = require('mongoose');
const IdentityDocument = require('../models/IdentityDocument');
const { reviewDownloadUrl } = require('../services/cloudinaryDocumentService');
const { readSession, sendAccessError } = require('../../../shared/authSession');

class CnicReviewController {
  IdentityDocument = IdentityDocument;
  reviewDownloadUrl = reviewDownloadUrl;
  readSession = readSession;
  sendAccessError = sendAccessError;
  status = this.reviewAction(this.respondWithStatus.bind(this));
  submit = this.reviewAction(this.submitReview.bind(this));
  pending = this.adminOnly(this.listPendingReviews.bind(this));
  decide = this.adminOnly(this.decideReview.bind(this));

  async submitReview(req, res) {
    const document = await this.IdentityDocument.findOne(this.ownedCnic(req))
      .sort({ createdAt: -1, _id: -1 }).select('_id cnicReview.status').lean();
    if (!document) return res.status(409).json({ status: 'missing' });
    await this.IdentityDocument.updateOne(
      { ...this.ownedCnic(req), _id: document._id, 'cnicReview.status': { $exists: false } },
      { $set: { cnicReview: { status: 'pending', submittedAt: new Date() } } },
    );
    return this.respondWithStatus(req, res);
  }

  async listPendingReviews(req, res) {
    const documents = await this.IdentityDocument.find({
      type: 'cnic',
      userId: { $ne: req.user.userId },
      'cnicReview.status': 'pending',
    })
      .sort({ 'cnicReview.submittedAt': 1, _id: 1 }).limit(50)
      .select('userId files cnicReview.submittedAt').lean();
    res.json({ data: documents.map(document => ({
      id: document._id,
      userId: document.userId,
      submittedAt: document.cnicReview.submittedAt,
      evidence: document.files.map(this.reviewDownloadUrl),
    })) });
  }

  async decideReview(req, res) {
    const { id } = req.params;
    const decision = req.body?.status;
    if (!mongoose.isValidObjectId(id) || !['approved', 'rejected'].includes(decision)) {
      return res.status(400).json({ message: 'A valid CNIC review decision is required.' });
    }
    const result = await this.IdentityDocument.updateOne(
      { _id: id, type: 'cnic', userId: { $ne: req.user.userId }, 'cnicReview.status': 'pending' },
      { $set: {
        'cnicReview.status': decision,
        'cnicReview.reviewedAt': new Date(),
        'cnicReview.reviewerId': req.user.userId,
      } },
    );
    if (!result.modifiedCount) return res.status(409).json({ message: 'Review is unavailable.' });
    return res.json({ status: decision });
  }

  reviewAction(action) {
    return async (req, res) => {
    res.set('Cache-Control', 'no-store');
    let account;
    try {
      account = await this.readSession(req.get('Authorization'));
    } catch (error) {
      return this.sendAccessError(res, error);
    }
    req.user = { userId: account.id, role: account.role };
    try {
      return await action(req, res);
    } catch (error) {
      console.error('CNIC review failed:', error.name);
      return res.status(503).json({ message: 'CNIC review is temporarily unavailable.' });
    }
  };
  }

  ownedCnic(req) {
    return ({
    userId: req.user.userId,
    type: 'cnic',
    'files.0': { $exists: true },
  });
  }

  async respondWithStatus(req, res) {
    const document = await this.IdentityDocument.findOne(this.ownedCnic(req))
      .sort({ createdAt: -1, _id: -1 }).select('cnicReview.status').lean();
    res.json({ status: document?.cnicReview?.status || (document ? 'ready' : 'missing') });
  }

  adminOnly(action) {
    return this.reviewAction((req, res) => {
    if (req.user.role !== 'admin') return res.sendStatus(403);
    return action(req, res);
  });
  }
}

const instance = new CnicReviewController();

module.exports = {
  status: instance.status,
  submit: instance.submit,
  pending: instance.pending,
  decide: instance.decide,
};
