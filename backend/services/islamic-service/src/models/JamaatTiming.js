const mongoose = require('mongoose');

class JamaatTimingModelDefinition {
  constructor(mongooseLibrary = mongoose) {
    this.mongoose = mongooseLibrary;
    this.modelName = 'JamaatTiming';
    this.schema = this.createSchema();
  }

  createSchema() {
    const jamaatTimingSchema = new this.mongoose.Schema(
      {
        // Mosque these Jamaat timings belong to
        mosque: {
          type: this.mongoose.Schema.Types.ObjectId,
          ref: 'Mosque',
          required: true
        },

        // Manager who submitted these timings
        manager: {
          type: this.mongoose.Schema.Types.ObjectId,
          ref: 'MosqueManager',
          required: true
        },

        // Date for which these Jamaat timings are valid.
        // We will later restrict submissions to:
        // today -> maximum next 10 days.
        date: {
          type: Date,
          required: true
        },

        // Jamaat timings for this particular date.
        //
        // A prayer can be null because your requirement allows
        // the manager to update from the NEXT prayer onward.
        fajr: {
          type: String,
          default: null,
          trim: true
        },

        dhuhr: {
          type: String,
          default: null,
          trim: true
        },

        asr: {
          type: String,
          default: null,
          trim: true
        },

        maghrib: {
          type: String,
          default: null,
          trim: true
        },

        isha: {
          type: String,
          default: null,
          trim: true
        },

        // Whether this timing record is currently active.
        // We keep old records instead of deleting them.
        isActive: {
          type: Boolean,
          default: true
        }
      },
      {
        timestamps: true
      }
    );

    // One manager should have only ONE timing record
    // for a particular mosque on a particular date.
    //
    // If they update the timings later, we will update
    // this existing record instead of creating duplicates.
    jamaatTimingSchema.index(
      {
        mosque: 1,
        manager: 1,
        date: 1
      },
      {
        unique: true
      }
    );

    // Helps us quickly retrieve timings for a mosque/date.
    jamaatTimingSchema.index({
      mosque: 1,
      date: 1,
      isActive: 1
    });
    return jamaatTimingSchema;
  }

  createModel() {
    return this.mongoose.model(this.modelName, this.schema);
  }
}

const modelDefinition = new JamaatTimingModelDefinition();
const model = modelDefinition.createModel();
model.ModelDefinition = JamaatTimingModelDefinition;
model.modelDefinition = modelDefinition;
module.exports = model;
