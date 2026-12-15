const mongoose = require('mongoose');

class SafetyNetworkModel {
  contact = new mongoose.Schema({
    name: { type: String, required: true },
    phone: { type: String, required: true },
    accountId: String,
    acceptedAt: Date,
  });
  schema = new mongoose.Schema({
    ownerId: { type: String, required: true, unique: true },
    revision: { type: Number, default: 1 },
    contacts: [this.contact],
  }, { timestamps: true });

  configureIndexes() {
    this.schema.index({ 'contacts.accountId': 1 });
  }

  register() {
    this.configureIndexes();
    return mongoose.model('SafetyNetwork', this.schema);
  }
}

const instance = new SafetyNetworkModel();

module.exports = instance.register();
