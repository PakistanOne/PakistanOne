const mongoose = require('mongoose');

class AlertInteractionModel {
  schema = new mongoose.Schema({
    announcementId: { type: mongoose.Schema.Types.ObjectId, ref: 'Announcement' },
    actorId: { type: String, required: true },
    kind: {
      type: String, required: true,
      enum: ['acknowledgment', 'tip', 'sighting', 'helpful', 'comment', 'report', 'feedback'],
    },
    text: String,
    reason: String,
    rating: Number,
    status: { type: String, enum: ['pending', 'upheld', 'dismissed'] },
    reviewedBy: String,
    reviewedAt: Date,
    decisionNote: String,
    dedupeKey: String,
  }, { timestamps: true });

  configureIndexes() {
    this.schema.index({ dedupeKey: 1 }, { unique: true, partialFilterExpression: { dedupeKey: { $type: 'string' } } });
    this.schema.index({ actorId: 1, _id: -1 });
    this.schema.index({ announcementId: 1, kind: 1, _id: -1 });
    this.schema.index({ kind: 1, status: 1, _id: -1 });
  }

  register() {
    this.configureIndexes();
    return mongoose.model('AlertInteraction', this.schema);
  }
}

const instance = new AlertInteractionModel();

module.exports = instance.register();
