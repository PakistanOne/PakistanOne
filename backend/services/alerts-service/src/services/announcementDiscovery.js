const { Types } = require('mongoose');
const Announcement = require('../models/Announcement');
const { categories, invalid } = require('./announcementRules');
const { evidenceUrl } = require('./announcementMedia');
const { ServiceError } = require('../../../../shared/authSession');
const verification = require('./verificationNetwork');

class AnnouncementDiscovery {
  Announcement = Announcement;
  verification = verification;
  located = { 'location.coordinates.0': { $exists: true }, 'location.coordinates.1': { $exists: true } };
  published = { status: 'published', publishedAt: { $type: 'date' } };

  notFound() {
    return new ServiceError(404, 'ANNOUNCEMENT_NOT_FOUND', 'Announcement not found.');
  }

  number(value, min, max, label) {
    if (typeof value !== 'string' || !/^[+-]?(?:\d+(?:\.\d*)?|\.\d+)(?:e[+-]?\d+)?$/i.test(value)) {
      throw invalid(`Invalid ${label}.`);
    }
    const result = Number(value);
    if (!Number.isFinite(result) || result < min || result > max) throw invalid(`Invalid ${label}.`);
    return result;
  }

  point(query, latKey, lngKey) {
    if (query[latKey] === undefined && query[lngKey] === undefined) return null;
    return {
      lat: this.number(query[latKey], -90, 90, latKey),
      lng: this.number(query[lngKey], -180, 180, lngKey),
    };
  }

  objectId(value) {
    if (typeof value !== 'string' || !/^[a-f0-9]{24}$/i.test(value)) throw invalid('Invalid announcement ID or cursor.');
    return new Types.ObjectId(value);
  }

  viewport(value) {
    if (typeof value !== 'string' || value.split(',').length !== 4) throw invalid('Use bounds=south,west,north,east.');
    const [south, west, north, east] = value.split(',').map((part, i) =>
      this.number(part, i % 2 ? -180 : -90, i % 2 ? 180 : 90, 'viewport coordinate'));
    const width = west <= east ? east - west : 360 - west + east;
    if (south >= north || width <= 0) throw invalid('Viewport must have positive width and height.');
    const longitude = 'location.coordinates.0';
    return {
      'location.coordinates.1': { $gte: south, $lte: north },
      ...(west <= east
        ? { [longitude]: { $gte: west, $lte: east } }
        : { $or: [{ [longitude]: { $gte: west } }, { [longitude]: { $lte: east } }] }),
    };
  }

  distance(origin) {
    const radians = degrees => degrees * Math.PI / 180;
    const lat = { $degreesToRadians: { $arrayElemAt: ['$location.coordinates', 1] } };
    const lng = { $degreesToRadians: { $arrayElemAt: ['$location.coordinates', 0] } };
    const cosine = { $add: [
      { $multiply: [Math.sin(radians(origin.lat)), { $sin: lat }] },
      { $multiply: [Math.cos(radians(origin.lat)), { $cos: lat }, { $cos: { $subtract: [lng, radians(origin.lng)] } }] },
    ] };
    return { $cond: [
      { $isArray: '$location.coordinates' },
      { $multiply: [6371.0088, { $acos: { $max: [-1, { $min: [1, cosine] }] } }] },
      null,
    ] };
  }

  visibility(viewer, own) {
    const everyone = { audience: 'everyone' };
    const publicOrOwn = own ? { $or: [everyone, own] } : everyone;
    if (!viewer) return [{ $match: { ...this.published, ...publicOrOwn } }];
    return [
      { $match: { ...this.published, $or: [everyone, { audience: 'nearby', ...this.located }, ...(own ? [own] : [])] } },
      { $set: { viewerDistanceKm: this.distance(viewer) } },
      { $match: { $or: [
        everyone,
        {
          audience: 'nearby', radiusKm: { $gte: 1, $lte: 100 },
          viewerDistanceKm: { $type: 'number' },
          $expr: { $lte: ['$viewerDistanceKm', '$radiusKm'] },
        },
        ...(own ? [own] : []),
      ] } },
    ];
  }

  representation(record) {
    const { _id, title, description, kind, category, audience, status, anonymous, location, createdAt, publishedAt } = record;
    const id = String(_id);
    const distanceKm = record.areaDistanceKm ?? record.viewerDistanceKm ?? null;
    return {
      id, title, description, kind, category, audience, status, anonymous, createdAt, publishedAt,
      location: location?.coordinates ? {
        longitude: location.coordinates[0], latitude: location.coordinates[1], label: location.label,
      } : null,
      distanceKm: distanceKm === null ? null : Math.round(distanceKm * 100) / 100,
      canShare: status === 'published' && audience === 'everyone' && Boolean(publishedAt),
      media: (record.attachments || []).map((attachment, index) => ({
        type: attachment.resourceType, path: `/api/alerts/announcements/${id}/media/${index}`,
      })),
    };
  }

