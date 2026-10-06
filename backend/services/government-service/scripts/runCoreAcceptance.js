// Explicit opt-in integration runner, kept outside the unit-test directory.
// Seeds an isolated real MongoDB database, starts real detached services, and
// executes the actual Postman collection with Newman. No repository/provider stubs.
const fs = require('fs');
const path = require('path');
const net = require('net');
const { spawn } = require('child_process');
const mongoose = require('mongoose');
const jwt = require('jsonwebtoken');
const dotenv = require('dotenv');
const assert = require('node:assert/strict');
const root = path.resolve(__dirname, '../../../..');
const governmentDir = path.resolve(__dirname, '..');
const newman = require(path.join(root, '.codex/government-acceptance-tools/node_modules/newman'));
const ports = { gateway: 5300, government: 5503, ai: 5604 };

const checkPort = port => new Promise((resolve, reject) => {
  const probe = net.createServer();
  probe.once('error', () => reject(new Error(`Port ${port} is occupied; existing processes were not stopped.`)));
  probe.listen(port, () => probe.close(resolve));
});
const waitFor = async (url, options = {}) => {
  for (let i = 0; i < 60; i++) {
    try {
      const response = await fetch(url, { ...options, signal: AbortSignal.timeout(2000) });
      if (response.ok) return response.json();
    } catch {}
    await new Promise(resolve => setTimeout(resolve, 500));
  }
  throw new Error(`Server did not become ready: ${url}`);
};
const isReachable = async url => {
  try {
    const response = await fetch(url, { signal: AbortSignal.timeout(2000) });
    return response.ok;
  } catch { return false; }
};

