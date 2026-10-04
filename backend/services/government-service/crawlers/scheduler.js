const cron = require('node-cron');
const DgipPassportCrawler = require('./DgipPassportCrawler');
const crawlerRepository = require('../repositories/crawlerRepository');
const { createOfficialCrawlers } = require('./registry');

let running = false;
const runCrawler = async crawler => {
  const run = await crawlerRepository.startRun({ sourceKey: crawler.sourceKey, sourceName: crawler.sourceName });
  try {
    const report = await crawler.crawl();
    const status = report.pagesFailed.length ? 'partial' : 'success';
    await crawlerRepository.finishRun(run._id, {
      status, pagesVisited: report.pagesVisited.length, pagesFailed: report.pagesFailed.length,
      serviceUpdates: report.saved.services, officeUpdates: report.saved.offices,
      failures: report.pagesFailed.slice(0, 20),
    });
    return report;
  } catch (error) {
    await crawlerRepository.finishRun(run._id, {
      status: 'failed', failures: [{ message: error.message.slice(0, 500) }],
    });
    throw error;
  }
};

const runDgipCrawler = async () => {
  if (running) return;
  running = true;
  try {
    const report = await runCrawler(new DgipPassportCrawler());
    console.log(`DGIP crawl completed: ${report.pagesVisited.length} pages, ${report.saved.services} service updates, ${report.saved.offices} office updates.`);
    if (report.pagesFailed.length) console.warn(`DGIP crawl skipped ${report.pagesFailed.length} failed pages.`);
  } catch (error) {
    console.error('DGIP crawl failed:', error.message);
  } finally { running = false; }
};

const runAllOfficialCrawlers = async () => {
  if (running) return [];
  running = true;
  const results = [];
  try {
    for (const crawler of createOfficialCrawlers()) {
      try {
        const report = await runCrawler(crawler);
        results.push({ sourceKey: crawler.sourceKey, ok: true, report });
      } catch (error) {
        console.error(`${crawler.sourceName} crawl failed:`, error.message);
        results.push({ sourceKey: crawler.sourceKey, ok: false, error: error.message });
      }
    }
    return results;
  } finally { running = false; }
};

const scheduleDgipCrawler = () => {
  const expression = process.env.DGIP_CRAWL_CRON || '0 3 * * *';
  if (!cron.validate(expression)) throw new Error('DGIP_CRAWL_CRON is invalid.');
  return cron.schedule(expression, runDgipCrawler, { timezone: 'Asia/Karachi' });
};

const scheduleGovernmentCrawlers = () => {
  const expression = process.env.GOVERNMENT_CRAWL_CRON || process.env.DGIP_CRAWL_CRON || '0 3 * * *';
  if (!cron.validate(expression)) throw new Error('GOVERNMENT_CRAWL_CRON is invalid.');
  return cron.schedule(expression, runAllOfficialCrawlers, { timezone: 'Asia/Karachi' });
};

module.exports = { runCrawler, runDgipCrawler, runAllOfficialCrawlers, scheduleDgipCrawler, scheduleGovernmentCrawlers };
