const mongoose = require('mongoose');

const contact = new mongoose.Schema({
  name: { type: String, required: true },
  phone: { type: String, required: true },
  accountId: String,
  acceptedAt: Date,
});

const schema = new mongoose.Schema({
  ownerId: { type: String, required: true, unique: true },
  revision: { type: Number, default: 1 },
  contacts: [contact],
}, { timestamps: true });

schema.index({ 'contacts.accountId': 1 });
module.exports = mongoose.model('SafetyNetwork', schema);
