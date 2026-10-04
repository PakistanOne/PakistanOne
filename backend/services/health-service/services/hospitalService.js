const hospitalRepository = require('../repositories/hospitalRepository');

async function listHospitals() {
  return hospitalRepository.findAllHospitals();
}

module.exports = {
  listHospitals,
};