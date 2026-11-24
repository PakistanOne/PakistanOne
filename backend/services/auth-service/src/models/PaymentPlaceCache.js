const mongoose = require('mongoose');

const schema = new mongoose.Schema({
  area: { type: String, required: true, unique: true },
  places: { type: [mongoose.Schema.Types.Mixed], default: [] },
  fetchedAt: { type: Date, required: true },
});
schema.index({ fetchedAt: 1 }, { expireAfterSeconds: 86400 });
module.exports = mongoose.model('PaymentPlaceCache', schema);

