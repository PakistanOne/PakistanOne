const mongoose = require('mongoose');

class EIdentityProfileModel {
  eIdentityProfileSchema = new mongoose.Schema(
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

  register() {
    return mongoose.model('EIdentityProfile', this.eIdentityProfileSchema);
  }
}

const instance = new EIdentityProfileModel();

module.exports = instance.register();
