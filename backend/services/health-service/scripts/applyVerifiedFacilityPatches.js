require('dotenv').config({ quiet: true });
const mongoose = require('mongoose');
const connectDB = require('../config/db');
const Facility = require('../models/HealthFacility');
const verified = require('../data/verifiedFacilityPatches.json');
const { missingFieldPatch } = require('../services/verifiedEnrichment');

class ApplyVerifiedFacilityPatches {
  connectDB = connectDB;
  Facility = Facility;
  verified = verified;
  missingFieldPatch = missingFieldPatch;

  async run() {
    await this.connectDB();
    const apply = process.argv.includes('--apply');
    for (const record of this.verified) {
      // Match by stable ID, then exact name within the same category/city.
      const current = await this.Facility.findOne({category:record.category,city:record.city,$or:[{facilityId:record.facilityId},{name:record.name}]}).lean();
      if (!current) { console.log(record.name + ': not found; no duplicate inserted'); continue; }
      const patch = this.missingFieldPatch(current, record);
      console.log(record.name + ': ' + Object.keys(patch).join(', '));
      if (apply && Object.keys(patch).length) await this.Facility.updateOne({_id:current._id},{$set:patch},{runValidators:true});
    }
  }
}

const instance = new ApplyVerifiedFacilityPatches();

instance.run().catch(e=>{console.error(e.name);process.exitCode=1}).finally(()=>mongoose.disconnect());
