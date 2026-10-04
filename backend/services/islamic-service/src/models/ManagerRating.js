const mongoose = require('mongoose');

const managerRatingSchema = new mongoose.Schema(
  {
    // Manager being rated
    manager: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'MosqueManager',
      required: true
    },

    // Mosque for which this manager is being rated
    mosque: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Mosque',
      required: true
    },

    // User who gave the rating.
    // We store the auth-service user ID here.
    // We do NOT create another User model in islamic-service.
    userId: {
      type: mongoose.Schema.Types.ObjectId,
      required: true
    },

    // Rating from 1 to 5
    rating: {
      type: Number,
      required: true,
      min: 1,
      max: 5
    }
  },
  {
    timestamps: true
  }
);

// One user can have only ONE active rating for a particular
// manager at a particular mosque.
//
// If the user changes their rating later, we update
// the existing record instead of creating another one.
managerRatingSchema.index(
  {
    manager: 1,
    mosque: 1,
    userId: 1
  },
  {
    unique: true
  }
);

// Helps when calculating a manager's average rating.
managerRatingSchema.index({
  manager: 1,
  mosque: 1
});

module.exports = mongoose.model(
  'ManagerRating',
  managerRatingSchema
);