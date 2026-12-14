const mongoose = require('mongoose');
const { containsIdentityFields } = require('../utils/submittedData');

class GovernmentApplicationModelDefinition {
  constructor(mongooseLibrary = mongoose, identityFieldValidator = containsIdentityFields) {
    this.mongoose = mongooseLibrary;
    this.containsIdentityFields = identityFieldValidator;
    this.modelName = 'GovernmentApplication';
    this.schema = this.createSchema();
  }

  isSubmittedDataValid(value) {
    return value == null || (
      typeof value === 'object' && !Array.isArray(value) &&
      !this.containsIdentityFields(value)
    );
  }

  createSchema() {
    return new this.mongoose.Schema(
      {
        userId: { type: String, required: true, index: true },
        serviceId: { type: String, required: true },
        officeId: String,
        trackingId: { type: String, required: true, unique: true },
        providerReference: String,
        status: String,
        workflowSnapshot: [String],
        submittedData: {
          type: this.mongoose.Schema.Types.Mixed,
          validate: {
            validator: value => this.isSubmittedDataValid(value),
            message: 'submittedData must be an object without citizen identity fields.',
          },
        },
        statusHistory: [{ status: String, timestamp: Date }],
        preparationStatus: {
          type: String,
          enum: ['prepared', 'officially-submitted'],
          default: 'officially-submitted',
        },
        identityConsentId: String,
        documentReferences: [{
          documentId: { type: String, required: true },
          type: { type: String, required: true },
          displayName: String,
        }],
        declarationAcceptedAt: Date,
      },
      { timestamps: true },
    );
  }

  createModel() { return this.mongoose.model(this.modelName, this.schema); }
}

const governmentApplicationDefinition = new GovernmentApplicationModelDefinition();
const GovernmentApplication = governmentApplicationDefinition.createModel();
GovernmentApplication.ModelDefinition = GovernmentApplicationModelDefinition;
GovernmentApplication.modelDefinition = governmentApplicationDefinition;
module.exports = GovernmentApplication;
