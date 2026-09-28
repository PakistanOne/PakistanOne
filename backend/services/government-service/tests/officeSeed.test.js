const { test } = require('node:test');
const assert = require('node:assert/strict');
const { offices, legacyOfficeNames } = require('../seed/offices');
const { haversineDistance } = require('../services/officeService');

test('office seed stays focused on Abbottabad and nearby KP locations', () => {
  assert.equal(offices.length, 16);
  assert.deepEqual([...new Set(offices.map(office => office.city))].sort(),
    ['Abbottabad', 'Haripur', 'Havelian', 'Mansehra']);
  assert.equal(new Set(offices.map(office => office.department)).size, 8);
  for (const office of offices) {
    assert.equal(office.province, 'Khyber Pakhtunkhwa');
    assert.equal(office.dataSource, 'seed');
    assert.ok(haversineDistance(34.1688, 73.2215, office.location) < 40,
      `${office.name} should remain within the Abbottabad demo region`);
    assert.ok(!legacyOfficeNames.includes(office.name));
  }

  const nadra = offices.filter(office => office.department === 'NADRA');
  assert.equal(nadra.length, 2);
  assert.ok(nadra.every(office => office.servicesSupported.includes('cnic-renewal')));
  assert.notDeepEqual(nadra[0].servicesSupported, nadra[1].servicesSupported);
  assert.ok(nadra.some(office => office.servicesSupported.includes('frc')));
  assert.ok(nadra.some(office => office.servicesSupported.includes('nicop')));
});
