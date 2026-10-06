const express = require('express');

const { getHospitals } = require('../controllers/hospitalController');

const {
  getFacilities,
  getFacilityDetails,
} = require('../controllers/healthFacilityController');

const {
  searchMedicines,
  getMedicineByBarcode,
} = require('../controllers/medicineController');

const {
  submitMedicineFeedback,
  getMedicineFeedback,
  getBestRatedMedicines,
} = require('../controllers/medicineFeedbackController');

const router = express.Router();

// ============================================================
// HOSPITAL ROUTES
// ============================================================

router.get('/hospitals', getHospitals);

// ============================================================
// HEALTH FACILITY ROUTES
// ============================================================

router.get('/facilities', getFacilities);
router.get('/facilities/:facilityId', getFacilityDetails);

// ============================================================
// MEDICINE ROUTES
// ============================================================

// Search medicine by name / formula
router.get('/medicines/search', searchMedicines);

// Find medicine using barcode
router.get(
  '/medicines/barcode/:barcode',
  getMedicineByBarcode
);

// ============================================================
// MEDICINE FEEDBACK & RATINGS
// ============================================================

// User submits or updates feedback for a medicine
router.post(
  '/medicines/feedback',
  submitMedicineFeedback
);

// Get Best Rated by Users medicines
router.get(
  '/medicines/best-rated',
  getBestRatedMedicines
);

// Get reviews and rating for one medicine
router.get(
  '/medicines/:medicineId/feedback',
  getMedicineFeedback
);

router.post('/assistant', require('../controllers/healthAssistantController').askHealthAssistant);

module.exports = router;