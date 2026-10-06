const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');

// Exercise the real controller and service without a live MongoDB instance.
function fixture(seed) {
  const managers = [
    { _id: 'a', averageRating: 5, ratingCount: 10 },
    { _id: 'b', averageRating: 1, ratingCount: 1 }
  ];
  const records = [];
  let clock = 1;
  const matches = (row, query) => Object.entries(query).every(([key, value]) =>
    value && value.$in ? value.$in.includes(row[key]) :
      value instanceof Date ? +row[key] === +value : row[key] === value);
  const Timing = {
    findOne(query) {
      let sort;
      const result = () => {
        const found = records.filter(row => matches(row, query));
        if (sort) found.sort((a, b) => b.updatedAt - a.updatedAt);
        return found[0] || null;
      };
      return {
        sort(value) { sort = value; return this; },
        lean: async () => result(),
        then(resolve, reject) { return Promise.resolve(result()).then(resolve, reject); }
      };
    },
    async create(data) {
      const row = { ...data, updatedAt: ++clock,
        async save() { this.updatedAt = ++clock; return this; } };
      records.push(row);
      return row;
    }
  };
  const Manager = {
    find: () => ({ sort() { return this; }, lean: async () => managers }),
    findOne: async query => managers.find(m => m._id === query._id)
  };
  const Mosque = { findOne: () => {
    const row = { _id: 'mosque', name: 'Test Mosque', initialJamaatTimings: seed };
    return { lean: async () => row, then(resolve) { return Promise.resolve(row).then(resolve); } };
  } };
  const sourceDir = fs.existsSync(path.join(__dirname, '../src'))
    ? path.join(__dirname, '../src') : __dirname;
  function load(name, deps) {
    const file = fs.existsSync(path.join(sourceDir, name)) ?
      path.join(sourceDir, name) : path.join(sourceDir, name.split('/').pop());
    const module = { exports: {} };
    vm.runInNewContext(fs.readFileSync(file, 'utf8'), {
      module, require: id => { assert.ok(id in deps, id); return deps[id]; },
      Date, console
    }, { filename: file });
    return module.exports;
  }
  const service = load('services/jamaatTimingService.js', {
    '../models/Mosque': Mosque, '../models/MosqueManager': Manager, '../models/JamaatTiming': Timing
  });
  const controller = load('controllers/jamaatTimingController.js', {
    mongoose: { Types: { ObjectId: { isValid: () => true } } },
    '../models/Mosque': Mosque, '../models/MosqueManager': Manager,
    '../models/JamaatTiming': Timing, '../services/jamaatTimingService': service
  });
  async function call(fn, body, date) {
    const res = { headers: {}, set(k, v) { this.headers[k] = v; },
      status(code) { this.code = code; return this; }, json(data) { this.body = data; return this; } };
    await fn({ params: { mosqueId: 'mosque' }, user: { id: 'user' },
      body, query: { date } }, res);
    return res;
  }
  return { service, controller, call, records, Timing };
}

test('lower-rated manager partial PUT is immediately public; omitted prayers survive manager switches', async () => {
  const { service, controller: c, call } = fixture();
  const future = new Date(Date.now() + 86400000 + 5 * 3600000).toISOString().slice(0, 10);
  const full = { fajr: '05:30', dhuhr: '13:30', asr: '16:45', maghrib: '18:20', isha: '20:00' };
  assert.equal((await call(c.submitJamaatTimings, { managerId: 'a', date: future, ...full })).code, 201);
  assert.equal((await call(c.submitJamaatTimings, { managerId: 'b', date: future, dhuhr: '14:00' })).code, 201);
  let display = await call(c.getDisplayedJamaatTiming, {}, future);
  assert.equal(display.body.trustedManager.managerId, 'b');
  assert.equal(JSON.stringify(display.body.data), JSON.stringify({ ...full, dhuhr: '14:00' }));
  assert.equal(display.headers['Cache-Control'], 'no-store');
  await call(c.submitJamaatTimings, { managerId: 'a', date: future, asr: '17:00' });
  display = await call(c.getDisplayedJamaatTiming, {}, future);
  assert.equal(display.body.data.dhuhr, '14:00');
  assert.equal(display.body.data.asr, '17:00');
  assert.equal(display.body.trustedManager.managerId, 'a');
  assert.equal(service.buildTimingUpdate({ fajr: null, dhuhr: '14:00' }).fajr, undefined);
});

