require('dotenv').config();
const mongoose = require('mongoose');
const connectDB = require('../config/db');
const { runAllOfficialCrawlers } = require('../crawlers/scheduler');

async function run() {
  try {
    await connectDB();
    const results = await runAllOfficialCrawlers();
    for (const result of results) {
      if (!result.ok) {
        console.warn(`${result.sourceKey}: failed safely; seeded fallback remains active.`);
        continue;
      }
      const { report } = result;
      console.log(`${result.sourceKey}: ${report.pagesVisited.length} pages visited, ` +
        `${report.saved.services} service patches, ${report.saved.offices} office updates, ` +
        `${report.pagesFailed.length} page failures.`);
    }
  } finally { await mongoose.disconnect(); }
}

run().catch(error => {
  console.error('Official crawler run failed:', error.message);
  process.exitCode = 1;
});
