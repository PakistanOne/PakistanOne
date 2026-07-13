const express = require('express');

const {
  getInstitutesByCategory,
  getNearbyInstitutes,
  getInstituteById,
  getBestOptions,
  refreshComsatsAdmissionData
} = require('../controllers/educationController');

const router = express.Router();

// Best Option recommendation
router.post('/best-option', getBestOptions);
router.post(
  '/comsats/refresh',
  refreshComsatsAdmissionData
);

// Nearby institutes
router.get('/nearby', getNearbyInstitutes);

// Search and filter institutes
router.get('/', getInstitutesByCategory);

// Get one institute by ID
router.get('/:id', getInstituteById);

module.exports = router;