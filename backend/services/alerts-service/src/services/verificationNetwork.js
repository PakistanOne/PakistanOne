const Network = require('../models/VerificationNetwork');
const Announcement = require('../models/Announcement');
const { ServiceError } = require('../../../../shared/authSession');
const { page } = require('./announcementService');
const { validId } = require('./safetyNetwork');

class VerificationNetworkService {
  Network = Network;
  Announcement = Announcement;
  maxMembers = 10;
  choices = ['confirmed', 'unsure', 'rejected'];
  published = { status: 'published', publishedAt: { $type: 'date' } };

  invalid(message) {
    return new ServiceError(400, 'INVALID_VERIFICATION_REQUEST', message);
  }

  unavailable() {
    return new ServiceError(404, 'REVIEW_UNAVAILABLE', 'This alert is unavailable for review.');
  }

  publicVotes(votes) {
    const counts = { confirmed: 0, unsure: 0, rejected: 0 };
    for (const vote of votes instanceof Map ? votes.values() : Object.values(votes || {})) {
      if (this.choices.includes(vote)) counts[vote]++;
    }
    return counts;
  }

  myVote(record, accountId) {
    const votes = record.verificationVotes;
    return (votes instanceof Map ? votes.get(accountId) : votes?.[accountId]) ?? null;
  }

  async get(ownerId) {
    const row = await this.Network.findById(ownerId);
    return {
      accountId: ownerId,
      members: (row?.members || []).map(({ accountId, name }) => ({ accountId, name })),
    };
  }

  async add(ownerId, body) {
    const accountId = typeof body.accountId === 'string' ? body.accountId.trim().toLowerCase() : null;
    const name = typeof body.name === 'string' ? body.name.trim() : '';
    if (!validId(accountId) || accountId === ownerId || !name || name.length > 80) {
      throw this.invalid('Enter a contact name and their PakistanOne account ID. Use a different account from your own.');
    }
    try {
      await this.Network.updateOne({ _id: ownerId }, { $setOnInsert: { members: [] } }, { upsert: true });
    } catch (error) {
      if (error.code !== 11000) throw error;
    }
    const result = await this.Network.updateOne({
      _id: ownerId,
      'members.accountId': { $ne: accountId },
      [`members.${this.maxMembers - 1}`]: { $exists: false },
    }, { $push: { members: { accountId, name } } });
    const current = await this.get(ownerId);
    if (!result.matchedCount && !current.members.some(member => member.accountId === accountId)) {
      throw new ServiceError(409, 'VERIFICATION_NETWORK_FULL', 'You can add up to ten verification contacts.');
    }
    return current;
  }

  async remove(ownerId, accountId) {
    if (!validId(accountId)) throw this.invalid('Enter a valid account ID.');
    await this.Network.updateOne({ _id: ownerId }, { $pull: { members: { accountId } } });
    return this.get(ownerId);
  }

  async reviewable(id, accountId) {
    if (!validId(id)) throw this.invalid('Enter a valid announcement ID.');
    const record = await this.Announcement.findOne({ _id: id, ...this.published }).lean();
    if (!record || !await this.canReview(record.ownerId, accountId)) {
      throw this.unavailable();
    }
    return record;
  }

  async canReview(ownerId, accountId) {
    return validId(accountId) && ownerId !== accountId &&
      Boolean(await this.Network.exists({ _id: ownerId, 'members.accountId': accountId }));
  }

  async inbox(accountId, query) {
    if (!validId(accountId)) return { data: [], nextCursor: null };
    const authors = await this.Network.find({
      _id: { $ne: accountId }, 'members.accountId': accountId,
    }).distinct('_id');
    const filter = { ...this.published, ownerId: { $in: authors } };
    if (query.pending === 'true') filter[`verificationVotes.${accountId}`] = { $exists: false };
    const result = await page(filter, query, -1);
    return {
      nextCursor: result.nextCursor,
      data: result.data.map(record => ({
        id: record.id, title: record.title, description: record.description,
        category: record.category, publishedAt: record.publishedAt, myVote: this.myVote(record, accountId),
      })),
    };
  }

  async vote(id, accountId, value) {
    if (!validId(accountId) || !this.choices.includes(value)) {
      throw this.invalid('Choose Confirm, Unsure, or Reject.');
    }
    const record = await this.reviewable(id, accountId);
    const updated = await this.Announcement.findOneAndUpdate({
      _id: record._id, ownerId: record.ownerId, ...this.published,
    }, { $set: { [`verificationVotes.${accountId}`]: value } }, { returnDocument: 'after' });
    if (!updated) throw this.unavailable();
    return { myVote: this.myVote(updated, accountId), verification: this.publicVotes(updated.verificationVotes) };
  }
}

const instance = new VerificationNetworkService();

module.exports = {
  get: instance.get.bind(instance),
  add: instance.add.bind(instance),
  remove: instance.remove.bind(instance),
  reviewable: instance.reviewable.bind(instance),
  canReview: instance.canReview.bind(instance),
  inbox: instance.inbox.bind(instance),
  vote: instance.vote.bind(instance),
  publicVotes: instance.publicVotes.bind(instance),
  myVote: instance.myVote.bind(instance),
};
