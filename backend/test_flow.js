const http = require('http');
const mongoose = require('mongoose');
const User = require('./models/User');
const Otp = require('./models/Otp');
require('dotenv').config();

const BASE_URL = 'http://localhost:5000/api/auth';
const testEmail = `testuser_${Date.now()}@example.com`;
const oldPassword = 'password123';
const newPassword = 'newpassword123';

const request = (method, path, body) => {
  return new Promise((resolve, reject) => {
    const data = JSON.stringify(body);
    const req = http.request(
      `${BASE_URL}${path}`,
      {
        method,
        headers: {
          'Content-Type': 'application/json',
          'Content-Length': Buffer.byteLength(data),
        },
      },
      (res) => {
        let responseData = '';
        res.on('data', (chunk) => { responseData += chunk; });
        res.on('end', () => {
          resolve({
            statusCode: res.statusCode,
            body: JSON.parse(responseData || '{}'),
          });
        });
      }
    );
    req.on('error', reject);
    req.write(data);
    req.end();
  });
};

const runTests = async () => {
  try {
    console.log('Connecting to MongoDB...');
    await mongoose.connect(process.env.MONGO_URI);
    console.log('Connected.');

    // 1. Register User
    console.log(`\nRegistering user ${testEmail}...`);
    const regRes = await request('POST', '/register', { fullName: 'Test User', email: testEmail, password: oldPassword });
    console.log('Register Response:', regRes.statusCode, regRes.body);

    // 2. Forgot Password
    console.log(`\nRequesting forgot password...`);
    const forgotRes = await request('POST', '/forgot-password', { email: testEmail });
    console.log('Forgot Password Response:', forgotRes.statusCode, forgotRes.body);
    if (forgotRes.body.otp) {
        console.error('FAILED: OTP is exposed in response!');
    } else {
        console.log('SUCCESS: OTP is NOT exposed in response.');
    }

    // 3. Get OTP from DB
    console.log('\nFetching OTP from database...');
    const user = await User.findOne({ email: testEmail });
    const otpRecord = await Otp.findOne({ userId: user._id });
    if (!otpRecord) throw new Error('OTP record not found in DB!');
    const actualOtp = otpRecord.otpCode;
    console.log('Found OTP in DB:', actualOtp);

    // 4. Verify OTP (Wrong)
    console.log(`\nVerifying WRONG OTP (000000)...`);
    const verifyWrong = await request('POST', '/verify-otp', { email: testEmail, otp: '000000' });
    console.log('Verify Wrong OTP Response:', verifyWrong.statusCode, verifyWrong.body);

    // 5. Verify OTP (Correct)
    console.log(`\nVerifying CORRECT OTP (${actualOtp})...`);
    const verifyCorrect = await request('POST', '/verify-otp', { email: testEmail, otp: actualOtp });
    console.log('Verify Correct OTP Response:', verifyCorrect.statusCode, verifyCorrect.body);

    // 6. Reset Password
    console.log(`\nResetting Password to ${newPassword}...`);
    const resetRes = await request('POST', '/reset-password', { email: testEmail, otp: actualOtp, newPassword });
    console.log('Reset Password Response:', resetRes.statusCode, resetRes.body);

    // 7. Login with New Password
    console.log(`\nLogging in with new password...`);
    const loginNew = await request('POST', '/login', { email: testEmail, password: newPassword });
    console.log('Login New Password Response:', loginNew.statusCode, loginNew.body.success ? 'Success' : 'Fail');

    // 8. Login with Old Password
    console.log(`\nLogging in with old password...`);
    const loginOld = await request('POST', '/login', { email: testEmail, password: oldPassword });
    console.log('Login Old Password Response:', loginOld.statusCode, loginOld.body.success ? 'Success' : 'Fail');

    console.log('\nAll tests completed.');
    process.exit(0);
  } catch (err) {
    console.error('Test Error:', err);
    process.exit(1);
  }
};

runTests();
