const mongoose = require('mongoose');

class DocumentConsentModel {
  documentConsentSchema = new mongoose.Schema({
    userId: { type: String, required: true, index: true },
    serviceId: { type: String, required: true },
    purpose: { type: String, required: true },
    documentIds: [{ type: mongoose.Schema.Types.ObjectId, ref: 'IdentityDocument' }],
    expiresAt: { type: Date, required: true, index: true },
    usedAt: Date,
  }, { timestamps: true });

  register() {
    return mongoose.model('DocumentConsent', this.documentConsentSchema);
  }
}

const instance = new DocumentConsentModel();

module.exports = instance.register();
