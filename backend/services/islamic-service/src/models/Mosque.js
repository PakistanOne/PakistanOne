const mongoose = require('mongoose');

class MosqueModelDefinition {
  constructor(mongooseLibrary = mongoose) {
    this.mongoose = mongooseLibrary;
    this.modelName = 'Mosque';
    this.schema = this.createSchema();
  }

  createSchema() {
    const mosqueSchema = new this.mongoose.Schema(
      {
        // Name of the mosque
        name: {
          type: String,
          required: true,
          trim: true
        },

        // Optional address entered during registration
        address: {
          type: String,
          trim: true,
          default: ''
        },

        // Public registration schedule, independent of optional manager membership.
        initialJamaatTimings: {
          date: Date,
          fajr: String, dhuhr: String, asr: String, maghrib: String, isha: String
        },

        // Location selected on the map
        // GeoJSON format is used so MongoDB can find nearby mosques efficiently.
        location: {
          type: {
            type: String,
            enum: ['Point'],
            default: 'Point',
            required: true
          },

          // IMPORTANT:
          // GeoJSON coordinates are [longitude, latitude]
          coordinates: {
            type: [Number],
            required: true,
            validate: {
              validator: function (value) {
                if (!Array.isArray(value) || value.length !== 2) {
                  return false;
                }

                const [longitude, latitude] = value;

                return (
                  Number.isFinite(longitude) &&
                  Number.isFinite(latitude) &&
                  longitude >= -180 &&
                  longitude <= 180 &&
                  latitude >= -90 &&
                  latitude <= 90
                );
              },
              message:
                'Mosque coordinates must contain valid longitude and latitude.'
            }
          }
        },

        // User who originally registered this mosque.
        // We keep this separate from mosque managers because later
        // more than one manager can belong to the same mosque.
        registeredBy: {
          type: this.mongoose.Schema.Types.ObjectId,
          ref: 'User',
          required: true
        },

        // Allows us to disable a bad/duplicate mosque without deleting it.
        isActive: {
          type: Boolean,
          default: true
        }
      },
      {
        timestamps: true
      }
    );

    // Required for nearby mosque searches.
    // Example: find mosques within 5 km of the user's location.
    mosqueSchema.index({
      location: '2dsphere'
    });
    return mosqueSchema;
  }

  createModel() {
    return this.mongoose.model(this.modelName, this.schema);
  }
}

const modelDefinition = new MosqueModelDefinition();
const model = modelDefinition.createModel();
model.ModelDefinition = MosqueModelDefinition;
model.modelDefinition = modelDefinition;
module.exports = model;
