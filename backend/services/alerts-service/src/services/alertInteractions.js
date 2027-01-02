const { Types } = require('mongoose');
const { ServiceError } = require('../../../../shared/authSession');
const Interaction = require('../models/AlertInteraction');
const Announcement = require('../models/Announcement');
const { page } = require('./announcementService');
const { visibleRecord } = require('./announcementDiscovery');
const { invalid } = require('./announcementRules');

const reasons = ['fake', 'inappropriate', 'spam', 'privacy', 'other'];
const duplicateKinds = ['acknowledgment', 'helpful', 'report'];
const privateKinds = ['acknowledgment', 'tip', 'sighting'];
const denied = () => new ServiceError(403, 'INTERACTION_NOT_ALLOWED', 'This action is unavailable for this announcement.');
const visibleInteraction = { adminRemovedAt: { $exists: false } };

function text(value, required = true) {
  if (value === undefined && !required) return undefined;
  if (typeof value !== 'string' || !value.trim() || value.trim().length > 1000) {
    throw invalid('Enter text between 1 and 1000 characters.');
  }
  return value.trim();
}

function serialize(record) {
  const { id, announcementId, kind, text, reason, rating, status, createdAt, reviewedAt,
    ownerReply, repliedAt } = record;
  return { id, announcementId, kind, text, reason, rating, status, createdAt, reviewedAt,
    ...(ownerReply && { ownerReply, repliedAt }) };
}

async function create(actorId, kind, body = {}, announcementId, query) {
  const record = announcementId ? await visibleRecord(announcementId, query) : null;
  if (privateKinds.includes(kind) && (record.kind !== 'response' || record.ownerId === actorId)) throw denied();
  if (kind === 'report' && record.ownerId === actorId) throw denied();
  const fields = { actorId, kind, announcementId: record?._id };
  if (['tip', 'sighting', 'comment'].includes(kind)) fields.text = text(body.text);
  if (kind === 'report') {
    if (!reasons.includes(body.reason)) throw invalid('Choose a supported report reason.');
    Object.assign(fields, { reason: body.reason, status: 'pending', text: text(body.text, false) });
  }
  if (kind === 'feedback') {
    if (!Number.isInteger(body.rating) || body.rating < 1 || body.rating > 5) throw invalid('Rating must be 1 to 5.');
    Object.assign(fields, { rating: body.rating, text: text(body.text, false) });
  }
  if (duplicateKinds.includes(kind)) {
    fields.dedupeKey = JSON.stringify([actorId, String(record._id), kind]);
  }
  try {
    return { data: serialize(await Interaction.create(fields)), created: true };
  } catch (error) {
    if (!fields.dedupeKey || error.code !== 11000) throw error;
    const existing = await Interaction.findOne({ dedupeKey: fields.dedupeKey }).read('primary');
    if (!existing) throw error;
    if (existing.adminRemovedAt) throw denied();
    return { data: serialize(existing), created: false };
  }
}

async function list(filter, query) {
  const { data, nextCursor } = await page(filter, query, -1, Interaction);
  return { data: data.map(serialize), nextCursor };
}

async function citizenHistory(filter, query) {
  const limit = Number(query.limit ?? 20);
  if (!Number.isInteger(limit) || limit < 1 || limit > 50) throw invalid('Limit must be between 1 and 50.');
  if (query.cursor !== undefined) filter = { ...filter, _id: { $lt: objectId(query.cursor) } };
  const rows = await Interaction.aggregate([
    { $match: { ...filter, ...visibleInteraction } },
    { $sort: { _id: -1 } },
    { $lookup: {
      from: Announcement.collection.name,
      localField: 'announcementId',
      foreignField: '_id',
      pipeline: [{ $match: { $or: [
        { adminRemovedAt: { $exists: true } }, { ownerRemovedAt: { $exists: true } },
      ] } }, { $project: { _id: 1 } }],
      as: 'removedTarget',
    } },
    { $match: { 'removedTarget.0': { $exists: false } } },
    { $limit: limit + 1 },
  ]);
  const data = rows.slice(0, limit).map(row => serialize({ ...row, id: String(row._id) }));
  return { data, nextCursor: rows.length > limit ? data.at(-1).id : null };
}

async function comments(id, query, actorId) {
  const { _id } = await visibleRecord(id, query, query.scope === 'mine' ? actorId : undefined);
  const visibleComments = { adminRemovedAt: { $exists: false }, ownerRemovedAt: { $exists: false } };
  const [{ data, nextCursor }, helpfulCount, commentCount, helpfulByMe, acknowledgedByMe] = await Promise.all([
    list({ announcementId: _id, kind: 'comment', ...visibleComments }, query),
    Interaction.countDocuments({ announcementId: _id, kind: 'helpful' }),
    Interaction.countDocuments({ announcementId: _id, kind: 'comment', ...visibleComments }),
    Interaction.exists({ announcementId: _id, kind: 'helpful', actorId }),
    Interaction.exists({ announcementId: _id, kind: 'acknowledgment', actorId }),
  ]);
  return { data, nextCursor, helpfulCount, commentCount, helpfulByMe: Boolean(helpfulByMe), acknowledgedByMe: Boolean(acknowledgedByMe) };
}

