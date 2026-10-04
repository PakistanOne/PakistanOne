const mongoose = require("mongoose");

const azkarSchema = new mongoose.Schema(
  {
    category: {
      type: String,
      required: true,
      trim: true,
    },

    order: {
      type: Number,
      required: true,
      min: 1,
    },

    title: {
      type: String,
      required: true,
      trim: true,
    },

    arabic: {
      type: String,
      required: true,
      trim: true,
    },

    transliteration: {
      type: String,
      default: "",
      trim: true,
    },

    translationEnglish: {
      type: String,
      default: "",
      trim: true,
    },

    reference: {
      type: String,
      default: "",
      trim: true,
    },

    repeatCount: {
      type: Number,
      default: 1,
      min: 1,
    },
  },
  {
    timestamps: true,
  }
);

// Each order number must be unique only inside its own category.
azkarSchema.index(
  { category: 1, order: 1 },
  { unique: true }
);

module.exports = mongoose.model("Azkar", azkarSchema);