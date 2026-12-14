const express = require('express');
const serviceController = require('../controllers/serviceController');
const applicationController = require('../controllers/applicationController');
const authMiddleware = require('../middleware/authMiddleware');
const officeController = require('../controllers/officeController');
const assistantController = require('../controllers/assistantController');
const officeFeedbackController = require('../controllers/officeFeedbackController');

class GovernmentRouter {
  constructor({
    expressLibrary = express,
    services = serviceController,
    applications = applicationController,
    auth = authMiddleware,
    offices = officeController,
    assistant = assistantController,
    officeFeedback = officeFeedbackController,
  } = {}) {
    this.express = expressLibrary;
    this.serviceController = services;
    this.applicationController = applications;
    this.authMiddleware = auth;
    this.officeController = offices;
    this.assistantController = assistant;
    this.officeFeedbackController = officeFeedback;
    this.router = this.express.Router();
    this.registerRoutes();
  }

  registerRoutes() {
    this.router.get('/offices/:officeId/feedback', this.officeFeedbackController.summary);
    this.router.post('/offices/:officeId/feedback', this.authMiddleware.protect, this.officeFeedbackController.submit);

    this.router.get('/services', this.serviceController.listServices);
    this.router.get('/services/:serviceId', this.serviceController.getServiceById);
    this.router.get('/services/:serviceId/application-requirements', this.serviceController.getApplicationRequirements);
    this.router.get('/offices/nearby', this.officeController.getNearbyOffices);

    this.router.post('/assistant/query', this.assistantController.query);

    this.router.post('/applications', this.authMiddleware.protect, this.applicationController.submitApplication);
    this.router.post('/applications/prepare', this.authMiddleware.protect, this.applicationController.prepareApplication);
    this.router.get('/applications/:trackingId', this.authMiddleware.protect, this.applicationController.getApplicationByTrackingId);
    this.router.get('/applications', this.authMiddleware.protect, this.applicationController.getApplicationsByUser);
    return this.router;
  }
}

const governmentRouter = new GovernmentRouter();
module.exports = governmentRouter.router;
module.exports.GovernmentRouter = GovernmentRouter;
module.exports.governmentRouter = governmentRouter;