async function replyToComment(announcementId, commentId, ownerId, body = {}) {
  const announcement = await Announcement.findOne({ _id: objectId(announcementId), ownerId }).select('_id');
  if (!announcement) throw new ServiceError(404, 'ANNOUNCEMENT_NOT_FOUND', 'Announcement not found.');
  const repliedAt = new Date();
  const record = await Interaction.findOneAndUpdate(
    { _id: objectId(commentId), announcementId: announcement._id, kind: 'comment', ...visibleInteraction,
      ownerRemovedAt: { $exists: false } },
    { $set: { ownerReply: text(body.text), repliedBy: ownerId, repliedAt } },
    { returnDocument: 'after' },
  );
  if (!record) throw new ServiceError(404, 'COMMENT_NOT_FOUND', 'Comment not found.');
  return { data: serialize(record) };
}

async function deleteComment(announcementId, commentId, ownerId) {
  const announcement = await Announcement.findOne({ _id: objectId(announcementId), ownerId }).select('_id');
  if (!announcement) throw new ServiceError(404, 'ANNOUNCEMENT_NOT_FOUND', 'Announcement not found.');
  const record = await Interaction.findOneAndUpdate(
    { _id: objectId(commentId), announcementId: announcement._id, kind: 'comment', ...visibleInteraction,
      ownerRemovedAt: { $exists: false } },
    { $set: { ownerRemovedBy: ownerId, ownerRemovedAt: new Date() } },
    { returnDocument: 'after' },
  );
  if (!record) throw new ServiceError(404, 'COMMENT_NOT_FOUND', 'Comment not found.');
  return { data: { deleted: true } };
}

async function responses(id, query, account, admin = false) {
  const record = admin
    ? await Announcement.findById(objectId(id)).select('_id ownerId')
    : await visibleRecord(id, query, account.id);
  if (!record) throw new ServiceError(404, 'ANNOUNCEMENT_NOT_FOUND', 'Announcement not found.');
  return list({ announcementId: record._id, kind: { $in: privateKinds } }, query);
}

function objectId(id) {
  if (typeof id !== 'string' || !/^[a-f0-9]{24}$/i.test(id)) throw invalid('Invalid record ID.');
  return new Types.ObjectId(id);
}

async function reportQueue(query) {
  const status = query.status ?? 'pending';
  if (!['all', 'pending', 'upheld', 'dismissed'].includes(status)) throw invalid('Unknown report status.');
  const result = await list({
    kind: 'report', ...visibleInteraction, ...(status !== 'all' && { status }),
  }, query);
  const ids = result.data.map(report => report.announcementId);
  const [counts, posts] = await Promise.all([
    Interaction.aggregate([
      { $match: { announcementId: { $in: ids }, kind: 'report', status: { $ne: 'dismissed' }, ...visibleInteraction } },
      { $group: { _id: '$announcementId', count: { $sum: 1 } } },
    ]),
    Announcement.find({ _id: { $in: ids } }).select('title kind category status'),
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

async function decide(id, account, body = {}) {
  if (!['upheld', 'dismissed'].includes(body.status)) throw invalid('Choose upheld or dismissed.');
  const filter = { _id: objectId(id), kind: 'report', status: 'pending', actorId: { $ne: account.id }, ...visibleInteraction };
  const unavailable = () => new ServiceError(409, 'REPORT_UNAVAILABLE', 'This report is unavailable for review.');
  const report = await Interaction.findOne(filter).select('announcementId');
  if (!report || await Announcement.exists({ _id: report.announcementId, ownerId: account.id })) throw unavailable();
  const record = await Interaction.findOneAndUpdate(filter, { $set: {
    status: body.status, decisionNote: text(body.note), reviewedAt: new Date(), reviewedBy: account.id,
  } }, { returnDocument: 'after' });
  if (!record) throw unavailable();
  return serialize(record);
}

async function removeReport(id, adminId) {
  const record = await Interaction.findOneAndUpdate({
    _id: objectId(id), kind: 'report', ...visibleInteraction,
  }, { $set: { adminRemovedAt: new Date(), adminRemovedBy: adminId } }, {
    returnDocument: 'after', projection: { _id: 1 },
  });
  if (!record) throw new ServiceError(404, 'REPORT_UNAVAILABLE', 'This report is unavailable.');
  return { id: record.id };
}

async function systemActivity(query) {
  if (query.source === 'announcements') {
    const { data, nextCursor } = await page({}, query, -1);
    return { nextCursor, data: data.map(record => ({
      id: record.id, kind: 'announcement', status: record.status, createdAt: record.createdAt,
      audit: record.audit,
      ...(record.reviewedAt && { review: { by: record.reviewedBy, at: record.reviewedAt } }),
    })) };
  }
  if (query.source !== undefined && query.source !== 'interactions') throw invalid('Unknown activity source.');
  const { data, nextCursor } = await page({}, query, -1, Interaction);
  return { nextCursor, data: data.map(record => ({
    id: record.id, announcementId: record.announcementId, kind: record.kind, createdAt: record.createdAt,
    actorId: record.actorId,
    ...(record.adminRemovedAt && { removal: { by: record.adminRemovedBy, at: record.adminRemovedAt } }),
    ...(record.reviewedAt && { decision: {
      by: record.reviewedBy, at: record.reviewedAt, status: record.status, note: record.decisionNote,
    } }),
  })) };
}

module.exports = { create, list, citizenHistory, comments, replyToComment, deleteComment, responses, reportQueue, decide, removeReport, systemActivity };
