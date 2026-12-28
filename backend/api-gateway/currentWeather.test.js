const assert = require('node:assert/strict');
const { test } = require('node:test');
const { ServiceError } = require('../shared/authSession');
const { currentWeather } = require('./currentWeather');

async function call(handler, body, token) {
  const result = { status: 200, headers: {} };
  await handler({ body, get: () => token }, {
    set(name, value) { result.headers[name] = value; },
    status(value) { result.status = value; return this; },
    json(value) { result.body = value; },
  });
  return result;
}

test('weather checks sign-in and forwards rounded coordinates without returning the API key', async () => {
  const handler = currentWeather({
    apiKey: 'fixture-key',
    async verifySession(token) {
      if (token !== 'Bearer fixture') throw new ServiceError(401, 'SESSION_REQUIRED', 'Sign in again.');
    },
    async request(url) {
      assert.equal(url.origin, 'https://api.openweathermap.org');
      assert.equal(url.searchParams.get('lat'), '34.17');
      assert.equal(url.searchParams.get('lon'), '73.22');
      assert.equal(url.searchParams.get('units'), 'metric');
      return { ok: true, json: async () => ({ name: 'Abbottabad', main: { temp: 16 } }) };
    },
  });
  const coordinates = { latitude: 34.1688, longitude: 73.2215 };
  assert.equal((await call(handler, coordinates)).status, 401);
  const response = await call(handler, coordinates, 'Bearer fixture');
  assert.deepEqual(response.body, { city: 'Abbottabad', temperature: 16 });
  assert.equal(response.headers['Cache-Control'], 'no-store');
});

test('missing weather configuration and malformed coordinates return distinct errors', async () => {
  const handler = currentWeather({ apiKey: '', request: () => assert.fail('No upstream request expected') });
  assert.equal((await call(handler, { latitude: 95, longitude: 73 })).status, 400);
  assert.equal((await call(handler, { latitude: 34, longitude: 73 })).status, 503);
});
