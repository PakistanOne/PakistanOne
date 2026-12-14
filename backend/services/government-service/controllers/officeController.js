const officeService = require('../services/officeService');

class OfficeController {
  constructor(service = officeService) { this.officeService = service; }

  async getNearbyOffices(req, res) {
    try {
      const { lat, lng, serviceId } = req.query;
      const offices = await this.officeService.getNearbyOffices(lat, lng, serviceId);
      return res.json({ success: true, data: offices });
    } catch (error) {
      const invalid = error instanceof this.officeService.OfficeQueryError;
      return res.status(invalid ? 400 : 500).json({
        success: false, message: invalid ? error.message : 'Unable to load government offices.',
      });
    }
  }
}

const officeController = new OfficeController();
module.exports = {
  OfficeController,
  officeController,
  getNearbyOffices: officeController.getNearbyOffices.bind(officeController),
};
