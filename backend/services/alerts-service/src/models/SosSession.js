const mongoose = require('mongoose');

class SosSessionModel {
  recipient = new mongoose.Schema({
    contactId: mongoose.Schema.Types.ObjectId,
    name: String,
    phone: String,
    accountId: String,
    acceptedAt: Date,
  }, { _id: false });
  location = new mongoose.Schema({
    latitude: Number,
    longitude: Number,
    accuracyMeters: Number,
    updatedAt: Date,
  }, { _id: false });
  schema = new mongoose.Schema({
    ownerId: { type: String, required: true },
    key: { type: String, required: true },
    shareLocation: Boolean,
    status: { type: String, enum: ['active', 'completed', 'cancelled', 'expired'], default: 'active' },
    expiresAt: { type: Date, required: true },
    endedAt: Date,
    recipients: [this.recipient],
    location: this.location,
    locationSequence: { type: Number, default: 0 },
  }, { timestamps: true });

  configureIndexes() {
    this.schema.index({ ownerId: 1, key: 1 }, { unique: true });
    this.schema.index({ ownerId: 1, status: 1 }, { unique: true, partialFilterExpression: { status: 'active' } });
    this.schema.index({ ownerId: 1, _id: -1 });
    this.schema.index({ 'recipients.accountId': 1, status: 1, _id: -1 });
  }

  register() {
    this.configureIndexes();
    return mongoose.model('SosSession', this.schema);
  }
}

const instance = new SosSessionModel();

module.exports = instance.register();
