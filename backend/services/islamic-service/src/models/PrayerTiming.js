const mongoose = require("mongoose");

const prayerTimingSchema = new mongoose.Schema(
  {
    month: {
      type: Number,
      required: true,
      min: 1,
      max: 12,
    },

    day: {
      type: Number,
      required: true,
      min: 1,
      max: 31,
    },

    subhSadiq: {
      type: String,
      required: true,
    },

    sunrise: {
      type: String,
      required: true,
    },

    zawal: {
      type: String,
      required: true,
    },

    mislAwwal: {
      type: String,
      required: true,
    },

    asr: {
      type: String,
      required: true,
    },

    maghrib: {
      type: String,
      required: true,
    },

    isha: {
      type: String,
      required: true,
    },
  },
  {
    timestamps: true,
  }
);

// There must only be one record for each month/day.
prayerTimingSchema.index(
  { month: 1, day: 1 },
  { unique: true }
);

module.exports = mongoose.model(
  "PrayerTiming",
  prayerTimingSchema
);