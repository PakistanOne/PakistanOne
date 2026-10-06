const mongoose = require('mongoose');

const medicineFeedbackSchema = new mongoose.Schema(
  {
    // Medicine being reviewed
    medicine: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Medicine',
      required: true,
      index: true,
    },

    // User who submitted the review
    userId: {
      type: String,
      required: true,
      trim: true,
      index: true,
    },

    // 1 to 5 star rating
    rating: {
      type: Number,
      required: true,
      min: 1,
      max: 5,
    },

    // Written user experience/review
    feedback: {
      type: String,
      required: true,
      trim: true,
      maxlength: 1000,
    },
  },
  {
    timestamps: true,
  }
);

// One user can maintain one review for each medicine.
// Later, if they submit again, we can update their existing review.
medicineFeedbackSchema.index(
  {
    medicine: 1,
    userId: 1,
  },
  {
    unique: true,
  }
);

module.exports = mongoose.model(
  'MedicineFeedback',
  medicineFeedbackSchema
);