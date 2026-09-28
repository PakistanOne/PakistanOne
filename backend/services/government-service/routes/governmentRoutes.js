const express = require('express');
const { listServices, getServiceById } = require('../controllers/serviceController');
const applicationController = require('../controllers/applicationController');
const { protect } = require('../middleware/authMiddleware');
const officeController = require('../controllers/officeController');
const assistantController = require('../controllers/assistantController');

const router = express.Router();

router.get('/services', listServices);
router.get('/services/:serviceId', getServiceById);
router.get('/offices/nearby', officeController.getNearbyOffices);

// Public: this only recommends data from the already-public service catalog.
router.post('/assistant/query', assistantController.query);

router.post('/applications', protect, applicationController.submitApplication);
router.get('/applications/:trackingId', protect, applicationController.getApplicationByTrackingId);
router.get('/applications', protect, applicationController.getApplicationsByUser);

module.exports = router;
