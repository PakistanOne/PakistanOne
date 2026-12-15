const express = require("express");

const {
  getPrayerTimingByDate,
} = require("../controllers/prayerTimingController");

class PrayerTimingRoutes {
  constructor({
    express: providedExpress = express,
    getPrayerTimingByDate: providedGetPrayerTimingByDate = getPrayerTimingByDate,
  } = {}) {
    this.express = providedExpress;
    this.getPrayerTimingByDate = providedGetPrayerTimingByDate;
    this.router = this.express.Router();
    this.registerRoutes();
  }

  registerRoutes() {
    // Example:
    // GET /api/islamic/prayer-times/10/3
    // Returns the stored prayer timings for October 3
    this.router.get(
      "/prayer-times/:month/:day",
      this.getPrayerTimingByDate
    );
    return this.router;
  }
}

const instance = new PrayerTimingRoutes();
module.exports = instance.router;
module.exports.PrayerTimingRoutes = PrayerTimingRoutes;
module.exports.instance = instance;
