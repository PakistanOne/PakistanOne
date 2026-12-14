const cheerio = require('cheerio');
const BaseCrawler = require('./BaseCrawler');
const GovernmentService = require('../models/GovernmentService');
const GovernmentOffice = require('../models/GovernmentOffice');

// DGIP publishes application-counter instructions, but not a stable enum of
// tracking labels. These v1 lifecycle stages reflect its published flow from
// verification through production, dispatch and collection/delivery.
const PASSPORT_STATUS_WORKFLOW = Object.freeze([
  'Application Submitted',
  'Under Verification',
  'Approved for Production',
  'Passport Printing',
  'Dispatched',
  'Ready for Collection / Delivery',
  'Completed',
]);

class DgipContentNormalizer {
  clean(value) { return String(value || '').replace(/\s+/g, ' ').trim(); }

  money(value) { return Number(this.clean(value).replace(/[^0-9]/g, '')); }

  unique(values) { return [...new Set(values.map(value => this.clean(value)).filter(Boolean))]; }

  uniqueFees(fees) { return [...new Map(fees.map(fee => [fee.tier, fee])).values()]; }
}

class DgipPassportCrawler extends BaseCrawler {
  constructor(options = {}) {
    super({
      sourceKey: 'dgip-passport',
      sourceName: 'Directorate General of Immigration & Passports',
      entryPoints: [
        'https://dgip.gov.pk/passport/ordinary-passport.php',
        'https://dgip.gov.pk/passport/types.php',
        'https://dgip.gov.pk/passport/process.php',
        'https://dgip.gov.pk/contactus/offices.php',
      ],
      allowlistPattern: /^\/(?:passport|contactus)\//,
      allowedHost: 'dgip.gov.pk',
      collections: { services: GovernmentService, offices: GovernmentOffice },
      ...options,
    });
    this.contentNormalizer = options.contentNormalizer || new DgipContentNormalizer();
  }

  extract(html, url) {
    const path = new URL(url).pathname;
    const $ = cheerio.load(html);
    if (path === '/contactus/offices.php') return this.extractOffices($);
    if (path === '/passport/ordinary-passport.php') return this.extractOrdinaryPassport($);
    if (path === '/passport/process.php') return this.extractProcess($);
    if (path === '/passport/types.php') return { kind: 'passportTypes' };
    return { kind: 'ignored' };
  }

  extractOrdinaryPassport($) {
    const requiredDocuments = this.contentNormalizer.unique($('#docs-required').closest('.card').find('li')
      .map((_, element) => $(element).text()).get());
    const validity = this.contentNormalizer.unique($('#validity').closest('.card').find('li')
      .map((_, element) => $(element).text()).get());
    const processing = $('#duration').closest('.card').find('table tr').slice(1).map((_, row) => {
      const cells = $(row).find('th,td').map((__, cell) => this.contentNormalizer.clean($(cell).text())).get();
      return { category: cells.at(-2), duration: Number((cells.at(-1)?.match(/\d+/) || [])[0]) };
    }).get().filter(row => row.category && Number.isFinite(row.duration));

    const fees = [];
    $('#fast-track').closest('.card').find('table tr').slice(1).each((_, row) => {
      const cells = $(row).find('th,td').map((__, cell) => this.contentNormalizer.clean($(cell).text())).get();
      if (cells.length < 4) return;
      for (const [period, raw] of [['5 Years', cells[2]], ['10 Years', cells[3]]]) {
        const amount = this.contentNormalizer.money(raw);
        if (amount) fees.push({ tier: `${cells[1]} / ${period} / MRP Fast Track`, amount, currency: 'PKR' });
      }
    });
    let category;
    $('#pp-fee').closest('.card').find('table tr').slice(1).each((_, row) => {
      const cells = $(row).find('th,td').map((__, cell) => this.contentNormalizer.clean($(cell).text())).get();
      let period; let normal; let urgent;
      if (cells.length >= 5) {
        category = cells[1]; [period, normal, urgent] = cells.slice(2, 5);
      } else if (cells.length === 3) {
        [period, normal, urgent] = cells;
      } else return;
      for (const [priority, raw] of [['Normal', normal], ['Urgent', urgent]]) {
        const amount = this.contentNormalizer.money(raw);
        if (category && amount) fees.push({ tier: `${category} / ${period} / MRP ${priority}`, amount, currency: 'PKR' });
      }
    });
    if (!requiredDocuments.length || !processing.length || !fees.length) {
      throw new Error('DGIP ordinary passport page did not contain the expected documents, duration and fee sections.');
    }
    return { kind: 'ordinaryPassport', requiredDocuments, validity, processing,
      fees: this.contentNormalizer.uniqueFees(fees) };
  }

