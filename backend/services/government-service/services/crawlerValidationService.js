const GovernmentService = require('../models/GovernmentService');

const allowedFields = new Set([
  'title', 'department', 'category', 'serviceType', 'shortDescription', 'description',
  'eligibility', 'requiredDocuments', 'fees', 'processingTime', 'workflow', 'officialLink', 'tags',
]);
const textFields = new Set(['title', 'department', 'category', 'serviceType', 'shortDescription', 'description', 'officialLink']);
const listFields = new Set(['eligibility', 'requiredDocuments', 'workflow', 'tags']);

const hasMarkup = value => /<[^>]+>/.test(value);
const validateText = (field, value) => {
  if (typeof value !== 'string' || !value.trim() || value.length > 10000 || hasMarkup(value)) {
    throw new Error(`Crawler produced an invalid ${field}.`);
  }
  if (field === 'officialLink' && new URL(value).protocol !== 'https:') {
    throw new Error('Crawler officialLink must use HTTPS.');
  }
};

const validatePatch = async record => {
  if (!record || typeof record !== 'object' || Array.isArray(record) || !record.serviceId) {
    throw new Error('Crawler service patch requires serviceId.');
  }
  const patch = {};
  for (const [field, value] of Object.entries(record)) {
    if (field === 'serviceId') continue;
    if (!allowedFields.has(field)) throw new Error(`Crawler field is not allowed: ${field}.`);
    if (textFields.has(field)) validateText(field, value);
    if (listFields.has(field)) {
      if (!Array.isArray(value) || !value.length || value.some(item => typeof item !== 'string' || !item.trim() || hasMarkup(item))) {
        throw new Error(`Crawler produced an invalid ${field} list.`);
      }
    }
    if (field === 'fees' && (!Array.isArray(value) || !value.length || value.some(fee =>
      !fee || typeof fee.tier !== 'string' || !fee.tier.trim() || !Number.isFinite(fee.amount) ||
      fee.amount < 0 || typeof fee.currency !== 'string' || !fee.currency.trim()))) {
      throw new Error('Crawler produced invalid fees.');
    }
    if (field === 'processingTime' && (!value || !Number.isFinite(value.min) || !Number.isFinite(value.max) ||
      value.min < 0 || value.max < value.min || typeof value.unit !== 'string' || !value.unit.trim())) {
      throw new Error('Crawler produced invalid processing time.');
    }
    patch[field] = value;
  }
  if (!Object.keys(patch).length) throw new Error('Crawler service patch contained no usable fields.');
  if (Object.keys(patch).every(field => field === 'officialLink')) {
    throw new Error('Official page exposed no validated service fields; seeded fallback remains active.');
  }
  await new GovernmentService({ serviceId: record.serviceId, ...patch }).validate();
  return patch;
};

module.exports = { validatePatch, allowedFields };
