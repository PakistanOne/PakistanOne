const mongoose = require('mongoose');
const dns = require('node:dns');

class HealthDatabase {
  async connectDB() {
    if (!process.env.MONGO_URI) {
      throw new Error('MONGO_URI is missing in .env');
    }

    if (process.env.DNS_SERVERS) {
      dns.setServers(
        process.env.DNS_SERVERS.split(',').map(value => value.trim())
      );
    }

    await mongoose.connect(process.env.MONGO_URI, {
      dbName: 'pakistanone_health',
      serverSelectionTimeoutMS: 10000,
    });

    console.log('Health database connected successfully.');
  }
}

const instance = new HealthDatabase();

module.exports = instance.connectDB.bind(instance);
