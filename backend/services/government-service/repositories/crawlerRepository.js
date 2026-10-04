const GovernmentServiceSnapshot = require('../models/GovernmentServiceSnapshot');
const CrawlerRun = require('../models/CrawlerRun');

const upsertServicePatch = ({ serviceId, sourceKey, sourceName, priority, patch, sourceUrl,
  crawledAt, expiresAt }) => {
  const set = {
    sourceName, priority, lastSuccessAt: crawledAt,
  };
  for (const [field, value] of Object.entries(patch)) {
    set[`payload.${field}`] = value;
    set[`fieldMeta.${field}`] = { sourceUrl, lastSuccessAt: crawledAt, expiresAt };
  }
  return GovernmentServiceSnapshot.findOneAndUpdate(
    { serviceId, sourceKey },
    { $set: set, $setOnInsert: { serviceId, sourceKey } },
    { upsert: true, returnDocument: 'after', runValidators: true },
  );
};

const findByServiceIds = serviceIds => serviceIds.length
  ? GovernmentServiceSnapshot.find({ serviceId: { $in: serviceIds } }).lean()
  : [];

const startRun = data => CrawlerRun.create({ ...data, status: 'running', startedAt: new Date() });
const finishRun = (id, update) => CrawlerRun.findByIdAndUpdate(id, {
  $set: { ...update, completedAt: new Date() },
}, { returnDocument: 'after' });

module.exports = { upsertServicePatch, findByServiceIds, startRun, finishRun };
