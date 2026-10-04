const crawlerRepository = require('../repositories/crawlerRepository');

const plain = value => value?.toObject ? value.toObject() : { ...value };

const resolveServices = async services => {
  const baselines = services.map(plain);
  const snapshots = await crawlerRepository.findByServiceIds(baselines.map(item => item.serviceId));
  const grouped = new Map();
  for (const snapshot of snapshots) {
    if (!grouped.has(snapshot.serviceId)) grouped.set(snapshot.serviceId, []);
    grouped.get(snapshot.serviceId).push(snapshot);
  }
  const now = new Date();
  return baselines.map(baseline => {
    const result = { ...baseline, dataSource: 'seed' };
    const sources = [];
    const candidates = (grouped.get(baseline.serviceId) || []).sort((a, b) => a.priority - b.priority);
    for (const snapshot of candidates) {
      const usedFields = [];
      for (const [field, value] of Object.entries(snapshot.payload || {})) {
        const expiresAt = snapshot.fieldMeta?.[field]?.expiresAt;
        if (!expiresAt || new Date(expiresAt) <= now) continue;
        result[field] = value;
        usedFields.push(field);
      }
      if (usedFields.length) {
        result.dataSource = 'crawler';
        sources.push({
          sourceKey: snapshot.sourceKey,
          sourceName: snapshot.sourceName,
          fields: usedFields,
          lastCheckedAt: snapshot.lastSuccessAt,
        });
      }
    }
    result.sourceMetadata = sources;
    return result;
  });
};

module.exports = { resolveServices };
