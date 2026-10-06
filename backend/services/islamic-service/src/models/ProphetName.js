const mongoose = require("mongoose");

const prophetNameSchema = new mongoose.Schema(
  {
    order: {
      type: Number,
      required: true,
      unique: true,
      min: 1,
      max: 99,
    },

    arabic: {
      type: String,
      required: true,
    },

    name: {
      type: String,
      required: true,
      trim: true,
    },

    meaning: {
      type: String,
      required: true,
      trim: true,
    },

    meaningUrdu: {
      type: String,
      required: true,
      trim: true,
    },

    reference: {
      type: String,
      required: true,
      trim: true,
    },
  },
  {
    timestamps: true,
  }
);

module.exports = mongoose.model("ProphetName", prophetNameSchema);