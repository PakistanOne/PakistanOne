require('dotenv').config({quiet:true});
const mongoose=require('mongoose');
const connectDB=require('../config/db');
const Medicine=require('../models/Medicine');
const records=require('../data/verifiedMedicineImages.json');

class ApplyVerifiedMedicineImages {
  connectDB = connectDB;
  Medicine = Medicine;
  records = records;

  async run() {await this.connectDB();for(const record of this.records){const medicine=await this.Medicine.findOne({registrationNumber:record.registrationNumber,packSize:record.packSize}).lean();if(!medicine || !medicine.manufacturer.includes(record.manufacturerIncludes) || !medicine.productName.includes(record.productNameIncludes)){console.log('Skipped identity mismatch: '+record.registrationNumber);continue;}if(process.argv.includes('--apply'))await this.Medicine.updateOne({_id:medicine._id,imageUrl:{$in:[null,'']}},{$set:{imageUrl:record.imageUrl,imageSourceUrl:record.imageSourceUrl}},{runValidators:true});console.log('Verified image: '+record.registrationNumber)}}
}

const instance = new ApplyVerifiedMedicineImages();

instance.run().catch(e=>{console.error(e.name);process.exitCode=1}).finally(()=>mongoose.disconnect());
