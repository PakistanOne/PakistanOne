const mongoose = require('mongoose');
const IdentityDocument = require('../models/IdentityDocument');
const { reviewDownloadUrl } = require('../services/cloudinaryDocumentService');
const { readSession, sendAccessError } = require('../../../shared/authSession');

const reviewAction = action => async (req, res) => {
  res.set('Cache-Control', 'no-store');
  let account;
  try {
    account = await readSession(req.get('Authorization'));
  } catch (error) {
    return sendAccessError(res, error);
  }
  req.user = { userId: account.id, role: account.role };
  try {
    return await action(req, res);
  } catch (error) {
    console.error('CNIC review failed:', error.name);
    return res.status(503).json({ message: 'CNIC review is temporarily unavailable.' });
  }
};

const ownedCnic = req => ({
  userId: req.user.userId,
  type: 'cnic',
  'files.0': { $exists: true },
});

const respondWithStatus = async (req, res) => {
  const document = await IdentityDocument.findOne(ownedCnic(req))
    .sort({ createdAt: -1, _id: -1 }).select('cnicReview.status').lean();
  res.json({ status: document?.cnicReview?.status || (document ? 'ready' : 'missing') });
};
const status = reviewAction(respondWithStatus);

const submit = reviewAction(async (req, res) => {
  const document = await IdentityDocument.findOne(ownedCnic(req))
    .sort({ createdAt: -1, _id: -1 }).select('_id cnicReview.status').lean();
  if (!document) return res.status(409).json({ status: 'missing' });
  await IdentityDocument.updateOne(
    { ...ownedCnic(req), _id: document._id, 'cnicReview.status': { $exists: false } },
    { $set: { cnicReview: { status: 'pending', submittedAt: new Date() } } },
  );
  return respondWithStatus(req, res);
});

const adminOnly = action => reviewAction((req, res) => {
  if (req.user.role !== 'admin') return res.sendStatus(403);
  return action(req, res);
});

const pending = adminOnly(async (req, res) => {
  const documents = await IdentityDocument.find({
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
    evidence: document.files.map(reviewDownloadUrl),
  })) });
});

const decide = adminOnly(async (req, res) => {
  const { id } = req.params;
  const decision = req.body?.status;
  if (!mongoose.isValidObjectId(id) || !['approved', 'rejected'].includes(decision)) {
    return res.status(400).json({ message: 'A valid CNIC review decision is required.' });
  }
  const result = await IdentityDocument.updateOne(
    { _id: id, type: 'cnic', userId: { $ne: req.user.userId }, 'cnicReview.status': 'pending' },
    { $set: {
      'cnicReview.status': decision,
      'cnicReview.reviewedAt': new Date(),
      'cnicReview.reviewerId': req.user.userId,
    } },
  );
  if (!result.modifiedCount) return res.status(409).json({ message: 'Review is unavailable.' });
  return res.json({ status: decision });
});

module.exports = { status, submit, pending, decide };
