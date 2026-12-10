const test = require('node:test');
const assert = require('node:assert/strict');
const { searchPaymentPlaces } = require('../src/services/paymentPlacesService');

test('payment place search returns real, located OpenStreetMap candidates by kind', async () => {
  let calls = 0;
  const fetchImpl = async (url, options) => {
    calls += 1;
    assert.equal(url, 'https://overpass-api.de/api/interpreter');
    assert.match(options.headers['User-Agent'], /^PakistanOne\//);
    assert.match(new URLSearchParams(options.body).get('data'), /around:7000,34.16,73.23/);
    return {
      ok: true,
      json: async () => ({ elements: [
        { type: 'node', id: 1, lat: 34.1, lon: 73.2, tags: { amenity: 'bank', name: 'Sample Bank', 'addr:city': 'Abbottabad' } },
        { type: 'way', id: 2, center: { lat: 34.2, lon: 73.3 }, tags: { amenity: 'post_office' } },
        { type: 'node', id: 3, lat: 34.3, lon: 73.4, tags: { brand: 'JazzCash' } },
        { type: 'node', id: 4, tags: { amenity: 'bank' } },
      ] }),
    };
  };
  const places = await searchPaymentPlaces({ latitude: 34.16, longitude: 73.23, fetchImpl });
  assert.equal(calls, 1);
  assert.deepEqual(places.map(place => place.kind), ['bank', 'post', 'wallet']);
  assert.equal(places[0].address, 'Abbottabad');
  assert.equal(places[1].name, 'Post office');
});

test('location search exposes the upstream HTTP status for diagnosis', async () => {
  await assert.rejects(
    searchPaymentPlaces({ latitude: 34.16, longitude: 73.23,
      fetchImpl: async () => ({ ok: false, status: 429 }) }),
    /HTTP 429/,
  );
});

test('location search uses a second server when the first returns 502', async () => {
  const urls = [];
  const places = await searchPaymentPlaces({ latitude: 34.16, longitude: 73.23,
    fetchImpl: async (url) => {
      urls.push(url);
      return urls.length === 1
        ? { ok: false, status: 502 }
        : { ok: true, json: async () => ({ elements: [] }) };
    },
  });
  assert.deepEqual(places, []);
  assert.equal(urls[1], 'https://overpass.private.coffee/api/interpreter');
});

test('location search retries rate limits and incomplete Overpass results', async () => {
  for (const firstResult of [
    { ok: false, status: 429 },
    { ok: true, json: async () => ({ elements: [], remark: 'Query timed out' }) },
  ]) {
    let calls = 0;
    const places = await searchPaymentPlaces({ latitude: 34.16, longitude: 73.23,
      fetchImpl: async () => ++calls === 1
        ? firstResult
        : { ok: true, json: async () => ({ elements: [] }) },
    });
    assert.equal(calls, 2);
    assert.deepEqual(places, []);
  }
});
