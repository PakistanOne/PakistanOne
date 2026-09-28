const cron = require('node-cron');
const DgipPassportCrawler = require('./DgipPassportCrawler');

let running = false;
const runDgipCrawler = async () => {
  if (running) return;
  running = true;
  try {
    const report = await new DgipPassportCrawler().crawl();
    console.log(`DGIP crawl completed: ${report.pagesVisited.length} pages, ${report.saved.services} service updates, ${report.saved.offices} office updates.`);
    if (report.pagesFailed.length) console.warn(`DGIP crawl skipped ${report.pagesFailed.length} failed pages.`);
  } catch (error) {
    console.error('DGIP crawl failed:', error.message);
  } finally { running = false; }
};

const scheduleDgipCrawler = () => {
  const expression = process.env.DGIP_CRAWL_CRON || '0 3 * * *';
  if (!cron.validate(expression)) throw new Error('DGIP_CRAWL_CRON is invalid.');
  return cron.schedule(expression, runDgipCrawler, { timezone: 'Asia/Karachi' });
};

module.exports = { runDgipCrawler, scheduleDgipCrawler };