async function main() {
  const config = dotenv.parse(fs.readFileSync(path.join(governmentDir, '.env')));
  const auth = dotenv.parse(fs.readFileSync(path.join(root, 'backend/services/auth-service/.env')));
  assert.ok(config.JWT_SECRET && config.JWT_SECRET === auth.JWT_SECRET, 'Government and Auth JWT secrets must match.');
  const parsedUri = new URL(config.MONGO_URI);
  parsedUri.pathname = '/pakistanone_government_test';
  process.env.MONGO_URI = parsedUri.toString();
  process.env.JWT_SECRET = config.JWT_SECRET;
  const reuseRunningServices = await isReachable(`http://127.0.0.1:${ports.government}/government/services`) &&
    await isReachable(`http://127.0.0.1:${ports.gateway}/api/gateway/status`) &&
    await isReachable(`http://127.0.0.1:${ports.gateway}/government/services`);
  if (!reuseRunningServices) {
    await checkPort(ports.gateway);
    await checkPort(ports.government);
  }

  const { seedServices } = require('../seed/services');
  const { seedOffices } = require('../seed/offices');
  await seedServices();
  await seedOffices();
  await seedOffices(); // Check repeatability against MongoDB, not a stub.
  const connectDB = require('../config/db');
  await connectDB();
  const DgipPassportCrawler = require('../crawlers/DgipPassportCrawler');
  const crawlerReport = await new DgipPassportCrawler().crawl();
  assert.equal(crawlerReport.pagesFailed.length, 0, 'DGIP crawl must complete without page failures.');
  const Office = require('../models/GovernmentOffice');
  const fixtures = JSON.parse(fs.readFileSync(path.join(root, 'docs/government-postman-offices.json')));
  for (const fixture of fixtures) {
    const { _id, ...data } = fixture;
    await Office.updateOne({ _id: _id.$oid }, { $set: data }, { upsert: true, runValidators: true });
  }
  for (const fixture of fixtures) {
    const persisted = await Office.findById(fixture._id.$oid).lean();
    assert.deepEqual(persisted.servicesSupported, fixture.servicesSupported);
    assert.deepEqual(persisted.location, fixture.location);
  }
  assert.equal(await Office.countDocuments({ name: /^DEMO - /, active: { $ne: false } }), 0);
  assert.equal(await Office.countDocuments({ servicesSupported: 'tax-filer-status' }), 0);
  await mongoose.disconnect();

  const outputDir = path.join(root, '.codex/government-acceptance-results');
  fs.mkdirSync(outputDir, { recursive: true });
  const start = (name, cwd, env) => {
    const log = fs.openSync(path.join(outputDir, `${name}.log`), 'a');
    const child = spawn(process.execPath, ['server.js'], {
      cwd, env: { ...process.env, ...env }, detached: true, windowsHide: true, stdio: ['ignore', log, log],
    });
    fs.closeSync(log);
    child.unref();
    return child.pid;
  };
  const processFile = path.join(outputDir, 'processes.json');
  const processes = reuseRunningServices && fs.existsSync(processFile)
    ? JSON.parse(fs.readFileSync(processFile))
    : {
      government: start('government', governmentDir, {
        PORT: String(ports.government), AI_SERVICE_URL: `http://127.0.0.1:${ports.ai}`,
      }),
      gateway: start('gateway', path.join(root, 'backend/api-gateway'), {
        PORT: String(ports.gateway), GOVERNMENT_SERVICE_URL: `http://127.0.0.1:${ports.government}`,
      }),
    };
  fs.writeFileSync(processFile, JSON.stringify(processes, null, 2));
  await waitFor(`http://127.0.0.1:${ports.government}/government/services`);
  await waitFor(`http://127.0.0.1:${ports.gateway}/api/gateway/status`);
  await waitFor(`http://127.0.0.1:${ports.gateway}/government/services`);
  await waitFor(`http://127.0.0.1:${ports.ai}/classify`, {
    method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ text: 'replace my lost cnic' }),
  });
  console.log(`LIVE: Government :${ports.government}, Gateway :${ports.gateway}, and AI :${ports.ai} reachable; isolated database pakistanone_government_test.`);

  // Distinct synthetic test principals, signed with the configured shared secret.
  // These exercise real JWT verification; no Auth accounts or real users altered.
  const ownerUserId = '650000000000000000000011';
  const otherUserId = '650000000000000000000012';
  const values = { baseUrl: `http://127.0.0.1:${ports.gateway}`, ownerUserId, otherUserId,
    ownerToken: jwt.sign({ id: ownerUserId }, config.JWT_SECRET, { expiresIn: '15m' }),
    otherToken: jwt.sign({ id: otherUserId }, config.JWT_SECRET, { expiresIn: '15m' }),
  };
  const summary = await new Promise((resolve, reject) => newman.run({
    collection: JSON.parse(fs.readFileSync(path.join(root, 'PakistanOne_Government.postman_collection.json'))),
    environment: { values: Object.entries(values).map(([key, value]) => ({ key, value, enabled: true })) },
    reporters: ['cli'], timeoutRequest: 10000,
  }, (error, result) => error ? reject(error) : resolve(result)));

  await connectDB();
  const GovernmentApplication = require('../models/GovernmentApplication');
  const privacyProbeId = 'POSTMAN-IDENTITY-BOUNDARY-20260920';
  const privacySavedDocument = await GovernmentApplication.findOne({
    'submittedData.privacyProbeId': privacyProbeId,
  }).lean();
  await mongoose.disconnect();

  // Save only response evidence, never request authorization headers/environment.
  const report = {
    runAt: new Date().toISOString(), database: 'pakistanone_government_test', processes,
    crawler: { pagesVisited: crawlerReport.pagesVisited.length, pagesFailed: crawlerReport.pagesFailed },
    authentication: 'Two distinct synthetic principals; genuine HS256 JWT verification using shared Auth/Government secret. Not an Auth login-flow test.',
    privacyPersistenceAudit: {
      probeId: privacyProbeId,
      savedDocument: privacySavedDocument,
      result: privacySavedDocument === null ? 'No GovernmentApplication document was saved.' : 'FAILED: a document was saved.',
    },
    stats: summary.run.stats,
    failures: summary.run.failures.map(f => ({ request: f.source?.name, name: f.error?.name, message: f.error?.message })),
    requests: summary.run.executions.map(e => ({ name: e.item.name, status: e.response?.code,
      body: e.response?.stream?.toString(),
      assertions: e.assertions?.map(a => ({ name: a.assertion, passed: !a.error, error: a.error?.message })),
    })),
  };
  fs.writeFileSync(path.join(root, 'docs/government-acceptance-results.json'), JSON.stringify(report, null, 2));
  console.log(`LIVE RESULT: ${report.requests.length} requests; ${report.failures.length} failures. Response-only evidence saved.`);
  if (report.requests.length !== 27 || report.failures.length || privacySavedDocument !== null) process.exitCode = 1;
}

main().catch(async error => {
  // Do not print Mongo URI or signing material in diagnostics.
  console.error('Live acceptance could not complete:', error.code || error.name);
  await mongoose.disconnect();
  process.exitCode = 1;
});
