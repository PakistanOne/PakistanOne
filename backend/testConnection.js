require('dotenv').config();
const mongoose = require('mongoose');
const dns = require('dns');

// Force Node.js to use Google's Public DNS to bypass local DNS blocks
dns.setServers(['8.8.8.8', '8.8.4.4']);

console.log('--- MongoDB Diagnostic Test ---');
console.log(`Node.js Version: ${process.version}`);
console.log(`Mongoose Version: ${require('mongoose/package.json').version}`);
console.log(`MongoDB Driver Version: ${require('mongodb/package.json').version}`);
console.log(`MONGO_URI exists in environment: ${!!process.env.MONGO_URI}`);
console.log('-------------------------------');

const testConnection = async () => {
  if (!process.env.MONGO_URI) {
    console.error('ERROR: MONGO_URI is not defined in the environment variables.');
    process.exit(1);
  }

  console.log(`Attempting connection to MongoDB Atlas...`);

  try {
    // Attempt connection
    await mongoose.connect(process.env.MONGO_URI);
    console.log('✅ Connection Successful!');
    process.exit(0);
  } catch (error) {
    console.error('❌ Connection Failed!\n');
    console.error('--- COMPLETE ERROR OBJECT ---');
    console.dir(error, { depth: null });
    console.error('-----------------------------');
    process.exit(1);
  }
};

testConnection();
