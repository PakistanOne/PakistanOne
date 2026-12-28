const test = require('node:test');
const assert = require('node:assert/strict');
const mongoose = require('mongoose');
const Mosque = require('../src/models/Mosque');
const Manager = require('../src/models/MosqueManager');
const controller = require('../src/controllers/mosqueManagerController');

const id = () => new mongoose.Types.ObjectId().toString();
const mosqueId = id();
const managerId = id();
const user = { id: id(), role: 'student' };

function response() {
  return {
    status(code) { this.code = code; return this; },
    set() {},
    json(body) { this.body = body; return this; }
  };
}

test('a complete registration grants immediate manager access', async t => {
  t.mock.method(Mosque, 'exists', async () => true);
  t.mock.method(Manager, 'findOneAndUpdate', async () => null);
  t.mock.method(Manager, 'findOne', () => ({ lean: async () => null }));
  const create = t.mock.method(Manager, 'create', async data => data);
  const res = response();
  await controller.registerAsManager({
    params: { mosqueId }, user, body: { name: 'Test Manager',
      affiliation: 'Worshipper', reason: 'Maintain the schedule', livesNearby: false, status: 'pending' }
  }, res);
  assert.equal(res.code, 201);
  assert.equal(res.body.data.status, 'approved');
  assert.equal(res.body.data.livesNearby, false);
  assert.equal(create.mock.callCount(), 1);
});

test('admin removal cannot be reversed by registering again', async t => {
  t.mock.method(Mosque, 'exists', async () => true);
  t.mock.method(Manager, 'findOneAndUpdate', async filter => {
    assert.deepEqual(filter.adminRemovedAt, { $exists: false });
    return null;
  });
  t.mock.method(Manager, 'findOne', () => ({
    lean: async () => ({ isActive: false, adminRemovedAt: new Date() }),
  }));
  const create = t.mock.method(Manager, 'create', async () => {});
  const res = response();
  await controller.registerAsManager({
    params: { mosqueId }, user, body: { name: 'Test Manager',
      affiliation: 'Worshipper', reason: 'Maintain the schedule', livesNearby: false }
  }, res);
  assert.equal(res.code, 403);
  assert.equal(create.mock.callCount(), 0);
});

test('a manager cannot rate their own profile', async t => {
  const { rateManager } = require('../src/controllers/managerRatingController');
  t.mock.method(Manager, 'findOne', async () => ({ _id: managerId, user: user.id, mosque: mosqueId }));
  t.mock.method(Mosque, 'findOne', async () => ({ _id: mosqueId }));
  const res = response();
  await rateManager({ params: { managerId }, user, body: { rating: 5 } }, res);
  assert.equal(res.code, 403);
});

test('withdrawal is scoped to the signed-in manager and preserves records', async t => {
  t.mock.method(Manager, 'findOneAndUpdate', async (filter, update) => {
    assert.deepEqual(filter, { _id: managerId, user: user.id, isActive: true });
    return update;
  });
  const res = response();
  await controller.withdraw({ params: { managerId }, user }, res);
  assert.equal(res.code, 200);
  assert.equal(res.body.data.isActive, false);
  assert.ok(res.body.data.withdrawnAt instanceof Date);
});

test('two managers can rate each other with separate account identities', async t => {
  const { rateManager } = require('../src/controllers/managerRatingController');
  const Rating = require('../src/models/ManagerRating');
  const secondUser = { id: id(), role: 'student' };
  const secondManager = id();
  const owners = new Map([[managerId, user.id], [secondManager, secondUser.id]]);
  t.mock.method(Manager, 'findOne', async filter => ({
    _id: filter._id, user: owners.get(filter._id), mosque: mosqueId
  }));
  t.mock.method(Mosque, 'findOne', async () => ({ _id: mosqueId }));
  t.mock.method(Rating, 'findOne', async () => null);
  const create = t.mock.method(Rating, 'create', async vote => vote);
  t.mock.method(Rating, 'aggregate', async () => [{ averageRating: 4, ratingCount: 1 }]);
  t.mock.method(Manager, 'findByIdAndUpdate', async () => ({}));
  const first = response();
  const second = response();
  await rateManager({ params: { managerId: secondManager }, user, body: { rating: 4 } }, first);
  await rateManager({ params: { managerId }, user: secondUser, body: { rating: 4 } }, second);
  assert.equal(first.code, 200);
  assert.equal(second.code, 200);
  assert.deepEqual(create.mock.calls.map(({ arguments: [vote] }) => [vote.manager, vote.userId]),
    [[secondManager, user.id], [managerId, secondUser.id]]);
});

test('an existing manager can retry registration without changing the record', async t => {
  const existing = { _id: managerId, user: user.id, status: 'approved', isActive: true };
  t.mock.method(Mosque, 'exists', async () => true);
  t.mock.method(Manager, 'findOneAndUpdate', async () => null);
  t.mock.method(Manager, 'findOne', () => ({ lean: async () => existing }));
  const create = t.mock.method(Manager, 'create', async () => assert.fail('Duplicate profile'));
  const res = response();
  await controller.registerAsManager({
    params: { mosqueId }, user, body: { name: 'Test Manager',
      affiliation: 'Worshipper', reason: 'Maintain the schedule', livesNearby: false }
  }, res);
  assert.equal(res.code, 200);
  assert.equal(res.body.data, existing);
  assert.equal(create.mock.callCount(), 0);
});

test('signed-in manager appears first without exposing account IDs', async t => {
  t.mock.method(Mosque, 'findOne', () => ({ select() { return this; }, lean: async () => ({ _id: mosqueId }) }));
  t.mock.method(Manager, 'find', () => ({
    select() { return this; }, sort() { return this; },
    lean: async () => [{ user: id(), _id: id(), averageRating: 5 }, { user: user.id, _id: managerId }]
  }));
  const res = response();
  await controller.getMosqueManagers({ params: { mosqueId }, user }, res);
  assert.equal(res.body.data[0]._id, managerId);
  assert.equal(res.body.data[0].isMe, true);
  assert.equal(res.body.data[1].isMe, false);
  assert.ok(res.body.data.every(item => !('user' in item)));
});

test('editing a manager profile updates only the signed-in manager details', async t => {
  t.mock.method(Manager, 'findOneAndUpdate', async (filter, update) => {
    assert.deepEqual(filter, { mosque: mosqueId, user: user.id, status: 'approved', isActive: true });
    assert.deepEqual(update.$set, {
      name: 'New Name', affiliation: 'Worshipper', reason: 'Help', livesNearby: true
    });
    return update.$set;
  });
  const res = response();
  await controller.updateMyMosqueManager({
    params: { mosqueId }, user, body: { name: 'New Name',
      affiliation: 'Worshipper', reason: 'Help', livesNearby: true, averageRating: 5 }
  }, res);
  assert.equal(res.code, 200);
});
