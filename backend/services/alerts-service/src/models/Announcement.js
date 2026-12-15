const mongoose = require('mongoose');
const { categories, statuses } = require('../services/announcementRules');

class AnnouncementModel {
  attachment = new mongoose.Schema({
    publicId: { type: String, required: true },
    resourceType: { type: String, enum: ['image', 'video'], required: true },
    format: { type: String, required: true },
    secureUrl: String,
  }, { _id: false });
  point = new mongoose.Schema({
    type: { type: String, enum: ['Point'], required: true },
    coordinates: { type: [Number], required: true },
    label: String,
  }, { _id: false });
  schema = new mongoose.Schema({
    ownerId: { type: String, required: true },
    submissionKey: { type: String, required: true },
    fingerprint: { type: String, required: true },
    kind: { type: String, enum: ['information', 'response', 'incident'], required: true },
    category: { type: String, enum: categories, required: true },
    title: { type: String, required: true, maxlength: 120 },
    description: { type: String, required: true, maxlength: 500 },
    audience: { type: String, enum: ['nearby', 'everyone'], required: true },
    anonymous: { type: Boolean, default: false },
    location: this.point,
    radiusKm: Number,
    status: { type: String, enum: statuses, default: 'pending' },
    attachments: [this.attachment],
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

  configureIndexes() {
    this.schema.index({ ownerId: 1, submissionKey: 1 }, { unique: true });
    this.schema.index({ ownerId: 1, _id: -1 });
    this.schema.index({ status: 1, _id: 1 });
    this.schema.index({ status: 1, pushAfter: 1 });
    this.schema.index({ location: '2dsphere' });
  }

  register() {
    this.configureIndexes();
    return mongoose.model('Announcement', this.schema);
  }
}

const instance = new AnnouncementModel();

module.exports = instance.register();
