const mongoose = require('mongoose');
const dns = require('dns');

class DatabaseConnection {
  constructor({ mongooseLibrary = mongoose, dnsLibrary = dns, environment = process.env } = {}) {
    this.mongoose = mongooseLibrary;
    this.dns = dnsLibrary;
    this.environment = environment;
    this.dnsServers = ['8.8.8.8', '8.8.4.4'];
    this.configureDns();
  }

  configureDns() {
    this.dns.setServers(this.dnsServers);
  }

  async connect() {
    try {
      const connection = await this.mongoose.connect(this.environment.MONGO_URI);
      console.log(`MongoDB Connected: ${connection.connection.host}`);
      return connection;
    } catch (error) {
      console.error(`Error: ${error.message}`);
      process.exit(1);
    }
  }
}

const databaseConnection = new DatabaseConnection();
const connectDB = databaseConnection.connect.bind(databaseConnection);

module.exports = connectDB;
module.exports.DatabaseConnection = DatabaseConnection;
module.exports.databaseConnection = databaseConnection;
