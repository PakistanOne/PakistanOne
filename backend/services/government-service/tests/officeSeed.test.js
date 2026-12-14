const { test } = require('node:test');
const assert = require('node:assert/strict');
const { offices, legacyOfficeNames } = require('../seed/offices');
const { haversineDistance } = require('../services/officeService');

class OfficeSeedTestSuite {
  register() {
test('office seed stays focused on Abbottabad and nearby KP locations', () => {
  assert.equal(offices.length, 9);
  assert.deepEqual([...new Set(offices.map(office => office.city))].sort(),
    ['Abbottabad']);
  assert.equal(new Set(offices.map(office => office.listingKey)).size, offices.length);
  assert.ok(offices.every(office => !office.servicesSupported.includes('degree-attestation')));
  assert.ok(offices.every(office => !office.servicesSupported.includes('tax-filer-status')));
  for (const office of offices) {
    assert.equal(office.province, 'Khyber Pakhtunkhwa');
    assert.equal(office.dataSource, 'seed');
    assert.ok(haversineDistance(34.1688, 73.2215, office.location) < 40,
      `${office.name} should remain within the Abbottabad demo region`);
    assert.ok(!legacyOfficeNames.includes(office.name));
  }

  const nadra = offices.filter(office => office.department === 'NADRA');
  assert.equal(nadra.length, 4);
  assert.ok(nadra.every(office => office.servicesSupported.includes('cnic-renewal')));
  assert.ok(nadra.every(office => office.serviceAvailabilityConfirmed === false));
  assert.ok(nadra.some(office => office.servicesSupported.includes('frc')));
  assert.ok(nadra.some(office => office.servicesSupported.includes('nicop')));
});

test('office guidance uses landmark addresses and labels approximate pins', () => {
  assert.ok(offices.every(office => office.address && !/confirm/i.test(office.address)));
  const passport = offices.find(office => office.listingKey === 'passport-abbottabad');
  assert.match(passport.address, /House No\. 878, near PC Hotel/);
  assert.equal(passport.locationStatus, 'approximate');
  assert.match(passport.insiderTip, /pin marks PC Hotel/);
  const police = offices.find(office => office.listingKey === 'police-abbottabad-approx');
  assert.match(police.address, /Police Lines/);
  assert.equal(police.locationStatus, 'approximate');
});
  }
}

new OfficeSeedTestSuite().register();
