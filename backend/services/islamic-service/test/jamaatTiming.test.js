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
const query = value => ({ sort() { return this; }, lean: async () => value });
const futureDate = days => service.pakistanDateKey(new Date(Date.now() + days * 86400000));

function response() {
  return {
    status(code) { this.code = code; return this; },
    set() {},
    json(body) { this.body = body; return this; }
  };
}

test('the highest-rated manager with timings supplies each public date', async t => {
  const secondId = new mongoose.Types.ObjectId().toString();
  t.mock.method(Manager, 'find', filter => {
    assert.equal(filter.status, 'approved');
    assert.equal(filter.isActive, true);
    return {
      sort(order) {
        assert.equal(order.averageRating, -1);
        assert.equal(order.ratingCount, -1);
        return this;
      },
      lean: async () => [{ _id: managerId }, { _id: secondId }]
    };
  });
  const date = futureDate(1);
  const lower = { manager: secondId, date: new Date(date), isha: '20:00' };
  const highest = { manager: managerId, date: new Date(date), asr: '16:30' };
  const timings = t.mock.method(Timing, 'find', filter => {
    assert.deepEqual(filter.manager.$in, [managerId, secondId]);
    return query([lower]);
  });
  const available = await service.findDisplayedTiming(mosqueId, date);
  assert.equal(available.manager._id, secondId);
  assert.equal(available.timing.isha, '20:00');
  timings.mock.mockImplementation(() => query([lower, highest]));
  const ranked = await service.findDisplayedTiming(mosqueId, date);
  assert.equal(ranked.manager._id, managerId);
  assert.deepEqual(service.buildTimingUpdate(ranked.timing), { asr: '16:30' });
});

test('history and upcoming results include today and future saved dates', async t => {
  const today = futureDate(0);
  const tomorrow = futureDate(1);
  const yesterday = futureDate(-1);
  t.mock.method(Manager, 'find', () => query([{ _id: managerId }]));
  t.mock.method(Timing, 'aggregate', async stages => {
    return (stages[0].$match.date.$gte ? [today, tomorrow] : [yesterday, today, tomorrow])
      .map(_id => ({ _id }));
  });
  t.mock.method(Timing, 'find', filter => query(
    [yesterday, today, tomorrow].map(date => ({ date: new Date(date), manager: managerId, fajr: '05:30' }))
      .filter(row => row.date >= filter.date.$gte && row.date < filter.date.$lt)
  ));
  assert.deepEqual((await service.listHistoricalTimings({ _id: mosqueId })).data.map(row => row.date),
    [tomorrow, today, yesterday]);
  assert.deepEqual((await service.listHistoricalTimings({ _id: mosqueId }, undefined, true)).data.map(row => row.date),
    [today, tomorrow]);
});

test('one prayer can be saved ten days ahead without overwriting other prayers', async t => {
  t.mock.method(Mosque, 'findOne', async () => ({ _id: mosqueId }));
  t.mock.method(Manager, 'findOne', async filter => {
    assert.equal(filter.user, userId);
    assert.equal(filter.isActive, true);
    return { _id: managerId };
  });
  t.mock.method(Timing, 'findOne', () => query(null));
  t.mock.method(Timing, 'findOneAndUpdate', async (filter, update, options) => {
    assert.equal(filter.manager, managerId);
    assert.deepEqual(update.$set, { fajr: '17:00', isActive: true });
    assert.equal(options.upsert, true);
    return update.$set;
  });
  const res = response();
  await controller.submitJamaatTimings({
    params: { mosqueId }, user: { id: userId },
    body: { managerId, date: futureDate(10), fajr: '17:00' }
  }, res);
  assert.equal(res.code, 200);
  assert.throws(() => service.validateSubmissionDate(futureDate(11)), /10 days ahead/);
  assert.throws(() => service.validatePrayerTimes({}), /At least one/);
  assert.throws(() => service.validateTime('24:00', 'isha'), /HH:MM/);
});

test('a reconciled legacy registration schedule remains in history before managers exist', async t => {
  t.mock.method(Manager, 'find', () => query([]));
  const result = await service.listHistoricalTimings({
    _id: mosqueId,
    initialJamaatTimings: { date: new Date('2026-01-01T00:00:00Z'), fajr: '05:30' }
  });
  assert.deepEqual(result.data, [{ date: '2026-01-01', timings: { fajr: '05:30' } }]);
});
