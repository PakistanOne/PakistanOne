const mongoose = require('mongoose');

class AsmaUlHusnaModelDefinition {
  constructor(mongooseLibrary = mongoose) {
    this.mongoose = mongooseLibrary;
    this.modelName = "AsmaUlHusna";
    this.schema = this.createSchema();
  }

  createSchema() {
    const asmaUlHusnaSchema = new this.mongoose.Schema(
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
    return asmaUlHusnaSchema;
  }

  createModel() {
    return this.mongoose.model(this.modelName, this.schema);
  }
}

const modelDefinition = new AsmaUlHusnaModelDefinition();
const model = modelDefinition.createModel();
model.ModelDefinition = AsmaUlHusnaModelDefinition;
model.modelDefinition = modelDefinition;
module.exports = model;
