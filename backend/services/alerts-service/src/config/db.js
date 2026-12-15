const mongoose = require('mongoose');
const dns = require('node:dns');

// Some local and campus networks refuse MongoDB Atlas SRV lookups. Education
// already uses public DNS for the same reason, so keep Alerts consistent.
const dnsServers = (process.env.DNS_SERVERS || '8.8.8.8,8.8.4.4')
  .split(',')
  .map(value => value.trim())
  .filter(Boolean);
if (dnsServers.length) dns.setServers(dnsServers);

class AlertsDatabase {
  async connectDB() {
    if (!process.env.MONGO_URI) throw new Error('MONGO_URI is required');
    await mongoose.connect(process.env.MONGO_URI, {
      dbName: 'pakistanone_alerts',
      serverSelectionTimeoutMS: 10000,
    });
  }
}

const instance = new AlertsDatabase();

module.exports = instance.connectDB.bind(instance);
