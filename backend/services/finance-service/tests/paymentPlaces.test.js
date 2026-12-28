const test = require('node:test');
const assert = require('node:assert/strict');
const { searchPaymentPlaces } = require('../src/services/paymentPlacesService');

class PaymentPlacesTestSuite {
  constructor({ testRunner = test, assertionLibrary = assert, search = searchPaymentPlaces } = {}) {
    this.test = testRunner;
    this.assert = assertionLibrary;
    this.searchPaymentPlaces = search;
  }

  register() {
    this.test('payment place search returns real, located OpenStreetMap candidates by kind', async () => {
      let calls = 0;
      const fetchImpl = async (url, options) => {
        calls += 1;
        this.assert.equal(url, 'https://overpass-api.de/api/interpreter');
        this.assert.match(options.headers['User-Agent'], /^PakistanOne\//);
        this.assert.match(new URLSearchParams(options.body).get('data'), /around:7000,34.16,73.23/);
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
      const places = await this.searchPaymentPlaces({ latitude: 34.16, longitude: 73.23, fetchImpl });
      this.assert.equal(calls, 1);
      this.assert.deepEqual(places.map(place => place.kind), ['bank', 'post', 'wallet']);
      this.assert.equal(places[0].address, 'Abbottabad');
      this.assert.equal(places[1].name, 'Post office');
    });

    this.test('location search exposes the upstream HTTP status for diagnosis', async () => {
      await this.assert.rejects(
        this.searchPaymentPlaces({
          latitude: 34.16,
          longitude: 73.23,
          fetchImpl: async () => ({ ok: false, status: 429 }),
        }),
        /HTTP 429/,
      );
    });

    this.test('location search uses a second server when the first returns 502', async () => {
      const urls = [];
      const places = await this.searchPaymentPlaces({
        latitude: 34.16,
        longitude: 73.23,
        fetchImpl: async url => {
          urls.push(url);
          return urls.length === 1
            ? { ok: false, status: 502 }
            : { ok: true, json: async () => ({ elements: [] }) };
        },
      });
      this.assert.deepEqual(places, []);
      this.assert.equal(urls[1], 'https://overpass.private.coffee/api/interpreter');
    });

    this.test('location search retries rate limits and incomplete Overpass results', async () => {
      for (const firstResult of [
        { ok: false, status: 429 },
        { ok: true, json: async () => ({ elements: [], remark: 'Query timed out' }) },
      ]) {
        let calls = 0;
        const places = await this.searchPaymentPlaces({
          latitude: 34.16,
          longitude: 73.23,
          fetchImpl: async () => ++calls === 1
            ? firstResult
            : { ok: true, json: async () => ({ elements: [] }) },
        });
        this.assert.equal(calls, 2);
        this.assert.deepEqual(places, []);
      }
    });
  }
}

new PaymentPlacesTestSuite().register();

module.exports = { PaymentPlacesTestSuite };
