const express = require("express");
const router = express.Router();

const {
  getPrayerTimingByDate,
} = require("../controllers/prayerTimingController");

// Example:
// GET /api/islamic/prayer-times/10/3
// Returns the stored prayer timings for October 3
router.get(
  "/prayer-times/:month/:day",
  getPrayerTimingByDate
);

module.exports = router;