const Network = require('../models/VerificationNetwork');
const Announcement = require('../models/Announcement');
const { ServiceError } = require('../../../../shared/authSession');
const { page } = require('./announcementService');
const { validId } = require('./safetyNetwork');

const maxMembers = 10;
const choices = ['confirmed', 'unsure', 'rejected'];
const published = { status: 'published', publishedAt: { $type: 'date' } };
const invalid = message => new ServiceError(400, 'INVALID_VERIFICATION_REQUEST', message);
const unavailable = () => new ServiceError(404, 'REVIEW_UNAVAILABLE', 'This alert is unavailable for review.');

function publicVotes(votes) {
  const counts = { confirmed: 0, unsure: 0, rejected: 0 };
  for (const vote of votes instanceof Map ? votes.values() : Object.values(votes || {})) {
    if (choices.includes(vote)) counts[vote]++;
  }
  return counts;
}

function myVote(record, accountId) {
  const votes = record.verificationVotes;
  return (votes instanceof Map ? votes.get(accountId) : votes?.[accountId]) ?? null;
}

async function get(ownerId) {
  const row = await Network.findById(ownerId);
  return {
    accountId: ownerId,
    members: (row?.members || []).map(({ accountId, name }) => ({ accountId, name })),
  };
}

async function add(ownerId, body) {
  const accountId = typeof body.accountId === 'string' ? body.accountId.trim().toLowerCase() : null;
  const name = typeof body.name === 'string' ? body.name.trim() : '';
  if (!validId(accountId) || accountId === ownerId || !name || name.length > 80) {
    throw invalid('Enter a contact name and their PakistanOne account ID. Use a different account from your own.');
  }
  try {
    await Network.updateOne({ _id: ownerId }, { $setOnInsert: { members: [] } }, { upsert: true });
  } catch (error) {
    if (error.code !== 11000) throw error;
  }
  const result = await Network.updateOne({
    _id: ownerId,
    'members.accountId': { $ne: accountId },
    [`members.${maxMembers - 1}`]: { $exists: false },
  }, { $push: { members: { accountId, name } } });
  const current = await get(ownerId);
  if (!result.matchedCount && !current.members.some(member => member.accountId === accountId)) {
    throw new ServiceError(409, 'VERIFICATION_NETWORK_FULL', 'You can add up to ten verification contacts.');
  }
  return current;
}

async function remove(ownerId, accountId) {
  if (!validId(accountId)) throw invalid('Enter a valid account ID.');
  await Network.updateOne({ _id: ownerId }, { $pull: { members: { accountId } } });
  return get(ownerId);
}

async function rename(ownerId, accountId, input) {
  const name = typeof input === 'string' ? input.trim() : '';
  if (!validId(accountId) || !name || name.length > 80) throw invalid('Enter a valid contact name.');
  const result = await Network.updateOne(
    { _id: ownerId, 'members.accountId': accountId },
    { $set: { 'members.$.name': name } },
  );
  if (!result.matchedCount) throw unavailable();
  return get(ownerId);
}

async function reviewable(id, accountId) {
  if (!validId(id)) throw invalid('Enter a valid announcement ID.');
  const record = await Announcement.findOne({ _id: id, ...published }).lean();
  if (!record || !await canReview(record.ownerId, accountId)) {
    throw unavailable();
  }
  return record;
}

async function canReview(ownerId, accountId) {
  return validId(accountId) && ownerId !== accountId &&
    Boolean(await Network.exists({ _id: ownerId, 'members.accountId': accountId }));
}

async function inbox(accountId, query) {
  if (!validId(accountId)) return { data: [], nextCursor: null };
  const authors = await Network.find({
    _id: { $ne: accountId }, 'members.accountId': accountId,
  }).distinct('_id');
  const filter = { ...published, ownerId: { $in: authors } };
  if (query.pending === 'true') filter[`verificationVotes.${accountId}`] = { $exists: false };
  const result = await page(filter, query, -1);
  return {
    nextCursor: result.nextCursor,
    data: result.data.map(record => ({
      id: record.id, title: record.title, description: record.description,
      category: record.category, publishedAt: record.publishedAt, myVote: myVote(record, accountId),
    })),
  };
}

async function vote(id, accountId, value) {
  if (!validId(accountId) || !choices.includes(value)) {
    throw invalid('Choose Confirm, Unsure, or Reject.');
  }
  const record = await reviewable(id, accountId);
  const updated = await Announcement.findOneAndUpdate({
    _id: record._id, ownerId: record.ownerId, ...published,
  }, { $set: { [`verificationVotes.${accountId}`]: value } }, { returnDocument: 'after' });
  if (!updated) throw unavailable();
  return { myVote: myVote(updated, accountId), verification: publicVotes(updated.verificationVotes) };
}

module.exports = { get, add, remove, rename, reviewable, canReview, inbox, vote, publicVotes, myVote };
