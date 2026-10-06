const mongoose = require("mongoose");

const asmaUlHusnaSchema = new mongoose.Schema(
  {
    number: {
      type: Number,
      required: true,
      unique: true,
      min: 1,
      max: 99,
    },

    arabic: {
      type: String,
      required: true,
      trim: true,
    },

    transliteration: {
      type: String,
      required: true,
      trim: true,
    },

    meaningEnglish: {
      type: String,
      required: true,
      trim: true,
    },

    meaningUrdu: {
      type: String,
      required: true,
      trim: true,
    },
  },
  {
    timestamps: true,
  }
);

module.exports = mongoose.model(
  "AsmaUlHusna",
  asmaUlHusnaSchema
);