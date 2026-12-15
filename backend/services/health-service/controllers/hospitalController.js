const hospitalService = require('../services/hospitalService');

class HospitalController {
  hospitalService = hospitalService;

  async getHospitals(req, res) {
    try {
      const hospitals = await this.hospitalService.listHospitals();

      return res.status(200).json({
        success: true,
        count: hospitals.length,
        data: hospitals,
      });
    } catch (error) {
      console.error('Hospital list request failed:', error.name);

      return res.status(500).json({
        success: false,
        message: 'Unable to load hospitals. Please try again later.',
      });
    }
  }
}

const instance = new HospitalController();

module.exports = {
  getHospitals: instance.getHospitals.bind(instance),
};
