const PrayerTiming = require('../models/PrayerTiming');

class PrayerTimingRepository {
  constructor(model = PrayerTiming) {
    this.model = model;
  }

  findOne(...args) {
    return this.model.findOne(...args);
  }

  updateOne(...args) {
    return this.model.updateOne(...args);
  }
}

module.exports = PrayerTimingRepository;
