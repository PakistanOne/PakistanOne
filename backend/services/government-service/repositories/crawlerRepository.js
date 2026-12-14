const GovernmentServiceSnapshot = require('../models/GovernmentServiceSnapshot');
const CrawlerRun = require('../models/CrawlerRun');

class CrawlerRepository {
  constructor(snapshotModel = GovernmentServiceSnapshot, runModel = CrawlerRun) {
    this.snapshotModel = snapshotModel;
    this.runModel = runModel;
  }

  upsertServicePatch({ serviceId, sourceKey, sourceName, priority, patch, sourceUrl,
    crawledAt, expiresAt }) {
    const set = { sourceName, priority, lastSuccessAt: crawledAt };
    for (const [field, value] of Object.entries(patch)) {
      set[`payload.${field}`] = value;
      set[`fieldMeta.${field}`] = { sourceUrl, lastSuccessAt: crawledAt, expiresAt };
    }
    return this.snapshotModel.findOneAndUpdate(
      { serviceId, sourceKey },
      { $set: set, $setOnInsert: { serviceId, sourceKey } },
      { upsert: true, returnDocument: 'after', runValidators: true },
    );
  }

  findByServiceIds(serviceIds) {
    return serviceIds.length
      ? this.snapshotModel.find({ serviceId: { $in: serviceIds } }).lean()
      : [];
  }

  startRun(data) {
    return this.runModel.create({ ...data, status: 'running', startedAt: new Date() });
  }

  finishRun(id, update) {
    return this.runModel.findByIdAndUpdate(id, {
      $set: { ...update, completedAt: new Date() },
    }, { returnDocument: 'after' });
  }
}

const repository = new CrawlerRepository();
module.exports = {
  CrawlerRepository,
  repository,
  upsertServicePatch: repository.upsertServicePatch.bind(repository),
  findByServiceIds: repository.findByServiceIds.bind(repository),
  startRun: repository.startRun.bind(repository),
  finishRun: repository.finishRun.bind(repository),
};
