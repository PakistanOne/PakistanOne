const {
  getFacilitiesByCategory,
  getFacilityById,
} = require('../services/healthFacilityService');

class HealthFacilityController {
  getFacilitiesByCategory = getFacilitiesByCategory;
  getFacilityById = getFacilityById;

  handleError(res, error) {
    const statusCode = [400, 404].includes(error.statusCode)
      ? error.statusCode
      : 500;

    if (statusCode === 500) {
      console.error('Health facility request failed.');
    }

    return res.status(statusCode).json({
      success: false,
      message:
        statusCode === 500
          ? 'Unable to fetch health facility data.'
          : error.message,
    });
  }

  async getFacilities(req, res) {
    try {
      const facilities = await this.getFacilitiesByCategory(
        req.query.category
      );

      return res.status(200).json({
        success: true,
        count: facilities.length,
        data: facilities,
      });
    } catch (error) {
      return this.handleError(res, error);
    }
  }

  async getFacilityDetails(req, res) {
    try {
      const facility = await this.getFacilityById(req.params.facilityId);

      return res.status(200).json({
        success: true,
        data: facility,
      });
    } catch (error) {
      return this.handleError(res, error);
    }
  }
}

const instance = new HealthFacilityController();

module.exports = {
  getFacilities: instance.getFacilities.bind(instance),
  getFacilityDetails: instance.getFacilityDetails.bind(instance),
};
