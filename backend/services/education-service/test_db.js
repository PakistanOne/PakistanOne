const mongoose = require('mongoose');
const dns = require('dns');
dns.setServers(['8.8.8.8', '8.8.4.4']);
require('dotenv').config({ path: './.env' });
const Institute = require('./src/models/Institute');

const run = async () => {
  await mongoose.connect(process.env.MONGO_URI);
  const count = await Institute.countDocuments();
  console.log('Total institutes:', count);
  
  if(count > 0) {
     const sample = await Institute.findOne();
     console.log('Sample category:', sample.category);
  }
  process.exit(0);
};
run().catch(console.error);
