const { createHash } = require('node:crypto');
const { Types } = require('mongoose');
const { ServiceError } = require('../../../../shared/authSession');
const Announcement = require('../models/Announcement');
const { invalid, normalizeAnnouncement, statuses } = require('./announcementRules');
const media = require('./announcementMedia');

class AnnouncementService {
  Announcement = Announcement;
  media = media;

  conflict(message) {
    return new ServiceError(409, 'ANNOUNCEMENT_CONFLICT', message);
  }

  notFound() {
    return new ServiceError(404, 'ANNOUNCEMENT_NOT_FOUND', 'Announcement not found.');
  }

  async submit(ownerId, submissionKey, input, files) {
    if (typeof submissionKey !== 'string' || !/^[A-Za-z0-9_.:-]{8,128}$/.test(submissionKey)) {
      throw invalid('Send a valid Idempotency-Key header.');
    }
    const fields = normalizeAnnouncement(input);
    const formats = this.media.validateFiles(files);
    const hash = createHash('sha256').update(JSON.stringify(fields));
    files.forEach((file, index) => {
      hash.update(JSON.stringify(formats[index]));
      hash.update(createHash('sha256').update(file.buffer).digest());
    });
    const fingerprint = hash.digest('hex');
    const key = { ownerId, submissionKey };
    const replay = async existing => {
      if (existing.fingerprint !== fingerprint) throw this.conflict('This submission key is already used for different content.');
      const record = existing.status === 'pending'
        ? await this.transition(existing.id, ownerId, 'published') : existing;
      return { record, created: false };
    };
    const existing = await this.Announcement.findOne(key);
    if (existing) return replay(existing);

    const _id = new Types.ObjectId();
    const attempted = [];
    let attachments;
    try {
      attachments = [];
      for (const [index, format] of formats.entries()) {
        const target = { ...format, publicId: `pakistanone/alerts/${_id}/${index}` };
        attempted.push(target);
        attachments.push(await this.media.upload(files[index], target));
      }
    } catch (error) {
      await this.media.cleanup(attempted);
      throw error;
    }

    try {
      const publishedAt = new Date();
      const record = await this.Announcement.create({
        _id, ...key, fingerprint, ...fields, attachments, status: 'published', publishedAt, pushAfter: publishedAt,
        audit: [{ status: 'published', actorId: ownerId, at: publishedAt }],
      });
      return { record, created: true };
    } catch (error) {
      // A lost write response can still leave a committed announcement.
      let winner;
      try {
        winner = await this.Announcement.findOne(key).read('primary');
      } catch (lookupError) {
        // Preserve evidence until the write outcome can be reconciled.
        console.error('Announcement write outcome unknown; reconcile evidence for:', String(_id));
        throw lookupError;
      }
      if (winner && winner.id === String(_id)) return { record: winner, created: true };
      await this.media.cleanup(attempted);
      if (winner) return replay(winner);
      throw error;
    }
  }

  objectId(value) {
    if (typeof value !== 'string' || !/^[a-f0-9]{24}$/i.test(value)) throw invalid('Invalid announcement ID or cursor.');
    return new Types.ObjectId(value);
  }

  async page(filter, query, direction, Model = this.Announcement) {
    const limit = Number(query.limit ?? 20);
    if (!Number.isInteger(limit) || limit < 1 || limit > 50) throw invalid('Limit must be between 1 and 50.');
    if (query.cursor !== undefined) {
      filter._id = { [direction === 1 ? '$gt' : '$lt']: this.objectId(query.cursor) };
    }
    const records = await Model.find(filter).sort({ _id: direction }).limit(limit + 1);
    const hasMore = records.length > limit;
    const data = records.slice(0, limit);
    return { data, nextCursor: hasMore ? data.at(-1).id : null };
  }

  ownerHistory(ownerId, query) {
    const filter = { ownerId };
    if (query.status !== undefined) {
      if (!statuses.includes(query.status)) throw invalid('Unknown announcement status.');
      filter.status = query.status;
    }
    return this.page(filter, query, -1);
  }

  async evidence(id, ownerId) {
    const filter = { _id: this.objectId(id) };
    if (ownerId !== undefined) filter.ownerId = ownerId;
    const record = await this.Announcement.findOne(filter);
    if (!record) throw this.notFound();
    return record.attachments.map(file => ({ type: file.resourceType, url: this.media.evidenceUrl(file) }));
  }

  async transition(id, ownerId, target) {
    const allowedFrom = { published: ['pending'], resolved: ['published'], archived: ['pending', 'published', 'resolved', 'rejected'] };
    if (!Object.hasOwn(allowedFrom, target)) throw invalid('Choose published, resolved or archived.');
    const filter = { _id: this.objectId(id), ownerId };
    const now = new Date();
    const updated = await this.Announcement.findOneAndUpdate(
      { ...filter, status: { $in: allowedFrom[target] } },
      {
        $set: { status: target, ...(target === 'published' && { publishedAt: now, pushAfter: now }) },
        $push: { audit: { status: target, actorId: ownerId, at: now } },
      },
      { returnDocument: 'after' },
    );
    if (updated) return updated;
    const existing = await this.Announcement.findOne(filter);
    if (!existing) throw this.notFound();
    if (existing.status === target) return existing;
    throw this.conflict('This status change is unavailable.');
  }

  async review(id, reviewerId, target, reason) {
    if (!['published', 'rejected'].includes(target)) throw invalid('Choose published or rejected.');
    if (target === 'rejected' && (typeof reason !== 'string' || !reason.trim() || reason.trim().length > 500)) {
      throw invalid('Provide a rejection reason up to 500 characters.');
    }
    const now = new Date();
    const updated = await this.Announcement.findOneAndUpdate(
      { _id: this.objectId(id), ownerId: { $ne: reviewerId }, status: 'pending' },
      { $set: {
        status: target, reviewedAt: now, reviewedBy: reviewerId,
        ...(target === 'published' ? { publishedAt: now, pushAfter: now } : { rejectionReason: reason.trim() }),
      }, $push: { audit: { status: target, actorId: reviewerId, at: now } } },
      { returnDocument: 'after' },
    );
    if (!updated) throw this.conflict('This announcement is unavailable for review.');
    return updated;
  }
}

const instance = new AnnouncementService();

module.exports = {
  submit: instance.submit.bind(instance),
  ownerHistory: instance.ownerHistory.bind(instance),
  page: instance.page.bind(instance),
  evidence: instance.evidence.bind(instance),
  transition: instance.transition.bind(instance),
  review: instance.review.bind(instance),
};
