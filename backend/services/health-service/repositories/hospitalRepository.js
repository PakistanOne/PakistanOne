const Hospital = require('../models/Hospital');

class HospitalRepository {
  Hospital = Hospital;

  async upsertHospital(data) {
    return this.Hospital.findOneAndUpdate(
      { hospitalId: data.hospitalId },
      { $set: data },
      {
        upsert: true,
        returnDocument: 'after',
        runValidators: true,
        setDefaultsOnInsert: true,
      }
    );
  }

  async findAllHospitals() {
    return this.Hospital.find()
      .select('-__v')
      .sort({ name: 1 })
      .lean();
  }
}

const instance = new HospitalRepository();

module.exports = {
  upsertHospital: instance.upsertHospital.bind(instance),
  findAllHospitals: instance.findAllHospitals.bind(instance),
};
