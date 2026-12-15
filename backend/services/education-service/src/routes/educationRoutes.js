const express = require('express');
const {
  getInstitutesByCategory,
  getNearbyInstitutes,
  getInstituteById,
  getBestOptions,
  refreshComsatsAdmissionData
} = require('../controllers/educationController');

class EducationRoutes {
  getInstitutesByCategory = getInstitutesByCategory;
  getNearbyInstitutes = getNearbyInstitutes;
  getInstituteById = getInstituteById;
  getBestOptions = getBestOptions;
  refreshComsatsAdmissionData = refreshComsatsAdmissionData;
  router = express.Router();

  constructor() {
    this.router.post('/best-option', this.getBestOptions);
    this.router.post(
      '/comsats/refresh',
      this.refreshComsatsAdmissionData
    );
    this.router.get('/nearby', this.getNearbyInstitutes);
    this.router.get('/', this.getInstitutesByCategory);
    this.router.get('/:id', this.getInstituteById);
  }
}

const instance = new EducationRoutes();

module.exports = instance.router;
