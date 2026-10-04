const mongoose = require('mongoose');

const governmentServiceSnapshotSchema = new mongoose.Schema({
  serviceId: { type: String, required: true, index: true },
  sourceKey: { type: String, required: true },
  sourceName: { type: String, required: true },
  priority: { type: Number, default: 100 },
  payload: { type: mongoose.Schema.Types.Mixed, default: {} },
  fieldMeta: { type: mongoose.Schema.Types.Mixed, default: {} },
  lastSuccessAt: { type: Date, required: true },
}, { timestamps: true });

governmentServiceSnapshotSchema.index({ serviceId: 1, sourceKey: 1 }, { unique: true });

module.exports = mongoose.model('GovernmentServiceSnapshot', governmentServiceSnapshotSchema);
