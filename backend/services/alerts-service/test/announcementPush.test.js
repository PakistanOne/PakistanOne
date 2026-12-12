const assert = require('node:assert/strict');
const { test } = require('node:test');
const Device = require('../src/models/AlertDevice');
const { recipientQuery, notificationData, sendBatch } = require('../src/services/announcementPush');

test('public pushes require opt-in and nearby pushes also require a fresh location inside the radius', () => {
  const now = new Date();
  const publicStages = recipientQuery({ audience: 'everyone', ownerId: 'publisher' }, now);
  assert.deepEqual(publicStages[1].$match.preferences.$elemMatch, { pushEnabled: true });
  assert.deepEqual(publicStages[2].$match, { ownerId: { $ne: 'publisher' } });
  const nearbyStages = recipientQuery({
    audience: 'nearby', location: { coordinates: [73, 34] }, radiusKm: 5,
  }, now);
  const criteria = nearbyStages[0].$match;
  assert.equal(criteria.nearbyExpiresAt.$gt, now);
  assert.deepEqual(criteria.nearbyLocation.$geoWithin.$centerSphere, [[73, 34], 5 / 6371.0088]);
  assert.deepEqual(nearbyStages[2].$match.preferences.$elemMatch, {
    pushEnabled: true, locationEnabled: true,
  });
});

test('notification payload includes the category and summary without private account IDs or coordinates', () => {
  const payload = notificationData({
    _id: 'test-id', category: 'missing-person', title: '  Person missing ',
    description: 'Important information. '.repeat(30), ownerId: 'private-owner',
    location: { label: 'Supply Chowk', coordinates: [73, 34] },
  });
  assert.equal(payload.categoryLabel, 'Missing person');
  assert.equal(payload.title, 'Person missing');
  assert.equal(payload.location, 'Supply Chowk');
  assert.equal(Array.from(payload.body).length, 220);
  assert.deepEqual(Object.keys(payload), ['alertId', 'category', 'title', 'categoryLabel', 'body', 'location']);
});

test('FCM delivery sends announcement data and removes an unregistered token', async t => {
  const devices = [{ _id: 'valid-token', ownerId: 'one' }, { _id: 'old-token', ownerId: 'two' }];
  const auth = { getProjectId: async () => 'test-project', getAccessToken: async () => 'test-authorization' };
  const data = { alertId: 'test-alert', category: 'medical', title: 'Test headline' };
  const requests = [];
  t.mock.method(global, 'fetch', async (url, options) => {
    const { message } = JSON.parse(options.body);
    requests.push({ url, message });
    if (message.token === 'valid-token') return { ok: true, json: async () => ({ name: 'test-message' }) };
    return { ok: false, json: async () => ({ error: { details: [{ errorCode: 'UNREGISTERED' }] } }) };
  });
  const remove = t.mock.method(Device, 'deleteOne', async () => ({}));
  assert.deepEqual(await sendBatch(auth, devices, data, 60_000), { accepted: 1, retry: false });
  assert.equal(requests[0].url, 'https://fcm.googleapis.com/v1/projects/test-project/messages:send');
  assert.deepEqual(requests[0].message, {
    token: 'valid-token', data, android: { priority: 'high', ttl: '60s' },
  });
  assert.deepEqual(remove.mock.calls[0].arguments[0], { _id: 'old-token', ownerId: 'two' });
});