  async discover(query, view, ownerId) {
    const viewer = this.point(query, 'viewerLat', 'viewerLng');
    const center = this.point(query, 'centerLat', 'centerLng') || viewer;
    const limit = query.limit === undefined ? 20 : this.number(query.limit, 1, 50, 'limit');
    if (!Number.isInteger(limit)) throw invalid('Limit must be a whole number.');
    const bounds = query.bounds === undefined ? null : this.viewport(query.bounds);
    const own = ownerId ? { ownerId } : null;
    const ownOutsideArea = view === 'map' ? null : own;
    const radius = query.radiusKm === undefined ? null : this.number(query.radiusKm, 1, 100, 'radius');
    if (radius !== null && !center) throw invalid('Radius requires a search center.');
    const filters = [];
    if (bounds) filters.push(ownOutsideArea ? { $or: [bounds, ownOutsideArea] } : bounds);
    if (query.cursor !== undefined) filters.push({ _id: { $lt: this.objectId(query.cursor) } });
    if (query.category !== undefined) {
      if (typeof query.category !== 'string') throw invalid('Invalid category.');
      const selected = query.category.split(',');
      if (selected.some(category => !categories.includes(category))) throw invalid('Unknown category.');
      filters.push({ category: { $in: selected } });
    }
    if (query.q !== undefined) {
      if (typeof query.q !== 'string' || query.q.trim().length > 100) throw invalid('Invalid search text.');
      if (query.q.trim()) {
        const literal = new RegExp(query.q.trim().replace(/[.*+?^${}()|[\]\\]/g, '\\$&'), 'i');
        filters.push({ $or: ['title', 'description', 'location.label'].map(key => ({ [key]: literal })) });
      }
    }
    if (view === 'map' || (view === 'nearby' && (center || bounds))) {
      filters.push(ownOutsideArea ? { $or: [this.located, ownOutsideArea] } : this.located);
    }
    const stages = this.visibility(viewer, own);
    if (filters.length) stages.unshift({ $match: { $and: filters } });
    if (center) stages.push({ $set: { areaDistanceKm: this.distance(center) } });
    const effectiveRadius = radius ?? (center && !bounds && (view !== 'feed' || query.centerLat !== undefined) ? 10 : null);
    if (effectiveRadius !== null) {
      const withinArea = { areaDistanceKm: { $type: 'number', $lte: effectiveRadius } };
      stages.push({ $match: ownOutsideArea ? { $or: [withinArea, ownOutsideArea] } : withinArea });
    }
    stages.push({ $sort: { _id: -1 } }, { $limit: limit + 1 });
    const records = await this.Announcement.aggregate(stages);
    return {
      data: records.slice(0, limit).map(record => ({
        ...this.representation(record),
        ...(own && record.ownerId === ownerId && { isOwn: true }),
      })),
      nextCursor: records.length > limit ? String(records[limit - 1]._id) : null,
      area: center || bounds ? 'selected' : 'public-fallback',
    };
  }

  async visibleRecord(id, query, ownerId) {
    const viewer = this.point(query, 'viewerLat', 'viewerLng');
    const filters = ownerId ? [{ $match: { ownerId } }] : this.visibility(viewer);
    const [record] = await this.Announcement.aggregate([{ $match: { _id: this.objectId(id) } }, ...filters, { $limit: 1 }]);
    if (!record) throw this.notFound();
    return record;
  }

  async detail(id, query, ownerId, reviewerId, viewerAccountId) {
    const record = reviewerId
      ? await this.verification.reviewable(id, reviewerId)
      : await this.visibleRecord(id, query, ownerId);
    const canReview = Boolean(reviewerId) || (record.status === 'published' &&
      !ownerId && await this.verification.canReview(record.ownerId, viewerAccountId));
    return {
      ...this.representation(record),
      verification: this.verification.publicVotes(record.verificationVotes),
      ...(canReview && { canReview: true, myVote: this.verification.myVote(record, reviewerId || viewerAccountId) }),
      ...(ownerId && record.status === 'rejected' && { rejectionReason: record.rejectionReason }),
    };
  }

  async media(id, index, query, ownerId, reviewerId) {
    const record = reviewerId
      ? await this.verification.reviewable(id, reviewerId)
      : await this.visibleRecord(id, query, ownerId);
    const attachment = /^\d+$/.test(index) && record.attachments?.[Number(index)];
    if (!attachment) throw this.notFound();
    return { type: attachment.resourceType, url: evidenceUrl(attachment) };
  }

  async share(id) {
    const record = await this.visibleRecord(id, {});
    return { id: String(record._id), title: record.title, text: `${record.title}\n${record.description}` };
  }
}

const instance = new AnnouncementDiscovery();

module.exports = {
  discover: instance.discover.bind(instance),
  detail: instance.detail.bind(instance),
  media: instance.media.bind(instance),
  share: instance.share.bind(instance),
  visibleRecord: instance.visibleRecord.bind(instance),
};
