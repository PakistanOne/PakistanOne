const cheerio = require('cheerio');
const BaseCrawler = require('./BaseCrawler');
const GovernmentOffice = require('../models/GovernmentOffice');

class StructuredContentNormalizer {
  clean(value) { return String(value || '').replace(/\s+/g, ' ').trim(); }

  unique(values) {
    return [...new Set(values.map(value => this.clean(value))
      .filter(value => value.length >= 3 && value.length <= 600))];
  }
}

class StructuredOfficialCrawler extends BaseCrawler {
  constructor({ sourceKey, sourceName, allowedHost, pages, freshnessDays = 30, ...options }) {
    super({
      sourceKey, sourceName, allowedHost,
      entryPoints: pages.map(page => page.url),
      allowlistPattern: /$a/,
      collections: { offices: GovernmentOffice },
      maxPages: pages.length,
      freshnessDays,
      ...options,
    });
    this.pages = pages;
    this.contentNormalizer = options.contentNormalizer || new StructuredContentNormalizer();
  }

  // These sources are deliberately page-bounded. DGIP remains the link-following crawler.
  discoverLinks() { return []; }

  extract(html, url) {
    const $ = cheerio.load(html);
    const root = $('main, article, .entry-content, .page-content, #content').first().length
      ? $('main, article, .entry-content, .page-content, #content').first() : $('body');
    const sections = [];
    root.find('h1,h2,h3,h4,h5,h6').each((_, heading) => {
      const title = this.contentNormalizer.clean($(heading).text());
      if (!title) return;
      const values = [];
      $(heading).nextUntil('h1,h2,h3,h4,h5,h6').each((__, block) => {
        const node = $(block);
        const listItems = node.is('li') ? [this.contentNormalizer.clean(node.text())]
          : node.find('li').map((___, item) => this.contentNormalizer.clean($(item).text())).get();
        const rows = node.is('tr') ? [this.contentNormalizer.clean(node.text())]
          : node.find('tr').map((___, row) => this.contentNormalizer.clean($(row).find('th,td')
            .map((____, cell) => this.contentNormalizer.clean($(cell).text())).get().join(' — '))).get();
        if (listItems.length || rows.length) values.push(...listItems, ...rows);
        else if (node.is('p,div')) values.push(this.contentNormalizer.clean(node.text()));
      });
      sections.push({ title, values: this.contentNormalizer.unique(values) });
    });
    return {
      url,
      pageTitle: this.contentNormalizer.clean($('h1').first().text() || $('title').text()),
      sections,
      bodyText: this.contentNormalizer.clean($('body').text()),
      tables: $('table').map((_, table) => [$(table).find('tr').map((__, row) =>
        [$(row).find('th,td').map((___, cell) => this.contentNormalizer.clean($(cell).text())).get()]).get()]).get(),
    };
  }

  normalize(rawData, url) {
    const page = this.pages.find(candidate => candidate.url === url);
    if (!page) return {};
    const sectionValues = pattern => this.contentNormalizer.unique(rawData.sections
      .filter(section => pattern.test(section.title))
      .flatMap(section => section.values));
    const requiredDocuments = sectionValues(/document|required attachment|required record|what.*need/i);
    const eligibility = sectionValues(/eligib|who can|criteria|qualification/i);
    const timing = sectionValues(/processing time|time limit|timeline|delivery time|duration/i).join(' ');
    const numbers = [...timing.matchAll(/\b(\d{1,3})\b/g)].map(match => Number(match[1]));

    const sourcePatch = page.extractor ? page.extractor(rawData) : {};
    return {
      services: page.serviceIds.map(serviceId => ({
        serviceId,
        officialLink: url,
        ...(requiredDocuments.length ? { requiredDocuments: requiredDocuments.slice(0, 20) } : {}),
        ...(eligibility.length ? { eligibility: eligibility.slice(0, 15) } : {}),
        ...(numbers.length && /day|working day/i.test(timing) ? {
          processingTime: {
            min: Math.min(...numbers), max: Math.max(...numbers),
            unit: 'days (published by the official source)',
          },
        } : {}),
        ...sourcePatch,
      })),
    };
  }
}

module.exports = StructuredOfficialCrawler;
module.exports.StructuredContentNormalizer = StructuredContentNormalizer;
