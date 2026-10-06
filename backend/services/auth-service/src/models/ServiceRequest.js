const mongoose = require('mongoose');

const serviceRequestSchema = new mongoose.Schema(
  {
    userId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
      index: true,
    },
    title: { type: String, required: true, trim: true, maxlength: 120 },
    category: { type: String, required: true, trim: true, maxlength: 60 },
    description: { type: String, required: true, trim: true, maxlength: 1500 },
    audience: { type: String, default: 'Everyone', trim: true, maxlength: 80 },
    features: { type: [String], default: [] },
    priority: {
      type: String,
      enum: ['Nice to have', 'Important', 'Urgent'],
      default: 'Important',
    },
    location: { type: String, default: '', trim: true, maxlength: 120 },
    notes: { type: String, default: '', trim: true, maxlength: 1000 },
    mayContact: { type: Boolean, default: false },
    status: {
      type: String,
      enum: ['new', 'reviewing', 'planned', 'declined'],
      default: 'new',
    },
  },
  { timestamps: true }
);

module.exports = mongoose.model('ServiceRequest', serviceRequestSchema);
