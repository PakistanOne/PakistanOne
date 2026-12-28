const assert = require('node:assert/strict');
const test = require('node:test');

const uri = process.env.PASSWORD_RESET_TEST_MONGO_URI;

test('email recovery issues a private, limited-use code', { skip: !uri }, async () => {
  assert.match(uri, /\/pakistanone_test_auth(?:\?|$)/);
  const mongoose = require('mongoose');
  const bcrypt = require('bcryptjs');
  const User = require('../src/models/User');
  const Otp = require('../src/models/Otp');
  const mail = require('../src/services/emailService');
  const delivered = [];
  mail.sendEmail = async (email, _subject, body) => {
    delivered.push({ email, code: body.match(/\d{6}/)[0] });
  };
  const { forgotPassword, verifyOtp, resetPassword } = require('../src/controllers/authController');
  const email = `recovery-${Date.now()}@example.invalid`;
  const request = async (handler, body) => {
    const response = {
      statusCode: 200,
      status(code) { this.statusCode = code; return this; },
      json(data) { return { status: this.statusCode, data }; },
    };
    return handler({ body }, response);
  };

  process.env.EMAIL_USER = 'fixture@example.invalid';
  process.env.EMAIL_PASS = 'test-only';
  await mongoose.connect(uri);
  const user = await User.create({ fullName: 'Recovery fixture', email, password: 'fixture-initial-password' });
  try {
    const issued = await request(forgotPassword, { email });
    assert.equal(issued.status, 200);
    assert.equal(issued.data.otp, undefined);
    assert.equal(delivered.length, 1);
    assert.equal(delivered[0].email, email);
    assert.deepEqual(await request(forgotPassword, { email: 'missing@example.invalid' }), issued);
    await request(forgotPassword, { email });
    assert.equal(delivered.length, 1);

    const code = delivered[0].code;
    const wrong = code === '123456' ? '654321' : '123456';
    assert.notEqual((await Otp.findById(user.id)).otpCode, code);
    for (let attempt = 0; attempt < 5; attempt += 1) {
      assert.equal((await request(verifyOtp, { email, otp: wrong })).status, 400);
    }
    assert.equal((await request(verifyOtp, { email, otp: code })).status, 400);

    await Otp.updateOne({ _id: user.id }, { expiresAt: new Date(0) });
    await request(forgotPassword, { email });
    assert.equal(delivered.length, 2);
    const nextCode = delivered[1].code;
    assert.equal((await request(verifyOtp, { email, otp: nextCode })).status, 200);
    const reset = { email, otp: nextCode, newPassword: 'a-new-fixture-password' };
    const results = await Promise.all([request(resetPassword, reset), request(resetPassword, reset)]);
    assert.deepEqual(results.map(result => result.status).sort(), [200, 400]);
    assert.ok(await bcrypt.compare(reset.newPassword, (await User.findById(user.id)).password));
  } finally {
    await Promise.all([User.deleteOne({ _id: user.id }), Otp.deleteOne({ _id: user.id })]);
    await mongoose.disconnect();
  }
});
