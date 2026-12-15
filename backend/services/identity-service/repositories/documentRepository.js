const IdentityDocument = require('../models/IdentityDocument');
const DocumentConsent = require('../models/DocumentConsent');
const IdentityNotification = require('../models/IdentityNotification');

class DocumentRepository {
  IdentityDocument = IdentityDocument;
  DocumentConsent = DocumentConsent;
  IdentityNotification = IdentityNotification;

  create(data) {
    return this.IdentityDocument.create(data);
  }

  findEquivalent(userId, type, dedupeKey, extractedData = {}) {
    const alternatives = [{ dedupeKey }];
    if (type === 'cnic' && extractedData.cnic) alternatives.push({ 'extractedData.cnic': extractedData.cnic });
    if (extractedData.documentNumber) alternatives.push({ 'extractedData.documentNumber': extractedData.documentNumber });
    return this.IdentityDocument.findOne({ userId, type, $or: alternatives }).sort({ createdAt: -1 });
  }

  findByUserId(userId) {
    return this.IdentityDocument.find({ userId }).sort({ createdAt: -1 });
  }

  findOwnedById(id, userId) {
    return this.IdentityDocument.findOne({ _id: id, userId });
  }

  findOwnedIds(ids, userId) {
    return this.IdentityDocument.find({ _id: { $in: ids }, userId });
  }

  updateOwned(id, userId, update) {
    return this.IdentityDocument.findOneAndUpdate(
    { _id: id, userId }, update, { returnDocument: 'after', runValidators: true }
  );
  }

  removeOwned(id, userId) {
    return this.IdentityDocument.findOneAndDelete({ _id: id, userId });
  }

  findExpiring(from, to) {
    return this.IdentityDocument.find({
    type: { $ne: 'cnic' }, retentionExpiresAt: { $gte: from, $lte: to },
  });
  }

  findExpired(now) {
    return this.IdentityDocument.find({
    type: { $ne: 'cnic' },
    retentionExpiresAt: { $lte: now },
    $or: [{ inUseUntil: null }, { inUseUntil: { $lte: now } }],
  });
  }

  createConsent(data) {
    return this.DocumentConsent.create(data);
  }

  findConsent(id, userId) {
    return this.DocumentConsent.findOne({ _id: id, userId });
  }

  markConsentUsed(id) {
    return this.DocumentConsent.findByIdAndUpdate(id, { $set: { usedAt: new Date() } });
  }

  createNotificationOnce(data) {
    return this.IdentityNotification.updateOne(
    { dedupeKey: data.dedupeKey }, { $setOnInsert: data }, { upsert: true }
  );
  }

  listNotifications(userId) {
    return this.IdentityNotification.find({ userId }).sort({ createdAt: -1 }).limit(50);
  }

  markNotificationRead(id, userId) {
    return this.IdentityNotification.findOneAndUpdate(
    { _id: id, userId }, { $set: { readAt: new Date() } }, { returnDocument: 'after' }
  );
  }
}

const instance = new DocumentRepository();

module.exports = {
  create: instance.create.bind(instance),
  findEquivalent: instance.findEquivalent.bind(instance),
  findByUserId: instance.findByUserId.bind(instance),
  findOwnedById: instance.findOwnedById.bind(instance),
  findOwnedIds: instance.findOwnedIds.bind(instance),
  updateOwned: instance.updateOwned.bind(instance),
  removeOwned: instance.removeOwned.bind(instance),
  findExpiring: instance.findExpiring.bind(instance),
  findExpired: instance.findExpired.bind(instance),
  createConsent: instance.createConsent.bind(instance),
  findConsent: instance.findConsent.bind(instance),
  markConsentUsed: instance.markConsentUsed.bind(instance),
  createNotificationOnce: instance.createNotificationOnce.bind(instance),
  listNotifications: instance.listNotifications.bind(instance),
  markNotificationRead: instance.markNotificationRead.bind(instance),
};
