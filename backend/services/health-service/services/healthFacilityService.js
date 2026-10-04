const {
  findFacilitiesByCategory,
  findFacilityById,
} = require('../repositories/healthFacilityRepository');

const validCategories = [
  'hospital',
  'clinic',
  'pharmacy',
  'laboratory',
  'emergency'
];

async function getFacilitiesByCategory(category) {
  if (!validCategories.includes(category)) {
    const error = new Error(
      'Invalid category. Use hospital, clinic, or pharmacy.'
    );
    error.statusCode = 400;
    throw error;
  }

  return findFacilitiesByCategory(category);
}

async function getFacilityById(facilityId) {
  if (typeof facilityId !== 'string' || !facilityId.trim()) {
    const error = new Error('Facility ID is required.');
    error.statusCode = 400;
    throw error;
  }

  const facility = await findFacilityById(facilityId.trim());

  if (!facility) {
    const error = new Error('Health facility not found.');
    error.statusCode = 404;
    throw error;
  }

  return facility;
}

module.exports = {
  getFacilitiesByCategory,
  getFacilityById,
};