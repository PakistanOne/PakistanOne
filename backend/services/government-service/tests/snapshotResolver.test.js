const { test } = require('node:test');
const assert = require('node:assert/strict');
const crawlerRepository = require('../repositories/crawlerRepository');
const { resolveServices } = require('../services/serviceSnapshotResolver');

class SnapshotResolverTestSuite {
  register() {
test('fresh crawler fields overlay seed fields while stale fields fall back independently', async t => {
  const now = Date.now();
  t.mock.method(crawlerRepository, 'findByServiceIds', async () => [{
    serviceId: 'example', sourceKey: 'official', sourceName: 'Official source', priority: 100,
    lastSuccessAt: new Date(now - 1000),
    payload: { requiredDocuments: ['Fresh official document'], fees: [{ tier: 'Old', amount: 1, currency: 'PKR' }] },
    fieldMeta: {
      requiredDocuments: { expiresAt: new Date(now + 86400000) },
      fees: { expiresAt: new Date(now - 86400000) },
    },
  }]);
  const [service] = await resolveServices([{
    serviceId: 'example', requiredDocuments: ['Seed document'],
    fees: [{ tier: 'Seed', amount: 10, currency: 'PKR' }], dataSource: 'seed',
  }]);
  assert.deepEqual(service.requiredDocuments, ['Fresh official document']);
  assert.deepEqual(service.fees, [{ tier: 'Seed', amount: 10, currency: 'PKR' }]);
  assert.equal(service.dataSource, 'crawler');
  assert.deepEqual(service.sourceMetadata[0].fields, ['requiredDocuments']);
});

test('service remains entirely seeded when no crawler field is fresh', async t => {
  t.mock.method(crawlerRepository, 'findByServiceIds', async () => []);
  const [service] = await resolveServices([{ serviceId: 'example', title: 'Seed title', dataSource: 'seed' }]);
  assert.equal(service.title, 'Seed title');
  assert.equal(service.dataSource, 'seed');
  assert.deepEqual(service.sourceMetadata, []);
});
  }
}

new SnapshotResolverTestSuite().register();
