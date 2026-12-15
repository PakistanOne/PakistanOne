const mongoose = require('mongoose');

class ProphetNameModelDefinition {
  constructor(mongooseLibrary = mongoose) {
    this.mongoose = mongooseLibrary;
    this.modelName = "ProphetName";
    this.schema = this.createSchema();
  }

  createSchema() {
    const prophetNameSchema = new this.mongoose.Schema(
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
    return prophetNameSchema;
  }

  createModel() {
    return this.mongoose.model(this.modelName, this.schema);
  }
}

const modelDefinition = new ProphetNameModelDefinition();
const model = modelDefinition.createModel();
model.ModelDefinition = ProphetNameModelDefinition;
model.modelDefinition = modelDefinition;
module.exports = model;
