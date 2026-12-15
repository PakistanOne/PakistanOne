const mongoose = require('mongoose');

class IdentityNotificationModel {
  identityNotificationSchema = new mongoose.Schema({
    userId: { type: String, required: true, index: true },
    type: { type: String, required: true },
    title: { type: String, required: true },
    message: { type: String, required: true },
    documentId: { type: mongoose.Schema.Types.ObjectId, ref: 'IdentityDocument' },
    dedupeKey: { type: String, required: true, unique: true },
    readAt: Date,
  }, { timestamps: true });

  register() {
    return mongoose.model('IdentityNotification', this.identityNotificationSchema);
  }
}

const instance = new IdentityNotificationModel();

module.exports = instance.register();
