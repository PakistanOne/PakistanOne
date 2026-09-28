const mongoose = require('mongoose');

const governmentServiceSchema = new mongoose.Schema(
  {
    serviceId: { type: String, required: true, unique: true },
    title: String,
    department: String,
    category: String,
    serviceType: { type: String, enum: ['transactional', 'informational'] },
    shortDescription: String,
    description: String,
    eligibility: [String],
    requiredDocuments: [String],
    fees: [{ tier: String, amount: Number, currency: String }],
    processingTime: { min: Number, max: Number, unit: String },
    workflow: [String],
    officialLink: String,
    tags: [String],
    dataSource: { type: String, enum: ['seed', 'crawler'], default: 'seed' },
  },
  { timestamps: true }
);

module.exports = mongoose.model('GovernmentService', governmentServiceSchema);
