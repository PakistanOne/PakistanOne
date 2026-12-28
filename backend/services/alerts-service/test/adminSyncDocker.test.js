const assert = require('node:assert/strict');
const { randomBytes } = require('node:crypto');
const { test } = require('node:test');

test('shared moderation survives refresh and sign-in with two citizens and one admin', {
  skip: process.env.RUN_ISOLATED_ADMIN_SYNC !== '1',
}, async t => {
  assert.equal(process.env.MONGO_URI, 'mongodb://verify-mongo:27017/pakistanone_test_alerts');
  assert.ok(!process.env.GOOGLE_APPLICATION_CREDENTIALS);
  const mongoose = require('mongoose');
  const Announcement = require('../src/models/Announcement');
  const Interaction = require('../src/models/AlertInteraction');
  const gateway = 'http://api-gateway:3000';
  const authDb = await mongoose.createConnection('mongodb://verify-mongo:27017/pakistanone_test_auth').asPromise();
  t.after(() => authDb.close());
  await require('../src/config/db')();
  t.after(() => mongoose.disconnect());
  const stamp = Date.now();
  const password = randomBytes(18).toString('base64url');

  async function call(path, expected, { token, method = 'GET', body, key } = {}) {
    const response = await fetch(gateway + path, {
      method,
      headers: {
        ...(token && { Authorization: `Bearer ${token}` }),
        ...(body && { 'Content-Type': 'application/json' }),
        ...(key && { 'Idempotency-Key': key }),
      },
      ...(body && { body: JSON.stringify(body) }),
      signal: AbortSignal.timeout(10000),
    });
    assert.equal(response.status, expected, `${method} ${path}`);
    const data = await response.json();
    if (path.startsWith('/api/alerts/')) assert.equal(response.headers.get('cache-control'), 'no-store');
    return data;
  }

  const emails = ['author', 'reader', 'admin'].map(role => `${role}-${stamp}@example.invalid`);
  for (const email of emails) {
    await call('/api/auth/register', 201, {
      method: 'POST', body: { email, password, fullName: 'Admin sync fixture' },
    });
  }
  const promotion = await authDb.collection('users').updateOne({ email: emails[2] }, { $set: { role: 'admin' } });
  assert.equal(promotion.modifiedCount, 1);
  const signIn = email => call('/api/auth/login', 200, { method: 'POST', body: { email, password } });
  let [author, reader, admin] = await Promise.all(emails.map(signIn));
  assert.equal(admin.user.role, 'admin');
  const prefix = '/api/alerts';
  const announcements = `${prefix}/announcements`;
  const manage = `${prefix}/admin/announcements`;
  const location = 'viewerLat=34.16&viewerLng=73.22';
  const includes = (page, id) => page.data.some(record => record.id === id);
  const rows = async (path, session, id, expected) => {
    assert.equal(includes(await call(path, 200, session), id), expected, path);
  };

  for (const [kind, category, audience] of [
    ['information', 'community', 'everyone'],
    ['incident', 'road-closure', 'nearby'],
    ['incident', 'accident', 'nearby'],
    ['incident', 'fire', 'nearby'],
  ]) {
    const title = `Disposable ${category} ${stamp}`;
    const payload = {
      kind, category, audience, title, description: 'Synthetic verification fixture.',
      location: { latitude: 34.16, longitude: 73.22, radiusKm: 5 },
    };
    const response = await call(announcements, 201, {
      ...author, method: 'POST', key: `admin-sync-${category}-${stamp}`, body: payload,
    });
    const { id, status } = response.data;
    assert.equal(status, 'published');
    const search = `${announcements}?${location}&q=${encodeURIComponent(title)}`;
    const nearby = `${prefix}/nearby?${location}`;
    const mine = `${announcements}/mine`;
    const details = `${announcements}/${id}`;
    await rows(search, reader, id, true);
    await rows(nearby, reader, id, true);
    await rows(mine, author, id, true);
    await rows(manage, admin, id, true);
    await rows(`${manage}/pending`, admin, id, false);
    if (audience === 'nearby') await call(details, 404, reader);

    if (category === 'community') {
      const reported = await call(`${details}/reports?${location}`, 201, {
        ...reader, method: 'POST', body: { reason: 'spam', text: 'Disposable report' },
      });
      const reportId = reported.data.id;
      const reportQueue = `${prefix}/admin/reports`;
      await rows(`${reportQueue}?status=all`, admin, reportId, true);
      await rows(`${prefix}/activity/mine`, reader, reportId, true);
      await call(`${reportQueue}/${reportId}`, 403, { ...reader, method: 'DELETE' });
      await call(`${reportQueue}/${reportId}`, 200, { ...admin, method: 'DELETE' });
      await call(`${reportQueue}/${reportId}`, 404, { ...admin, method: 'DELETE' });
      await rows(`${reportQueue}?status=all`, admin, reportId, false);
      const removedReport = await Interaction.findById(reportId).lean();
      assert.equal(removedReport.adminRemovedBy, admin.user._id);
      reader = await signIn(emails[1]);
      await rows(`${prefix}/activity/mine`, reader, reportId, false);
      await call(`${details}?${location}`, 200, reader);
    }

    await call(`${manage}/${id}`, 403, { ...author, method: 'DELETE' });
    await call(`${manage}/${id}`, 200, { ...admin, method: 'DELETE' });
    [author, reader] = await Promise.all(emails.slice(0, 2).map(signIn));
    await rows(search, reader, id, false);
    await rows(nearby, reader, id, false);
    await rows(mine, author, id, false);
    await rows(manage, admin, id, false);
    await call(`${details}?${location}`, 404, reader);
    await call(`${details}?scope=mine`, 404, author);
  }

  const pending = await Announcement.collection.insertOne({
    ownerId: author.user._id, submissionKey: `pending-review-${stamp}`,
    kind: 'information', category: 'community', title: `Disposable pending review ${stamp}`,
    description: 'Existing pending state fixture.', status: 'pending', audience: 'everyone',
    createdAt: new Date(), updatedAt: new Date(), attachments: [],
  });
  const pendingId = String(pending.insertedId);
  await rows(`${manage}/pending`, admin, pendingId, true);
  await rows(manage, admin, pendingId, true);
  await call(`${announcements}/${pendingId}`, 404, reader);
  await call(`${manage}/${pendingId}`, 200, { ...admin, method: 'DELETE' });
  await rows(`${manage}/pending`, admin, pendingId, false);

  const blood = `${prefix}/blood/requests`;
  const bloodManage = `${prefix}/admin/blood-requests`;
  const created = await call(blood, 201, { ...author, method: 'POST', body: {
    clientId: String(stamp), group: 'A+', component: 'Whole blood', units: 1,
    hospital: 'Synthetic hospital', city: 'Abbottabad', deadline: new Date(stamp + 3600000).toISOString(),
  } });
  const bloodId = created.data.id;
  await rows(blood, reader, bloodId, true);
  await rows(`${bloodManage}?scope=active`, admin, bloodId, true);
  await call(`${bloodManage}/${bloodId}`, 403, { ...reader, method: 'DELETE' });
  await call(`${bloodManage}/${bloodId}`, 200, { ...admin, method: 'DELETE' });
  [author, reader] = await Promise.all(emails.slice(0, 2).map(signIn));
  await rows(`${blood}?scope=mine`, author, bloodId, false);
  await rows(blood, reader, bloodId, false);
  await rows(`${bloodManage}?scope=active`, admin, bloodId, false);
  await call(`${blood}/${bloodId}`, 404, reader);
});
