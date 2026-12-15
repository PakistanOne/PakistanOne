const test = require('node:test');

const assert = require('node:assert/strict');

const mongoose = require('mongoose');

const Mosque = require('../src/models/Mosque');

const Manager = require('../src/models/MosqueManager');

const controller = require('../src/controllers/mosqueManagerController');

const mosqueId = new mongoose.Types.ObjectId().toString();

const managerId = new mongoose.Types.ObjectId().toString();

const user = { id: new mongoose.Types.ObjectId().toString(), role: 'student' };

class MosqueManagerTestSuite {
  constructor({
    test: providedTest = test,
    assert: providedAssert = assert,
    mongoose: providedMongoose = mongoose,
    Mosque: providedMosque = Mosque,
    Manager: providedManager = Manager,
    controller: providedController = controller,
    mosqueId: providedMosqueId = mosqueId,
    managerId: providedManagerId = managerId,
    user: providedUser = user,
  } = {}) {
    this.test = providedTest;
    this.assert = providedAssert;
    this.mongoose = providedMongoose;
    this.Mosque = providedMosque;
    this.Manager = providedManager;
    this.controller = providedController;
    this.mosqueId = providedMosqueId;
    this.managerId = providedManagerId;
    this.user = providedUser;
  }

  id() {
    return new this.mongoose.Types.ObjectId().toString();
  }

  response() {
    return {
      status(code) { this.code = code; return this; },
      set() {},
      json(body) { this.body = body; return this; }
    };
  }

  register() {
    this.test('a complete registration grants immediate manager access', async t => {
      t.mock.method(this.Mosque, 'exists', async () => true);
      t.mock.method(this.Manager, 'findOneAndUpdate', async () => null);
      t.mock.method(this.Manager, 'findOne', () => ({ lean: async () => null }));
      const create = t.mock.method(this.Manager, 'create', async data => data);
      const res = this.response();
      await this.controller.registerAsManager({
        params: { mosqueId: this.mosqueId }, user: this.user, body: { name: 'Test Manager',
          affiliation: 'Worshipper', reason: 'Maintain the schedule', livesNearby: false, status: 'pending' }
      }, res);
      this.assert.equal(res.code, 201);
      this.assert.equal(res.body.data.status, 'approved');
      this.assert.equal(res.body.data.livesNearby, false);
      this.assert.equal(create.mock.callCount(), 1);
    });

    this.test('a manager cannot rate their own profile', async t => {
      const { rateManager } = require('../src/controllers/managerRatingController');
      t.mock.method(this.Manager, 'findOne', async () => ({ _id: this.managerId, user: this.user.id, mosque: this.mosqueId }));
      t.mock.method(this.Mosque, 'findOne', async () => ({ _id: this.mosqueId }));
      const res = this.response();
      await rateManager({ params: { managerId: this.managerId }, user: this.user, body: { rating: 5 } }, res);
      this.assert.equal(res.code, 403);
    });

    this.test('withdrawal is scoped to the signed-in manager and preserves records', async t => {
      t.mock.method(this.Manager, 'findOneAndUpdate', async (filter, update) => {
        this.assert.deepEqual(filter, { _id: this.managerId, user: this.user.id, isActive: true });
        return update;
      });
      const res = this.response();
      await this.controller.withdraw({ params: { managerId: this.managerId }, user: this.user }, res);
      this.assert.equal(res.code, 200);
      this.assert.equal(res.body.data.isActive, false);
      this.assert.ok(res.body.data.withdrawnAt instanceof Date);
    });

    this.test('two managers can rate each other with separate account identities', async t => {
      const { rateManager } = require('../src/controllers/managerRatingController');
      const Rating = require('../src/models/ManagerRating');
      const secondUser = { id: this.id(), role: 'student' };
      const secondManager = this.id();
      const owners = new Map([[this.managerId, this.user.id], [secondManager, secondUser.id]]);
      t.mock.method(this.Manager, 'findOne', async filter => ({
        _id: filter._id, user: owners.get(filter._id), mosque: this.mosqueId
      }));
      t.mock.method(this.Mosque, 'findOne', async () => ({ _id: this.mosqueId }));
      t.mock.method(Rating, 'findOne', async () => null);
      const create = t.mock.method(Rating, 'create', async vote => vote);
      t.mock.method(Rating, 'aggregate', async () => [{ averageRating: 4, ratingCount: 1 }]);
      t.mock.method(this.Manager, 'findByIdAndUpdate', async () => ({}));
      const first = this.response();
      const second = this.response();
      await rateManager({ params: { managerId: secondManager }, user: this.user, body: { rating: 4 } }, first);
      await rateManager({ params: { managerId: this.managerId }, user: secondUser, body: { rating: 4 } }, second);
      this.assert.equal(first.code, 200);
      this.assert.equal(second.code, 200);
      this.assert.deepEqual(create.mock.calls.map(({ arguments: [vote] }) => [vote.manager, vote.userId]),
        [[secondManager, this.user.id], [this.managerId, secondUser.id]]);
    });

    this.test('an existing manager can retry registration without changing the record', async t => {
      const existing = { _id: this.managerId, user: this.user.id, status: 'approved', isActive: true };
      t.mock.method(this.Mosque, 'exists', async () => true);
      t.mock.method(this.Manager, 'findOneAndUpdate', async () => null);
      t.mock.method(this.Manager, 'findOne', () => ({ lean: async () => existing }));
      const create = t.mock.method(this.Manager, 'create', async () => this.assert.fail('Duplicate profile'));
      const res = this.response();
      await this.controller.registerAsManager({
        params: { mosqueId: this.mosqueId }, user: this.user, body: { name: 'Test Manager',
          affiliation: 'Worshipper', reason: 'Maintain the schedule', livesNearby: false }
      }, res);
      this.assert.equal(res.code, 200);
      this.assert.equal(res.body.data, existing);
      this.assert.equal(create.mock.callCount(), 0);
    });

    this.test('signed-in manager appears first without exposing account IDs', async t => {
      t.mock.method(this.Mosque, 'findOne', () => ({ select() { return this; }, lean: async () => ({ _id: this.mosqueId }) }));
      t.mock.method(this.Manager, 'find', () => ({
        select() { return this; }, sort() { return this; },
        lean: async () => [{ user: this.id(), _id: this.id(), averageRating: 5 }, { user: this.user.id, _id: this.managerId }]
      }));
      const res = this.response();
      await this.controller.getMosqueManagers({ params: { mosqueId: this.mosqueId }, user: this.user }, res);
      this.assert.equal(res.body.data[0]._id, this.managerId);
      this.assert.equal(res.body.data[0].isMe, true);
      this.assert.equal(res.body.data[1].isMe, false);
      this.assert.ok(res.body.data.every(item => !('user' in item)));
    });

    this.test('editing a manager profile updates only the signed-in manager details', async t => {
      t.mock.method(this.Manager, 'findOneAndUpdate', async (filter, update) => {
        this.assert.deepEqual(filter, { mosque: this.mosqueId, user: this.user.id, status: 'approved', isActive: true });
        this.assert.deepEqual(update.$set, {
          name: 'New Name', affiliation: 'Worshipper', reason: 'Help', livesNearby: true
        });
        return update.$set;
      });
      const res = this.response();
      await this.controller.updateMyMosqueManager({
        params: { mosqueId: this.mosqueId }, user: this.user, body: { name: 'New Name',
          affiliation: 'Worshipper', reason: 'Help', livesNearby: true, averageRating: 5 }
      }, res);
      this.assert.equal(res.code, 200);
    });
  }
}

new MosqueManagerTestSuite().register();
