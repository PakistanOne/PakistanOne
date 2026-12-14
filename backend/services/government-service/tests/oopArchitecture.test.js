const { test } = require('node:test');
const assert = require('node:assert/strict');

class OopArchitectureTestSuite {
  register() {
test('government layers expose classes while preserving legacy callable exports', () => {
  const modules = [
    ['../controllers/applicationController', 'ApplicationController', 'submitApplication'],
    ['../controllers/assistantController', 'AssistantController', 'query'],
    ['../controllers/officeController', 'OfficeController', 'getNearbyOffices'],
    ['../controllers/officeFeedbackController', 'OfficeFeedbackController', 'submit'],
    ['../controllers/serviceController', 'ServiceController', 'listServices'],
    ['../repositories/applicationRepository', 'ApplicationRepository', 'create'],
    ['../repositories/crawlerRepository', 'CrawlerRepository', 'startRun'],
    ['../repositories/officeFeedbackRepository', 'OfficeFeedbackRepository', 'save'],
    ['../repositories/officeRepository', 'OfficeRepository', 'findById'],
    ['../repositories/serviceRepository', 'ServiceRepository', 'findByServiceId'],
    ['../services/applicationRequirements', 'ApplicationRequirements', 'getRequirements'],
    ['../services/assistantService', 'AssistantService', 'classifyAndFetch'],
    ['../services/crawlerValidationService', 'CrawlerValidationService', 'validatePatch'],
    ['../services/officeFeedbackService', 'OfficeFeedbackService', 'summary'],
    ['../services/officeService', 'OfficeService', 'haversineDistance'],
    ['../services/serviceCatalogService', 'ServiceCatalogService', 'getServiceById'],
    ['../services/serviceSnapshotResolver', 'ServiceSnapshotResolver', 'resolveServices'],
    ['../integrations/aiClient', 'AiClient', 'classify'],
    ['../integrations/identityClient', 'IdentityClient', 'validateDocumentConsent'],
    ['../middleware/authMiddleware', 'AuthMiddleware', 'protect'],
    ['../crawlers/registry', 'OfficialCrawlerRegistry', 'createOfficialCrawlers'],
    ['../crawlers/scheduler', 'CrawlerScheduler', 'runCrawler'],
    ['../crawlers/sourceExtractors', 'SourceExtractors', 'drivingRequirements'],
    ['../seed/offices', 'GovernmentOfficeSeeder', 'seedOffices'],
    ['../seed/services', 'GovernmentServiceSeeder', 'seedServices'],
  ];

  for (const [path, className, legacyOperation] of modules) {
    const exported = require(path);
    assert.equal(typeof exported[className], 'function', `${path} must export ${className}`);
    assert.equal(typeof exported[legacyOperation], 'function', `${path} must preserve ${legacyOperation}`);
  }

  const router = require('../routes/governmentRoutes');
  assert.equal(typeof router, 'function');
  assert.equal(typeof router.GovernmentRouter, 'function');

  const officeListings = require('../seed/officeListings');
  assert.equal(typeof officeListings.OfficeListingCatalog, 'function');
  assert.equal(typeof officeListings.officeListingCatalog.getAll, 'function');

  for (const [path, className] of [
    ['../scripts/checkOfficeFeedback', 'OfficeFeedbackAcceptanceCheck'],
    ['../scripts/runAllOfficialCrawlers', 'OfficialCrawlerRunner'],
    ['../scripts/runDgipCrawler', 'DgipCrawlerRunner'],
  ]) {
    assert.equal(typeof require(path)[className], 'function');
  }
});

test('government persistence models remain Mongoose model classes with schema attributes', () => {
  for (const name of [
    'CrawlerRun', 'GovernmentApplication', 'GovernmentOffice', 'GovernmentService',
    'GovernmentServiceSnapshot', 'OfficeFeedback',
  ]) {
    const Model = require(`../models/${name}`);
    assert.equal(typeof Model, 'function');
    assert.ok(Model.schema, `${name} must retain its Mongoose schema`);
    assert.equal(typeof Model.ModelDefinition, 'function');
    assert.equal(typeof Model.modelDefinition.createSchema, 'function');
    assert.equal(typeof Model.findOne, 'function');
    assert.equal(typeof Model.prototype.save, 'function');
  }
});
  }
}

new OopArchitectureTestSuite().register();
