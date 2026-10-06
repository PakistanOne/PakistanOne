require('dotenv').config({ quiet: true });
const mongoose = require('mongoose');
const connectDB = require('../config/db');
const Facility = require('../models/HealthFacility');
const verified = require('../data/verifiedFacilityPatches.json');
const { missingFieldPatch } = require('../services/verifiedEnrichment');
async function run() {
  await connectDB();
  const apply = process.argv.includes('--apply');
  for (const record of verified) {
    // Match by stable ID, then exact name within the same category/city.
    const current = await Facility.findOne({category:record.category,city:record.city,$or:[{facilityId:record.facilityId},{name:record.name}]}).lean();
    if (!current) { console.log(record.name + ': not found; no duplicate inserted'); continue; }
    const patch = missingFieldPatch(current, record);
    console.log(record.name + ': ' + Object.keys(patch).join(', '));
    if (apply && Object.keys(patch).length) await Facility.updateOne({_id:current._id},{$set:patch},{runValidators:true});
  }
}
run().catch(e=>{console.error(e.name);process.exitCode=1}).finally(()=>mongoose.disconnect());
