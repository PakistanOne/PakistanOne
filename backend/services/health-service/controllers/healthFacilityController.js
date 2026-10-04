const {
  getFacilitiesByCategory,
  getFacilityById,
} = require('../services/healthFacilityService');

function handleError(res, error) {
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

async function getFacilities(req, res) {
  try {
    const facilities = await getFacilitiesByCategory(
      req.query.category
    );

    return res.status(200).json({
      success: true,
      count: facilities.length,
      data: facilities,
    });
  } catch (error) {
    return handleError(res, error);
  }
}

async function getFacilityDetails(req, res) {
  try {
    const facility = await getFacilityById(req.params.facilityId);

    return res.status(200).json({
      success: true,
      data: facility,
    });
  } catch (error) {
    return handleError(res, error);
  }
}

module.exports = {
  getFacilities,
  getFacilityDetails,
};