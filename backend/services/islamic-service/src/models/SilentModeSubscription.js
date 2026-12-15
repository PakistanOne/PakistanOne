const mongoose = require('mongoose');

class SilentModeSubscriptionModelDefinition {
  constructor(mongooseLibrary = mongoose) {
    this.mongoose = mongooseLibrary;
    this.modelName = 'SilentModeSubscription';
    this.schema = this.createSchema();
  }

  createSchema() {
    const silentModeSubscriptionSchema = new this.mongoose.Schema(
      {
        // User who enabled the silent-mode feature.
        // The user belongs to the central auth service,
        // so we store the user ID rather than using populate().
        userId: {
          type: this.mongoose.Schema.Types.ObjectId,
          required: true,
          index: true
        },

        // Mosque selected by the user.
        mosque: {
          type: this.mongoose.Schema.Types.ObjectId,
          ref: 'Mosque',
          required: true,
          index: true
        },

        // Whether the feature is currently enabled.
        isEnabled: {
          type: Boolean,
          default: true
        },

        // How many minutes before Jamaat the user should
        // receive the notification.
        notifyBeforeMinutes: {
          type: Number,
          default: 5,
          min: 1,
          max: 60
        },

        // How long after Jamaat before the phone should
        // return from silent mode.
        //
        // Flutter/Android will perform the actual sound-mode
        // change; the backend only stores the preference.
        restoreAfterMinutes: {
          type: Number,
          default: 15,
          min: 1,
          max: 60
        }
      },
      {
        timestamps: true
      }
    );

    // One user should have only one subscription record
    // for a particular mosque.
    silentModeSubscriptionSchema.index(
      {
        userId: 1,
        mosque: 1
      },
      {
        unique: true
      }
    );
    return silentModeSubscriptionSchema;
  }

  createModel() {
    return this.mongoose.model(this.modelName, this.schema);
  }
}

const modelDefinition = new SilentModeSubscriptionModelDefinition();
const model = modelDefinition.createModel();
model.ModelDefinition = SilentModeSubscriptionModelDefinition;
model.modelDefinition = modelDefinition;
module.exports = model;
