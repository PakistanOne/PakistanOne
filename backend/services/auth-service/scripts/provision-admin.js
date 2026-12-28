const { readFileSync } = require('node:fs');
const bcrypt = require('bcryptjs');
const mongoose = require('mongoose');
const User = require('../src/models/User');

async function provision() {
  const email = process.argv[2]?.trim().toLowerCase();
  if (!email || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email) || process.argv.length !== 3) {
    throw new Error('Provide the administrator email as the only argument.');
  }
  if (email.endsWith('.invalid') && process.env.NODE_ENV !== 'test') {
    throw new Error('Use a real administrator email outside the test environment.');
  }
  if (!process.env.MONGO_URI || process.stdin.isTTY) {
    throw new Error('Set the Auth database connection and supply the password on standard input.');
  }
  const password = readFileSync(0, 'utf8').replace(/\r?\n$/, '');
  if (password.length < 12 || Buffer.byteLength(password) > 72 || /[\r\n\0]/.test(password)) {
    throw new Error('Use at least 12 characters, up to 72 bytes, on one line.');
  }

  try {
    await mongoose.connect(process.env.MONGO_URI, { serverSelectionTimeoutMS: 10000 });
  } catch {
    throw new Error('Could not connect to the configured Auth database.');
  }

  try {
    await User.init();
    const createdAt = new Date();
    const result = await User.updateOne({ email }, { $setOnInsert: {
      email, role: 'admin', fullName: 'PakistanOne Administrator',
      password: await bcrypt.hash(password, 10), isVerified: true,
      createdAt, updatedAt: createdAt,
    } }, { upsert: true, runValidators: true, timestamps: false, setDefaultsOnInsert: true })
      .catch(error => {
        if (error.code !== 11000) throw error;
        return { upsertedCount: 0 };
      });
    if (result.upsertedCount === 1) {
      console.log('Administrator created in the configured Auth database.');
      return;
    }
    const account = await User.findOne({ email }).select('role password').lean();
    if (account?.role !== 'admin' || !account.password || !(await bcrypt.compare(password, account.password))) {
      throw new Error('The email already exists with different credentials or permissions. The account was left unchanged.');
    }
    console.log('The existing administrator credentials match.');
  } finally {
    await mongoose.disconnect();
  }
}

provision().catch(error => {
  console.error(error instanceof mongoose.Error || error.name === 'MongoServerError'
    ? 'Administrator provisioning failed in the configured Auth database.'
    : error.message);
  process.exitCode = 1;
});
