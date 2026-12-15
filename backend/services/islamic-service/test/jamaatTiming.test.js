const test = require('node:test');

const assert = require('node:assert/strict');

const mongoose = require('mongoose');

const Mosque = require('../src/models/Mosque');

const Manager = require('../src/models/MosqueManager');

const Timing = require('../src/models/JamaatTiming');

const service = require('../src/services/jamaatTimingService');

const controller = require('../src/controllers/jamaatTimingController');

const mosqueId = new mongoose.Types.ObjectId().toString();

const managerId = new mongoose.Types.ObjectId().toString();

const userId = new mongoose.Types.ObjectId().toString();

class JamaatTimingTestSuite {
  constructor({
    test: providedTest = test,
    assert: providedAssert = assert,
    mongoose: providedMongoose = mongoose,
    Mosque: providedMosque = Mosque,
    Manager: providedManager = Manager,
    Timing: providedTiming = Timing,
    service: providedService = service,
    controller: providedController = controller,
    mosqueId: providedMosqueId = mosqueId,
    managerId: providedManagerId = managerId,
    userId: providedUserId = userId,
  } = {}) {
    this.test = providedTest;
    this.assert = providedAssert;
    this.mongoose = providedMongoose;
    this.Mosque = providedMosque;
    this.Manager = providedManager;
    this.Timing = providedTiming;
    this.service = providedService;
    this.controller = providedController;
    this.mosqueId = providedMosqueId;
    this.managerId = providedManagerId;
    this.userId = providedUserId;
  }

  query(value) {
    return ({ sort() { return this; }, lean: async () => value });
  }

  futureDate(days) {
    return this.service.pakistanDateKey(new Date(Date.now() + days * 86400000));
  }

  response() {
    return {
      status(code) { this.code = code; return this; },
      set() {},
      json(body) { this.body = body; return this; }
    };
  }

  register() {
    this.test('the highest-rated manager with timings supplies each public date', async t => {
      const secondId = new this.mongoose.Types.ObjectId().toString();
      t.mock.method(this.Manager, 'find', filter => {
        this.assert.equal(filter.status, 'approved');
        this.assert.equal(filter.isActive, true);
        return {
          sort(order) {
            assert.equal(order.averageRating, -1);
            assert.equal(order.ratingCount, -1);
            return this;
          },
          lean: async () => [{ _id: this.managerId }, { _id: secondId }]
        };
      });
      const date = this.futureDate(1);
      const lower = { manager: secondId, date: new Date(date), isha: '20:00' };
      const highest = { manager: this.managerId, date: new Date(date), asr: '16:30' };
      const timings = t.mock.method(this.Timing, 'find', filter => {
        this.assert.deepEqual(filter.manager.$in, [this.managerId, secondId]);
        return this.query([lower]);
      });
      const available = await this.service.findDisplayedTiming(this.mosqueId, date);
      this.assert.equal(available.manager._id, secondId);
      this.assert.equal(available.timing.isha, '20:00');
      timings.mock.mockImplementation(() => this.query([lower, highest]));
      const ranked = await this.service.findDisplayedTiming(this.mosqueId, date);
      this.assert.equal(ranked.manager._id, this.managerId);
      this.assert.deepEqual(this.service.buildTimingUpdate(ranked.timing), { asr: '16:30' });
    });

    this.test('history and upcoming results include today and future saved dates', async t => {
      const today = this.futureDate(0);
      const tomorrow = this.futureDate(1);
      const yesterday = this.futureDate(-1);
      t.mock.method(this.Manager, 'find', () => this.query([{ _id: this.managerId }]));
      t.mock.method(this.Timing, 'aggregate', async stages => {
        return (stages[0].$match.date.$gte ? [today, tomorrow] : [yesterday, today, tomorrow])
          .map(_id => ({ _id }));
      });
      t.mock.method(this.Timing, 'find', filter => this.query(
        [yesterday, today, tomorrow].map(date => ({ date: new Date(date), manager: this.managerId, fajr: '05:30' }))
          .filter(row => row.date >= filter.date.$gte && row.date < filter.date.$lt)
      ));
      this.assert.deepEqual((await this.service.listHistoricalTimings({ _id: this.mosqueId })).data.map(row => row.date),
        [tomorrow, today, yesterday]);
      this.assert.deepEqual((await this.service.listHistoricalTimings({ _id: this.mosqueId }, undefined, true)).data.map(row => row.date),
        [today, tomorrow]);
    });

    this.test('one prayer can be saved ten days ahead without overwriting other prayers', async t => {
      t.mock.method(this.Mosque, 'findOne', async () => ({ _id: this.mosqueId }));
      t.mock.method(this.Manager, 'findOne', async filter => {
        this.assert.equal(filter.user, this.userId);
        this.assert.equal(filter.isActive, true);
        return { _id: this.managerId };
      });
      t.mock.method(this.Timing, 'findOne', () => this.query(null));
      t.mock.method(this.Timing, 'findOneAndUpdate', async (filter, update, options) => {
        this.assert.equal(filter.manager, this.managerId);
        this.assert.deepEqual(update.$set, { fajr: '17:00', isActive: true });
        this.assert.equal(options.upsert, true);
        return update.$set;
      });
      const res = this.response();
      await this.controller.submitJamaatTimings({
        params: { mosqueId: this.mosqueId }, user: { id: this.userId },
        body: { managerId: this.managerId, date: this.futureDate(10), fajr: '17:00' }
      }, res);
      this.assert.equal(res.code, 200);
      this.assert.throws(() => this.service.validateSubmissionDate(this.futureDate(11)), /10 days ahead/);
      this.assert.throws(() => this.service.validatePrayerTimes({}), /At least one/);
      this.assert.throws(() => this.service.validateTime('24:00', 'isha'), /HH:MM/);
    });

    this.test('a reconciled legacy registration schedule remains in history before managers exist', async t => {
      t.mock.method(this.Manager, 'find', () => this.query([]));
      const result = await this.service.listHistoricalTimings({
        _id: this.mosqueId,
        initialJamaatTimings: { date: new Date('2026-01-01T00:00:00Z'), fajr: '05:30' }
      });
      this.assert.deepEqual(result.data, [{ date: '2026-01-01', timings: { fajr: '05:30' } }]);
    });
  }
}

new JamaatTimingTestSuite().register();