test('Pakistan today locks passed stored prayers even if replacement is in the future', () => {
  const { service } = fixture();
  const original = Date.now;
  Date.now = () => Date.parse('2026-10-05T04:00:00Z'); // 09:00 Pakistan
  try {
    const date = service.validateSubmissionDate('2026-10-05');
    assert.throws(() => service.validatePrayerTimes(date, { fajr: '10:00' },
      { existingTimes: { fajr: '05:30' } }), /already passed/);
    assert.doesNotThrow(() => service.validatePrayerTimes(date, { dhuhr: '14:00' },
      { existingTimes: { fajr: '05:30' } }));
    assert.doesNotThrow(() => service.validatePrayerTimes(date, { fajr: '05:30' },
      { existingTimes: { fajr: '05:30' } }));
    assert.throws(() => service.validatePrayerTimes(date, { dhuhr: 'bad' }), /HH:MM/);
  } finally { Date.now = original; }
});

test('Pakistan calendar boundary is independent of server timezone', () => {
  const { service } = fixture();
  const original = Date.now;
  Date.now = () => Date.parse('2026-10-04T20:30:00Z'); // Oct 5 in Pakistan
  try {
    assert.doesNotThrow(() => service.validateSubmissionDate('2026-10-05'));
    assert.throws(() => service.validateSubmissionDate('2026-10-04'), /past date/);
  } finally { Date.now = original; }
});

test('today partial PUT from another manager retains passed public Fajr', async () => {
  const { service, controller: c, call, Timing } = fixture();
  const original = Date.now;
  Date.now = () => Date.parse('2026-10-05T04:00:00Z');
  try {
    await Timing.create({ mosque: 'mosque', manager: 'a',
      date: service.parseDateOnly('2026-10-05'), isActive: true,
      fajr: '05:30', dhuhr: '13:30', asr: '16:45', maghrib: '18:20', isha: '20:00' });
    const saved = await call(c.submitJamaatTimings,
      { managerId: 'b', date: '2026-10-05', dhuhr: '14:00' });
    assert.equal(saved.code, 201);
    const display = await call(c.getDisplayedJamaatTiming, {}, '2026-10-05');
    assert.equal(display.body.data.fajr, '05:30');
    assert.equal(display.body.data.dhuhr, '14:00');
    const rejected = await call(c.submitJamaatTimings,
      { managerId: 'b', date: '2026-10-05', fajr: '10:00' });
    assert.equal(rejected.code, 400);
    assert.equal((await call(c.getDisplayedJamaatTiming, {}, '2026-10-05')).body.data.fajr, '05:30');
  } finally { Date.now = original; }
});

test('display remains scoped to mosque/date and missing timings return 404', async () => {
  const { service, controller: c, call, Timing } = fixture();
  const future = new Date(Date.now() + 86400000 + 5 * 3600000).toISOString().slice(0, 10);
  await Timing.create({ mosque: 'other-mosque', manager: 'a',
    date: service.parseDateOnly(future), isActive: true, dhuhr: '14:00' });
  const missing = await call(c.getDisplayedJamaatTiming, {}, future);
  assert.equal(missing.code, 404);
});

