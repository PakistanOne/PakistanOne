const mongoose = require('mongoose');
const dns = require('dns');

// Match the existing services' Atlas DNS configuration.
dns.setServers(['8.8.8.8', '8.8.4.4']);

const connectDB = async () => {
  await mongoose.connect(process.env.MONGO_URI);
  console.log('Government database connected');
};

module.exports = connectDB;
