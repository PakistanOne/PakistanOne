const { test } = require('node:test');
const assert = require('node:assert/strict');
const BaseCrawler = require('../crawlers/BaseCrawler');
const DgipPassportCrawler = require('../crawlers/DgipPassportCrawler');
const StructuredOfficialCrawler = require('../crawlers/StructuredOfficialCrawler');
const sourceExtractors = require('../crawlers/sourceExtractors');
const GovernmentOffice = require('../models/GovernmentOffice');

class CrawlerTestSuite {
  register() {
test('BaseCrawler follows only discovered, allowlisted DGIP links and upserts crawler data', async () => {
  const writes = [];
  const snapshotRepository = { upsertServicePatch: async data => writes.push(data) };
  class TestCrawler extends BaseCrawler {
    constructor() {
      super({ sourceKey: 'test-source', sourceName: 'Test Source',
        entryPoints: ['https://dgip.gov.pk/passport/a.php'],
        allowlistPattern: /^\/(?:passport|contactus)\//, allowedHost: 'dgip.gov.pk',
        collections: { offices: { updateOne: async () => {} } }, snapshotRepository,
        maxPages: 5, delayMs: 0 });
    }
    async fetchPage(url) {
      if (url.endsWith('/a.php')) return `<a href="b.php?x=1#part">B</a><a href="/visa/no.php">Visa</a>
        <a href="https://evil.example/passport/no.php">External</a><a href="http://dgip.gov.pk/passport/insecure.php">HTTP</a>`;
      if (url.endsWith('/b.php')) return '<p>discovered page</p>';
      throw new Error('Unexpected URL');
    }
    extract(html, url) { return { id: url.endsWith('/a.php') ? 'a' : 'b' }; }
    normalize(raw) { return { services: [{ serviceId: raw.id, shortDescription: `Verified service ${raw.id}`,
      officialLink: `https://dgip.gov.pk/${raw.id}` }] }; }
  }
  const report = await new TestCrawler().crawl();
  assert.deepEqual(report.pagesVisited, [
    'https://dgip.gov.pk/passport/a.php', 'https://dgip.gov.pk/passport/b.php',
  ]);
  assert.equal(report.discovered.length, 1);
  assert.equal(writes.length, 2);
  for (const write of writes) {
    assert.equal(write.sourceKey, 'test-source');
    assert.match(write.patch.officialLink, /^https:\/\/dgip\.gov\.pk\//);
    assert.ok(write.expiresAt > write.crawledAt);
  }
});

test('source-specific extractors publish only verified official fields', () => {
  const driving = sourceExtractors.drivingRequirements({ bodyText:
    'Requirements: CNIC of the Concerned District. Medical Form duly signed. Fee Slip deposit in the designated Bank. After fulfilling the above requirements.' });
  assert.equal(driving.requiredDocuments.length, 3);
  const police = sourceExtractors.policeClearance({ bodyText:
    'Submit the application along with CNIC, passport copy & 2 pictures in the SP office. Collect the certificate within 7 working days.' });
  assert.equal(police.processingTime.max, 7);
  assert.equal(police.requiredDocuments.length, 1);
  const birth = sourceExtractors.birthRegistration({ tables: [[
    ['1', 'Registration & Certificate of Birth', 'Download Form', '2 Days'],
  ]] });
  assert.deepEqual(birth.processingTime, { min: 2, max: 2, unit: 'days (official notified target)' });
  const degree = sourceExtractors.degreeAttestation({ bodyText:
    'Applicants are required to upload clear and legible scanned copies of their CNIC (both front and back) along with degree(s) / transcript(s). The attestation fee is Rs. 3,000 per document.' });
  assert.equal(degree.fees[0].amount, 3000);
  assert.ok(degree.requiredDocuments.length >= 2);
});

test('structured official crawler only publishes strongly labelled sections', () => {
  const crawler = new StructuredOfficialCrawler({
    sourceKey: 'kp-test', sourceName: 'KP Test', allowedHost: 'example.gov.pk', delayMs: 0,
    pages: [{ url: 'https://example.gov.pk/service', serviceIds: ['driving-license'] }],
  });
  const html = `<main><h1>Driving licence</h1><h2>Required Documents</h2>
    <ul><li>Original CNIC</li><li>Medical certificate</li></ul><h2>Eligibility Criteria</h2>
    <p>Applicant must be at least 18 years old.</p><h2>Processing Time</h2><p>3 to 7 working days</p>
    <h2>News</h2><p>This unrelated content must not be published.</p></main>`;
  const normalized = crawler.normalize(crawler.extract(html, 'https://example.gov.pk/service'),
    'https://example.gov.pk/service').services[0];
  assert.deepEqual(normalized.requiredDocuments, ['Original CNIC', 'Medical certificate']);
  assert.deepEqual(normalized.eligibility, ['Applicant must be at least 18 years old.']);
  assert.deepEqual(normalized.processingTime, { min: 3, max: 7, unit: 'days (published by the official source)' });
  assert.equal(normalized.description, undefined);
});

test('DGIP extractor maps fees, documents, processing, workflow and regional offices', async () => {
  const crawler = new DgipPassportCrawler({ collections: {}, delayMs: 0 });
  const ordinary = `
    <div class="card"><div class="card-header"><h3 id="docs-required">Documents</h3></div><ul><li>Valid CNIC</li><li>Previous passport</li></ul></div>
    <div class="card"><div class="card-header"><h3 id="validity">Validity</h3></div><ul><li>Five years</li><li>Ten years</li></ul></div>
    <div class="card"><div class="card-header"><h3 id="duration">Priority</h3></div><table><tr><th>No</th><th>Category</th><th>Duration</th></tr><tr><td>1</td><td>Fast Track</td><td>2 working days</td></tr><tr><td>2</td><td>Normal</td><td>21 working days</td></tr></table></div>
    <div class="card"><div class="card-header"><h3 id="fast-track">Fast</h3></div><table><tr><th>No</th><th>Category</th><th>5</th><th>10</th></tr><tr><td>1</td><td>36 Pages</td><td>Rs.12,500/-</td><td>Rs.16,200/-</td></tr></table></div>
    <div class="card"><div class="card-header"><h3 id="pp-fee">MRP</h3></div><table><tr><th>No</th><th>Category</th><th>Period</th><th>Normal</th><th>Urgent</th></tr><tr><td>1</td><td>36 Pages</td><td>5 Years</td><td>Rs.4,500/-</td><td>Rs.7,500/-</td></tr><tr><td>10 Years</td><td>Rs.6,700/-</td><td>Rs.11,200/-</td></tr></table></div>`;
  const raw = crawler.extract(ordinary, 'https://dgip.gov.pk/passport/ordinary-passport.php');
  assert.deepEqual(raw.requiredDocuments, ['Valid CNIC', 'Previous passport']);
  assert.equal(raw.fees.length, 6);
  assert.deepEqual(raw.fees.find(fee => fee.tier.includes('5 Years / MRP Normal')),
    { tier: '36 Pages / 5 Years / MRP Normal', amount: 4500, currency: 'PKR' });
  const normalized = crawler.normalize(raw, 'https://dgip.gov.pk/passport/ordinary-passport.php');
  assert.deepEqual(normalized.services[0].processingTime,
    { min: 2, max: 21, unit: 'working days (DGIP published; courier time excluded)' });

  const process = crawler.extract('<h5>Step 1 – Arrive</h5><h5>Step 2 - Verify</h5>',
    'https://dgip.gov.pk/passport/process.php');
  assert.deepEqual(process.steps, ['Arrive', 'Verify']);
  assert.deepEqual(
    crawler.normalize(process, 'https://dgip.gov.pk/passport/process.php').services[0].workflow,
    ['Application Submitted', 'Under Verification', 'Approved for Production', 'Passport Printing',
      'Dispatched', 'Ready for Collection / Delivery', 'Completed'],
  );

  const offices = crawler.extract(`<div class="card"><div class="card-header">Punjab</div><table>
    <tr><th>S#</th><th>City</th><th>Address</th><th>Phone</th></tr>
    <tr><td>1</td><td>Lahore-I</td><td>Official address</td><td>042-1</td></tr>
    <tr><td>2</td><td>EPO Lahore</td><td>Excluded EPO</td><td></td></tr></table></div>
    <div class="card"><div class="card-header">Punjab</div><table><tr><th>S#</th><th>Tehsil</th><th>Address</th><th>Phone</th></tr><tr><td>1</td><td>PPC Test</td><td>Excluded PPC</td><td></td></tr></table></div>`,
  'https://dgip.gov.pk/contactus/offices.php');
  assert.equal(offices.offices.length, 1);
  assert.deepEqual(offices.offices[0].servicesSupported, ['passport-renewal']);

  const validOffice = new GovernmentOffice({ ...offices.offices[0], dataSource: 'crawler' });
  await validOffice.validate();
  assert.equal(validOffice.dataSource, 'crawler');
});
  }
}

new CrawlerTestSuite().register();
