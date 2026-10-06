const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');

function fixture(manager, mosque = {}) {
  let query;
  const deps = {
    mongoose: { Types: { ObjectId: { isValid: id => id === 'mosque' || id === 'user' } } },
    '../models/Mosque': { findOne: () => ({ lean: async () => mosque }) },
    '../models/MosqueManager': { findOne: filter => {
      query = filter;
      return { lean: async () => manager };
    } }
  };
  const module = { exports: {} };
  const repoFile = path.join(__dirname, '../src/controllers/mosqueManagerController.js');
  const file = fs.existsSync(repoFile) ? repoFile : path.join(__dirname, 'mosqueManagerController.js');
  vm.runInNewContext(fs.readFileSync(file, 'utf8'), {
    module, require: id => deps[id], console
  });
  async function call(user = { id: 'user' }, mosqueId = 'mosque') {
    const res = { headers: {}, set(key, value) { this.headers[key] = value; },
      status(code) { this.code = code; return this; }, json(body) { this.body = body; return this; } };
    await module.exports.getMyMosqueManager({ params: { mosqueId }, user }, res);
    return res;
  }
  return { call, query: () => query };
}

test('existing registration is returned for authenticated user and selected mosque', async () => {
  const record = { _id: 'manager', status: 'approved', isActive: true };
  const f = fixture(record);
  const res = await f.call();
  assert.equal(res.code, 200);
  assert.equal(res.body.data, record);
  assert.equal(JSON.stringify(f.query()), JSON.stringify({ mosque: 'mosque', user: 'user' }));
  assert.equal(res.headers['Cache-Control'], 'no-store');
});

test('unregistered user gets null without creating registration', async () => {
  const res = await fixture(null).call();
  assert.equal(res.code, 200);
  assert.equal(res.body.data, null);
});

test('inactive registration is remembered without changing access status', async () => {
  const record = { _id: 'manager', status: 'rejected', isActive: false };
  const res = await fixture(record).call();
  assert.equal(res.body.data, record);
  assert.equal(res.body.data.isActive, false);
});

test('missing auth, invalid IDs and nonexistent mosque are rejected', async () => {
  assert.equal((await fixture(null).call(null)).code, 401);
  assert.equal((await fixture(null).call({ id: 'wrong' })).code, 400);
  assert.equal((await fixture(null).call({ id: 'user' }, 'wrong')).code, 400);
  assert.equal((await fixture(null, null).call()).code, 404);
});
