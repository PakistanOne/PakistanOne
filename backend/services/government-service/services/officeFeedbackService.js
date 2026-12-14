const offices = require('../repositories/officeRepository');
const services = require('../repositories/serviceRepository');
const feedback = require('../repositories/officeFeedbackRepository');
class FeedbackError extends Error {
  constructor(message, status = 400) { super(message); this.status = status; }
}
const correctionLimits = {
  name: 160, address: 500, phone: 24, website: 500, servicesOffered: 1000,
  locationDetails: 1000, accessibility: 1000, other: 1000,
};

class OfficeFeedbackService {
  constructor(officeRepository = offices, serviceRepository = services, feedbackRepository = feedback) {
    this.officeRepository = officeRepository;
    this.serviceRepository = serviceRepository;
    this.feedbackRepository = feedbackRepository;
    this.correctionLimits = correctionLimits;
  }

  async check(officeId, serviceId) {
    if (!/^[a-f0-9]{24}$/i.test(officeId || '') || typeof serviceId !== 'string' || !serviceId.trim()) {
      throw new FeedbackError('A valid office and service are required.');
    }
    const [office, service] = await Promise.all([
      this.officeRepository.findById(officeId), this.serviceRepository.findByServiceId(serviceId),
    ]);
    if (!office || !service) throw new FeedbackError('Office or service not found.', 404);
    if (!office.servicesSupported.includes(serviceId)) throw new FeedbackError('This service is not listed for this office.');
  }

  async summary(officeId, serviceId) {
    await this.check(officeId, serviceId);
    const [row] = await this.feedbackRepository.counts(officeId, serviceId);
    const result = row || { reports: 0, available: 0, unavailable: 0, unsure: 0, locationCorrect: 0, locationIncorrect: 0 };
    const answers = result.available + result.unavailable;
    return { ...result, availabilityPercent: answers ? Math.round(100 * result.available / answers) : null,
      needsReview: result.unavailable > 0 || result.locationIncorrect > 0 };
  }

  async submit(userId, officeId, data) {
    const { serviceId, visited, serviceAvailable, locationCorrect, correctionType = '', comment = '', corrections = {} } = data || {};
    if (typeof visited !== 'boolean' || !['yes', 'no', 'unsure'].includes(serviceAvailable) ||
        !['yes', 'no', 'unsure'].includes(locationCorrect) ||
        !['', 'address', 'hours', 'contact', 'service', 'other'].includes(correctionType) ||
        typeof comment !== 'string' || comment.length > 1000) throw new FeedbackError('Invalid feedback fields.');
    if (!visited && (serviceAvailable !== 'unsure' || locationCorrect !== 'unsure')) {
      throw new FeedbackError('Visit answers require a visit; you can still suggest a correction.');
    }
    const cleanCorrections = this.validateCorrections(corrections);
    if (!visited && !Object.keys(cleanCorrections).length && (!correctionType || !comment.trim())) {
      throw new FeedbackError('Fill at least one correction field or mark that you visited.');
    }
    await this.check(officeId, serviceId);
    await this.feedbackRepository.save({ userId, officeId, serviceId }, { visited, serviceAvailable, locationCorrect,
      correctionType, comment: comment.trim(), corrections: Object.keys(cleanCorrections).length ? cleanCorrections : undefined,
      reviewStatus: 'pending' });
    return this.summary(officeId, serviceId);
  }

  validateCorrections(value) {
    if (value == null) return {};
    if (typeof value !== 'object' || Array.isArray(value)) throw new FeedbackError('Invalid correction fields.');
    const clean = {};
    for (const [field, limit] of Object.entries(this.correctionLimits)) {
      if (value[field] == null || value[field] === '') continue;
      if (typeof value[field] !== 'string' || value[field].trim().length > limit) {
        throw new FeedbackError(`Invalid ${field} correction.`);
      }
      clean[field] = value[field].trim();
    }
    if (clean.phone) {
      const digits = clean.phone.replace(/\D/g, '');
      if (!/^[+()\-\s\d]+$/.test(clean.phone) || digits.length < 7 || digits.length > 15) {
        throw new FeedbackError('Enter a valid phone number.');
      }
    }
    if (clean.website) {
      let parsed;
      try { parsed = new URL(clean.website); } catch (_) { throw new FeedbackError('Enter a valid website URL.'); }
      if (!['http:', 'https:'].includes(parsed.protocol)) throw new FeedbackError('Enter a valid website URL.');
    }
    if (value.openingHours != null) {
      if (!Array.isArray(value.openingHours) || value.openingHours.length > 7) {
        throw new FeedbackError('Invalid opening hours.');
      }
      const days = new Set();
      clean.openingHours = value.openingHours.map(row => {
        if (!row || typeof row !== 'object' || !['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'].includes(row.day) || days.has(row.day)) {
          throw new FeedbackError('Invalid opening hours.');
        }
        days.add(row.day);
        if (row.closed === true) return { day: row.day, closed: true, open: '', close: '' };
        if (!/^([01]\d|2[0-3]):[0-5]\d$/.test(row.open || '') || !/^([01]\d|2[0-3]):[0-5]\d$/.test(row.close || '') || row.close <= row.open) {
          throw new FeedbackError(`Invalid opening hours for ${row.day}.`);
        }
        return { day: row.day, closed: false, open: row.open, close: row.close };
      });
      if (!clean.openingHours.length) delete clean.openingHours;
    }
    return clean;
  }
}

const officeFeedbackService = new OfficeFeedbackService();
module.exports = {
  OfficeFeedbackService,
  FeedbackError,
  officeFeedbackService,
  submit: officeFeedbackService.submit.bind(officeFeedbackService),
  summary: officeFeedbackService.summary.bind(officeFeedbackService),
  validateCorrections: officeFeedbackService.validateCorrections.bind(officeFeedbackService),
};
