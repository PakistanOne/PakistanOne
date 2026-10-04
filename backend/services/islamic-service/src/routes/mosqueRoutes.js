const express = require('express');

const {
  registerMosque,
  getNearbyMosques,
  getMosqueById
} = require('../controllers/mosqueController');

const { protect } = require('../middleware/authMiddleware');

const router = express.Router();


// ======================================================
// REGISTER A NEW MOSQUE
//
// POST /api/islamic/mosques
//
// AUTHENTICATION REQUIRED
//
// A logged-in user registers a mosque and can then
// continue with manager registration for that mosque.
// ======================================================
router.post(
  '/',
  protect,
  registerMosque
);


// ======================================================
// GET NEARBY MOSQUES
//
// Example:
// GET /api/islamic/mosques/nearby
// ?latitude=34.1688
// &longitude=73.2215
// &radius=5
//
// PUBLIC ROUTE
//
// Used by the Jamaat Timing map to show mosques
// near the user's current location.
//
// IMPORTANT:
// This route must stay ABOVE /:mosqueId.
// Otherwise Express could interpret "nearby"
// as a mosqueId.
// ======================================================
router.get(
  '/nearby',
  getNearbyMosques
);


// ======================================================
// GET ONE MOSQUE BY ID
//
// GET /api/islamic/mosques/:mosqueId
//
// PUBLIC ROUTE
//
// Used when the user opens a mosque marker or
// selects "More Details".
// ======================================================
router.get(
  '/:mosqueId',
  getMosqueById
);


module.exports = router;