const assert = require('node:assert/strict');
const { test } = require('node:test');
const { Types } = require('mongoose');
const Announcement = require('../src/models/Announcement');
const discovery = require('../src/services/announcementDiscovery');

const id = new Types.ObjectId();
const position = { viewerLat: '34', viewerLng: '73' };

test('discovery, detail and evidence use identical audience predicates', async t => {
  const calls = [];
  t.mock.method(Announcement, 'aggregate', async pipeline => {
    calls.push(pipeline);
    return [];
  });
  for (const query of [{}, position]) {
    calls.length = 0;
    for (const view of ['map', 'nearby', 'feed']) await discovery.discover(query, view);
    await assert.rejects(discovery.detail(String(id), query), { status: 404 });
    await assert.rejects(discovery.media(String(id), '0', query), { status: 404 });

    const predicates = pipeline => {
      const start = pipeline.findIndex(stage => stage.$match?.status === 'published');
      assert.ok(start >= 0, 'approved publication is required');
      return pipeline.slice(start, start + (query.viewerLat ? 3 : 1));
    };
    const expected = predicates(calls[0]);
    for (const call of calls.slice(1)) assert.deepEqual(predicates(call), expected);
    assert.deepEqual(expected[0].$match.publishedAt, { $type: 'date' });
    if (query.viewerLat) {
      assert.deepEqual(expected[2].$match.$or[1].$expr, { $lte: ['$viewerDistanceKm', '$radiusKm'] });
    } else {
      assert.equal(expected[0].$match.audience, 'everyone');
    }
  }
});

test('area browsing never substitutes its center for viewer location', async t => {
  const aggregate = t.mock.method(Announcement, 'aggregate', async () => []);
  await discovery.discover({
    centerLat: '34', centerLng: '73', radiusKm: '5', bounds: '10,170,20,-170',
    q: 'A+B', category: 'weather,safety',
  }, 'map');
  const [pipeline] = aggregate.mock.calls[0].arguments;
  assert.equal(pipeline[1].$match.audience, 'everyone');
  const [bounds, category, search] = pipeline[0].$match.$and;
  assert.deepEqual(bounds.$or, [
    { 'location.coordinates.0': { $gte: 170 } },
    { 'location.coordinates.0': { $lte: -170 } },
  ]);
  assert.deepEqual(category.category.$in, ['weather', 'safety']);
  assert.ok(search.$or[0].title.test('A+B'));
  assert.ok(!search.$or[0].title.test('AAB'));
  await assert.rejects(discovery.discover({ viewerLat: '34' }, 'nearby'), { status: 400 });
  await assert.rejects(discovery.discover({ bounds: '20,73,10,74' }, 'map'), { status: 400 });
  await assert.rejects(discovery.discover({ ...position, radiusKm: '101' }, 'map'), { status: 400 });
  assert.equal(aggregate.mock.callCount(), 1);
});

test('public share omits identity, media and location and requires approved everyone visibility', async t => {
  const record = {
    _id: id, title: 'Road closed', description: 'Use another route', audience: 'everyone',
    status: 'published', anonymous: true, ownerId: 'private-owner', reviewedBy: 'private-admin',
    reviewedAt: new Date(), publishedAt: new Date(), location: { coordinates: [73, 34] },
    attachments: [{ publicId: 'private-key', resourceType: 'image' }],
  };
  const aggregate = t.mock.method(Announcement, 'aggregate', async () => [record]);
  const share = await discovery.share(String(id));
  assert.deepEqual(share, { id: String(id), title: record.title, text: 'Road closed\nUse another route' });
  const [pipeline] = aggregate.mock.calls[0].arguments;
  assert.equal(pipeline[1].$match.status, 'published');
  assert.equal(pipeline[1].$match.audience, 'everyone');
  const detail = await discovery.detail(String(id), {});
  assert.equal(detail.ownerId, undefined);
  assert.equal(detail.reviewedBy, undefined);
  assert.equal(detail.media[0].publicId, undefined);
  assert.equal(detail.canShare, true);
  await discovery.detail(String(id), {}, 'private-owner');
  assert.deepEqual(aggregate.mock.calls[2].arguments[0][1], { $match: { ownerId: 'private-owner' } });
});

test('discovery returns a cursor from the last emitted record', async t => {
  const records = [new Types.ObjectId(), new Types.ObjectId()].map(_id => ({ _id })).reverse();
  t.mock.method(Announcement, 'aggregate', async () => records);
  const results = await discovery.discover({ limit: '1' }, 'feed');
  assert.equal(results.data.length, 1);
  assert.equal(results.nextCursor, results.data[0].id);
  assert.equal(results.area, 'public-fallback');
});

test('the signed-in author can list published posts without GPS or a matching map area', async t => {
  const ownerId = 'test-owner';
  const record = {
    _id: id, ownerId, kind: 'response', category: 'lost-item',
    audience: 'nearby', status: 'published', publishedAt: new Date(),
  };
  const aggregate = t.mock.method(Announcement, 'aggregate', async () => [record]);
  const query = { centerLat: '34', centerLng: '73' };
  const nearby = await discovery.discover(query, 'nearby', ownerId);
  assert.equal(nearby.data[0].isOwn, true);
  assert.equal(nearby.data[0].ownerId, undefined);
  const [filters, visibility, , area] = aggregate.mock.calls[0].arguments[0];
  assert.deepEqual(filters.$match.$and[0].$or[1], { ownerId });
  assert.deepEqual(visibility.$match.$or, [{ audience: 'everyone' }, { ownerId }]);
  assert.equal(visibility.$match.status, 'published');
  assert.deepEqual(area.$match.$or[1], { ownerId });
  await discovery.discover(query, 'nearby');
  const [, publicVisibility, , publicArea] = aggregate.mock.calls[1].arguments[0];
  assert.equal(publicVisibility.$match.audience, 'everyone');
  assert.equal(publicArea.$match.areaDistanceKm.$lte, 10);
});

test('rejection reasons are returned only by owner-scoped detail', async t => {
  const record = { _id: id, status: 'rejected', rejectionReason: 'More context needed' };
  t.mock.method(Announcement, 'aggregate', async pipeline =>
    pipeline.some(stage => stage.$match?.ownerId === 'private-owner') ? [record] : []);
  await assert.rejects(discovery.detail(String(id), {}), { status: 404 });
  const detail = await discovery.detail(String(id), {}, 'private-owner');
  assert.equal(detail.rejectionReason, record.rejectionReason);
});

test('mapped missing-person posts still need coordinates in the selected area', async t => {
  const aggregate = t.mock.method(Announcement, 'aggregate', async () => []);
  await discovery.discover({
    centerLat: '34', centerLng: '73', category: 'missing-person,missing-child',
  }, 'map', 'author');
  const [filters, visibility, , area] = aggregate.mock.calls[0].arguments[0];
  assert.deepEqual(filters.$match.$and[0].category.$in, ['missing-person', 'missing-child']);
  assert.deepEqual(filters.$match.$and[1]['location.coordinates.0'], { $exists: true });
  assert.deepEqual(visibility.$match.$or[1], { ownerId: 'author' });
  assert.equal(area.$match.areaDistanceKm.$lte, 10);
});
