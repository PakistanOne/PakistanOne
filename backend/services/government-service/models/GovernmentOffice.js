const mongoose = require('mongoose');

class GovernmentOfficeModelDefinition {
  constructor(mongooseLibrary = mongoose) {
    this.mongoose = mongooseLibrary;
    this.modelName = 'GovernmentOffice';
    this.schema = this.createSchema();
  }

  createSchema() {
    return new this.mongoose.Schema(
      {
        name: String,
        listingKey: { type: String, unique: true, sparse: true },
        active: { type: Boolean, default: true },
        locationStatus: { type: String, enum: ['user-supplied', 'approximate', 'source-listed'], default: 'approximate' },
        sourceUrl: String,
        checkedAt: Date,
        serviceAvailabilityConfirmed: { type: Boolean, default: false },
        department: String,
        address: String,
        city: String,
        district: String,
        province: String,
        location: { lat: Number, lng: Number },
        phone: String,
        email: String,
        openingHours: [{ day: String, open: String, close: String }],
        servicesSupported: [String],
        estimatedWaitTime: Number,
        accessibilityFeatures: [String],
        insiderTip: String,
        dataSource: { type: String, enum: ['seed', 'crawler'], default: 'seed' },
      },
      { timestamps: true },
    );
  }

  createModel() { return this.mongoose.model(this.modelName, this.schema); }
}

const governmentOfficeDefinition = new GovernmentOfficeModelDefinition();
const GovernmentOffice = governmentOfficeDefinition.createModel();
GovernmentOffice.ModelDefinition = GovernmentOfficeModelDefinition;
GovernmentOffice.modelDefinition = governmentOfficeDefinition;
module.exports = GovernmentOffice;
