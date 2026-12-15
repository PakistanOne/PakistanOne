const mongoose = require('mongoose');

class AlertDeviceModel {
  schema = new mongoose.Schema({
    _id: String,
    ownerId: { type: String, required: true, index: true },
    nearbyLocation: {
      type: { type: String, enum: ['Point'] },
      coordinates: { type: [Number], default: undefined },
    },
    nearbyExpiresAt: { type: Date, index: true },
  }, { timestamps: true });

  configureIndexes() {
    this.schema.index({ nearbyLocation: '2dsphere' });
  }

  register() {
    this.configureIndexes();
    return mongoose.model('AlertDevice', this.schema);
  }
}

const instance = new AlertDeviceModel();

module.exports = instance.register();
