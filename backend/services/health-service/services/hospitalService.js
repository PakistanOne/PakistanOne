const hospitalRepository = require('../repositories/hospitalRepository');

class HospitalService {
  hospitalRepository = hospitalRepository;

  async listHospitals() {
    return this.hospitalRepository.findAllHospitals();
  }
}

const instance = new HospitalService();

module.exports = {
  listHospitals: instance.listHospitals.bind(instance),
};
