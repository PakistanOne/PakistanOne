const mongoose = require('mongoose');

class AlertPreferencesModel {
  schema = new mongoose.Schema({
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

  register() {
    return mongoose.model('AlertPreferences', this.schema);
  }
}

const instance = new AlertPreferencesModel();

module.exports = instance.register();
