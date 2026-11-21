const mongoose = require('mongoose');

const schema = new mongoose.Schema({
  _id: String,
  pushEnabled: { type: Boolean, default: false },
  locationEnabled: { type: Boolean, default: true },
  historyHiddenBefore: Date,
  places: [{
    label: String,
    latitude: Number,
    longitude: Number,
  }],
});

module.exports = mongoose.model('AlertPreferences', schema);
