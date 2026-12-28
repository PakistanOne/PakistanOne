const assert = require('node:assert/strict');
const { test } = require('node:test');
const alerts = require('../services/alerts-service/src/routes/alertsRoutes');
const blood = require('../services/alerts-service/src/routes/bloodRoutes');
const islamic = require('../services/islamic-service/src/routes/mosqueManagerRoutes');
const Announcement = require('../services/alerts-service/src/models/Announcement');
const { BloodRequest } = require('../services/alerts-service/src/models/BloodRequest');
const MosqueManager = require('../services/islamic-service/src/models/MosqueManager');

const id = '100000000000000000000001';
const actor = '100000000000000000000002';

function handler(router, path, method) {
  const match = router.stack.find(({ route }) => route?.path === path && route.methods[method]);
  assert.ok(match, method + ' ' + path);
  return match.route.stack[0].handle;
}

async function invoke(action, access, params = {}, query = {}) {
  const res = {
    statusCode: 200,
    set() {},
    status(status) { this.statusCode = status; return this; },
    json(body) { this.body = body; return this; },
  };
  await action({ get: () => access && 'Bearer ' + access, params, query }, res);
  return res;
}

test('moderation routes verify current role and remove only the requested record', async t => {
  t.mock.method(global, 'fetch', async (_url, request) => {
    const token = request.headers.Authorization;
    return Response.json({ id: actor, role: token === 'Bearer admin' ? 'admin' : 'student' });
  });
  const cases = [
    [alerts, '/admin/announcements', Announcement, 'title', update => {
      assert.equal(update.$set.status, 'archived');
      assert.equal(update.$push.audit.actorId, actor);
      assert.equal(update.$unset.pushAfter, 1);
    }],
    [blood, '/admin/blood-requests', BloodRequest, 'hospital', update => {
      assert.equal(update.$set.status, 'cancelled');
      assert.equal(update.$set.adminRemovedBy, actor);
      assert.deepEqual(update.$unset, { donorAfter: 1, widerAfter: 1, shareAfter: 1 });
    }],
    [islamic, '/admin/mosque-managers', MosqueManager, 'name', update => {
      assert.equal(update.$set.isActive, false);
      assert.equal(update.$set.adminRemovedBy, actor);
    }],
  ];
  for (const [router, path, model, field, checkUpdate] of cases) {
    let removed = false;
    const update = t.mock.method(model, 'findOneAndUpdate', (filter, patch) => {
      assert.equal(filter._id, id);
      checkUpdate(patch);
      if (removed) return null;
      removed = true;
      return { _id: id };
    });
    const find = t.mock.method(model, 'find', () => ({
      select(fields) {
        assert.ok(fields.split(' ').includes(field));
        assert.doesNotMatch(fields, /\b(contact|owner|user|offers)\b/);
        return this;
      },
      sort() { return this; },
      limit() { return this; },
      populate() { return this; },
      lean: async () => removed ? [] : [{ _id: id, [field]: 'Example' }],
    }));
    const list = handler(router, path, 'get');
    const remove = handler(router, path + '/:recordId', 'delete');
    assert.equal((await invoke(list, 'citizen')).statusCode, 403);
    assert.equal(find.mock.callCount(), 0);
    assert.equal((await invoke(remove, undefined, { recordId: id })).statusCode, 401);
    assert.equal((await invoke(remove, 'citizen', { recordId: id })).statusCode, 403);
    assert.equal((await invoke(remove, 'admin', { recordId: 'invalid' })).statusCode, 400);
    assert.equal(update.mock.callCount(), 0);
    assert.equal((await invoke(list, 'admin')).body.data[0].id, id);
    assert.deepEqual((await invoke(remove, 'admin', { recordId: id })).body.data, { id });
    assert.deepEqual((await invoke(list, 'admin')).body.data, []);
    assert.equal((await invoke(remove, 'admin', { recordId: id })).statusCode, 404);
  }
});

test('a removed blood request cannot be opened by its old reference', async t => {
  t.mock.method(global, 'fetch', async () => Response.json({ id: actor, role: 'student' }));
  t.mock.method(BloodRequest, 'findById', () => ({
    lean: async () => ({ adminRemovedAt: new Date(), status: 'cancelled' }),
  }));
  const detail = handler(blood, '/blood/requests/:id', 'get');
  assert.equal((await invoke(detail, 'citizen', { id })).statusCode, 404);
});

test('only an admin can hide the complete history and the active scope is excluded', async t => {
  t.mock.method(global, 'fetch', async (_url, request) => Response.json({
    id: actor,
    role: request.headers.Authorization === 'Bearer admin' ? 'admin' : 'student',
  }));
  const update = t.mock.method(BloodRequest, 'updateMany', async (filter, patch) => {
    assert.deepEqual(filter.adminRemovedAt, { $exists: false });
    assert.deepEqual(filter.$or[0], { status: { $ne: 'open' } });
    assert.ok(filter.$or[1].deadline.$lte instanceof Date);
    assert.equal(patch.$set.adminRemovedBy, actor);
    assert.deepEqual(patch.$unset, { donorAfter: 1, widerAfter: 1, shareAfter: 1 });
    return { modifiedCount: 2 };
  });
  const deleteHistory = handler(blood, '/admin/blood-requests/history', 'delete');
  assert.equal((await invoke(deleteHistory, 'citizen')).statusCode, 403);
  assert.equal(update.mock.callCount(), 0);
  assert.deepEqual((await invoke(deleteHistory, 'admin')).body.data, { removed: 2 });
});
