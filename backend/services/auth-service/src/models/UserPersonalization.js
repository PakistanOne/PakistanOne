const mongoose = require('mongoose');

const shortcutSchema = new mongoose.Schema(
  {
    key: { type: String, required: true, trim: true, maxlength: 160 },
    module: { type: String, required: true, trim: true, maxlength: 80 },
    title: { type: String, required: true, trim: true, maxlength: 120 },
    subtitle: { type: String, default: '', trim: true, maxlength: 160 },
    kind: { type: String, required: true, trim: true, maxlength: 60 },
    targetId: { type: String, required: true, trim: true, maxlength: 180 },
    iconKey: { type: String, default: 'service', trim: true, maxlength: 40 },
    lastOpenedAt: { type: Date, default: Date.now },
    savedAt: { type: Date },
  },
  { _id: false }
);

const userPersonalizationSchema = new mongoose.Schema(
  {
    userId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
      unique: true,
      index: true,
    },
    recentServices: { type: [shortcutSchema], default: [] },
    savedServices: { type: [shortcutSchema], default: [] },
  },
  { timestamps: true }
);

module.exports = mongoose.model('UserPersonalization', userPersonalizationSchema);
