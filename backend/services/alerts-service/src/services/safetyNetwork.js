const SafetyNetwork = require('../models/SafetyNetwork');
const { ServiceError } = require('../../../../shared/authSession');
const { page } = require('./announcementService');

class SafetyNetworkService {
  SafetyNetwork = SafetyNetwork;

  invalid(message) {
    return new ServiceError(400, 'INVALID_SAFETY_REQUEST', message);
  }

  conflict(message) {
    return new ServiceError(409, 'SAFETY_CONFLICT', message);
  }

  notFound() {
    return new ServiceError(404, 'SAFETY_NOT_FOUND', 'Safety record not found.');
  }

  validId(value) {
    return typeof value === 'string' && /^[a-f0-9]{24}$/i.test(value);
  }

  normalizeContacts(contacts, ownerId) {
    if (!Array.isArray(contacts) || contacts.length > 5) {
      throw this.invalid('You can save up to five trusted contacts.');
    }
    const phones = new Set();
    const accounts = new Set();
    return contacts.map(entry => {
      const { name, phone, accountId } = entry ?? {};
      const parsedPhone = typeof phone === 'string' && phone.replace(/[ ()-]/g, '');
      if (typeof name !== 'string' || !name.trim() || name.trim().length > 80 ||
          !/^\+[1-9]\d{7,14}$/.test(parsedPhone)) {
        throw this.invalid('Each contact needs a name and a phone number in international format.');
      }
      const linkedId = typeof accountId === 'string' ? accountId.toLowerCase() : accountId;
      if (linkedId !== undefined && (!this.validId(linkedId) || linkedId === ownerId || accounts.has(linkedId))) {
        throw this.invalid('Use distinct app account IDs and exclude your own account.');
      }
      if (phones.has(parsedPhone)) throw this.invalid('Phone numbers must be unique.');
      phones.add(parsedPhone);
      if (linkedId) accounts.add(linkedId);
      return { name: name.trim(), phone: parsedPhone, accountId: linkedId };
    });
  }

  view(network) {
    return {
      revision: network?.revision ?? 0,
      contacts: (network?.contacts ?? []).map(contact => ({
        id: String(contact._id), name: contact.name, phone: contact.phone, accountId: contact.accountId,
        linkStatus: contact.acceptedAt ? 'linked' : contact.accountId ? 'pending' : 'phone-only',
      })),
    };
  }

  async get(ownerId) {
    return this.view(await this.SafetyNetwork.findOne({ ownerId }));
  }

  async replace(ownerId, body) {
    const { revision } = body;
    if (!Number.isSafeInteger(revision) || revision < 0) throw this.invalid('Send the current network revision.');
    const contacts = this.normalizeContacts(body.contacts, ownerId);
    const current = await this.SafetyNetwork.findOne({ ownerId });
    if ((current?.revision ?? 0) !== revision) throw this.conflict('Reload the Safety Network and try again.');
    const next = contacts.map(contact => {
      const old = current?.contacts.find(item => item.phone === contact.phone && item.accountId === contact.accountId);
      return old ? { ...contact, _id: old._id, acceptedAt: old.acceptedAt } : contact;
    });
    if (!current) {
      try {
        return this.view(await this.SafetyNetwork.create({ ownerId, contacts: next }));
      } catch (error) {
        if (error.code !== 11000) throw error;
        throw this.conflict('Reload the Safety Network and try again.');
      }
    }
    const updated = await this.SafetyNetwork.findOneAndUpdate({ ownerId, revision },
      { $set: { contacts: next }, $inc: { revision: 1 } }, { returnDocument: 'after' });
    if (!updated) throw this.conflict('Reload the Safety Network and try again.');
    return this.view(updated);
  }

  async invitations(accountId, query) {
    const { data, nextCursor } = await page({ 'contacts.accountId': accountId }, query, -1, this.SafetyNetwork);
    return { nextCursor, data: data.flatMap(network => network.contacts
      .filter(contact => contact.accountId === accountId)
      .map(contact => ({
        id: String(contact._id), ownerId: network.ownerId, status: contact.acceptedAt ? 'linked' : 'pending',
      }))) };
  }

  async changeLink(accountId, id, status) {
    if (!this.validId(id) || !['accepted', 'revoked'].includes(status)) throw this.invalid('Choose accepted or revoked.');
    const contact = { _id: id, accountId };
    const match = { contacts: { $elemMatch: { ...contact, acceptedAt: { $exists: status === 'revoked' } } } };
    const update = status === 'accepted'
      ? { $set: { 'contacts.$.acceptedAt': new Date() } }
      : { $unset: { 'contacts.$.acceptedAt': 1 } };
    const result = await this.SafetyNetwork.updateOne(match, { ...update, $inc: { revision: 1 } });
    if (!result.matchedCount && !await this.SafetyNetwork.exists({ contacts: { $elemMatch: contact } })) throw this.notFound();
    return { id, status };
  }
}

const instance = new SafetyNetworkService();

module.exports = {
  get: instance.get.bind(instance),
  replace: instance.replace.bind(instance),
  invitations: instance.invitations.bind(instance),
  changeLink: instance.changeLink.bind(instance),
  normalizeContacts: instance.normalizeContacts.bind(instance),
  invalid: instance.invalid.bind(instance),
  conflict: instance.conflict.bind(instance),
  notFound: instance.notFound.bind(instance),
  validId: instance.validId.bind(instance),
};
