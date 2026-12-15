const test = require('node:test');

const assert = require('node:assert/strict');

const mongoose = require('mongoose');

const Mosque = require('../src/models/Mosque');

const { registerMosque } = require('../src/controllers/mosqueController');

class MosqueRegistrationTestSuite {
  constructor({
    test: providedTest = test,
    assert: providedAssert = assert,
    mongoose: providedMongoose = mongoose,
    Mosque: providedMosque = Mosque,
    registerMosque: providedRegisterMosque = registerMosque,
  } = {}) {
    this.test = providedTest;
    this.assert = providedAssert;
    this.mongoose = providedMongoose;
    this.Mosque = providedMosque;
    this.registerMosque = providedRegisterMosque;
  }

  async call(extra = {}) {
    const res = { status(code) { this.code = code; return this; },
      json(data) { this.body = data; return this; } };
    await this.registerMosque({
      user: { id: new this.mongoose.Types.ObjectId().toString() },
      body: { name: 'Test Mosque', latitude: 34, longitude: 73, ...extra }
    }, res);
    return res;
  }

  register() {
    this.test('registering a mosque cannot create an unverified manager or publish submitted timings', async t => {
      t.mock.method(this.Mosque, 'findOne', async () => null);
      t.mock.method(this.Mosque, 'create', async data => data);
      const result = await this.call({ registerAsManager: true, timings: { fajr: '05:00' } });
      this.assert.equal(result.code, 201);
      this.assert.equal(result.body.managerRegistration.isRegistered, false);
      this.assert.equal(result.body.data.initialJamaatTimings, undefined);
      this.assert.deepEqual(result.body.data.location.coordinates, [73, 34]);
    });

    this.test('registration still rejects missing coordinates and nearby duplicates', async t => {
      t.mock.method(this.Mosque, 'findOne', async () => ({ name: 'Existing Mosque' }));
      this.assert.equal((await this.call({ latitude: undefined })).code, 400);
      this.assert.equal((await this.call()).code, 409);
    });
  }
}

new MosqueRegistrationTestSuite().register();
