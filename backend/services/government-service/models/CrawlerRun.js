const mongoose = require('mongoose');

class CrawlerRunModelDefinition {
  constructor(mongooseLibrary = mongoose) {
    this.mongoose = mongooseLibrary;
    this.modelName = 'CrawlerRun';
    this.schema = this.createSchema();
  }

  createSchema() {
    return new this.mongoose.Schema({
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
  }

  createModel() { return this.mongoose.model(this.modelName, this.schema); }
}

const crawlerRunDefinition = new CrawlerRunModelDefinition();
const CrawlerRun = crawlerRunDefinition.createModel();
CrawlerRun.ModelDefinition = CrawlerRunModelDefinition;
CrawlerRun.modelDefinition = crawlerRunDefinition;
module.exports = CrawlerRun;
