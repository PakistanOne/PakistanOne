require('dotenv').config({quiet:true});
const axios=require('axios');const mongoose=require('mongoose');const connectDB=require('../config/db');const Facility=require('../models/HealthFacility');const {chooseBestResult}=require('../crawlers/ClinicLocationResolver');
async function run(){
 await connectDB();
 const facilities=await Facility.find({category:{$in:['hospital','clinic']},$or:[{latitude:null},{longitude:null}]}).lean();
 let updated=0;
 for(const facility of facilities){
  const q=facility.name.split('(')[0].trim()+', '+facility.city+', Pakistan';
  try {
   const {data}=await axios.get('https://nominatim.openstreetmap.org/search',{params:{q,format:'jsonv2',addressdetails:1,limit:5,countrycodes:'pk'},headers:{'User-Agent':'PakistanOne-FYP-HealthService/1.0'},timeout:7000});
   const match=chooseBestResult(data,facility);
   if(match){
    const source=match.osm_type&&match.osm_id?'https://www.openstreetmap.org/'+match.osm_type+'/'+match.osm_id:'https://nominatim.openstreetmap.org/search?q='+encodeURIComponent(q)+'&format=jsonv2';
    if(process.argv.includes('--apply'))await Facility.updateOne({_id:facility._id,$or:[{latitude:null},{longitude:null}]},{$set:{latitude:Number(match.lat),longitude:Number(match.lon),locationSourceUrl:source},$addToSet:{sourceUrls:source}},{runValidators:true});
    updated++;console.log('MATCH '+facility.facilityId+' '+match.display_name);
   }else console.log('NO EXACT MATCH '+facility.facilityId);
  }catch(e){console.log('LOOKUP FAILED '+facility.facilityId+' '+e.code)}
  await new Promise(resolve=>setTimeout(resolve,1100));
 }
 console.log('Verified locations: '+updated+' of '+facilities.length);
}
run().catch(e=>{console.error(e.name);process.exitCode=1}).finally(()=>mongoose.disconnect());
