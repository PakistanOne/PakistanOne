const mongoose = require('mongoose');

const recipient = new mongoose.Schema({
  contactId: mongoose.Schema.Types.ObjectId,
  name: String,
  phone: String,
  accountId: String,
  acceptedAt: Date,
}, { _id: false });

const location = new mongoose.Schema({
  latitude: Number,
  longitude: Number,
  accuracyMeters: Number,
  updatedAt: Date,
}, { _id: false });

const schema = new mongoose.Schema({
  ownerId: { type: String, required: true },
  key: { type: String, required: true },
  shareLocation: Boolean,
  status: { type: String, enum: ['active', 'completed', 'cancelled', 'expired'], default: 'active' },
  expiresAt: { type: Date, required: true },
  endedAt: Date,
  recipients: [recipient],
  location,
  locationSequence: { type: Number, default: 0 },
}, { timestamps: true });

schema.index({ ownerId: 1, key: 1 }, { unique: true });
schema.index({ ownerId: 1, status: 1 }, { unique: true, partialFilterExpression: { status: 'active' } });
schema.index({ ownerId: 1, _id: -1 });
schema.index({ 'recipients.accountId': 1, status: 1, _id: -1 });
module.exports = mongoose.model('SosSession', schema);
