const { ServiceError } = require('../../../../shared/authSession');

class AnnouncementRules {
  categories = [
    'accident', 'road-closure', 'weather', 'safety', 'missing-child',
    'missing-person', 'lost-item', 'found-item', 'fire', 'medical', 'harassment',
    'theft', 'suspicious-activity', 'community', 'other',
  ];
  responseCategories = ['missing-child', 'missing-person', 'lost-item', 'found-item'];
  statuses = ['pending', 'published', 'resolved', 'rejected', 'archived'];

  invalid(message) {
    return new ServiceError(400, 'INVALID_ANNOUNCEMENT', message);
  }

  normalizeAnnouncement(input) {
    const { kind, category, title, description, audience, anonymous = false, location } = input || {};
    if (!['information', 'response', 'incident'].includes(kind) || !this.categories.includes(category)) {
      throw this.invalid('Choose a supported announcement type and category.');
    }
    if (this.responseCategories.includes(category) !== (kind === 'response')) {
      throw this.invalid('Missing-person and lost/found categories use the response request type.');
    }
    if (typeof title !== 'string' || !title.trim() || title.trim().length > 120 ||
        typeof description !== 'string' || !description.trim() || description.trim().length > 500) {
      throw this.invalid('Enter a title up to 120 characters and description up to 500 characters.');
    }
    if (typeof anonymous !== 'boolean' || !['nearby', 'everyone'].includes(audience)) {
      throw this.invalid('Choose a valid audience and anonymous display setting.');
    }
    if ((audience === 'nearby' || kind === 'incident' || location != null) && (
      !Number.isFinite(location?.latitude) || Math.abs(location.latitude) > 90 ||
      !Number.isFinite(location.longitude) || Math.abs(location.longitude) > 180 ||
      (location.label !== undefined && (typeof location.label !== 'string' || location.label.trim().length > 160))
    )) {
      throw this.invalid('Provide valid coordinates and an optional location label.');
    }
    if (audience === 'nearby' && (
      !Number.isFinite(location.radiusKm) || location.radiusKm < 1 || location.radiusKm > 100
    )) {
      throw this.invalid('Choose a nearby radius from 1 to 100 km.');
    }
    return {
      kind, category, title: title.trim(), description: description.trim(), audience, anonymous,
      ...(location && { location: {
        type: 'Point', coordinates: [location.longitude, location.latitude],
        label: location.label?.trim(),
      } }),
      ...(audience === 'nearby' && { radiusKm: location.radiusKm }),
    };
  }
}

const instance = new AnnouncementRules();

module.exports = {
  categories: instance.categories,
  statuses: instance.statuses,
  invalid: instance.invalid.bind(instance),
  normalizeAnnouncement: instance.normalizeAnnouncement.bind(instance),
};
