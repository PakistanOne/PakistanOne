const { test } = require('node:test');
const assert = require('node:assert/strict');
const repository = require('../repositories/officeRepository');
const { getNearbyOffices, haversineDistance, isCurrentlyOpen, OfficeQueryError } = require('../services/officeService');

class OfficeTestSuite {
  register() {
test('capability first, distance primary, wait-time secondary', async t => {
  const office = (name, lat, wait, supported = ['cnic-renewal']) => ({
    name, location: { lat, lng: 0 }, estimatedWaitTime: wait, servicesSupported: supported, openingHours: [],
  });
  t.mock.method(repository, 'findByServiceCapability', async id => {
    assert.equal(id, 'cnic-renewal');
    return [office('unsupported', 0, 0, ['frc']), office('far', 2, 0), office('slow', 1, 50), office('fast', 1, 5)];
  });
  const found = await getNearbyOffices(0, 0, 'cnic-renewal');
  assert.deepEqual(found.map(o => o.name), ['fast', 'slow', 'far']);
  assert.ok(Math.abs(found[0].distanceKm - 111.195) < 0.01);
  assert.equal(haversineDistance(0, 0, { lat: 0, lng: 0 }), 0);
  assert.ok(Number.isFinite(haversineDistance(0, 0, { lat: 0, lng: 180 })));
  for (const args of [[undefined, 0, 'x'], ['', 0, 'x'], [91, 0, 'x'], [0, 181, 'x'], [0, 0, ''], [['1'], 0, 'x']]) {
    await assert.rejects(getNearbyOffices(...args), OfficeQueryError);
  }
});

test('Pakistan time, boundaries, weekends and overnight hours', () => {
  const hours = [{ day: 'Monday', open: '09:00', close: '17:00' }];
  assert.equal(isCurrentlyOpen(hours, new Date('2026-09-21T04:00:00Z')), true);
  assert.equal(isCurrentlyOpen(hours, new Date('2026-09-21T12:00:00Z')), false);
  assert.equal(isCurrentlyOpen(hours, new Date('2026-09-20T05:00:00Z')), false);
  assert.equal(isCurrentlyOpen([{ day: 'Sunday', open: '22:00', close: '02:00' }], new Date('2026-09-20T20:00:00Z')), true);
  assert.equal(isCurrentlyOpen([], new Date()), false);
});
  }
}

new OfficeTestSuite().register();
