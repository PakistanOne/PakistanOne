const PrayerTiming = require("../models/PrayerTiming");

class PrayerTimingController {
  constructor({ PrayerTiming: providedPrayerTiming = PrayerTiming } = {}) {
    this.PrayerTiming = providedPrayerTiming;
  }

  async getPrayerTimingByDate(req, res) {
    try {
      const month = Number(req.params.month);
      const day = Number(req.params.day);

      // Basic validation
      if (
        !Number.isInteger(month) ||
        !Number.isInteger(day) ||
        month < 1 ||
        month > 12 ||
        day < 1 ||
        day > 31
      ) {
        return res.status(400).json({
          success: false,
          message: "Invalid month or day.",
        });
      }

      // Read the timing directly from MongoDB
      const prayerTiming = await this.PrayerTiming.findOne({
        month,
        day,
      }).lean();

      if (!prayerTiming) {
        return res.status(404).json({
          success: false,
          message: "Prayer timing not found for this date.",
        });
      }

      return res.status(200).json({
        success: true,
        data: prayerTiming,
      });
    } catch (error) {
      console.error("Error fetching prayer timing:", error);

      return res.status(500).json({
        success: false,
        message: "Server error while fetching prayer timing.",
      });
    }
  }
}

const instance = new PrayerTimingController();
module.exports = {
  PrayerTimingController,
  instance,
  getPrayerTimingByDate: instance.getPrayerTimingByDate.bind(instance),
};
