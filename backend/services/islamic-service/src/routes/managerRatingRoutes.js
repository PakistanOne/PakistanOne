const express = require('express');

const {
  rateManager,
  getManagerRating
} = require('../controllers/managerRatingController');

const { protect } = require('../middleware/authMiddleware');

class ManagerRatingRoutes {
  constructor({
    express: providedExpress = express,
    rateManager: providedRateManager = rateManager,
    getManagerRating: providedGetManagerRating = getManagerRating,
    protect: providedProtect = protect,
  } = {}) {
    this.express = providedExpress;
    this.rateManager = providedRateManager;
    this.getManagerRating = providedGetManagerRating;
    this.protect = providedProtect;
    this.router = this.express.Router();
    this.registerRoutes();
  }

  registerRoutes() {
    // ======================================================
    // RATE / UPDATE RATING FOR A MOSQUE MANAGER
    //
    // PUT /api/islamic/managers/:managerId/rating
    //
    // AUTHENTICATION REQUIRED
    //
    // Body example:
    // {
    //   "rating": 5
    // }
    //
    // The authenticated user's ID comes from the JWT.
    //
    // If the user has already rated this manager,
    // the existing rating will be updated instead of
    // creating another rating.
    // ======================================================
    this.router.put(
      '/managers/:managerId/rating',
      this.protect,
      this.rateManager
    );
    // ======================================================
    // GET MANAGER RATING SUMMARY
    //
    // GET /api/islamic/managers/:managerId/rating
    //
    // PUBLIC ROUTE
    //
    // Returns:
    // - averageRating
    // - ratingCount
    // ======================================================
    this.router.get(
      '/managers/:managerId/rating',
      this.getManagerRating
    );
    return this.router;
  }
}

const instance = new ManagerRatingRoutes();
module.exports = instance.router;
module.exports.ManagerRatingRoutes = ManagerRatingRoutes;
module.exports.instance = instance;
