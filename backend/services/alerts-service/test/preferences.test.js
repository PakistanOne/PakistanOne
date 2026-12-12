const assert = require('node:assert/strict');
const { test } = require('node:test');
const preferences = require('../src/models/AlertPreferences');
const devices = require('../src/models/AlertDevice');
const { Profile: bloodProfiles } = require('../src/models/BloodRequest');
const router = require('../src/routes/preferencesRoutes');

const accountId = 'test-account';
const token = 'sample-firebase-token-123456';

async function invoke(method, path, body) {
  const route = router.stack.find(layer => layer.route?.path === path && layer.route.methods[method]).route;
  const res = {
    code: 200, set() {}, status(code) { this.code = code; return this; },
    json(payload) { this.payload = payload; return this; },
  };
  await route.stack.at(-1).handle({ get: () => 'Bearer test-session', body }, res);
  return res;
}

test('device registration observes opt-in and unregister is scoped to the authenticated owner', async t => {
  t.mock.method(global, 'fetch', async () => ({
    ok: true, json: async () => ({ id: accountId, role: 'student' }),
  }));
  let enabled = false;
  let bloodEnabled = false;
  t.mock.method(bloodProfiles, 'exists', async () => bloodEnabled);
  t.mock.method(preferences, 'findById', async () => ({ pushEnabled: enabled }));
  t.mock.method(preferences, 'exists', async () => enabled);
  const update = t.mock.method(devices, 'updateOne', async () => ({}));
  const remove = t.mock.method(devices, 'deleteOne', async () => ({}));
  assert.equal((await invoke('put', '/devices', { token })).code, 409);
  assert.equal(update.mock.callCount(), 0);
  enabled = true;
  assert.equal((await invoke('put', '/devices', { token })).payload.data.registered, true);
  assert.deepEqual(update.mock.calls[0].arguments[1], {
    $set: { ownerId: accountId }, $unset: { nearbyLocation: 1, nearbyExpiresAt: 1 },
  });
  enabled = false;
  bloodEnabled = true;
  assert.equal((await invoke('put', '/devices', { token })).payload.data.registered, true);
  assert.equal((await invoke('delete', '/devices', { token })).payload.data.registered, false);
  assert.deepEqual(remove.mock.calls[0].arguments[0], { _id: token, ownerId: accountId });
});

test('registration saves a short-lived nearby location only when permitted', async t => {
  t.mock.method(global, 'fetch', async () => ({
    ok: true, json: async () => ({ id: accountId, role: 'student' }),
  }));
  t.mock.method(preferences, 'findById', async () => ({ pushEnabled: true, locationEnabled: true }));
  t.mock.method(preferences, 'exists', async () => true);
  const update = t.mock.method(devices, 'updateOne', async () => ({}));
  assert.equal((await invoke('put', '/devices', { token, location: { latitude: 99, longitude: 73 } })).code, 400);
  assert.equal(update.mock.callCount(), 0);
  const start = Date.now();
  assert.equal((await invoke('put', '/devices', { token, location: { latitude: 34, longitude: 73 } })).code, 200);
  const values = update.mock.calls[0].arguments[1].$set;
  assert.deepEqual(values.nearbyLocation, { type: 'Point', coordinates: [73, 34] });
  assert.ok(values.nearbyExpiresAt.getTime() >= start + 86_400_000);
});
