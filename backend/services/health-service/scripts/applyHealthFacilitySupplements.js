require('dotenv').config({quiet:true});
const mongoose=require('mongoose');
const connectDB=require('../config/db');
const Facility=require('../models/HealthFacility');
const records=require('../data/healthFacilitySupplements.json');
async function run(){
 await connectDB();const apply=process.argv.includes('--apply');
 for(const record of records){
  const existing=await Facility.findOne({facilityId:record.facilityId,category:record.category}).lean();
  if(!existing){console.log(record.name+': missing; run existing crawler first');continue;}
  const patch={};
  for(const field of ['imageUrl','imageSourceUrl'])if(record[field])patch[field]=record[field];
  for(const field of ['phones','emails'])if(!existing[field]?.length&&record[field]?.length)patch[field]=record[field];
  if(existing.latitude==null&&existing.longitude==null&&record.latitude!=null&&record.longitude!=null){patch.latitude=record.latitude;patch.longitude=record.longitude;patch.locationSourceUrl=record.locationSourceUrl;}
  console.log(record.name+': '+(Object.keys(patch).join(', ')||'no missing fields'));
  if(apply)await Facility.updateOne({_id:existing._id},{$set:patch,$addToSet:{sourceUrls:{$each:record.sourceUrls||[]}}},{runValidators:true});
 }
 console.log(apply?'Saved supplements.':'Preview only; add --apply to save.');
}
run().catch(e=>{console.error(e.name);process.exitCode=1;}).finally(()=>mongoose.disconnect());
