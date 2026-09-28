require('dotenv').config();
const mongoose = require('mongoose');
const connectDB = require('../config/db');
const DgipPassportCrawler = require('../crawlers/DgipPassportCrawler');

async function run() {
  try {
    await connectDB();
    const report = await new DgipPassportCrawler().crawl();
    console.log(`DGIP crawl completed: ${report.pagesVisited.length} pages visited; ${report.saved.services} service updates; ${report.saved.offices} office updates; ${report.pagesFailed.length} page failures.`);
    if (report.pagesFailed.length) process.exitCode = 1;
  } finally { await mongoose.disconnect(); }
}

run().catch(error => {
  console.error('DGIP crawl failed:', error.message);
  process.exitCode = 1;
});
