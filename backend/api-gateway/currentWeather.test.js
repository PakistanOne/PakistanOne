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

test('without a key, signed-in users get current Celsius weather from Open-Meteo', async () => {
  const handler = currentWeather({
    apiKey: '',
    async verifySession(token) {
      if (token !== 'Bearer fixture') throw new ServiceError(401, 'SESSION_REQUIRED', 'Sign in again.');
    },
    async request(url) {
      assert.equal(url.origin, 'https://api.open-meteo.com');
      assert.equal(url.searchParams.get('latitude'), '34.17');
      assert.equal(url.searchParams.get('longitude'), '73.22');
      assert.equal(url.searchParams.get('current'), 'temperature_2m');
      assert.equal(url.searchParams.get('temperature_unit'), 'celsius');
      assert.equal(url.searchParams.has('appid'), false);
      return { ok: true, json: async () => ({ current: { temperature_2m: 16 } }) };
    },
  });
  assert.equal((await call(handler, { latitude: 95, longitude: 73 })).status, 400);
  const coordinates = { latitude: 34.1688, longitude: 73.2215 };
  assert.equal((await call(handler, coordinates)).status, 401);
  const response = await call(handler, coordinates, 'Bearer fixture');
  assert.deepEqual(response.body, { city: null, temperature: 16, source: 'open-meteo' });
});
