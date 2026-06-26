const mongoose = require('mongoose');
const dns = require('dns');

// Force Node.js to use Google's Public DNS to bypass local DNS restrictions
dns.setServers(['8.8.8.8', '8.8.4.4']);

/**
 * Connects to the MongoDB database using the provided MONGO_URI.
 * The process exits with a failure code if the connection cannot be established.
 */
const connectDB = async () => {
  try {
    const conn = await mongoose.connect(process.env.MONGO_URI);

    console.log(`MongoDB Connected: ${conn.connection.host}`);
  } catch (error) {
    console.error(`Error: ${error.message}`);
    // Exit process with failure
    process.exit(1);
  }
};

module.exports = connectDB;
