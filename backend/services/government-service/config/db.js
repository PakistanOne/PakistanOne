const mongoose = require('mongoose');
const dns = require('dns');

// Match the existing services' Atlas DNS configuration.
class DatabaseConnection {
  constructor(database = mongoose, dnsResolver = dns, environment = process.env) {
    this.mongoose = database;
    this.dns = dnsResolver;
    this.environment = environment;
    this.dnsServers = ['8.8.8.8', '8.8.4.4'];
    this.dns.setServers(this.dnsServers);
  }

  async connect() {
    await this.mongoose.connect(this.environment.MONGO_URI);
    console.log('Government database connected');
  }
}

const databaseConnection = new DatabaseConnection();
const connectDB = databaseConnection.connect.bind(databaseConnection);
module.exports = connectDB;
module.exports.DatabaseConnection = DatabaseConnection;
module.exports.databaseConnection = databaseConnection;
