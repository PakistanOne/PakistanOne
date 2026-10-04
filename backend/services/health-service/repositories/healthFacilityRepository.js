const HealthFacility = require('../models/HealthFacility');

async function findFacilitiesByCategory(category) {
  return HealthFacility.find({ category })
    .select('-__v')
    .sort({ name: 1 })
    .lean();
}

async function findFacilityById(facilityId) {
  return HealthFacility.findOne({ facilityId })
    .select('-__v')
    .lean();
}
async function upsertHealthFacility(data) {
  // Save se pehle required fields aur schema validation check karein.
  const candidate = new HealthFacility(data);
  await candidate.validate();

  const allowedFields = [
    'category',
    'name',
    'city',
    'address',
    'website',
    'phones',
    'emails',
    'description',
    'departments',
    'services',
    'openingHours',
    'latitude',
    'longitude',
    'locationSourceUrl',
    'sourceUrls',
    'lastCrawledAt',
  ];

  const updates = {};

  for (const field of allowedFields) {
    if (data[field] !== undefined) {
      updates[field] = candidate[field];
    }
  }

  return HealthFacility.findOneAndUpdate(
    { facilityId: candidate.facilityId },
    { $set: updates },
    {
      upsert: true,
      returnDocument: 'after',
      runValidators: true,
      setDefaultsOnInsert: true,
    }
  );
}

module.exports = {
  findFacilitiesByCategory,
  findFacilityById,
  upsertHealthFacility,
};