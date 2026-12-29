const mongoose = require('mongoose');
const { categories, statuses } = require('../services/announcementRules');

const attachment = new mongoose.Schema({
  publicId: { type: String, required: true },
  resourceType: { type: String, enum: ['image', 'video'], required: true },
  format: { type: String, required: true },
  secureUrl: String,
}, { _id: false });

const point = new mongoose.Schema({
  type: { type: String, enum: ['Point'], required: true },
  coordinates: { type: [Number], required: true },
  label: String,
}, { _id: false });

const schema = new mongoose.Schema({
  ownerId: { type: String, required: true },
  adminRemovedAt: Date,
  ownerRemovedAt: Date,
  submissionKey: { type: String, required: true },
  fingerprint: { type: String, required: true },
  kind: { type: String, enum: ['information', 'response', 'incident'], required: true },
  category: { type: String, enum: categories, required: true },
  title: { type: String, required: true, maxlength: 120 },
  description: { type: String, required: true, maxlength: 500 },
  audience: { type: String, enum: ['nearby', 'everyone'], required: true },
  anonymous: { type: Boolean, default: false },
  location: point,
  radiusKm: Number,
  status: { type: String, enum: statuses, default: 'pending' },
  attachments: [attachment],
  reviewedBy: String,
  reviewedAt: Date,
  publishedAt: Date,
  pushAfter: Date,
  pushAttempts: Number,
  verificationVotes: { type: Map, of: String },
  rejectionReason: String,
  audit: [{
    _id: false,
    status: String,
    actorId: String,
    at: Date,
  }],
}, { timestamps: true });

schema.index({ ownerId: 1, submissionKey: 1 }, { unique: true });
schema.index({ ownerId: 1, _id: -1 });
schema.index({ status: 1, _id: 1 });
schema.index({ status: 1, pushAfter: 1 });
schema.index({ location: '2dsphere' });

module.exports = mongoose.model('Announcement', schema);
