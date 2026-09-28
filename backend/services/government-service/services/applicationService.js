const { randomUUID } = require('crypto');
const IGovernmentProvider = require('../providers/IGovernmentProvider');
const applicationRepository = require('../repositories/applicationRepository');
const serviceRepository = require('../repositories/serviceRepository');
const { containsIdentityFields } = require('../utils/submittedData');

class ValidationError extends Error {}
class NotFoundError extends Error {}
class ForbiddenError extends Error {}

class ApplicationService {
  constructor(provider) {
    if (!(provider instanceof IGovernmentProvider)) {
      throw new TypeError('Provider must implement IGovernmentProvider.');
    }
    this.provider = provider;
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

    const service = await serviceRepository.findByServiceId(serviceId);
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
    const trackingId = `PKO-${department}-${new Date().getUTCFullYear()}-${randomUUID()}`;
    const { providerReference } = await this.provider.submitApplication(serviceId, submittedData);
    const status = workflowSnapshot[0];

    return applicationRepository.create({
      userId, serviceId, officeId, trackingId, providerReference,
      status, workflowSnapshot, submittedData,
      statusHistory: [{ status, timestamp: new Date() }],
    });
  }

  async getApplicationByTrackingId(trackingId, requestingUserId) {
    const application = await applicationRepository.findByTrackingId(trackingId);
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
    return applicationRepository.findByUserId(userId);
  }
}

module.exports = { ApplicationService, ValidationError, NotFoundError, ForbiddenError };
