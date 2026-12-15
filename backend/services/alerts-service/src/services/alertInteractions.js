const { Types } = require('mongoose');
const { ServiceError } = require('../../../../shared/authSession');
const Interaction = require('../models/AlertInteraction');
const Announcement = require('../models/Announcement');
const { page } = require('./announcementService');
const { visibleRecord } = require('./announcementDiscovery');
const { invalid } = require('./announcementRules');

class AlertInteractionService {
  Interaction = Interaction;
  Announcement = Announcement;
  reasons = ['fake', 'inappropriate', 'spam', 'privacy', 'other'];
  duplicateKinds = ['acknowledgment', 'helpful', 'report'];
  privateKinds = ['acknowledgment', 'tip', 'sighting'];

  denied() {
    return new ServiceError(403, 'INTERACTION_NOT_ALLOWED', 'This action is unavailable for this announcement.');
  }

  text(value, required = true) {
    if (value === undefined && !required) return undefined;
    if (typeof value !== 'string' || !value.trim() || value.trim().length > 1000) {
      throw invalid('Enter text between 1 and 1000 characters.');
    }
    return value.trim();
  }

  serialize(record) {
    const { id, announcementId, kind, text, reason, rating, status, createdAt, reviewedAt } = record;
    return { id, announcementId, kind, text, reason, rating, status, createdAt, reviewedAt };
  }

  async create(actorId, kind, body = {}, announcementId, query) {
    const record = announcementId ? await visibleRecord(announcementId, query) : null;
    if (this.privateKinds.includes(kind) && (record.kind !== 'response' || record.ownerId === actorId)) throw this.denied();
    if (kind === 'report' && record.ownerId === actorId) throw this.denied();
    const fields = { actorId, kind, announcementId: record?._id };
    if (['tip', 'sighting', 'comment'].includes(kind)) fields.text = this.text(body.text);
    if (kind === 'report') {
      if (!this.reasons.includes(body.reason)) throw invalid('Choose a supported report reason.');
      Object.assign(fields, { reason: body.reason, status: 'pending', text: this.text(body.text, false) });
    }
    if (kind === 'feedback') {
      if (!Number.isInteger(body.rating) || body.rating < 1 || body.rating > 5) throw invalid('Rating must be 1 to 5.');
      Object.assign(fields, { rating: body.rating, text: this.text(body.text, false) });
    }
    if (this.duplicateKinds.includes(kind)) {
      fields.dedupeKey = JSON.stringify([actorId, String(record._id), kind]);
    }
    try {
      return { data: this.serialize(await this.Interaction.create(fields)), created: true };
    } catch (error) {
      if (!fields.dedupeKey || error.code !== 11000) throw error;
      const existing = await this.Interaction.findOne({ dedupeKey: fields.dedupeKey }).read('primary');
      if (!existing) throw error;
      return { data: this.serialize(existing), created: false };
    }
  }

  async list(filter, query) {
    const { data, nextCursor } = await page(filter, query, -1, this.Interaction);
    return { data: data.map(this.serialize), nextCursor };
  }

  async comments(id, query, actorId) {
    const { _id } = await visibleRecord(id, query, query.scope === 'mine' ? actorId : undefined);
    const [{ data, nextCursor }, helpfulCount, commentCount, helpfulByMe, acknowledgedByMe] = await Promise.all([
      this.list({ announcementId: _id, kind: 'comment' }, query),
      this.Interaction.countDocuments({ announcementId: _id, kind: 'helpful' }),
      this.Interaction.countDocuments({ announcementId: _id, kind: 'comment' }),
      this.Interaction.exists({ announcementId: _id, kind: 'helpful', actorId }),
      this.Interaction.exists({ announcementId: _id, kind: 'acknowledgment', actorId }),
    ]);
    return { data, nextCursor, helpfulCount, commentCount, helpfulByMe: Boolean(helpfulByMe), acknowledgedByMe: Boolean(acknowledgedByMe) };
  }

