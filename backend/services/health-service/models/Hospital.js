const mongoose = require('mongoose');

class HospitalModel {
  hospitalSchema = new mongoose.Schema(
    {
      hospitalId: {
        type: String,
        required: true,
        unique: true,
        trim: true,
      },
      name: {
        type: String,
        required: true,
        trim: true,
      },
      city: {
        type: String,
        required: true,
        trim: true,
      },
      address: {
        type: String,
        trim: true,
        default: null,
      },
      website: {
        type: String,
        required: true,
        trim: true,
      },
      phones: {
        type: [String],
        default: [],
      },
      emails: {
        type: [String],
        default: [],
      },
      departments: {
        type: [String],
        default: [],
      },
      services: {
        type: [String],
        default: [],
      },
      latitude: {
        type: Number,
        min: -90,
        max: 90,
        default: null,
      },
      longitude: {
        type: Number,
        min: -180,
        max: 180,
        default: null,
      },
      sourceUrls: {
        type: [String],
        default: [],
      },
      lastCrawledAt: {
        type: Date,
        default: null,
      },
    },
    {
      timestamps: true,
    }
  );

  register() {
    return mongoose.model('Hospital', this.hospitalSchema);
  }
}

const instance = new HospitalModel();

module.exports = instance.register();
