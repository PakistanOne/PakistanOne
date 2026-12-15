const mongoose = require('mongoose');

class IdentityDocumentModel {
  documentFileSchema = new mongoose.Schema({
    publicId: { type: String, required: true },
    resourceType: { type: String, default: 'image' },
    format: String,
    originalName: String,
    bytes: Number,
  }, { _id: true });
  identityDocumentSchema = new mongoose.Schema({
    userId: { type: String, required: true, index: true },
    type: { type: String, required: true, index: true },
    displayName: { type: String, required: true },
    dedupeKey: String,
    files: { type: [this.documentFileSchema], default: [] },
    extractedData: { type: mongoose.Schema.Types.Mixed, default: {} },
    verificationStatus: {
      type: String,
      enum: ['user-confirmed', 'unverified'],
      default: 'user-confirmed',
    },
    lastUsedAt: Date,
    cnicReview: {
      status: { type: String, enum: ['pending', 'approved', 'rejected'] },
      submittedAt: Date,
      reviewedAt: Date,
      reviewerId: String,
    },
    retentionExpiresAt: Date,
    retentionExtensionCount: { type: Number, default: 0 },
    inUseUntil: Date,
  }, { timestamps: true });

  configureIndexes() {
    this.identityDocumentSchema.index({ userId: 1, type: 1 });
    this.identityDocumentSchema.index(
      { userId: 1, dedupeKey: 1 },
      { unique: true, partialFilterExpression: { dedupeKey: { $type: 'string' } } }
    );
    this.identityDocumentSchema.index({ retentionExpiresAt: 1 });
  }

  register() {
    this.configureIndexes();
    return mongoose.model('IdentityDocument', this.identityDocumentSchema);
  }
}

const instance = new IdentityDocumentModel();

module.exports = instance.register();
