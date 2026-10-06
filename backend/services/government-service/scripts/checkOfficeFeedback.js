// Live local-dev acceptance check. Only this run's synthetic feedback is removed.
require('dotenv').config();
const assert = require('node:assert/strict');
const crypto = require('crypto');
const mongoose = require('mongoose');
const jwt = require('jsonwebtoken');
const Feedback = require('../models/OfficeFeedback');
const connectDB = require('../config/db');
const userId = `office-feedback-check-${crypto.randomUUID()}`;
async function run() {
  await connectDB();
  await Feedback.init();
  const base = 'http://127.0.0.1:3000/government';
  const nearby = await fetch(`${base}/offices/nearby?lat=34.1688&lng=73.2215&serviceId=cnic-renewal`).then(r => r.json());
  const office = nearby.data.find(item => item.listingKey === 'nadra-white-rock');
  assert.ok(office);
  assert.equal(office.location.lat, 34.1727807);
  assert.ok(!nearby.data.some(item => item.active === false));
  const url = `${base}/offices/${office._id}/feedback`;
  const body = { serviceId: 'cnic-renewal', visited: true, serviceAvailable: 'yes', locationCorrect: 'yes' };
  const headers = { 'Content-Type': 'application/json', Authorization: `Bearer ${jwt.sign({ id: userId }, process.env.JWT_SECRET, { expiresIn: '5m' })}` };
  const post = (data, requestHeaders = headers) => fetch(url, { method: 'POST', headers: requestHeaders, body: JSON.stringify(data) });
  assert.equal((await post(body, { 'Content-Type': 'application/json' })).status, 401);
  assert.equal((await post(body)).status, 200);
  assert.equal((await post({ ...body, serviceAvailable: 'no' })).status, 200);
  assert.equal(await Feedback.countDocuments({ userId }), 1);
  const saved = await Feedback.findOne({ userId }).lean();
  assert.equal(saved.serviceAvailable, 'no');
  assert.equal(saved.reviewStatus, 'pending');
  const summary = await fetch(`${url}?serviceId=cnic-renewal`).then(r => r.json());
  assert.ok(summary.data.unavailable >= 1);
  assert.ok(!JSON.stringify(summary).includes(userId));
  assert.equal((await post({ ...body, visited: false })).status, 400);
  assert.equal((await post({ ...body, serviceId: 'birth-certificate' })).status, 400);
  for (const id of ['degree-attestation', 'tax-filer-status']) {
    const response = await fetch(`${base}/offices/nearby?lat=34.1688&lng=73.2215&serviceId=${id}`).then(r => r.json());
    assert.equal(response.data.length, 0);
  }
  console.log('PASS: live gateway listings, JWT 401, submit/update 200, one saved report, anonymous metrics, invalid reports 400, online-only office lists empty.');
}
run().catch(error => { console.error(error.message); process.exitCode = 1; }).finally(async () => {
  if (mongoose.connection.readyState === 1) await Feedback.deleteMany({ userId });
  await mongoose.disconnect();
});
