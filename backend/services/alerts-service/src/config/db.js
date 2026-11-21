const mongoose = require('mongoose');

async function connectDB() {
  if (!process.env.MONGO_URI) throw new Error('MONGO_URI is required');
  await mongoose.connect(process.env.MONGO_URI, {
    dbName: 'pakistanone_alerts',
    serverSelectionTimeoutMS: 10000,
  });
}

module.exports = connectDB;
