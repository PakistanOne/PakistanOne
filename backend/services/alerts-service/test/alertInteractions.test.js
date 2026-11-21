const assert = require('node:assert/strict');
const { test } = require('node:test');
const { Types } = require('mongoose');
const Announcement = require('../src/models/Announcement');
const Interaction = require('../src/models/AlertInteraction');
const service = require('../src/services/alertInteractions');

test('interactions require visibility and private response lists require ownership', async t => {
  const id = String(new Types.ObjectId());
  const aggregate = t.mock.method(Announcement, 'aggregate', async () => []);
  await assert.rejects(service.create('reader', 'tip', { text: 'Private' }, id, {}), { status: 404 });
  await assert.rejects(service.responses(id, {}, { id: 'reader' }), { status: 404 });
  assert.equal(aggregate.mock.calls[0].arguments[0][1].$match.audience, 'everyone');
  assert.deepEqual(aggregate.mock.calls[1].arguments[0][1], { $match: { ownerId: 'reader' } });
});

test('votes, acknowledgments and reports retry by stable unique key', async t => {
  const _id = new Types.ObjectId();
  t.mock.method(Announcement, 'aggregate', async () => [{ _id, ownerId: 'publisher', kind: 'response' }]);
  const rows = new Map();
  t.mock.method(Interaction, 'create', async data => {
    if (rows.has(data.dedupeKey)) throw Object.assign(new Error('duplicate'), { code: 11000 });
    const row = { ...data, id: data.kind };
    rows.set(data.dedupeKey, row);
    return row;
  });
  t.mock.method(Interaction, 'findOne', filter => ({ read: async () => rows.get(filter.dedupeKey) }));
  for (const kind of ['helpful', 'acknowledgment', 'report']) {
    const body = kind === 'report' ? { reason: 'fake' } : {};
    const first = await service.create('reader', kind, body, String(_id), {});
    const replay = await service.create('reader', kind, body, String(_id), {});
    assert.equal(replay.created, false);
    assert.deepEqual(first.data, replay.data);
    assert.equal(replay.data.actorId, undefined);
  }
  assert.equal(rows.size, 3);
});
