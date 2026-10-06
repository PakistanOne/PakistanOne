const offices = require('../repositories/officeRepository');
const services = require('../repositories/serviceRepository');
const feedback = require('../repositories/officeFeedbackRepository');
class FeedbackError extends Error {
  constructor(message, status = 400) { super(message); this.status = status; }
}
async function check(officeId, serviceId) {
  if (!/^[a-f0-9]{24}$/i.test(officeId || '') || typeof serviceId !== 'string' || !serviceId.trim()) {
    throw new FeedbackError('A valid office and service are required.');
  }
  const [office, service] = await Promise.all([offices.findById(officeId), services.findByServiceId(serviceId)]);
  if (!office || !service) throw new FeedbackError('Office or service not found.', 404);
  if (!office.servicesSupported.includes(serviceId)) throw new FeedbackError('This service is not listed for this office.');
}
async function summary(officeId, serviceId) {
  await check(officeId, serviceId);
  const [row] = await feedback.counts(officeId, serviceId);
  const result = row || { reports: 0, available: 0, unavailable: 0, unsure: 0, locationCorrect: 0, locationIncorrect: 0 };
  const answers = result.available + result.unavailable;
  return { ...result, availabilityPercent: answers ? Math.round(100 * result.available / answers) : null,
    needsReview: result.unavailable > 0 || result.locationIncorrect > 0 };
}
async function submit(userId, officeId, data) {
  const { serviceId, visited, serviceAvailable, locationCorrect, correctionType = '', comment = '' } = data || {};
  if (typeof visited !== 'boolean' || !['yes', 'no', 'unsure'].includes(serviceAvailable) ||
      !['yes', 'no', 'unsure'].includes(locationCorrect) ||
      !['', 'address', 'hours', 'contact', 'service', 'other'].includes(correctionType) ||
      typeof comment !== 'string' || comment.length > 1000) throw new FeedbackError('Invalid feedback fields.');
  if (!visited && (serviceAvailable !== 'unsure' || locationCorrect !== 'unsure')) {
    throw new FeedbackError('Visit answers require a visit; you can still suggest a correction.');
  }
  if (!visited && (!correctionType || !comment.trim())) throw new FeedbackError('Describe your suggested correction.');
  await check(officeId, serviceId);
  await feedback.save({ userId, officeId, serviceId }, { visited, serviceAvailable, locationCorrect,
    correctionType, comment: comment.trim(), reviewStatus: 'pending' });
  return summary(officeId, serviceId);
}
module.exports = { submit, summary, FeedbackError };
