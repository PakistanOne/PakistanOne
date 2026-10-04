const mongoose = require('mongoose');

const crawlerRunSchema = new mongoose.Schema({
  sourceKey: { type: String, required: true, index: true },
  sourceName: { type: String, required: true },
  status: { type: String, enum: ['running', 'success', 'partial', 'failed'], required: true },
  startedAt: { type: Date, required: true },
  completedAt: Date,
  pagesVisited: { type: Number, default: 0 },
  pagesFailed: { type: Number, default: 0 },
  serviceUpdates: { type: Number, default: 0 },
  officeUpdates: { type: Number, default: 0 },
  failures: [{ url: String, message: String }],
}, { timestamps: true });

module.exports = mongoose.model('CrawlerRun', crawlerRunSchema);
