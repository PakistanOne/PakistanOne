const test = require('node:test');
const assert = require('node:assert/strict');
const mongoose = require('mongoose');
const Mosque = require('../src/models/Mosque');
const { registerMosque } = require('../src/controllers/mosqueController');

async function call(extra = {}) {
  const res = { status(code) { this.code = code; return this; },
    json(data) { this.body = data; return this; } };
  await registerMosque({
    user: { id: new mongoose.Types.ObjectId().toString() },
    body: { name: 'Test Mosque', latitude: 34, longitude: 73, ...extra }
  }, res);
  return res;
}

test('registering a mosque cannot create an unverified manager or publish submitted timings', async t => {
  t.mock.method(Mosque, 'findOne', async () => null);
  t.mock.method(Mosque, 'create', async data => data);
  const result = await call({ registerAsManager: true, timings: { fajr: '05:00' } });
  assert.equal(result.code, 201);
  assert.equal(result.body.managerRegistration.isRegistered, false);
  assert.equal(result.body.data.initialJamaatTimings, undefined);
  assert.equal(result.body.data.verificationStatus, 'pending');
  assert.equal(result.body.data.isActive, false);
  assert.deepEqual(result.body.data.location.coordinates, [73, 34]);
});

test('registration still rejects missing coordinates and nearby duplicates', async t => {
  t.mock.method(Mosque, 'findOne', async () => ({ name: 'Existing Mosque' }));
  assert.equal((await call({ latitude: undefined })).code, 400);
  assert.equal((await call()).code, 409);
});
