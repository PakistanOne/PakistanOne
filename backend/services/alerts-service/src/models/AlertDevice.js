const mongoose = require('mongoose');

const schema = new mongoose.Schema({
  _id: String,
  ownerId: { type: String, required: true, index: true },
  nearbyLocation: {
    type: { type: String, enum: ['Point'] },
    coordinates: { type: [Number], default: undefined },
  },
  nearbyExpiresAt: { type: Date, index: true },
}, { timestamps: true });

schema.index({ nearbyLocation: '2dsphere' });
module.exports = mongoose.model('AlertDevice', schema);
