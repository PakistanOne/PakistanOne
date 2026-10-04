const express = require('express');
const { getHospitals } = require('../controllers/hospitalController');
const {
  getFacilities,
  getFacilityDetails,
} = require('../controllers/healthFacilityController');

const router = express.Router();

router.get('/hospitals', getHospitals);

router.get('/facilities', getFacilities);
router.get('/facilities/:facilityId', getFacilityDetails);

module.exports = router;