const assert = require('node:assert/strict');
const http = require('node:http');
const os = require('node:os');
const path = require('node:path');
const { test } = require('node:test');
const { once } = require('node:events');
const express = require('express');

const authRoot = '../../auth-service/src/';
const identityRoot = '../../identity-service/';
const authUsers = require(authRoot + 'models/User');
const identityDocuments = require(identityRoot + 'models/IdentityDocument');
const identityCloud = require(identityRoot + 'services/cloudinaryDocumentService');
const jwt = require('node:module').createRequire(require.resolve(authRoot + 'routes/authRoutes'))('jsonwebtoken');
const Announcement = require('../src/models/Announcement');
const Interaction = require('../src/models/AlertInteraction');
const VerificationNetwork = require('../src/models/VerificationNetwork');
const { BloodRequest } = require('../src/models/BloodRequest');
const MosqueManager = require('../../islamic-service/src/models/MosqueManager');
const Mosque = require('../../islamic-service/src/models/Mosque');
const ServiceRequest = require(authRoot + 'models/ServiceRequest');

test('real gateway forwards CNIC review, announcement submission, moderation and sharing over local HTTP', async t => {
  const originalEnv = {};
  const servers = [];
  const pipes = new Map();
  const originalRequest = http.request;
  const owner = '100000000000000000000001';
  const admin = '100000000000000000000002';
  const recipient = '100000000000000000000003';
  const documentId = '200000000000000000000001';
  let reviewerRole = 'admin';
  let document;
  const secret = 'isolated-gateway-smoke-fixture';

  const setEnv = (name, value) => {
    originalEnv[name] = process.env[name];
    process.env[name] = value;
  };
  t.after(async () => {
    await Promise.all(servers.map(server => new Promise(resolve => {
      server.close(resolve);
      server.closeAllConnections();
    })));
    for (const [name, value] of Object.entries(originalEnv)) {
      if (value === undefined) delete process.env[name];
      else process.env[name] = value;
    }
  });

  async function listen(app, label) {
    const name = `pakistanone-alerts-${process.pid}-${label}`;
    const socket = process.platform === 'win32'
      ? `\\\\.\\pipe\\${name}` : path.join(os.tmpdir(), `${name}.sock`);
    const server = app.listen(socket);
    servers.push(server);
    await once(server, 'listening');
    return socket;
  }

  function request(socketPath, route, { method = 'GET', headers = {}, body } = {}) {
    return new Promise((resolve, reject) => {
      const req = originalRequest({ socketPath, path: route, method, headers }, res => {
        const chunks = [];
        res.on('data', chunk => chunks.push(chunk));
        res.on('end', () => resolve(new Response(Buffer.concat(chunks), { status: res.statusCode })));
      });
      req.on('error', reject);
      req.end(body);
    });
  }

  setEnv('JWT_SECRET', secret);
  setEnv('AUTH_SERVICE_URL', 'http://127.0.0.1:33000');
  setEnv('IDENTITY_SERVICE_URL', 'http://127.0.0.1:33002');
  setEnv('ALERTS_SERVICE_URL', 'http://127.0.0.1:33007');
  setEnv('ISLAMIC_SERVICE_URL', 'http://127.0.0.1:33006');
  t.mock.method(http, 'request', (options, callback) =>
    originalRequest({ ...options, socketPath: pipes.get(String(options.port)) }, callback));
  t.mock.method(global, 'fetch', (url, options) => {
    const target = new URL(url);
    return request(pipes.get(target.port), target.pathname, options);
  });
  t.mock.method(authUsers, 'findById', id => ({ select: async () =>
    [owner, admin, recipient].includes(id) ? { _id: id, role: id === admin ? reviewerRole : 'student' } : null }));
  const query = result => ({
    sort() { return this; }, select() { return this; }, limit() { return this; }, lean: async () => result(),
  });
  t.mock.method(identityDocuments, 'findOne', filter => query(() =>
    filter.userId === owner ? document
      : filter.userId === recipient ? { cnicReview: { status: 'approved' } } : null));
  t.mock.method(identityDocuments, 'find', () => query(() => [document]));
  t.mock.method(identityCloud, 'reviewDownloadUrl', () => 'https://example.invalid/synthetic-cnic');
  t.mock.method(identityDocuments, 'updateOne', async (filter, { $set }) => {
    if (!document || String(filter._id) !== documentId) return { modifiedCount: 0 };
    if ($set.cnicReview && !document.cnicReview) {
      document.cnicReview = $set.cnicReview;
      return { modifiedCount: 1 };
    }
    if (document.cnicReview?.status === 'pending' && filter.userId?.$ne === admin) {
      document.cnicReview.status = $set['cnicReview.status'];
      return { modifiedCount: 1 };
    }
    return { modifiedCount: 0 };
  });

  const auth = express();
  auth.use('/api/auth', require(authRoot + 'routes/authRoutes'));
  pipes.set('33000', await listen(auth, 'auth'));
  const identity = express();
  identity.use(express.json());
  identity.use('/identity', require(identityRoot + 'routes/eIdentityRoutes').identityRouter);
  pipes.set('33002', await listen(identity, 'identity'));
  pipes.set('33007', await listen(require('../server'), 'alerts'));
  const islamic = express();
  islamic.use(express.json());
  islamic.use('/api/islamic', require('../../islamic-service/src/routes/mosqueManagerRoutes'));
  pipes.set('33006', await listen(islamic, 'islamic'));
  const gateway = await listen(require('../../../api-gateway/server'), 'gateway');
  const bearer = id => `Bearer ${jwt.sign({ id, role: 'admin' }, secret, { expiresIn: '5m' })}`;
  const check = async (route, expected, user, method = 'GET', data, key) => {
    const body = data === undefined ? undefined : JSON.stringify(data);
    const response = await request(gateway, route, { method, body, headers: {
      ...(user && { Authorization: bearer(user) }),
      ...(key && { 'Idempotency-Key': key }),
      ...(body && { 'Content-Type': 'application/json', 'Content-Length': Buffer.byteLength(body) }),
    } });
    assert.equal(response.status, expected, `${method} ${route}`);
    return response;
  };
  const access = '/api/alerts/access';
  const review = '/identity/cnic-review';
  const decision = `${review}/${documentId}`;
  await check(access, 401);
  await check('/api/alerts/map', 401);
  await check('/api/alerts/safety-network', 401);
  await check('/api/alerts/preferences', 401);
  assert.equal((await (await check(access, 200, owner)).json()).status, 'allowed');
  assert.equal((await (await check(review, 409, owner, 'POST')).json()).status, 'missing');
  document = { _id: documentId, userId: owner, files: [{}] };
  assert.equal((await (await check(access, 200, owner)).json()).status, 'allowed');
  assert.equal((await (await check(review, 200, owner, 'POST')).json()).status, 'pending');
  assert.equal((await (await check(access, 200, owner)).json()).status, 'allowed');
  await check(decision, 403, owner, 'PATCH', { status: 'approved' });
  assert.equal((await (await check(`${review}/pending`, 200, admin)).json()).data[0].userId, owner);
  reviewerRole = 'student';
  await check(decision, 403, admin, 'PATCH', { status: 'approved' });
  reviewerRole = 'admin';
  await check(decision, 200, admin, 'PATCH', { status: 'approved' });
  assert.equal((await (await check(access, 200, owner)).json()).status, 'allowed');

  const records = new Map();
  let reviewerNominated = true;
  t.mock.method(VerificationNetwork, 'exists', async filter =>
    reviewerNominated && filter._id === owner && filter['members.accountId'] === recipient);
  t.mock.method(Announcement, 'findOne', filter => {
    if (filter._id) return { lean: async () => {
      const row = records.get(String(filter._id));
      return row?.status === filter.status ? row : null;
    } };
    return Promise.resolve([...records.values()].find(row =>
      row.ownerId === filter.ownerId && row.submissionKey === filter.submissionKey));
  });
  t.mock.method(Announcement, 'create', async fields => {
    const row = { ...fields, id: String(fields._id) };
    records.set(row.id, row);
    return row;
  });
  t.mock.method(Announcement, 'findOneAndUpdate', async (filter, update) => {
    const row = records.get(String(filter._id));
    if (!row) return null;
    if (typeof filter.ownerId === 'string' && row.ownerId !== filter.ownerId) return null;
    if (row.ownerId === filter.ownerId?.$ne || !(filter.status.$in ?? [filter.status]).includes(row.status)) return null;
    const fields = { ...update.$set };
    for (const key of Object.keys(fields)) {
      if (!key.startsWith('verificationVotes.')) continue;
      row.verificationVotes ??= {};
      row.verificationVotes[key.split('.')[1]] = fields[key];
      delete fields[key];
    }
    return Object.assign(row, fields);
  });
  t.mock.method(Announcement, 'aggregate', async pipeline => {
    const audience = pipeline.find(stage => stage.$match?.status === 'published' || stage.$match?.ownerId);
    const lookup = pipeline.find(stage => stage.$match?._id);
    if (!lookup) {
      assert.equal(audience.$match.audience, 'everyone');
      return [...records.values()].filter(row => row.status === 'published' && row.audience === 'everyone');
    }
    const row = records.get(String(lookup.$match._id));
    if (!row) return [];
    if (audience.$match.ownerId) return row.ownerId === audience.$match.ownerId ? [row] : [];
    if (audience.$match.$or) {
      const distance = pipeline.find(stage => stage.$match?.$or?.[1]?.$expr);
      assert.deepEqual(distance.$match.$or[1].$expr, { $lte: ['$viewerDistanceKm', '$radiusKm'] });
      return row.status === 'published' ? [row] : [];
    }
    return row.status === audience.$match.status &&
        row.audience === audience.$match.audience && row.publishedAt instanceof Date ? [row] : [];
  });
  t.mock.method(Interaction, 'create', async fields => ({ ...fields, id: 'test-comment' }));
  const base = '/api/alerts/announcements';
  const fixtures = [
    { kind: 'information', category: 'weather', audience: 'everyone',
      location: { latitude: 34, longitude: 73 } },
    { kind: 'response', category: 'lost-item', audience: 'nearby',
      location: { latitude: 34, longitude: 73, radiusKm: 5 } },
  ];
  for (const fixture of fixtures) {
    const body = { title: 'Synthetic smoke test', description: 'No real event', ...fixture };
    const key = `test-${fixture.kind}`;
    const created = (await (await check(base, 201, owner, 'POST', body, key)).json()).data;
    assert.equal(created.status, 'published');
    const replay = (await (await check(base, 200, owner, 'POST', body, key)).json()).data;
    assert.equal(replay.id, created.id);
    if (fixture.kind === 'information') {
      records.get(created.id).status = 'pending';
      const resumed = (await (await check(base, 200, owner, 'POST', body, key)).json()).data;
      assert.equal(resumed.status, 'published');
      assert.equal(resumed.id, created.id);
    }
    const path = `${base}/${created.id}`;
    await check(`${path}?scope=mine`, 200, owner);
    const moderation = `/api/alerts/admin/announcements/${created.id}/review`;
    await check(moderation, 403, owner, 'PATCH', { status: 'published' });
    await check(moderation, 409, admin, 'PATCH', { status: 'published' });
    await check(path, fixture.audience === 'everyone' ? 200 : 404, owner);
    await check(`${path}/share`, fixture.audience === 'everyone' ? 200 : 404);
    await check(`${path}/comments`, fixture.audience === 'everyone' ? 201 : 404,
      owner, 'POST', { text: 'Synthetic test comment' });
    if (fixture.kind === 'response') {
      const privateReview = `${path}?scope=review`;
      await check(privateReview, 404, admin);
      const reviewDetail = (await (await check(privateReview, 200, recipient)).json()).data;
      assert.equal(reviewDetail.canReview, true);
      assert.equal(reviewDetail.ownerId, undefined);
      const verification = `${path}/verification`;
      await check(verification, 404, owner, 'PUT', { vote: 'confirmed' });
      await check(verification, 404, admin, 'PUT', { vote: 'rejected' });
      await check(verification, 200, recipient, 'PUT', { vote: 'unsure' });
      await check(verification, 200, recipient, 'PUT', { vote: 'confirmed' });
      const ownerDetail = (await (await check(`${path}?scope=mine`, 200, owner)).json()).data;
      assert.deepEqual(ownerDetail.verification, { confirmed: 1, unsure: 0, rejected: 0 });
      assert.equal(ownerDetail.verificationVotes, undefined);
      reviewerNominated = false;
      await check(privateReview, 404, recipient);
      await check(verification, 404, recipient, 'PUT', { vote: 'rejected' });
      await check(`${path}/tips`, 404, recipient, 'POST', { text: 'Synthetic test tip' });
      const location = '?viewerLat=34&viewerLng=73';
      await check(`${path}/tips${location}`, 403, owner, 'POST', { text: 'Synthetic owner tip' });
      const tip = await check(`${path}/tips${location}`, 201, recipient, 'POST', { text: 'Synthetic test tip' });
      assert.equal((await tip.json()).data.actorId, undefined);
      await check(`${path}/responses`, 404, recipient);
    }
  }
  const map = (await (await check('/api/alerts/map', 200, owner)).json()).data;
  const nearby = (await (await check('/api/alerts/nearby', 200, owner)).json()).data;
  assert.equal(map.length, 1);
  assert.deepEqual(map.map(row => row.id), nearby.map(row => row.id));
  await check(`${base}/${map[0].id}`, 200, owner);
  const alertRemoval = `/api/alerts/admin/announcements/${map[0].id}`;
  await check(alertRemoval, 403, owner, 'DELETE');
  await check(alertRemoval, 200, admin, 'DELETE');
  await check(`${base}/${map[0].id}`, 404, recipient);
  assert.equal(records.get(map[0].id).status, 'archived');

  let removedBlood;
  let removedManager;
  t.mock.method(BloodRequest, 'findOneAndUpdate', async (filter, update) => {
    assert.equal(filter._id, documentId);
    removedBlood = update.$set;
    return { _id: documentId };
  });
  t.mock.method(MosqueManager, 'findOneAndUpdate', async (filter, update) => {
    assert.deepEqual(filter, { _id: documentId, isActive: true });
    removedManager = update.$set;
    return { _id: documentId };
  });
  for (const path of [
    `/api/alerts/admin/blood-requests/${documentId}`,
    `/api/islamic/admin/mosque-managers/${documentId}`,
  ]) {
    await check(path, 401, undefined, 'DELETE');
    await check(path, 403, owner, 'DELETE');
    await check(path, 200, admin, 'DELETE');
  }
  assert.equal(removedBlood.status, 'cancelled');
  assert.equal(removedBlood.adminRemovedBy, admin);
  assert.equal(removedManager.isActive, false);
  assert.equal(removedManager.adminRemovedBy, admin);
  const suggestions = '/api/auth/admin/service-requests';
  t.mock.method(ServiceRequest, 'find', () => query(() => [
    { _id: documentId, title: 'Test suggestion', description: 'A new service' },
  ]));
  await check(suggestions, 403, owner);
  assert.equal((await (await check(suggestions, 200, admin)).json()).data[0].title, 'Test suggestion');

  const mosques = '/api/islamic/admin/mosques';
  let pending = true;
  t.mock.method(Mosque, 'find', filter => {
    assert.deepEqual(filter, { verificationStatus: 'pending', isActive: false });
    return query(() => pending ? [{ _id: documentId, name: 'Test mosque' }] : []);
  });
  t.mock.method(Mosque, 'findOneAndUpdate', async (filter, update) => {
    assert.deepEqual(filter, { _id: documentId, verificationStatus: 'pending', isActive: false });
    assert.equal(update.$set.isActive, true);
    assert.equal(update.$set.reviewedBy, admin);
    if (!pending) return null;
    pending = false;
    return { _id: documentId };
  });
  await check(mosques, 403, owner);
  assert.equal((await (await check(mosques, 200, admin)).json()).data.length, 1);
  await check(`${mosques}/${documentId}`, 403, owner, 'PATCH', { status: 'verified' });
  await check(`${mosques}/${documentId}`, 200, admin, 'PATCH', { status: 'verified' });
  assert.equal((await (await check(mosques, 200, admin)).json()).data.length, 0);
  pipes.set('33007', `${pipes.get('33007')}-unavailable`);
  await check(access, 503, owner);
});
