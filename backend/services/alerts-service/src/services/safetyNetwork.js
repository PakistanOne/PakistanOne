const SafetyNetwork = require('../models/SafetyNetwork');
const { ServiceError } = require('../../../../shared/authSession');
const { page } = require('./announcementService');

const invalid = message => new ServiceError(400, 'INVALID_SAFETY_REQUEST', message);
const conflict = message => new ServiceError(409, 'SAFETY_CONFLICT', message);
const notFound = () => new ServiceError(404, 'SAFETY_NOT_FOUND', 'Safety record not found.');
const validId = value => typeof value === 'string' && /^[a-f0-9]{24}$/i.test(value);

function normalizeContacts(contacts, ownerId) {
  if (!Array.isArray(contacts) || contacts.length < 2 || contacts.length > 5) {
    throw invalid('Configure between two and five trusted contacts.');
  }
  const phones = new Set();
  const accounts = new Set();
  return contacts.map(entry => {
    const { name, phone, accountId } = entry ?? {};
    const parsedPhone = typeof phone === 'string' && phone.replace(/[ ()-]/g, '');
    if (typeof name !== 'string' || !name.trim() || name.trim().length > 80 ||
        !/^\+[1-9]\d{7,14}$/.test(parsedPhone)) {
      throw invalid('Each contact needs a name and a phone number in international format.');
    }
    const linkedId = typeof accountId === 'string' ? accountId.toLowerCase() : accountId;
    if (linkedId !== undefined && (!validId(linkedId) || linkedId === ownerId || accounts.has(linkedId))) {
      throw invalid('Use distinct app account IDs and exclude your own account.');
    }
    if (phones.has(parsedPhone)) throw invalid('Phone numbers must be unique.');
    phones.add(parsedPhone);
    if (linkedId) accounts.add(linkedId);
    return { name: name.trim(), phone: parsedPhone, accountId: linkedId };
  });
}

function view(network) {
  return {
    revision: network?.revision ?? 0,
    contacts: (network?.contacts ?? []).map(contact => ({
      id: String(contact._id), name: contact.name, phone: contact.phone, accountId: contact.accountId,
      linkStatus: contact.acceptedAt ? 'linked' : contact.accountId ? 'pending' : 'phone-only',
    })),
  };
}

async function get(ownerId) {
  return view(await SafetyNetwork.findOne({ ownerId }));
}

async function replace(ownerId, body) {
  const { revision } = body;
  if (!Number.isSafeInteger(revision) || revision < 0) throw invalid('Send the current network revision.');
  const contacts = normalizeContacts(body.contacts, ownerId);
  const current = await SafetyNetwork.findOne({ ownerId });
  if ((current?.revision ?? 0) !== revision) throw conflict('Reload the Safety Network and try again.');
  const next = contacts.map(contact => {
    const old = current?.contacts.find(item => item.phone === contact.phone && item.accountId === contact.accountId);
    return old ? { ...contact, _id: old._id, acceptedAt: old.acceptedAt } : contact;
  });
  if (!current) {
    try {
      return view(await SafetyNetwork.create({ ownerId, contacts: next }));
    } catch (error) {
      if (error.code !== 11000) throw error;
      throw conflict('Reload the Safety Network and try again.');
    }
  }
  const updated = await SafetyNetwork.findOneAndUpdate({ ownerId, revision },
    { $set: { contacts: next }, $inc: { revision: 1 } }, { returnDocument: 'after' });
  if (!updated) throw conflict('Reload the Safety Network and try again.');
  return view(updated);
}

async function invitations(accountId, query) {
  const { data, nextCursor } = await page({ 'contacts.accountId': accountId }, query, -1, SafetyNetwork);
  return { nextCursor, data: data.flatMap(network => network.contacts
    .filter(contact => contact.accountId === accountId)
    .map(contact => ({
      id: String(contact._id), ownerId: network.ownerId, status: contact.acceptedAt ? 'linked' : 'pending',
    }))) };
}

async function changeLink(accountId, id, status) {
  if (!validId(id) || !['accepted', 'revoked'].includes(status)) throw invalid('Choose accepted or revoked.');
  const contact = { _id: id, accountId };
  const match = { contacts: { $elemMatch: { ...contact, acceptedAt: { $exists: status === 'revoked' } } } };
  const update = status === 'accepted'
    ? { $set: { 'contacts.$.acceptedAt': new Date() } }
    : { $unset: { 'contacts.$.acceptedAt': 1 } };
  const result = await SafetyNetwork.updateOne(match, { ...update, $inc: { revision: 1 } });
  if (!result.matchedCount && !await SafetyNetwork.exists({ contacts: { $elemMatch: contact } })) throw notFound();
  return { id, status };
}

module.exports = { get, replace, invitations, changeLink, normalizeContacts, invalid, conflict, notFound, validId };
