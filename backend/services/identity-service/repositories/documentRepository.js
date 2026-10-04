const IdentityDocument = require('../models/IdentityDocument');
const DocumentConsent = require('../models/DocumentConsent');
const IdentityNotification = require('../models/IdentityNotification');

const create = data => IdentityDocument.create(data);
const findEquivalent = (userId, type, dedupeKey, extractedData = {}) => {
  const alternatives = [{ dedupeKey }];
  if (type === 'cnic' && extractedData.cnic) alternatives.push({ 'extractedData.cnic': extractedData.cnic });
  if (extractedData.documentNumber) alternatives.push({ 'extractedData.documentNumber': extractedData.documentNumber });
  return IdentityDocument.findOne({ userId, type, $or: alternatives }).sort({ createdAt: -1 });
};
const findByUserId = userId => IdentityDocument.find({ userId }).sort({ createdAt: -1 });
const findOwnedById = (id, userId) => IdentityDocument.findOne({ _id: id, userId });
const findOwnedIds = (ids, userId) => IdentityDocument.find({ _id: { $in: ids }, userId });
const updateOwned = (id, userId, update) => IdentityDocument.findOneAndUpdate(
  { _id: id, userId }, update, { returnDocument: 'after', runValidators: true }
);
const removeOwned = (id, userId) => IdentityDocument.findOneAndDelete({ _id: id, userId });
const findExpiring = (from, to) => IdentityDocument.find({
  type: { $ne: 'cnic' }, retentionExpiresAt: { $gte: from, $lte: to },
});
const findExpired = now => IdentityDocument.find({
  type: { $ne: 'cnic' },
  retentionExpiresAt: { $lte: now },
  $or: [{ inUseUntil: null }, { inUseUntil: { $lte: now } }],
});

const createConsent = data => DocumentConsent.create(data);
const findConsent = (id, userId) => DocumentConsent.findOne({ _id: id, userId });
const markConsentUsed = id => DocumentConsent.findByIdAndUpdate(id, { $set: { usedAt: new Date() } });

const createNotificationOnce = data => IdentityNotification.updateOne(
  { dedupeKey: data.dedupeKey }, { $setOnInsert: data }, { upsert: true }
);
const listNotifications = userId => IdentityNotification.find({ userId }).sort({ createdAt: -1 }).limit(50);
const markNotificationRead = (id, userId) => IdentityNotification.findOneAndUpdate(
  { _id: id, userId }, { $set: { readAt: new Date() } }, { returnDocument: 'after' }
);

module.exports = {
  create, findEquivalent, findByUserId, findOwnedById, findOwnedIds, updateOwned, removeOwned,
  findExpiring, findExpired, createConsent, findConsent, markConsentUsed,
  createNotificationOnce, listNotifications, markNotificationRead,
};