  async responses(id, query, account, admin = false) {
    const record = admin
      ? await this.Announcement.findById(this.objectId(id)).select('_id ownerId')
      : await visibleRecord(id, query, account.id);
    if (!record) throw new ServiceError(404, 'ANNOUNCEMENT_NOT_FOUND', 'Announcement not found.');
    return this.list({ announcementId: record._id, kind: { $in: this.privateKinds } }, query);
  }

  objectId(id) {
    if (typeof id !== 'string' || !/^[a-f0-9]{24}$/i.test(id)) throw invalid('Invalid record ID.');
    return new Types.ObjectId(id);
  }

  async reportQueue(query) {
    const status = query.status ?? 'pending';
    if (!['pending', 'upheld', 'dismissed'].includes(status)) throw invalid('Unknown report status.');
    const result = await this.list({ kind: 'report', status }, query);
    const ids = result.data.map(report => report.announcementId);
    const [counts, posts] = await Promise.all([
      this.Interaction.aggregate([
        { $match: { announcementId: { $in: ids }, kind: 'report', status: { $ne: 'dismissed' } } },
        { $group: { _id: '$announcementId', count: { $sum: 1 } } },
      ]),
      this.Announcement.find({ _id: { $in: ids } }).select('title kind category status'),
    ]);
    const countById = new Map(counts.map(item => [String(item._id), item.count]));
    const postById = new Map(posts.map(post => [post.id, {
      title: post.title, kind: post.kind, category: post.category, status: post.status,
    }]));
    return { ...result, data: result.data.map(report => {
      const announcementId = String(report.announcementId);
      const count = countById.get(announcementId) || 0;
      return {
        ...report, reportCount: count, announcement: postById.get(announcementId) || null,
        riskSignals: [
          ...(count >= 3 ? ['multiple-reporters'] : []),
          ...(report.reason === 'fake' ? ['possible-false-alert'] : []),
          ...(report.reason === 'privacy' ? ['possible-sensitive-content'] : []),
        ],
      };
    }) };
  }

  async decide(id, account, body = {}) {
    if (!['upheld', 'dismissed'].includes(body.status)) throw invalid('Choose upheld or dismissed.');
    const filter = { _id: this.objectId(id), kind: 'report', status: 'pending', actorId: { $ne: account.id } };
    const unavailable = () => new ServiceError(409, 'REPORT_UNAVAILABLE', 'This report is unavailable for review.');
    const report = await this.Interaction.findOne(filter).select('announcementId');
    if (!report || await this.Announcement.exists({ _id: report.announcementId, ownerId: account.id })) throw unavailable();
    const record = await this.Interaction.findOneAndUpdate(filter, { $set: {
      status: body.status, decisionNote: this.text(body.note), reviewedAt: new Date(), reviewedBy: account.id,
    } }, { returnDocument: 'after' });
    if (!record) throw unavailable();
    return this.serialize(record);
  }

  async systemActivity(query) {
    if (query.source === 'announcements') {
      const { data, nextCursor } = await page({}, query, -1);
      return { nextCursor, data: data.map(record => ({
        id: record.id, kind: 'announcement', status: record.status, createdAt: record.createdAt,
        audit: record.audit,
        ...(record.reviewedAt && { review: { by: record.reviewedBy, at: record.reviewedAt } }),
      })) };
    }
    if (query.source !== undefined && query.source !== 'interactions') throw invalid('Unknown activity source.');
    const { data, nextCursor } = await page({}, query, -1, this.Interaction);
    return { nextCursor, data: data.map(record => ({
      id: record.id, announcementId: record.announcementId, kind: record.kind, createdAt: record.createdAt,
      actorId: record.actorId,
      ...(record.reviewedAt && { decision: {
        by: record.reviewedBy, at: record.reviewedAt, status: record.status, note: record.decisionNote,
      } }),
    })) };
  }
}

const instance = new AlertInteractionService();

module.exports = {
  create: instance.create.bind(instance),
  list: instance.list.bind(instance),
  comments: instance.comments.bind(instance),
  responses: instance.responses.bind(instance),
  reportQueue: instance.reportQueue.bind(instance),
  decide: instance.decide.bind(instance),
  systemActivity: instance.systemActivity.bind(instance),
};
