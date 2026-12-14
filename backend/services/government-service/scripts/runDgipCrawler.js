const dotenv = require('dotenv');
const mongoose = require('mongoose');
const connectDB = require('../config/db');
const DgipPassportCrawler = require('../crawlers/DgipPassportCrawler');

class DgipCrawlerRunner {
  constructor({ databaseConnector = connectDB, database = mongoose,
    CrawlerClass = DgipPassportCrawler, environmentLoader = dotenv } = {}) {
    this.connectDB = databaseConnector;
    this.mongoose = database;
    this.CrawlerClass = CrawlerClass;
    this.dotenv = environmentLoader;
  }

  async run() {
    this.dotenv.config();
    try {
      await this.connectDB();
      const report = await new this.CrawlerClass().crawl();
      console.log(`DGIP crawl completed: ${report.pagesVisited.length} pages visited; ${report.saved.services} service updates; ${report.saved.offices} office updates; ${report.pagesFailed.length} page failures.`);
      if (report.pagesFailed.length) process.exitCode = 1;
      return report;
    } finally { await this.mongoose.disconnect(); }
  }
}

const dgipCrawlerRunner = new DgipCrawlerRunner();
if (require.main === module) {
  dgipCrawlerRunner.run().catch(error => {
    console.error('DGIP crawl failed:', error.message);
    process.exitCode = 1;
  });
}

module.exports = { DgipCrawlerRunner, dgipCrawlerRunner };
