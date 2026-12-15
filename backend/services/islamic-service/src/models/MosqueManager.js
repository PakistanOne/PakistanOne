const mongoose = require('mongoose');

class MosqueManagerModelDefinition {
  constructor(mongooseLibrary = mongoose) {
    this.mongoose = mongooseLibrary;
    this.modelName = 'MosqueManager';
    this.schema = this.createSchema();
  }

  createSchema() {
    const mosqueManagerSchema = new this.mongoose.Schema(
      {
        // Mosque this manager belongs to
        mosque: {
          type: this.mongoose.Schema.Types.ObjectId,
          ref: 'Mosque',
          required: true
        },

        // User who is registered as a manager
        user: {
          type: this.mongoose.Schema.Types.ObjectId,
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
    return mosqueManagerSchema;
  }

  createModel() {
    return this.mongoose.model(this.modelName, this.schema);
  }
}

const modelDefinition = new MosqueManagerModelDefinition();
const model = modelDefinition.createModel();
model.ModelDefinition = MosqueManagerModelDefinition;
model.modelDefinition = modelDefinition;
module.exports = model;
