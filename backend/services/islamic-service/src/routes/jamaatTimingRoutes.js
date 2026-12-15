const express = require('express');

const {
  submitJamaatTimings,
  getMosqueTimingSubmissions,
  getDisplayedJamaatTiming,
  getJamaatTimingHistory
} = require('../controllers/jamaatTimingController');

const { protect } = require('../middleware/authMiddleware');

class JamaatTimingRoutes {
  constructor({
    express: providedExpress = express,
    submitJamaatTimings: providedSubmitJamaatTimings = submitJamaatTimings,
    getMosqueTimingSubmissions: providedGetMosqueTimingSubmissions = getMosqueTimingSubmissions,
    getDisplayedJamaatTiming: providedGetDisplayedJamaatTiming = getDisplayedJamaatTiming,
    getJamaatTimingHistory: providedGetJamaatTimingHistory = getJamaatTimingHistory,
    protect: providedProtect = protect,
  } = {}) {
    this.express = providedExpress;
    this.submitJamaatTimings = providedSubmitJamaatTimings;
    this.getMosqueTimingSubmissions = providedGetMosqueTimingSubmissions;
    this.getDisplayedJamaatTiming = providedGetDisplayedJamaatTiming;
    this.getJamaatTimingHistory = providedGetJamaatTimingHistory;
    this.protect = providedProtect;
    this.router = this.express.Router();
    this.registerRoutes();
  }

  registerRoutes() {
    this.router.get('/mosques/:mosqueId/jamaat-timings/history', this.getJamaatTimingHistory);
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
    this.router.put(
      '/mosques/:mosqueId/jamaat-timings',
      this.protect,
      this.submitJamaatTimings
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
    this.router.get(
      '/mosques/:mosqueId/jamaat-timings/display',
      this.getDisplayedJamaatTiming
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
    this.router.get(
      '/mosques/:mosqueId/jamaat-timings',
      this.protect,
      this.getMosqueTimingSubmissions
    );
    return this.router;
  }
}

const instance = new JamaatTimingRoutes();
module.exports = instance.router;
module.exports.JamaatTimingRoutes = JamaatTimingRoutes;
module.exports.instance = instance;
