const mongoose = require('mongoose');

class DatabaseConnection {
  constructor({ mongoose: providedMongoose = mongoose } = {}) {
    this.mongoose = providedMongoose;
  }

  async connectDB() {
    if (!process.env.MONGO_URI) {
      throw new Error('MONGO_URI is missing from the .env file');
    }

    await this.mongoose.connect(process.env.MONGO_URI, {
      dbName: 'pakistanone_islamic',
      serverSelectionTimeoutMS: 10000
    });

    console.log('MongoDB connected: pakistanone_islamic');
  }
}

const instance = new DatabaseConnection();
module.exports = instance.connectDB.bind(instance);
module.exports.DatabaseConnection = DatabaseConnection;
module.exports.instance = instance;
