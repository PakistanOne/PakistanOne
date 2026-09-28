const mongoose = require('mongoose');

const governmentOfficeSchema = new mongoose.Schema(
  {
    name: String,
    department: String,
    address: String,
    city: String,
    district: String,
    province: String,
    location: { lat: Number, lng: Number },
    phone: String,
    email: String,
    openingHours: [{ day: String, open: String, close: String }],
    servicesSupported: [String],
    estimatedWaitTime: Number,
    accessibilityFeatures: [String],
    insiderTip: String,
    dataSource: { type: String, enum: ['seed', 'crawler'], default: 'seed' },
  },
  { timestamps: true }
);

module.exports = mongoose.model('GovernmentOffice', governmentOfficeSchema);
