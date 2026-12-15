const { addFacilityDirectoryData } = require('../data/hospitalDirectoryData');
const {
  findFacilitiesByCategory,
  findFacilityById,
} = require('../repositories/healthFacilityRepository');

class HealthFacilityService {
  addFacilityDirectoryData = addFacilityDirectoryData;
  findFacilitiesByCategory = findFacilitiesByCategory;
  findFacilityById = findFacilityById;
  validCategories = [
    'hospital',
    'clinic',
    'pharmacy',
    'laboratory',
    'emergency'
  ];

  async getFacilitiesByCategory(category) {
    if (!this.validCategories.includes(category)) {
      const error = new Error(
        'Invalid category. Use hospital, clinic, or pharmacy.'
      );
      error.statusCode = 400;
      throw error;
    }

    const facilities = await this.findFacilitiesByCategory(category);
    return facilities.map(this.addFacilityDirectoryData);
  }

  async getFacilityById(facilityId) {
    if (typeof facilityId !== 'string' || !facilityId.trim()) {
      const error = new Error('Facility ID is required.');
      error.statusCode = 400;
      throw error;
    }

    const facility = await this.findFacilityById(facilityId.trim());

    if (!facility) {
      const error = new Error('Health facility not found.');
      error.statusCode = 404;
      throw error;
    }

    return this.addFacilityDirectoryData(facility);
  }
}

const instance = new HealthFacilityService();

module.exports = {
  getFacilitiesByCategory: instance.getFacilitiesByCategory.bind(instance),
  getFacilityById: instance.getFacilityById.bind(instance),
};
