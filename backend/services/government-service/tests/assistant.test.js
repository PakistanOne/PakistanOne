const { test } = require('node:test');
const assert = require('node:assert/strict');
const express = require('express');
const aiClient = require('../integrations/aiClient');
const serviceCatalogService = require('../services/serviceCatalogService');

class AssistantTestSuite {
  register() {
test('public assistant route applies confidence threshold and handles AI downtime', async (t) => {
  const originalThreshold = process.env.AI_CONFIDENCE_THRESHOLD;
  process.env.AI_CONFIDENCE_THRESHOLD = '0.6';
  t.after(() => {
    if (originalThreshold === undefined) delete process.env.AI_CONFIDENCE_THRESHOLD;
    else process.env.AI_CONFIDENCE_THRESHOLD = originalThreshold;
  });

  const service = { serviceId: 'cnic-replacement', title: 'CNIC Replacement' };
  t.mock.method(aiClient, 'classify', async message => {
    if (message === 'down') throw new aiClient.AiServiceUnavailableError();
    return { serviceId: service.serviceId, confidence: message === 'unclear' ? 0.59 : 0.6 };
  });
  const fetchService = t.mock.method(serviceCatalogService, 'getServiceById', async () => service);

  const app = express();
  app.use(express.json());
  app.use('/government', require('../routes/governmentRoutes'));
  const server = await new Promise(resolve => {
    const listener = app.listen(0, '127.0.0.1', () => resolve(listener));
  });
  t.after(() => new Promise(resolve => server.close(resolve)));
  const query = message => fetch(
    `http://127.0.0.1:${server.address().port}/government/assistant/query`,
    { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ message }) },
  );

  const low = await query('unclear');
  assert.equal(low.status, 200);
  assert.deepEqual((await low.json()).data, { matched: false });
  assert.equal(fetchService.mock.callCount(), 0);

  const matched = await query('lost cnic');
  assert.equal(matched.status, 200);
  assert.deepEqual((await matched.json()).data, {
    matched: true, serviceId: service.serviceId, confidence: 0.6, service,
  });
  assert.equal(fetchService.mock.callCount(), 1);

  assert.equal((await query('down')).status, 503);
  assert.equal((await query('   ')).status, 400);
  assert.equal((await query('x'.repeat(501))).status, 400);
});
  }
}

new AssistantTestSuite().register();
