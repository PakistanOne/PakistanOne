const axios = require('axios');
const cheerio = require('cheerio');
const crawlerRepository = require('../repositories/crawlerRepository');
const { validatePatch } = require('../services/crawlerValidationService');

class BaseCrawler {
  constructor({ sourceKey, sourceName, entryPoints, allowlistPattern, allowedHost, collections,
    maxPages = 40, delayMs = 250, freshnessDays = 30, snapshotRepository = crawlerRepository }) {
    this.sourceKey = sourceKey;
    this.sourceName = sourceName;
    this.entryPoints = entryPoints;
    this.allowlistPattern = allowlistPattern;
    this.allowedHost = allowedHost.replace(/^www\./, '').toLowerCase();
    this.collections = collections;
    this.maxPages = maxPages;
    this.delayMs = delayMs;
    this.freshnessDays = freshnessDays;
    this.snapshotRepository = snapshotRepository;
  }

  async fetchPage(url) {
    const response = await axios.get(url, {
      timeout: 20000,
      maxContentLength: 2 * 1024 * 1024,
      headers: { 'User-Agent': 'PakistanOneCrawler/1.0 (educational project; daily bounded crawl)' },
      responseType: 'text',
    });
    if (!/text\/html/i.test(response.headers['content-type'] || '')) {
      throw new Error(`Expected HTML from ${url}`);
    }
    return response.data;
  }

  discoverLinks(html, baseUrl, allowlistPattern = this.allowlistPattern) {
    const $ = cheerio.load(html);
    const links = new Set();
    $('a[href]').each((_, element) => {
      try {
        const resolved = new URL($(element).attr('href'), baseUrl);
        const host = resolved.hostname.replace(/^www\./, '').toLowerCase();
        allowlistPattern.lastIndex = 0;
        if (resolved.protocol !== 'https:' || host !== this.allowedHost ||
            !allowlistPattern.test(resolved.pathname)) return;
        resolved.hostname = this.allowedHost;
        resolved.hash = '';
        resolved.search = '';
        links.add(resolved.href);
      } catch { /* Ignore malformed and non-HTTP links. */ }
    });
    return [...links];
  }

  extract() {
    throw new Error('extract(html, url) must be implemented by a crawler subclass.');
  }

  normalize() {
    throw new Error('normalize(rawData, url) must be implemented by a crawler subclass.');
  }

  async saveToDb(data, targetCollection) {
    if (targetCollection === 'services') {
      for (const record of data) {
        const { serviceId } = record;
        const patch = await validatePatch(record);
        const crawledAt = new Date();
        const expiresAt = new Date(crawledAt.getTime() + this.freshnessDays * 86400000);
        await this.snapshotRepository.upsertServicePatch({
          serviceId, sourceKey: this.sourceKey, sourceName: this.sourceName,
          priority: 100, patch, sourceUrl: this.currentUrl, crawledAt, expiresAt,
        });
      }
      return;
    }
    const Model = this.collections[targetCollection];
    if (!Model) throw new Error(`Unknown crawler target collection: ${targetCollection}`);
    for (const record of data) {
      const filter = targetCollection === 'services'
        ? { serviceId: record.serviceId }
        : { name: record.name, city: record.city };
      await Model.updateOne(filter, { $set: { ...record, dataSource: 'crawler' } },
        { upsert: true, runValidators: true });
    }
  }

  async crawl() {
    const queue = [...new Set(this.entryPoints)];
    const visited = new Set();
    const report = { pagesVisited: [], pagesFailed: [], discovered: [], saved: { services: 0, offices: 0 } };

    while (queue.length && visited.size < this.maxPages) {
      const url = queue.shift();
      if (visited.has(url)) continue;
      visited.add(url);
      try {
        this.currentUrl = url;
        const html = await this.fetchPage(url);
        report.pagesVisited.push(url);
        const discovered = this.discoverLinks(html, url);
        for (const link of discovered) {
          if (!visited.has(link) && !queue.includes(link) && visited.size + queue.length < this.maxPages) {
            queue.push(link);
            report.discovered.push(link);
          }
        }
        const normalized = this.normalize(this.extract(html, url), url);
        for (const targetCollection of ['services', 'offices']) {
          const records = normalized[targetCollection] || [];
          if (records.length) {
            await this.saveToDb(records, targetCollection);
            report.saved[targetCollection] += records.length;
          }
        }
      } catch (error) {
        report.pagesFailed.push({ url, message: error.message });
      }
      if (queue.length && this.delayMs) {
        await new Promise(resolve => setTimeout(resolve, this.delayMs));
      }
    }
    if (!report.pagesVisited.length) throw new Error(`${this.sourceName} crawl failed: no entry page could be fetched.`);
    return report;
  }
}

module.exports = BaseCrawler;
