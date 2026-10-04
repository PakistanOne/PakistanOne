const { ApplicationService, ValidationError, NotFoundError, ForbiddenError } = require('../services/applicationService');
const provider = require('../providers');
const applicationService = new ApplicationService(provider);

const handleError = (res, error) => {
  if (error.code === 'IDENTITY_UNAVAILABLE') {
    return res.status(503).json({ success: false, message: error.message });
  }
  const status = error instanceof ForbiddenError ? 403 :
    error instanceof NotFoundError ? 404 : error instanceof ValidationError ? 400 : 500;
  return res.status(status).json({
    success: false,
    message: status === 500 ? 'Unable to process government application.' : error.message,
  });
};

const submitApplication = async (req, res) => {
  try {
    const { serviceId, officeId, submittedData } = req.body || {};
    const application = await applicationService.submitApplication(req.user.userId, serviceId, officeId, submittedData);
    return res.status(201).json({ success: true, data: application });
  } catch (error) { return handleError(res, error); }
};

const getApplicationByTrackingId = async (req, res) => {
  try {
    const application = await applicationService.getApplicationByTrackingId(req.params.trackingId, req.user.userId);
    return res.json({ success: true, data: application });
  } catch (error) { return handleError(res, error); }
};

const getApplicationsByUser = async (req, res) => {
  try {
    const applications = await applicationService.getApplicationsByUser(req.user.userId);
    return res.json({ success: true, data: applications });
  } catch (error) { return handleError(res, error); }
};

const prepareApplication = async (req, res) => {
  try {
    const application = await applicationService.prepareApplication(
      req.user.userId, req.body, req.headers.authorization,
    );
    return res.status(201).json({ success: true, data: application });
  } catch (error) { return handleError(res, error); }
};

module.exports = { submitApplication, prepareApplication, getApplicationByTrackingId, getApplicationsByUser };
