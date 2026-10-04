const mongoose = require('mongoose');
const { containsIdentityFields } = require('../utils/submittedData');

const governmentApplicationSchema = new mongoose.Schema(
  {
    userId: { type: String, required: true, index: true },
    serviceId: { type: String, required: true },
    officeId: String,
    trackingId: { type: String, required: true, unique: true },
    providerReference: String,
    status: String,
    workflowSnapshot: [String],
    submittedData: {
      type: mongoose.Schema.Types.Mixed,
      validate: {
        validator: (value) => value == null || (
          typeof value === 'object' && !Array.isArray(value) &&
          !containsIdentityFields(value)
        ),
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
  { timestamps: true }
);

module.exports = mongoose.model('GovernmentApplication', governmentApplicationSchema);
