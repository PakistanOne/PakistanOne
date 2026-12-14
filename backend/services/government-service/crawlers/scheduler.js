const cron = require('node-cron');
const DgipPassportCrawler = require('./DgipPassportCrawler');
const crawlerRepository = require('../repositories/crawlerRepository');
const crawlerRegistry = require('./registry');

class CrawlerScheduler {
  constructor({ cronLibrary = cron, repository = crawlerRepository, registry = crawlerRegistry,
    DgipCrawler = DgipPassportCrawler, environment = process.env } = {}) {
    this.cron = cronLibrary;
    this.crawlerRepository = repository;
    this.crawlerRegistry = registry;
    this.DgipPassportCrawler = DgipCrawler;
    this.environment = environment;
    this.running = false;
  }

  async runCrawler(crawler) {
    const run = await this.crawlerRepository.startRun({
      sourceKey: crawler.sourceKey, sourceName: crawler.sourceName,
    });
    try {
      const report = await crawler.crawl();
      const status = report.pagesFailed.length ? 'partial' : 'success';
      await this.crawlerRepository.finishRun(run._id, {
        status, pagesVisited: report.pagesVisited.length, pagesFailed: report.pagesFailed.length,
        serviceUpdates: report.saved.services, officeUpdates: report.saved.offices,
        failures: report.pagesFailed.slice(0, 20),
      });
      return report;
    } catch (error) {
      await this.crawlerRepository.finishRun(run._id, {
        status: 'failed', failures: [{ message: error.message.slice(0, 500) }],
      });
      throw error;
    }
  }

  async runDgipCrawler() {
    if (this.running) return undefined;
    this.running = true;
    try {
      const report = await this.runCrawler(new this.DgipPassportCrawler());
      console.log(`DGIP crawl completed: ${report.pagesVisited.length} pages, ${report.saved.services} service updates, ${report.saved.offices} office updates.`);
      if (report.pagesFailed.length) console.warn(`DGIP crawl skipped ${report.pagesFailed.length} failed pages.`);
      return undefined;
    } catch (error) {
      console.error('DGIP crawl failed:', error.message);
      return undefined;
    } finally { this.running = false; }
  }

  async runAllOfficialCrawlers() {
    if (this.running) return [];
    this.running = true;
    const results = [];
    try {
      for (const crawler of this.crawlerRegistry.createOfficialCrawlers()) {
        try {
          const report = await this.runCrawler(crawler);
          results.push({ sourceKey: crawler.sourceKey, ok: true, report });
        } catch (error) {
          console.error(`${crawler.sourceName} crawl failed:`, error.message);
          results.push({ sourceKey: crawler.sourceKey, ok: false, error: error.message });
        }
      }
      return results;
    } finally { this.running = false; }
  }

  scheduleDgipCrawler() {
    const expression = this.environment.DGIP_CRAWL_CRON || '0 3 * * *';
    if (!this.cron.validate(expression)) throw new Error('DGIP_CRAWL_CRON is invalid.');
    return this.cron.schedule(expression, this.runDgipCrawler.bind(this), { timezone: 'Asia/Karachi' });
  }

  scheduleGovernmentCrawlers() {
    const expression = this.environment.GOVERNMENT_CRAWL_CRON || this.environment.DGIP_CRAWL_CRON || '0 3 * * *';
    if (!this.cron.validate(expression)) throw new Error('GOVERNMENT_CRAWL_CRON is invalid.');
    return this.cron.schedule(expression, this.runAllOfficialCrawlers.bind(this), { timezone: 'Asia/Karachi' });
  }
}

const crawlerScheduler = new CrawlerScheduler();
module.exports = {
  CrawlerScheduler,
  crawlerScheduler,
  runCrawler: crawlerScheduler.runCrawler.bind(crawlerScheduler),
  runDgipCrawler: crawlerScheduler.runDgipCrawler.bind(crawlerScheduler),
  runAllOfficialCrawlers: crawlerScheduler.runAllOfficialCrawlers.bind(crawlerScheduler),
  scheduleDgipCrawler: crawlerScheduler.scheduleDgipCrawler.bind(crawlerScheduler),
  scheduleGovernmentCrawlers: crawlerScheduler.scheduleGovernmentCrawlers.bind(crawlerScheduler),
};
