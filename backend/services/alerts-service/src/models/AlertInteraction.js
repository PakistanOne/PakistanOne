const mongoose = require('mongoose');

const schema = new mongoose.Schema({
  announcementId: { type: mongoose.Schema.Types.ObjectId, ref: 'Announcement' },
  actorId: { type: String, required: true },
  kind: {
    type: String, required: true,
    enum: ['acknowledgment', 'tip', 'sighting', 'helpful', 'comment', 'report', 'feedback'],
  },
  text: String,
  ownerReply: String,
  repliedBy: String,
  repliedAt: Date,
  ownerRemovedBy: String,
  ownerRemovedAt: Date,
  reason: String,
  rating: Number,
  status: { type: String, enum: ['pending', 'upheld', 'dismissed'] },
  reviewedBy: String,
  reviewedAt: Date,
  decisionNote: String,
  adminRemovedAt: Date,
  adminRemovedBy: String,
  dedupeKey: String,
}, { timestamps: true });

schema.index({ dedupeKey: 1 }, { unique: true, partialFilterExpression: { dedupeKey: { $type: 'string' } } });
schema.index({ actorId: 1, _id: -1 });
schema.index({ announcementId: 1, kind: 1, _id: -1 });
schema.index({ kind: 1, status: 1, _id: -1 });

module.exports = mongoose.model('AlertInteraction', schema);
