const { test } = require('node:test');
const assert = require('node:assert/strict');
const express = require('express');
const jwt = require('jsonwebtoken');
const applicationRepository = require('../repositories/applicationRepository');
const serviceRepository = require('../repositories/serviceRepository');
const GovernmentApplication = require('../models/GovernmentApplication');
const IGovernmentProvider = require('../providers/IGovernmentProvider');
const MockNadraProvider = require('../providers/MockNadraProvider');
const identityClient = require('../integrations/identityClient');
const { ApplicationService, ForbiddenError } = require('../services/applicationService');

class ApplicationTestSuite {
  register() {
test('application service and protected routes (no database writes)', async (t) => {
  const originalSecret = process.env.JWT_SECRET;
  process.env.JWT_SECRET = 'government-tests-only-not-a-real-secret';
  t.after(() => {
    if (originalSecret === undefined) delete process.env.JWT_SECRET;
    else process.env.JWT_SECRET = originalSecret;
  });
  const service = { department: 'NADRA', serviceType: 'transactional', workflow: ['RECEIVED', 'VERIFIED'] };
  const records = [];
  t.mock.method(serviceRepository, 'findByServiceId', async id => id === 'cnic-renewal' ? service : null);
  t.mock.method(serviceRepository, 'findAll', async () => []);
  t.mock.method(applicationRepository, 'create', async data => {
    await new GovernmentApplication(data).validate();
    records.push(data);
    return data;
  });
  t.mock.method(applicationRepository, 'findByTrackingId', async id => records.find(item => item.trackingId === id));
  t.mock.method(applicationRepository, 'findByUserId', async id => records.filter(item => item.userId === id));

  // A different implementation can be injected without editing ApplicationService.
  class TestProvider extends IGovernmentProvider {
    async submitApplication() { return { providerReference: 'TEST-REF', status: 'SUBMITTED' }; }
  }
  const provider = new TestProvider();
  const submitSpy = t.mock.method(provider, 'submitApplication', provider.submitApplication);
  const applicationService = new ApplicationService(provider);
  const validateConsent = t.mock.method(identityClient, 'validateDocumentConsent', async ({ userId, serviceId, documentIds }) => {
    assert.equal(userId, 'owner');
    assert.equal(serviceId, 'cnic-renewal');
    assert.deepEqual(documentIds, ['document-1']);
    return [{ documentId: 'document-1', type: 'cnic', displayName: 'Existing CNIC' }];
  });
  t.mock.method(console, 'warn', () => {});
  for (const data of [{ name: 'private' }, { nested: [{ CNIC_number: 'private' }] },
    { nested: { date_of_birth: 'private' } }, { fatherName: 'private' }, { contact: { email: 'private' } }]) {
    await assert.rejects(applicationService.submitApplication('owner', 'cnic-renewal', undefined, data), /identity fields/);
  }
  assert.equal(submitSpy.mock.callCount(), 0);
  assert.equal(records.length, 0);
  const saved = await applicationService.submitApplication('owner', 'cnic-renewal', undefined, { priority: 'normal' });
  assert.equal(saved.status, 'RECEIVED');
  assert.equal(saved.providerReference, 'TEST-REF');
  assert.equal(saved.statusHistory[0].status, 'RECEIVED');
  assert.ok(saved.statusHistory[0].timestamp instanceof Date);
  assert.notEqual(saved.workflowSnapshot, service.workflow);
  service.workflow.push('COMPLETED');
  assert.deepEqual(saved.workflowSnapshot, ['RECEIVED', 'VERIFIED']);

  const prepared = await applicationService.prepareApplication('owner', {
    serviceId: 'cnic-renewal',
    documentIds: ['document-1'],
    identityConsentId: 'consent-1',
    declarationAccepted: true,
    submittedData: { priority: 'Urgent' },
  }, 'Bearer test-token');
  assert.equal(validateConsent.mock.callCount(), 1);
  assert.equal(prepared.status, 'Application Prepared');
  assert.equal(prepared.preparationStatus, 'prepared');
  assert.deepEqual(prepared.documentReferences, [
    { documentId: 'document-1', type: 'cnic', displayName: 'Existing CNIC' },
  ]);
  assert.equal(prepared.submittedData.cnic, undefined);
  assert.deepEqual(prepared.workflowSnapshot, ['Application Prepared', 'RECEIVED', 'VERIFIED', 'COMPLETED']);
  await assert.rejects(applicationService.prepareApplication('owner', {
    serviceId: 'cnic-renewal', documentIds: ['document-1'], identityConsentId: 'consent-1',
    declarationAccepted: true, submittedData: { cnic: 'must-not-cross-boundary' },
  }, 'Bearer test-token'), /identity fields/);
  await assert.rejects(applicationService.getApplicationByTrackingId(saved.trackingId, 'other'), ForbiddenError);

  const mock = new MockNadraProvider();
  const submitted = await mock.submitApplication('cnic-renewal', {});
  assert.match(submitted.providerReference, /^SIM-NADRA-/);
  assert.deepEqual(await mock.getStatus(submitted.providerReference), submitted);
  assert.equal(await mock.getStatus('unknown'), null);

  const app = express();
  app.use(express.json());
  app.use('/government', require('../routes/governmentRoutes'));
  const server = await new Promise(resolve => {
    const listener = app.listen(0, '127.0.0.1', () => resolve(listener));
  });
  t.after(() => new Promise(resolve => server.close(resolve)));
  const base = `http://127.0.0.1:${server.address().port}/government`;
  const token = id => jwt.sign({ id }, process.env.JWT_SECRET, { expiresIn: '1h' });
  const request = (url, tokenValue, body) => fetch(base + url, {
    method: body === undefined ? 'GET' : 'POST',
    headers: { ...(tokenValue ? { Authorization: `Bearer ${tokenValue}` } : {}), 'Content-Type': 'application/json' },
    ...(body === undefined ? {} : { body: JSON.stringify(body) }),
  });
  assert.equal((await request('/services')).status, 200);
  assert.equal((await request('/applications')).status, 401);
  assert.equal((await request('/applications/unknown')).status, 401);
  assert.equal((await request('/applications', undefined, {})).status, 401);
  assert.equal((await request('/applications', 'invalid')).status, 401);
  assert.equal((await request('/applications', jwt.sign({ id: 'owner' }, 'wrong-secret'))).status, 401);
  assert.equal((await request('/applications', jwt.sign({ id: 'owner' }, process.env.JWT_SECRET, { expiresIn: -1 }))).status, 401);
  assert.equal((await request('/applications', jwt.sign({ userId: 'owner' }, process.env.JWT_SECRET))).status, 401);

  const response = await request('/applications', token('owner'), {
    userId: 'attacker-selected-user', serviceId: 'cnic-renewal', submittedData: { priority: 'urgent' },
  });
  assert.equal(response.status, 201);
  const { data } = await response.json();
  assert.equal(data.userId, 'owner');
  assert.notEqual(data.trackingId, saved.trackingId);
  assert.equal((await request(`/applications/${data.trackingId}`, token('owner'))).status, 200);
  assert.equal((await request(`/applications/${data.trackingId}`, token('other'))).status, 403);
  assert.equal((await request('/applications/missing', token('owner'))).status, 404);
  assert.deepEqual((await (await request('/applications?userId=owner', token('other'))).json()).data, []);
  assert.equal((await request('/applications', token('owner'), { serviceId: 'missing' })).status, 404);
  assert.equal((await request('/applications', token('owner'), { serviceId: 'cnic-renewal', submittedData: { cnic: 'private' } })).status, 400);
  assert.equal((await request('/applications', token('owner'), { serviceId: 'cnic-renewal', submittedData: [] })).status, 400);
  service.serviceType = 'informational';
  assert.equal((await request('/applications', token('owner'), { serviceId: 'cnic-renewal' })).status, 400);
  service.serviceType = 'transactional';
  service.workflow = [];
  assert.equal((await request('/applications', token('owner'), { serviceId: 'cnic-renewal' })).status, 400);
  t.mock.method(applicationRepository, 'findByUserId', async () => { throw new Error('private database details'); });
  const failure = await request('/applications', token('owner'));
  assert.equal(failure.status, 500);
  assert.ok(!(await failure.text()).includes('private database details'));
});
  }
}

new ApplicationTestSuite().register();
