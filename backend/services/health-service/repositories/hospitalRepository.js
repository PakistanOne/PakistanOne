const Hospital = require('../models/Hospital');

async function upsertHospital(data) {
  return Hospital.findOneAndUpdate(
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

async function findAllHospitals() {
  return Hospital.find()
    .select('-__v')
    .sort({ name: 1 })
    .lean();
}

module.exports = {
  upsertHospital,
  findAllHospitals,
};