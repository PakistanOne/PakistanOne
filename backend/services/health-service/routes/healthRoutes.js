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

class HealthRoutes {
  getHospitals = getHospitals;
  getFacilities = getFacilities;
  getFacilityDetails = getFacilityDetails;
  searchMedicines = searchMedicines;
  getMedicineByBarcode = getMedicineByBarcode;
  submitMedicineFeedback = submitMedicineFeedback;
  getMedicineFeedback = getMedicineFeedback;
  getBestRatedMedicines = getBestRatedMedicines;
  router = express.Router();

  constructor() {
    // HOSPITAL ROUTES
    this.router.get('/hospitals', this.getHospitals);
    // HEALTH FACILITY ROUTES
    this.router.get('/facilities', this.getFacilities);
    this.router.get('/facilities/:facilityId', this.getFacilityDetails);
    // MEDICINE ROUTES
    // Search medicine by name / formula
    this.router.get('/medicines/search', this.searchMedicines);
    // Find medicine using barcode
    this.router.get(
      '/medicines/barcode/:barcode',
      this.getMedicineByBarcode
    );
    // MEDICINE FEEDBACK & RATINGS
    // User submits or updates feedback for a medicine
    this.router.post(
      '/medicines/feedback',
      this.submitMedicineFeedback
    );
    // Get Best Rated by Users medicines
    this.router.get(
      '/medicines/best-rated',
      this.getBestRatedMedicines
    );
    // Get reviews and rating for one medicine
    this.router.get(
      '/medicines/:medicineId/feedback',
      this.getMedicineFeedback
    );
    this.router.post('/assistant', require('../controllers/healthAssistantController').askHealthAssistant);
  }
}

const instance = new HealthRoutes();

module.exports = instance.router;
