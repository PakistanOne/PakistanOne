require('dotenv').config({quiet:true});
const axios=require('axios');
const fs=require('fs');
const mongoose=require('mongoose');
const connectDB=require('../config/db');
const Medicine=require('../models/Medicine');
const {matchMedicineImage}=require('../crawlers/MedicineImageMatcher');

class EnrichMedicineImages {
  connectDB = connectDB;
  Medicine = Medicine;
  matchMedicineImage = matchMedicineImage;

  async run() {await this.connectDB();const records=await this.Medicine.find({imageUrl:{$in:[null,'']}}).lean();const verified=[];
   for(const medicine of records){const brand=medicine.productName.replace(/^\W+/,'').match(/^[a-z0-9-]+/i)?.[0];try{
   const {data}=await axios.get('https://meripharmacy.pk/search/suggest.json',{params:{q:brand,'resources[type]':'product','resources[limit]':10},timeout:7000});
   const match=(data.resources?.results?.products||[]).find(product=>this.matchMedicineImage(medicine,product));
   if(match){const patch={imageUrl:match.image,imageSourceUrl:'https://meripharmacy.pk/products/'+match.handle};if(process.argv.includes('--apply'))await this.Medicine.updateOne({_id:medicine._id,imageUrl:{$in:[null,'']}},{$set:patch},{runValidators:true});verified.push({registrationNumber:medicine.registrationNumber,packSize:medicine.packSize,...patch});console.log('MATCH '+brand+' '+medicine.registrationNumber)}else console.log('NO EXACT IMAGE '+brand+' '+medicine.registrationNumber);
   }catch(e){console.log('LOOKUP FAILED '+brand+' '+e.code)}await new Promise(resolve=>setTimeout(resolve,750));}
   fs.writeFileSync(require('path').join(__dirname,'../data/crawledMedicineImages.json'),JSON.stringify(verified,null,2));console.log('Exact images: '+verified.length+' / '+records.length);}
}

const instance = new EnrichMedicineImages();

instance.run().catch(e=>{console.error(e.name);process.exitCode=1}).finally(()=>mongoose.disconnect());
