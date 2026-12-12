const mongoose = require('mongoose');

const member = new mongoose.Schema({
  accountId: { type: String, required: true },
  name: { type: String, required: true },
}, { _id: false });

const schema = new mongoose.Schema({
  _id: String,
  members: [member],
}, { timestamps: true });

schema.index({ 'members.accountId': 1 });
module.exports = mongoose.model('VerificationNetwork', schema);
