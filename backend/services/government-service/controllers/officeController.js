const officeService = require('../services/officeService');

const getNearbyOffices = async (req, res) => {
  try {
    const { lat, lng, serviceId } = req.query;
    const offices = await officeService.getNearbyOffices(lat, lng, serviceId);
    return res.json({ success: true, data: offices });
  } catch (error) {
    const invalid = error instanceof officeService.OfficeQueryError;
    return res.status(invalid ? 400 : 500).json({
      success: false, message: invalid ? error.message : 'Unable to load government offices.',
    });
  }
};

module.exports = { getNearbyOffices };
