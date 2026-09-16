const mongoose = require('mongoose');

const eIdentityProfileSchema = new mongoose.Schema(
  {
    userId: {
      type: String,
      required: true,
      unique: true, // indexed
    },
    schemaVersion: {
      type: Number,
      default: 1,
    },
    personalInfo: {
      fullName: String,
      dateOfBirth: Date,
      gender: String,
      nationality: String,
      fatherName: String,
    },
    nationalIdentity: {
      cnic: String,
      issueDate: Date,
      expiryDate: Date,
    },
    contactInfo: {
      phone: String,
      email: String,
      address: String,
      city: String,
      district: String,
      province: String,
    },
  },
  {
    timestamps: true, // Automatically adds createdAt and updatedAt
  }
);

const EIdentityProfile = mongoose.model('EIdentityProfile', eIdentityProfileSchema);

module.exports = EIdentityProfile;
