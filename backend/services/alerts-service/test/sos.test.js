const assert = require('node:assert/strict');
const { test } = require('node:test');
const { Types } = require('mongoose');
const Network = require('../src/models/SafetyNetwork');
const Session = require('../src/models/SosSession');
const { normalizeContacts } = require('../src/services/safetyNetwork');
const sos = require('../src/services/sosService');

const id = String(new Types.ObjectId());
const owner = String(new Types.ObjectId());
const recipient = String(new Types.ObjectId());
const phone = { name: 'Trusted contact', phone: '+92 300 1234567' };

test('network accepts zero or one contact and requires distinct phone numbers and account IDs', () => {
  assert.deepEqual(normalizeContacts([], owner), []);
  assert.equal(normalizeContacts([phone], owner)[0].phone, '+923001234567');
  assert.throws(() => normalizeContacts(Array(6).fill(phone), owner), { status: 400 });
  assert.throws(() => normalizeContacts([phone, { ...phone, phone: '+923001234567' }], owner), { status: 400 });
  assert.throws(() => normalizeContacts([{ ...phone, accountId: owner }, { ...phone, phone: '+923001234568' }], owner), { status: 400 });
  assert.equal(normalizeContacts([phone, { ...phone, phone: '+923001234568' }], owner)[0].phone, '+923001234567');
});

test('SOS start replays by owner and key and snapshots only accepted app contacts', async t => {
  let session;
  const acceptedAt = new Date();
  t.mock.method(Session, 'findOne', async () => session);
  const expire = t.mock.method(Session, 'updateOne', async () => ({}));
  t.mock.method(Network, 'findOne', async () => ({ contacts: [
    { ...phone, _id: new Types.ObjectId(), accountId: recipient, acceptedAt },
    { ...phone, _id: new Types.ObjectId(), accountId: 'pending-account' },
  ] }));
  const create = t.mock.method(Session, 'create', async data => {
    session = { ...data, id, status: 'active', createdAt: new Date() };
    return session;
  });
  const first = await sos.start(owner, 'retry-key', { shareLocation: true });
  const second = await sos.start(owner, 'retry-key', { shareLocation: true });
  assert.equal(create.mock.callCount(), 1);
  assert.equal(first.created, true);
  assert.deepEqual(expire.mock.calls[0].arguments[2], { updatePipeline: true });
  assert.equal(second.created, false);
  assert.equal(first.data.recipients[0].deliveryStatus, 'in-app-eligible-at-start');
  assert.equal(first.data.recipients[1].deliveryStatus, 'manual-only');
  await assert.rejects(sos.start(owner, 'retry-key', { shareLocation: false }), { status: 409 });
});

test('recipient detail requires a current accepted link and an unexpired active session', async t => {
  const acceptedAt = new Date();
  const contact = { _id: new Types.ObjectId(), accountId: recipient, acceptedAt };
  let links = [{ ownerId: owner, contacts: [contact] }];
  t.mock.method(Network, 'find', () => ({ select: async () => links }));
  const find = t.mock.method(Session, 'findOne', async filter => filter.$or ? {
    id, ownerId: owner, status: 'active', expiresAt: new Date(Date.now() + 10000),
    shareLocation: true, location: { latitude: 34, longitude: 73 },
  } : null);
  const result = await sos.detail(recipient, id);
  const filter = find.mock.calls[1].arguments[0];
  assert.equal(filter.status, 'active');
  assert.ok(filter.expiresAt.$gt instanceof Date);
  assert.deepEqual(filter.$or[0].recipients.$elemMatch, { accountId: recipient, contactId: contact._id, acceptedAt });
  assert.equal(result.recipients, undefined);
  assert.equal(result.location.latitude, 34);
  links = [];
  await assert.rejects(sos.detail(recipient, id), { status: 404 });
});

test('stop removes location atomically and an expired session hides stored coordinates', async t => {
  const ended = { id, status: 'completed', recipients: [], location: { latitude: 34 } };
  const update = t.mock.method(Session, 'findOneAndUpdate', async () => ended);
  assert.equal((await sos.end(owner, id, 'completed')).location, undefined);
  const [filter, write] = update.mock.calls[0].arguments;
  assert.equal(filter.ownerId, owner);
  assert.equal(filter.status, 'active');
  assert.deepEqual(write.$unset, { location: 1 });
  const expired = sos.summary({ ...ended, status: 'active', expiresAt: new Date(0), shareLocation: true }, true, true);
  assert.equal(expired.status, 'expired');
  assert.equal(expired.location, undefined);
});

test('a linked test recipient loses live location after revocation or owner stop', async t => {
  const acceptedAt = new Date();
  const contactId = new Types.ObjectId();
  const phoneOnly = String(new Types.ObjectId());
  let linked = true;
  const record = {
    id, ownerId: owner, status: 'active', expiresAt: new Date(Date.now() + 60000),
    shareLocation: true, location: { latitude: 34, longitude: 73 },
    recipients: [{ contactId, accountId: recipient, acceptedAt }],
  };
  t.mock.method(Network, 'find', filter => ({
    select: async () => linked && filter.contacts.$elemMatch.accountId === recipient
      ? [{ ownerId: owner, contacts: [{ _id: contactId, accountId: recipient, acceptedAt }] }] : [],
  }));
  t.mock.method(Session, 'findOne', async filter => {
    if (filter.ownerId === owner) return record;
    return filter.$or && record.status === 'active' ? record : null;
  });
  t.mock.method(Session, 'findOneAndUpdate', async (_filter, update) => {
    Object.assign(record, update.$set);
    if (update.$unset.location) delete record.location;
    return record;
  });
  await assert.rejects(sos.detail(phoneOnly, id), { status: 404 });
  assert.equal((await sos.detail(recipient, id)).location.latitude, 34);
  linked = false;
  await assert.rejects(sos.detail(recipient, id), { status: 404 });
  linked = true;
  await sos.end(owner, id, 'completed');
  await assert.rejects(sos.detail(recipient, id), { status: 404 });
  assert.equal((await sos.detail(owner, id)).location, undefined);
});
