const express = require('express');

const {
  submitJamaatTimings,
  getMosqueTimingSubmissions,
  getDisplayedJamaatTiming,
  getJamaatTimingHistory
} = require('../controllers/jamaatTimingController');

const { protect } = require('../middleware/authMiddleware');

const router = express.Router();

router.get('/mosques/:mosqueId/jamaat-timings/history', getJamaatTimingHistory);


// ======================================================
// SUBMIT / UPDATE JAMAAT TIMINGS
//
// PUT /api/islamic/mosques/:mosqueId/jamaat-timings
//
// AUTHENTICATION REQUIRED
//
// The JWT identifies the logged-in user.
// The controller/service then verifies that:
// - the user is a manager of this mosque
// - the manager is approved
// - the manager is active
// - the timing is within the allowed date window
// ======================================================
router.put(
  '/mosques/:mosqueId/jamaat-timings',
  protect,
  submitJamaatTimings
);


// ======================================================
// GET DISPLAYED / TRUSTED JAMAAT TIMINGS
//
// GET
// /api/islamic/mosques/:mosqueId/jamaat-timings/display
// ?date=YYYY-MM-DD
//
// PUBLIC ROUTE
//
// This is the main endpoint the map/details screen
// will use to show Jamaat timings.
//
// The backend selects the appropriate approved manager
// according to the rating/trust logic.
//
// IMPORTANT:
// Keep "/display" ABOVE the general timing route.
// ======================================================
router.get(
  '/mosques/:mosqueId/jamaat-timings/display',
  getDisplayedJamaatTiming
);


// ======================================================
// GET ALL MANAGER TIMING SUBMISSIONS
//
// GET
// /api/islamic/mosques/:mosqueId/jamaat-timings
// ?date=YYYY-MM-DD
//
// PUBLIC FOR NOW
//
// Returns the available manager submissions for
// the selected mosque/date.
// ======================================================
router.get(
  '/mosques/:mosqueId/jamaat-timings',
  protect,
  getMosqueTimingSubmissions
);


module.exports = router;