test('legacy partial record displays latest edits while retaining Fajr from previous trusted source', async () => {
  const { service, controller: c, call, Timing, records } = fixture();
  const future = new Date(Date.now() + 86400000 + 5 * 3600000).toISOString().slice(0, 10);
  const date = service.parseDateOnly(future);
  await Timing.create({ mosque: 'mosque', manager: 'a', date, isActive: true,
    fajr: '05:30', dhuhr: '13:30', asr: '16:45', maghrib: '18:20', isha: '20:00' });
  await Timing.create({ mosque: 'mosque', manager: 'b', date, isActive: true,
    fajr: null, dhuhr: '09:40', asr: '11:40', maghrib: '14:15', isha: '17:40' });
  let display = await call(c.getDisplayedJamaatTiming, {}, future);
  assert.equal(display.body.trustedManager.managerId, 'b');
  assert.equal(display.body.data.fajr, '05:30');
  assert.equal(display.body.data.dhuhr, '09:40');
  assert.equal(records[1].fajr, null); // GET does not modify stored data.
  await call(c.submitJamaatTimings, { managerId: 'b', date: future, isha: '18:00' });
  display = await call(c.getDisplayedJamaatTiming, {}, future);
  assert.equal(display.body.data.fajr, '05:30');
  assert.equal(display.body.data.isha, '18:00');
  assert.equal(records[1].fajr, '05:30'); // Subsequent PUT saves a full snapshot.
});

test('registration schedule displays without any manager and supplies partial edit baseline', async () => {
  const future = new Date(Date.now() + 86400000 + 5 * 3600000).toISOString().slice(0, 10);
  const seed = {date: new Date(`${future}T00:00:00`), fajr:'05:00', dhuhr:'13:00', asr:'16:00', maghrib:'18:00', isha:'20:00'};
  const {controller:c,call} = fixture(seed);
  let display = await call(c.getDisplayedJamaatTiming, {}, future);
  assert.equal(display.code,200);
  assert.equal(display.body.trustedManager,null);
  assert.equal(display.body.data.fajr,'05:00');
  await call(c.submitJamaatTimings,{managerId:'a',date:future,dhuhr:'14:00'});
  display=await call(c.getDisplayedJamaatTiming,{},future);
  assert.equal(display.body.data.dhuhr,'14:00');
  assert.equal(display.body.data.fajr,'05:00');
});
test('registration schedule does not leak into another date',async()=>{
  const future = new Date(Date.now() + 86400000 + 5 * 3600000).toISOString().slice(0, 10);
  const {controller:c,call}=fixture({date:new Date('2020-01-01'),fajr:'05:00'});
  assert.equal((await call(c.getDisplayedJamaatTiming,{},future)).code,404);
});

test('Fajr PM and Dhuhr AM are rejected, but legacy period mistakes can be corrected today', () => {
  const {service} = fixture();
  const original = Date.now;
  Date.now = () => Date.parse('2026-10-06T04:18:00Z');
  try {
    const date = service.validateSubmissionDate('2026-10-06');
    assert.throws(() => service.validatePrayerTimes(date, {fajr:'17:08'}), /AM/);
    assert.throws(() => service.validatePrayerTimes(date, {dhuhr:'09:15'}), /PM/);
    assert.doesNotThrow(() => service.validatePrayerTimes(date, {fajr:'04:18'}, {existingTimes:{fajr:'17:08'}}));
    assert.doesNotThrow(() => service.validatePrayerTimes(date, {dhuhr:'13:15'}, {existingTimes:{dhuhr:'09:15'}}));
    assert.throws(() => service.validatePrayerTimes(date, {fajr:'04:18'}, {existingTimes:{fajr:'05:30'}}), /already passed/);
    assert.throws(() => service.validatePrayerTimes(date, {fajr:'04:18'}), /already passed/);
  } finally {Date.now = original;}
});
test('corrected legacy Fajr is immediately displayed and other prayers stay unchanged', async () => {
  const {service,controller:c,call,Timing} = fixture();
  const original = Date.now;
  Date.now = () => Date.parse('2026-10-06T04:18:00Z');
  try {
    const date = service.parseDateOnly('2026-10-06');
    await Timing.create({mosque:'mosque',manager:'a',date,isActive:true,fajr:'17:08',dhuhr:'13:15',asr:'16:00',maghrib:'18:00',isha:'20:00'});
    const response=await call(c.submitJamaatTimings,{managerId:'b',date:'2026-10-06',fajr:'04:18'});
    assert.equal(response.code,201);
    const display=await call(c.getDisplayedJamaatTiming,{},'2026-10-06');
    assert.equal(display.body.data.fajr,'04:18');
    assert.equal(display.body.data.dhuhr,'13:15');
    assert.equal(display.body.data.asr,'16:00');
  } finally {Date.now=original;}
});
