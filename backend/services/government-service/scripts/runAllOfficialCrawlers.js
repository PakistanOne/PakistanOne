const dotenv = require('dotenv');
const mongoose = require('mongoose');
const connectDB = require('../config/db');
const { runAllOfficialCrawlers } = require('../crawlers/scheduler');

class OfficialCrawlerRunner {
  constructor({ databaseConnector = connectDB, database = mongoose,
    crawlerOperation = runAllOfficialCrawlers, environmentLoader = dotenv } = {}) {
    this.connectDB = databaseConnector;
    this.mongoose = database;
    this.runAllOfficialCrawlers = crawlerOperation;
    this.dotenv = environmentLoader;
  }

  reportResults(results) {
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
  }

  async run() {
    this.dotenv.config();
    try {
      await this.connectDB();
      const results = await this.runAllOfficialCrawlers();
      this.reportResults(results);
      return results;
    } finally { await this.mongoose.disconnect(); }
  }
}

const officialCrawlerRunner = new OfficialCrawlerRunner();
if (require.main === module) {
  officialCrawlerRunner.run().catch(error => {
    console.error('Official crawler run failed:', error.message);
    process.exitCode = 1;
  });
}

module.exports = { OfficialCrawlerRunner, officialCrawlerRunner };
