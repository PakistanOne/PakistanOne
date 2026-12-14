// Live local-dev acceptance check. Only this run's synthetic feedback is removed.
const dotenv = require('dotenv');
const assert = require('node:assert/strict');
const crypto = require('crypto');
const mongoose = require('mongoose');
const jwt = require('jsonwebtoken');
const Feedback = require('../models/OfficeFeedback');
const connectDB = require('../config/db');

class OfficeFeedbackAcceptanceCheck {
  constructor({ databaseConnector = connectDB, database = mongoose, feedbackModel = Feedback,
    tokenLibrary = jwt, fetchImplementation = fetch, assertionLibrary = assert,
    idFactory = () => crypto.randomUUID(), environment = process.env,
    environmentLoader = dotenv } = {}) {
    this.connectDB = databaseConnector;
    this.mongoose = database;
    this.Feedback = feedbackModel;
    this.jwt = tokenLibrary;
    this.fetch = fetchImplementation;
    this.assert = assertionLibrary;
    this.environment = environment;
    this.dotenv = environmentLoader;
    this.userId = `office-feedback-check-${idFactory()}`;
    this.baseUrl = 'http://127.0.0.1:3000/government';
  }

  createPost(url, headers) {
    return (data, requestHeaders = headers) => this.fetch(url, {
      method: 'POST', headers: requestHeaders, body: JSON.stringify(data),
    });
  }

  async run() {
    this.dotenv.config();
    await this.connectDB();
    await this.Feedback.init();
    const nearby = await this.fetch(`${this.baseUrl}/offices/nearby?lat=34.1688&lng=73.2215&serviceId=cnic-renewal`).then(r => r.json());
    const office = nearby.data.find(item => item.listingKey === 'nadra-white-rock');
    this.assert.ok(office);
    this.assert.equal(office.location.lat, 34.1727807);
    this.assert.ok(!nearby.data.some(item => item.active === false));
    const url = `${this.baseUrl}/offices/${office._id}/feedback`;
    const body = { serviceId: 'cnic-renewal', visited: true, serviceAvailable: 'yes', locationCorrect: 'yes' };
    const headers = { 'Content-Type': 'application/json', Authorization: `Bearer ${this.jwt.sign({ id: this.userId }, this.environment.JWT_SECRET, { expiresIn: '5m' })}` };
    const post = this.createPost(url, headers);
    this.assert.equal((await post(body, { 'Content-Type': 'application/json' })).status, 401);
    this.assert.equal((await post(body)).status, 200);
    this.assert.equal((await post({ ...body, serviceAvailable: 'no' })).status, 200);
    this.assert.equal(await this.Feedback.countDocuments({ userId: this.userId }), 1);
    const saved = await this.Feedback.findOne({ userId: this.userId }).lean();
    this.assert.equal(saved.serviceAvailable, 'no');
    this.assert.equal(saved.reviewStatus, 'pending');
    const summary = await this.fetch(`${url}?serviceId=cnic-renewal`).then(r => r.json());
    this.assert.ok(summary.data.unavailable >= 1);
    this.assert.ok(!JSON.stringify(summary).includes(this.userId));
    this.assert.equal((await post({ ...body, visited: false })).status, 400);
    this.assert.equal((await post({ ...body, serviceId: 'birth-certificate' })).status, 400);
    for (const id of ['degree-attestation', 'tax-filer-status']) {
      const response = await this.fetch(`${this.baseUrl}/offices/nearby?lat=34.1688&lng=73.2215&serviceId=${id}`).then(r => r.json());
      this.assert.equal(response.data.length, 0);
    }
    console.log('PASS: live gateway listings, JWT 401, submit/update 200, one saved report, anonymous metrics, invalid reports 400, online-only office lists empty.');
  }

  async cleanup() {
    if (this.mongoose.connection.readyState === 1) {
      await this.Feedback.deleteMany({ userId: this.userId });
    }
    await this.mongoose.disconnect();
  }
}

const officeFeedbackAcceptanceCheck = new OfficeFeedbackAcceptanceCheck();
if (require.main === module) {
  officeFeedbackAcceptanceCheck.run()
    .catch(error => { console.error(error.message); process.exitCode = 1; })
    .finally(() => officeFeedbackAcceptanceCheck.cleanup());
}

module.exports = { OfficeFeedbackAcceptanceCheck, officeFeedbackAcceptanceCheck };
