const mongoose = require("mongoose");

class MedicineModel {
  medicineSchema = new mongoose.Schema(
    {
      imageUrl: { type: String, trim: true, default: null },
      imageSourceUrl: { type: String, trim: true, default: null },

      formula: {
        type: String,
        required: true,
        trim: true,
        lowercase: true,
        index: true,
      },

      productName: {
        type: String,
        required: true,
        trim: true,
        index: true,
      },

      registrationNumber: {
        type: String,
        required: true,
        trim: true,
      },

      manufacturer: {
        type: String,
        default: null,
        trim: true,
      },

      category: {
        type: String,
        default: null,
        trim: true,
      },

      packSize: {
        type: String,
        default: null,
        trim: true,
      },

      price: {
        type: Number,
        default: null,
      },

      priceText: {
        type: String,
        default: null,
        trim: true,
      },

      effectiveFrom: {
        type: String,
        default: null,
        trim: true,
      },

      source: {
        type: String,
        default: "DRAP PharmaPrice Index",
        trim: true,
      },

      sourceUrl: {
        type: String,
        default: null,
        trim: true,
      },

      crawledAt: {
        type: Date,
        default: Date.now,
      },

      barcode: {
        type: String,
        default: null,
        trim: true,
      },
    },
    {
      timestamps: true,
    }
  );

  configureIndexes() {
    // Prevent the same DRAP product/pack from being saved repeatedly.
    this.medicineSchema.index(
      {
        registrationNumber: 1,
        packSize: 1,
      },
      {
        unique: true,
      }
    );
    // Useful for medicine search.
    this.medicineSchema.index({
      formula: "text",
      productName: "text",
      manufacturer: "text",
    });
  }

  register() {
    this.configureIndexes();
    return mongoose.model("Medicine", this.medicineSchema);
  }
}

const instance = new MedicineModel();

module.exports = instance.register();
