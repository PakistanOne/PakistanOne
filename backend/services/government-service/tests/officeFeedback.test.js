const { test } = require('node:test');
const assert = require('node:assert/strict');
const service = require('../services/officeFeedbackService');
const offices = require('../repositories/officeRepository');
const services = require('../repositories/serviceRepository');
const feedback = require('../repositories/officeFeedbackRepository');
const officeId = '123456789012345678901234';

class OfficeFeedbackTestSuite {
  register() {
test('feedback validates visits and service capabilities, excludes unsure from percentage', async t => {
  t.mock.method(offices, 'findById', async () => ({ servicesSupported: ['cnic-renewal'] }));
  t.mock.method(services, 'findByServiceId', async () => ({}));
  t.mock.method(feedback, 'counts', async () => [{ reports: 5, available: 3, unavailable: 1, unsure: 1, locationIncorrect: 1 }]);
  let key;
  t.mock.method(feedback, 'save', async (value, data) => { key = value; assert.equal(data.reviewStatus, 'pending'); });
  const data = { serviceId: 'cnic-renewal', visited: true, serviceAvailable: 'yes', locationCorrect: 'yes', userId: 'spoof' };
  const result = await service.submit('token-user', officeId, data);
  assert.equal(key.userId, 'token-user');
  assert.equal(result.availabilityPercent, 75);
  assert.equal(result.needsReview, true);
  await assert.rejects(service.submit('u', officeId, { ...data, visited: false }), service.FeedbackError);
  await assert.rejects(service.submit('u', officeId, { ...data, serviceId: 'frc' }), service.FeedbackError);
  await assert.rejects(service.submit('u', officeId, { ...data, comment: 'x'.repeat(1001) }), service.FeedbackError);
  await assert.rejects(service.submit('u', officeId, { ...data, corrections: { phone: 'not a phone' } }), service.FeedbackError);
  await assert.rejects(service.submit('u', officeId, { ...data, corrections: { website: 'not-a-url' } }), service.FeedbackError);
  await service.submit('u', officeId, { serviceId: 'cnic-renewal', visited: false,
    serviceAvailable: 'unsure', locationCorrect: 'unsure', corrections: {
      phone: '+92 992 123456', openingHours: [{ day: 'Monday', closed: false, open: '09:00', close: '17:00' }],
    } });
  await assert.rejects(service.summary('invalid', 'cnic-renewal'), service.FeedbackError);
});
  }
}

new OfficeFeedbackTestSuite().register();
