const mongoose = require('mongoose');
const dns = require('dns');

class FinanceDatabaseConnection {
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
      const uri = this.environment.FINANCE_MONGO_URI || this.environment.MONGO_URI;
      const connection = await this.mongoose.connect(uri);
      console.log(`Finance MongoDB Connected: ${connection.connection.host}`);
      return connection;
    } catch (error) {
      console.error(`Finance database error: ${error.message}`);
      process.exit(1);
    }
  }
}

const financeDatabaseConnection = new FinanceDatabaseConnection();
const connectDB = financeDatabaseConnection.connect.bind(financeDatabaseConnection);

module.exports = connectDB;
module.exports.FinanceDatabaseConnection = FinanceDatabaseConnection;
module.exports.financeDatabaseConnection = financeDatabaseConnection;
