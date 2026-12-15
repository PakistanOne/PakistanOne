const mongoose = require('mongoose');

class VerificationNetworkModel {
  member = new mongoose.Schema({
    accountId: { type: String, required: true },
    name: { type: String, required: true },
  }, { _id: false });
  schema = new mongoose.Schema({
    _id: String,
    members: [this.member],
  }, { timestamps: true });

  configureIndexes() {
    this.schema.index({ 'members.accountId': 1 });
  }

  register() {
    this.configureIndexes();
    return mongoose.model('VerificationNetwork', this.schema);
  }
}

const instance = new VerificationNetworkModel();

module.exports = instance.register();
