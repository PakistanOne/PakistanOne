const { ApplicationService, ValidationError, NotFoundError, ForbiddenError } = require('../services/applicationService');
const provider = require('../providers');
const applicationService = new ApplicationService(provider);

class ApplicationController {
  constructor(service = applicationService) {
    this.applicationService = service;
  }

  handleError(res, error) {
    if (error.code === 'IDENTITY_UNAVAILABLE') {
      return res.status(503).json({ success: false, message: error.message });
    }
    const status = error instanceof ForbiddenError ? 403 :
      error instanceof NotFoundError ? 404 : error instanceof ValidationError ? 400 : 500;
    return res.status(status).json({
      success: false,
      message: status === 500 ? 'Unable to process government application.' : error.message,
    });
  }

  async submitApplication(req, res) {
    try {
      const { serviceId, officeId, submittedData } = req.body || {};
      const application = await this.applicationService.submitApplication(
        req.user.userId, serviceId, officeId, submittedData,
      );
      return res.status(201).json({ success: true, data: application });
    } catch (error) { return this.handleError(res, error); }
  }

  async getApplicationByTrackingId(req, res) {
    try {
      const application = await this.applicationService.getApplicationByTrackingId(
        req.params.trackingId, req.user.userId,
      );
      return res.json({ success: true, data: application });
    } catch (error) { return this.handleError(res, error); }
  }

  async getApplicationsByUser(req, res) {
    try {
      const applications = await this.applicationService.getApplicationsByUser(req.user.userId);
      return res.json({ success: true, data: applications });
    } catch (error) { return this.handleError(res, error); }
  }

  async prepareApplication(req, res) {
    try {
      const application = await this.applicationService.prepareApplication(
        req.user.userId, req.body, req.headers.authorization,
      );
      return res.status(201).json({ success: true, data: application });
    } catch (error) { return this.handleError(res, error); }
  }
}

const applicationController = new ApplicationController();
module.exports = {
  ApplicationController,
  applicationController,
  submitApplication: applicationController.submitApplication.bind(applicationController),
  prepareApplication: applicationController.prepareApplication.bind(applicationController),
  getApplicationByTrackingId: applicationController.getApplicationByTrackingId.bind(applicationController),
  getApplicationsByUser: applicationController.getApplicationsByUser.bind(applicationController),
};
