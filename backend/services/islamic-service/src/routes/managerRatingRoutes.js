const express = require('express');

const {
  rateManager,
  getManagerRating
} = require('../controllers/managerRatingController');

const { protect } = require('../middleware/authMiddleware');

const router = express.Router();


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
router.put(
  '/managers/:managerId/rating',
  protect,
  rateManager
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
router.get(
  '/managers/:managerId/rating',
  getManagerRating
);


module.exports = router;