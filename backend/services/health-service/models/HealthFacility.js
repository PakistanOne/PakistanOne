const mongoose = require('mongoose');

class HealthFacilityModel {
  healthFacilitySchema = new mongoose.Schema(
    {
      facilityId: {
        type: String,
        required: true,
        unique: true,
        trim: true,
      },

     category: {
    type: String,
    required: true,
    enum: [
      'hospital',
      'clinic',
      'pharmacy',
      'laboratory',
      'emergency'
    ],
    index: true,
  },

      imageUrl: { type: String, trim: true, default: null },
      imageSourceUrl: { type: String, trim: true, default: null },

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

      // Facility's own website, not a directory listing.
      website: {
        type: String,
        trim: true,
        default: null,
      },

      phones: {
        type: [String],
        default: [],
      },

      emails: {
        type: [String],
        default: [],
      },

      description: {
        type: String,
        trim: true,
        default: null,
      },

      departments: {
        type: [String],
        default: [],
      },

      services: {
        type: [String],
        default: [],
      },

      // Store published timings only.
      openingHours: {
        type: String,
        trim: true,
        default: null,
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

      // Page supporting the saved coordinates.
      locationSourceUrl: {
        type: String,
        trim: true,
        default: null,
      },

      // Official pages or directory pages used for this record.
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
      collection: 'health_facilities',
    }
  );

  register() {
    return mongoose.model(
    'HealthFacility',
    this.healthFacilitySchema
  );
  }
}

const instance = new HealthFacilityModel();

module.exports = instance.register();
