const mongoose = require('mongoose');

class OfficeFeedbackModelDefinition {
  constructor(mongooseLibrary = mongoose) {
    this.mongoose = mongooseLibrary;
    this.modelName = 'OfficeFeedback';
    this.openingHoursCorrectionSchema = this.createOpeningHoursCorrectionSchema();
    this.correctionsSchema = this.createCorrectionsSchema();
    this.schema = this.createSchema();
  }

  createOpeningHoursCorrectionSchema() {
    return new this.mongoose.Schema({
      day: { type: String, enum: ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'], required: true },
      closed: { type: Boolean, default: false },
      open: { type: String, default: '' },
      close: { type: String, default: '' },
    }, { _id: false });
  }

  createCorrectionsSchema() {
    return new this.mongoose.Schema({
      name: { type: String, maxlength: 160, default: '' },
      address: { type: String, maxlength: 500, default: '' },
      phone: { type: String, maxlength: 24, default: '' },
      website: { type: String, maxlength: 500, default: '' },
      servicesOffered: { type: String, maxlength: 1000, default: '' },
      locationDetails: { type: String, maxlength: 1000, default: '' },
      accessibility: { type: String, maxlength: 1000, default: '' },
      other: { type: String, maxlength: 1000, default: '' },
      openingHours: { type: [this.openingHoursCorrectionSchema], default: [] },
    }, { _id: false });
  }

  createSchema() {
    const schema = new this.mongoose.Schema({
      userId: { type: String, required: true },
      officeId: { type: this.mongoose.Schema.Types.ObjectId, required: true },
      serviceId: { type: String, required: true },
      visited: { type: Boolean, required: true },
      serviceAvailable: { type: String, enum: ['yes', 'no', 'unsure'], required: true },
      locationCorrect: { type: String, enum: ['yes', 'no', 'unsure'], required: true },
      correctionType: { type: String, enum: ['', 'address', 'hours', 'contact', 'service', 'other'], default: '' },
      comment: { type: String, maxlength: 1000, default: '' },
      corrections: { type: this.correctionsSchema, default: undefined },
      reviewStatus: { type: String, enum: ['pending'], default: 'pending' },
    }, { timestamps: true });
    schema.index({ userId: 1, officeId: 1, serviceId: 1 }, { unique: true });
    return schema;
  }

  createModel() { return this.mongoose.model(this.modelName, this.schema); }
}

const officeFeedbackDefinition = new OfficeFeedbackModelDefinition();
const OfficeFeedback = officeFeedbackDefinition.createModel();
OfficeFeedback.ModelDefinition = OfficeFeedbackModelDefinition;
OfficeFeedback.modelDefinition = officeFeedbackDefinition;
module.exports = OfficeFeedback;
