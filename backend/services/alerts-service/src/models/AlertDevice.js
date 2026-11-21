const mongoose = require('mongoose');

module.exports = mongoose.model('AlertDevice', new mongoose.Schema({
  _id: String,
  ownerId: { type: String, required: true, index: true },
}, { timestamps: true }));