  extractProcess($) {
    const steps = this.contentNormalizer.unique($('h5').map((_, element) => this.contentNormalizer.clean($(element).text())).get()
      .filter(value => /^Step\s+\d+/i.test(value))
      .map(value => value.replace(/^Step\s+\d+\s*[–—-]\s*/i, '')));
    return { kind: 'passportProcess', steps };
  }

  extractOffices($) {
    const offices = [];
    $('table').each((_, table) => {
      const headers = $(table).find('tr').first().find('th,td').map((__, cell) => this.contentNormalizer.clean($(cell).text())).get();
      if (headers[1] !== 'City') return;
      const rawProvince = this.contentNormalizer.clean($(table).closest('.card').find('.card-header').first().text());
      const province = rawProvince === 'KPK' ? 'Khyber Pakhtunkhwa' : rawProvince;
      $(table).find('tr').slice(1).each((__, row) => {
        const cells = $(row).find('th,td').map((___, cell) => this.contentNormalizer.clean($(cell).text())).get();
        const city = cells[1];
        if (!city || /\b(?:EPO|HQ|OPF|National Assembly|Provincial Assembly|Asaan Khidmat)\b/i.test(city)) return;
        offices.push({ name: `DGI&P Passport Office - ${city}`,
          department: 'Directorate General of Immigration & Passports (DGI&P)', address: cells[2],
          city, province, phone: cells[3], servicesSupported: ['passport-renewal'] });
      });
    });
    if (!offices.length) throw new Error('DGIP office page did not contain the expected regional office tables.');
    return { kind: 'offices', offices };
  }

  normalize(rawData, url) {
    if (rawData.kind === 'ordinaryPassport') {
      const durations = rawData.processing.map(item => item.duration);
      return { services: [{ serviceId: 'passport-renewal', requiredDocuments: rawData.requiredDocuments,
        fees: rawData.fees,
        processingTime: { min: Math.min(...durations), max: Math.max(...durations),
          unit: 'working days (DGIP published; courier time excluded)' },
        // The HTML publishes MRP normal/urgent/fast-track amounts. It only links
        // to a separate EPO schedule, so no executive amount is invented.
        description: `DGI&P ordinary passport renewal. Published validity options: ${rawData.validity.join(', ')}. MRP fee tiers, documents and processing times were crawled from the official page; separate Executive Passport Office service charges are not included.`,
        officialLink: url }] };
    }
    if (rawData.kind === 'passportProcess' && rawData.steps.length) {
      // Do not persist the scraped "how to apply" counter steps as tracking statuses.
      return { services: [{ serviceId: 'passport-renewal', workflow: [...PASSPORT_STATUS_WORKFLOW] }] };
    }
    if (rawData.kind === 'passportTypes') {
      return { services: [{ serviceId: 'passport-renewal',
        shortDescription: 'Renew an ordinary Pakistani Machine-Readable Passport or e-Passport.' }] };
    }
    if (rawData.kind === 'offices') return { offices: rawData.offices };
    return {};
  }
}

module.exports = DgipPassportCrawler;
module.exports.DgipContentNormalizer = DgipContentNormalizer;
