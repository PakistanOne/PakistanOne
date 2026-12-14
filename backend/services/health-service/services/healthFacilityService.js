const { addFacilityDirectoryData } = require('../data/hospitalDirectoryData');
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

  const facilities = await findFacilitiesByCategory(category);
  return facilities.map(addFacilityDirectoryData);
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

  return addFacilityDirectoryData(facility);
}

module.exports = {
  getFacilitiesByCategory,
  getFacilityById,
};
