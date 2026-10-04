const mongoose = require('mongoose');

const documentConsentSchema = new mongoose.Schema({
  userId: { type: String, required: true, index: true },
  serviceId: { type: String, required: true },
  purpose: { type: String, required: true },
  documentIds: [{ type: mongoose.Schema.Types.ObjectId, ref: 'IdentityDocument' }],
  expiresAt: { type: Date, required: true, index: true },
  usedAt: Date,
}, { timestamps: true });

module.exports = mongoose.model('DocumentConsent', documentConsentSchema);
