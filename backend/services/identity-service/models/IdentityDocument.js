const mongoose = require('mongoose');

const documentFileSchema = new mongoose.Schema({
  publicId: { type: String, required: true },
  resourceType: { type: String, default: 'image' },
  format: String,
  originalName: String,
  bytes: Number,
}, { _id: true });

const identityDocumentSchema = new mongoose.Schema({
  userId: { type: String, required: true, index: true },
  type: { type: String, required: true, index: true },
  displayName: { type: String, required: true },
  dedupeKey: String,
  files: { type: [documentFileSchema], default: [] },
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

identityDocumentSchema.index({ userId: 1, type: 1 });
identityDocumentSchema.index(
  { userId: 1, dedupeKey: 1 },
  { unique: true, partialFilterExpression: { dedupeKey: { $type: 'string' } } }
);
identityDocumentSchema.index({ retentionExpiresAt: 1 });

module.exports = mongoose.model('IdentityDocument', identityDocumentSchema);
