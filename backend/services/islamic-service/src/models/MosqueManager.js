const mongoose = require('mongoose');

const mosqueManagerSchema = new mongoose.Schema(
  {
    // Mosque this manager belongs to
    mosque: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Mosque',
      required: true
    },

    // User who is registered as a manager
    user: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true
    },

    // Manager status
    // pending  = manager registration submitted
    // approved = allowed to submit Jamaat timings
    // rejected = registration rejected
    status: {
      type: String,
      enum: ['pending', 'approved', 'rejected'],
      default: 'approved'
    },

    name: String,
    profession: String,
    affiliation: String,
    reason: String,
    livesNearby: Boolean,
    withdrawnAt: Date,
    adminRemovedAt: Date,
    adminRemovedBy: String,

    // Rating statistics.
    // These will be updated when users rate this manager.
    averageRating: {
      type: Number,
      default: 0,
      min: 0,
      max: 5
    },

    ratingCount: {
      type: Number,
      default: 0,
      min: 0
    },

    // Allows manager access to be disabled without
    // deleting historical timings or ratings.
    isActive: {
      type: Boolean,
      default: true
    }
  },
  {
    timestamps: true
  }
);

// The same user should not become the manager of
// the same mosque more than once.
mosqueManagerSchema.index(
  {
    mosque: 1,
    user: 1
  },
  {
    unique: true
  }
);

// Helps when retrieving approved managers for a mosque.
mosqueManagerSchema.index({
  mosque: 1,
  status: 1,
  isActive: 1
});

module.exports = mongoose.model(
  'MosqueManager',
  mosqueManagerSchema
);
