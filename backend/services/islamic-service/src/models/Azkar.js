const mongoose = require('mongoose');

class AzkarModelDefinition {
  constructor(mongooseLibrary = mongoose) {
    this.mongoose = mongooseLibrary;
    this.modelName = "Azkar";
    this.schema = this.createSchema();
  }

  createSchema() {
    const azkarSchema = new this.mongoose.Schema(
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
    return azkarSchema;
  }

  createModel() {
    return this.mongoose.model(this.modelName, this.schema);
  }
}

const modelDefinition = new AzkarModelDefinition();
const model = modelDefinition.createModel();
model.ModelDefinition = AzkarModelDefinition;
model.modelDefinition = modelDefinition;
module.exports = model;
