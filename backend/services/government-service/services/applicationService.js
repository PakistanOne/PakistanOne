const { randomUUID } = require('crypto');
const IGovernmentProvider = require('../providers/IGovernmentProvider');
const applicationRepository = require('../repositories/applicationRepository');
const serviceRepository = require('../repositories/serviceRepository');
const { containsIdentityFields } = require('../utils/submittedData');
const identityClient = require('../integrations/identityClient');
const { getRequirements } = require('./applicationRequirements');

class ValidationError extends Error {}
class NotFoundError extends Error {}
class ForbiddenError extends Error {}

class ApplicationService {
  constructor(provider, dependencies = {}) {
    if (!(provider instanceof IGovernmentProvider)) {
      throw new TypeError('Provider must implement IGovernmentProvider.');
    }
    this.provider = provider;
    this.applicationRepository = dependencies.applicationRepository || applicationRepository;
    this.serviceRepository = dependencies.serviceRepository || serviceRepository;
    this.identityClient = dependencies.identityClient || identityClient;
    this.getRequirements = dependencies.getRequirements || getRequirements;
    this.uuid = dependencies.uuid || randomUUID;
  }

  async submitApplication(userId, serviceId, officeId, submittedData = {}) {
    if (typeof userId !== 'string' || !userId.trim() ||
        typeof serviceId !== 'string' || !serviceId.trim() ||
        (officeId !== undefined && (typeof officeId !== 'string' || !officeId.trim()))) {
      throw new ValidationError('Valid userId, serviceId and optional officeId are required.');
    }
    if (!submittedData || typeof submittedData !== 'object' || Array.isArray(submittedData)) {
      throw new ValidationError('submittedData must be an object.');
    }
    if (containsIdentityFields(submittedData)) {
      // Do not log submitted values or keys: they may contain personal data.
      console.warn('Rejected government submission containing identity fields.');
      throw new ValidationError('submittedData must not contain citizen identity fields.');
    }

    const service = await this.serviceRepository.findByServiceId(serviceId);
    if (!service) throw new NotFoundError('Government service not found.');
    if (service.serviceType !== 'transactional') {
      throw new ValidationError('Applications cannot be submitted for informational services.');
    }
    if (!service.workflow?.length || service.workflow.some(step => typeof step !== 'string' || !step.trim())) {
      throw new ValidationError('This service has no valid application workflow.');
    }

    const workflowSnapshot = [...service.workflow];
    const department = (service.department || 'GOV').replace(/[^a-z0-9]/gi, '').slice(0, 12).toUpperCase() || 'GOV';
    // UUID suffix avoids restart/concurrency collisions without a shared counter.
    const trackingId = `PKO-${department}-${new Date().getUTCFullYear()}-${this.uuid()}`;
    const { providerReference } = await this.provider.submitApplication(serviceId, submittedData);
    const status = workflowSnapshot[0];

    return this.applicationRepository.create({
      userId, serviceId, officeId, trackingId, providerReference,
      status, workflowSnapshot, submittedData,
      statusHistory: [{ status, timestamp: new Date() }],
    });
  }

  async prepareApplication(userId, payload, authorization) {
    const { serviceId, officeId, submittedData = {}, documentIds = [], identityConsentId, declarationAccepted } = payload || {};
    if (!declarationAccepted) throw new ValidationError('You must accept the declaration before preparing the application.');
    if (!serviceId || !identityConsentId || !Array.isArray(documentIds) || !documentIds.length) {
      throw new ValidationError('Service, document consent and required documents are required.');
    }
    if (!submittedData || typeof submittedData !== 'object' || Array.isArray(submittedData) || containsIdentityFields(submittedData)) {
      throw new ValidationError('Application answers must not contain citizen identity fields.');
    }
    const service = await this.serviceRepository.findByServiceId(serviceId);
    if (!service) throw new NotFoundError('Government service not found.');
    if (service.serviceType !== 'transactional') throw new ValidationError('This informational service does not accept applications.');

    let documents;
    try {
      documents = await this.identityClient.validateDocumentConsent({
        userId, serviceId, consentId: identityConsentId, documentIds, authorization,
      });
    } catch (error) {
      if (error.code === 'IDENTITY_UNAVAILABLE') throw error;
      throw new ValidationError(error.message);
    }
    const availableTypes = new Set(documents.map(document => document.type));
    const missing = this.getRequirements(serviceId).documents.filter(required => !availableTypes.has(required.type));
    if (missing.length) throw new ValidationError(`Missing required document: ${missing[0].label}.`);

    const now = new Date();
    const workflowSnapshot = ['Application Prepared', ...(service.workflow || []).filter(step => step !== 'Application Prepared')];
    const department = (service.department || 'GOV').replace(/[^a-z0-9]/gi, '').slice(0, 12).toUpperCase() || 'GOV';
    const trackingId = `PKO-${department}-${now.getUTCFullYear()}-${this.uuid()}`;
    return this.applicationRepository.create({
      userId, serviceId, officeId, trackingId, status: 'Application Prepared',
      workflowSnapshot, submittedData, preparationStatus: 'prepared', identityConsentId,
      documentReferences: documents, declarationAcceptedAt: now,
      statusHistory: [{ status: 'Application Prepared', timestamp: now }],
    });
  }

  async getApplicationByTrackingId(trackingId, requestingUserId) {
    const application = await this.applicationRepository.findByTrackingId(trackingId);
    if (!application) throw new NotFoundError('Government application not found.');
    if (!requestingUserId || application.userId !== requestingUserId) {
      throw new ForbiddenError('You cannot view another user\'s application.');
    }
    return application;
  }

  getApplicationsByUser(userId) {
    if (typeof userId !== 'string' || !userId.trim()) {
      throw new ValidationError('A valid userId is required.');
    }
    return this.applicationRepository.findByUserId(userId);
  }
}

module.exports = { ApplicationService, ValidationError, NotFoundError, ForbiddenError };
