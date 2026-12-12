const SosSession = require('../models/SosSession');
const SafetyNetwork = require('../models/SafetyNetwork');
const { page } = require('./announcementService');
const { invalid, conflict, notFound, validId } = require('./safetyNetwork');

const sessionLifetimeMs = 2 * 60 * 60 * 1000;
const states = ['active', 'completed', 'cancelled', 'expired'];

function summary(session, owner = false, includeLocation = false) {
  const expired = session.status === 'active' && session.expiresAt <= new Date();
  const status = expired ? 'expired' : session.status;
  return {
    id: session.id,
    status,
    startedAt: session.createdAt,
    expiresAt: session.expiresAt,
    endedAt: expired ? session.expiresAt : session.endedAt,
    sharingLocation: status === 'active' && session.shareLocation,
    ...(owner && { locationSequence: session.locationSequence ?? 0 }),
    ...(!owner && { senderAccountId: session.ownerId }),
    ...(owner && { recipients: session.recipients.map(contact => ({
      id: String(contact.contactId), name: contact.name, phone: contact.phone,
      channels: contact.accountId ? ['in-app-inbox', 'manual-call', 'manual-sms'] : ['manual-call', 'manual-sms'],
      deliveryStatus: contact.accountId ? 'in-app-eligible-at-start' : 'manual-only',
    })) }),
    ...(includeLocation && status === 'active' && session.shareLocation && session.location && {
      location: session.location,
    }),
  };
}

async function start(ownerId, key, body) {
  if (typeof key !== 'string' || !/^[A-Za-z0-9_.:-]{8,128}$/.test(key)) throw invalid('Send a valid Idempotency-Key header.');
  const { shareLocation = false } = body;
  if (typeof shareLocation !== 'boolean') throw invalid('shareLocation must be a boolean.');
  const replay = session => {
    if (session.shareLocation !== shareLocation) throw conflict('This key was used with different SOS settings.');
    return { created: false, data: summary(session, true) };
  };
  const existing = await SosSession.findOne({ ownerId, key });
  if (existing) return replay(existing);
  const network = await SafetyNetwork.findOne({ ownerId });
  if (!network || network.contacts.length < 2) throw conflict('Configure two to five trusted contacts first.');
  const now = new Date();
  await SosSession.updateOne({ ownerId, status: 'active', expiresAt: { $lte: now } },
    [{ $set: { status: 'expired', endedAt: '$expiresAt' } }, { $unset: 'location' }],
    { updatePipeline: true });
  try {
    const session = await SosSession.create({
      ownerId, key, shareLocation, expiresAt: new Date(now.getTime() + sessionLifetimeMs),
      recipients: network.contacts.map(contact => ({
        contactId: contact._id, name: contact.name, phone: contact.phone,
        ...(contact.acceptedAt && { accountId: contact.accountId, acceptedAt: contact.acceptedAt }),
      })),
    });
    return { created: true, data: summary(session, true) };
  } catch (error) {
    if (error.code !== 11000) throw error;
    const winner = await SosSession.findOne({ ownerId, key }).read('primary');
    if (winner) return replay(winner);
    throw conflict('An SOS session is already active.');
  }
}

function sessionId(id) {
  if (!validId(id)) throw invalid('Invalid SOS session ID.');
  return id;
}

async function recipientFilter(accountId) {
  const networks = await SafetyNetwork.find({
    contacts: { $elemMatch: { accountId, acceptedAt: { $type: 'date' } } },
  }).select('ownerId contacts');
  return networks.flatMap(network => network.contacts
    .filter(contact => contact.accountId === accountId && contact.acceptedAt)
    .map(contact => ({
      ownerId: network.ownerId,
      recipients: { $elemMatch: { accountId, contactId: contact._id, acceptedAt: contact.acceptedAt } },
    })));
}

const active = () => ({ status: 'active', expiresAt: { $gt: new Date() } });

async function detail(accountId, id) {
  const _id = sessionId(id);
  const own = await SosSession.findOne({ _id, ownerId: accountId });
  if (own) return summary(own, true, true);
  const filters = await recipientFilter(accountId);
  if (!filters.length) throw notFound();
  const shared = await SosSession.findOne({ _id, ...active(), $or: filters });
  if (!shared) throw notFound();
  return summary(shared, false, true);
}

async function inbox(accountId, query) {
  const filters = await recipientFilter(accountId);
  const result = await page({ ...active(), $or: filters.length ? filters : [{ _id: null }] }, query, -1, SosSession);
  return { ...result, data: result.data.map(session => summary(session)) };
}

async function history(ownerId, query) {
  const filter = { ownerId };
  if (query.status !== undefined) {
    if (!states.includes(query.status)) throw invalid('Unknown SOS status.');
    if (query.status === 'active') Object.assign(filter, active());
    else if (query.status === 'expired') filter.$or = [
      { status: 'expired' }, { status: 'active', expiresAt: { $lte: new Date() } },
    ];
    else filter.status = query.status;
  }
  const result = await page(filter, query, -1, SosSession);
  return { ...result, data: result.data.map(session => summary(session, true)) };
}

async function updateLocation(ownerId, id, body) {
  const { latitude, longitude, accuracyMeters, sequence } = body;
  if (!Number.isFinite(latitude) || Math.abs(latitude) > 90 ||
      !Number.isFinite(longitude) || Math.abs(longitude) > 180 ||
      (accuracyMeters !== undefined && (!Number.isFinite(accuracyMeters) || accuracyMeters < 0)) ||
      !Number.isSafeInteger(sequence) || sequence < 1) throw invalid('Provide valid coordinates and a positive update sequence.');
  const filter = { _id: sessionId(id), ownerId };
  const updated = await SosSession.findOneAndUpdate({
    ...filter, ...active(), shareLocation: true, locationSequence: { $lt: sequence },
  }, { $set: {
    location: { latitude, longitude, accuracyMeters, updatedAt: new Date() },
    locationSequence: sequence,
  } }, { returnDocument: 'after' });
  if (updated) return summary(updated, true, true);
  const existing = await SosSession.findOne(filter);
  if (!existing) throw notFound();
  if (existing.status === 'active' && existing.expiresAt > new Date() && existing.shareLocation &&
      existing.locationSequence >= sequence) return summary(existing, true, true);
  throw conflict('Location sharing is unavailable.');
}

async function end(ownerId, id, status) {
  if (!['completed', 'cancelled'].includes(status)) throw invalid('Choose completed or cancelled.');
  const filter = { _id: sessionId(id), ownerId };
  const updated = await SosSession.findOneAndUpdate({ ...filter, ...active() },
    { $set: { status, endedAt: new Date() }, $unset: { location: 1 } }, { returnDocument: 'after' });
  if (updated) return summary(updated, true);
  const existing = await SosSession.findOne(filter);
  if (!existing) throw notFound();
  if (existing.status === status) return summary(existing, true);
  throw conflict('This SOS session has already ended.');
}

module.exports = { start, detail, inbox, history, updateLocation, end, summary };
