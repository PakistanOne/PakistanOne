require('dotenv').config({quiet:true});
const mongoose=require('mongoose');
const fs=require('fs');
const path=require('path');
const connectDB=require('../config/db');
const Facility=require('../models/HealthFacility');
const {discoverClinicSources}=require('../crawlers/ClinicSourceDiscovery');
const {enrichClinic}=require('../crawlers/ClinicEnrichmentCrawler');
const {missingFieldPatch}=require('../services/verifiedEnrichment');

class EnrichExistingClinics {
  connectDB = connectDB;
  Facility = Facility;
  discoverClinicSources = discoverClinicSources;
  enrichClinic = enrichClinic;
  missingFieldPatch = missingFieldPatch;

  async run() {await this.connectDB();const clinics=await this.Facility.find({category:'clinic'}).lean();const report=[];const log=console.log;
  for(const clinic of clinics){console.log=()=>{};let result;try{const sources=await this.discoverClinicSources(clinic);const urls=sources.verifiedSourceUrls||[];let patch={};if(urls.length){const enriched=await this.enrichClinic(clinic,urls);patch=this.missingFieldPatch(clinic,enriched);if(process.argv.includes('--apply')&&Object.keys(patch).length)await this.Facility.updateOne({_id:clinic._id},{$set:patch},{runValidators:true});}result={facilityId:clinic.facilityId,verifiedSourceUrls:urls,updatedFields:Object.keys(patch)};}catch(e){result={facilityId:clinic.facilityId,error:e.name};}finally{console.log=log;}report.push(result);log(clinic.name+': '+(result.updatedFields?.join(', ')||'no verified supplemental data'));fs.writeFileSync(path.join(__dirname,'../data/clinicEnrichmentAudit.json'),JSON.stringify(report,null,2));} }
}

const instance = new EnrichExistingClinics();

instance.run().catch(e=>{console.error(e.name);process.exitCode=1}).finally(()=>mongoose.disconnect());
