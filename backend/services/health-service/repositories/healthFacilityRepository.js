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
    'imageUrl',
    'imageSourceUrl',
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

  const existing = await HealthFacility.findOne({facilityId: candidate.facilityId}).lean();
  const updates = {};
  const empty = value => value == null || (typeof value === 'string' && !value.trim()) || (Array.isArray(value) && value.length === 0);
  const pairedCoordinates = Number.isFinite(data.latitude) && Number.isFinite(data.longitude) && !empty(data.locationSourceUrl);


  for (const field of allowedFields) {
    if (data[field] === undefined) continue;
    // A failed crawl must not clear a previously verified value.
    if (existing && empty(data[field]) && !empty(existing[field])) continue;
    if (['latitude', 'longitude', 'locationSourceUrl'].includes(field) && !pairedCoordinates) continue;
    updates[field] = field === 'sourceUrls'
      ? [...new Set([...(existing?.sourceUrls || []), ...(data.sourceUrls || [])])]
      : candidate[field];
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