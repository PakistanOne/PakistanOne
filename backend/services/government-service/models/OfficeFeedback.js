const mongoose = require('mongoose');
const schema = new mongoose.Schema({
  userId: { type: String, required: true },
  officeId: { type: mongoose.Schema.Types.ObjectId, required: true },
  serviceId: { type: String, required: true },
  visited: { type: Boolean, required: true },
  serviceAvailable: { type: String, enum: ['yes', 'no', 'unsure'], required: true },
  locationCorrect: { type: String, enum: ['yes', 'no', 'unsure'], required: true },
  correctionType: { type: String, enum: ['', 'address', 'hours', 'contact', 'service', 'other'], default: '' },
  comment: { type: String, maxlength: 1000, default: '' },
  reviewStatus: { type: String, enum: ['pending'], default: 'pending' },
}, { timestamps: true });
schema.index({ userId: 1, officeId: 1, serviceId: 1 }, { unique: true });
module.exports = mongoose.model('OfficeFeedback', schema);
