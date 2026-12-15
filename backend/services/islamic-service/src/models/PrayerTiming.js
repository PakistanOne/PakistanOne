const mongoose = require('mongoose');

class PrayerTimingModelDefinition {
  constructor(mongooseLibrary = mongoose) {
    this.mongoose = mongooseLibrary;
    this.modelName = "PrayerTiming";
    this.schema = this.createSchema();
  }

  createSchema() {
    const prayerTimingSchema = new this.mongoose.Schema(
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
    return prayerTimingSchema;
  }

  createModel() {
    return this.mongoose.model(this.modelName, this.schema);
  }
}

const modelDefinition = new PrayerTimingModelDefinition();
const model = modelDefinition.createModel();
model.ModelDefinition = PrayerTimingModelDefinition;
model.modelDefinition = modelDefinition;
module.exports = model;
