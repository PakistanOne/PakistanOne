const crawlerRepository = require('../repositories/crawlerRepository');

class ServiceSnapshotResolver {
  constructor(repository = crawlerRepository, clock = () => new Date()) {
    this.crawlerRepository = repository;
    this.clock = clock;
  }

  plain(value) { return value?.toObject ? value.toObject() : { ...value }; }

  async resolveServices(services) {
    const baselines = services.map(value => this.plain(value));
    const snapshots = await this.crawlerRepository.findByServiceIds(baselines.map(item => item.serviceId));
    const grouped = new Map();
    for (const snapshot of snapshots) {
      if (!grouped.has(snapshot.serviceId)) grouped.set(snapshot.serviceId, []);
      grouped.get(snapshot.serviceId).push(snapshot);
    }
    const now = this.clock();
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
  }
}

const serviceSnapshotResolver = new ServiceSnapshotResolver();
module.exports = {
  ServiceSnapshotResolver,
  serviceSnapshotResolver,
  resolveServices: serviceSnapshotResolver.resolveServices.bind(serviceSnapshotResolver),
};
