const mongoose = require('mongoose');

async function connectDB() {
  if (!process.env.MONGO_URI) {
    throw new Error('MONGO_URI is missing from the .env file');
  }

  await mongoose.connect(process.env.MONGO_URI, {
    dbName: 'pakistanone_islamic',
    serverSelectionTimeoutMS: 10000
  });

  console.log('MongoDB connected: pakistanone_islamic');
}

module.exports = connectDB;