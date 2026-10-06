const test = require('node:test'); const assert = require('node:assert/strict');
const {missingFieldPatch} = require('../services/verifiedEnrichment');
const {extractHealthImage} = require('../crawlers/HealthImageExtractor');
test('manual supplementation preserves existing contact and coordinates',()=>{
 const patch=missingFieldPatch({phones:['01234'],latitude:34,longitude:73,services:[],sourceUrls:['old']},{phones:['09999'],latitude:35,longitude:74,locationSourceUrl:'new',services:['Radiology'],sourceUrls:['new']});
 assert.deepEqual(patch,{services:['Radiology'],sourceUrls:['old','new']});
});
test('partial coordinates only replaced together with evidence',()=>{
 assert.deepEqual(missingFieldPatch({latitude:34},{latitude:35}),{});
 assert.deepEqual(missingFieldPatch({latitude:34},{latitude:35,longitude:73,locationSourceUrl:'verified',sourceUrls:['verified']}),{latitude:35,longitude:73,locationSourceUrl:'verified',sourceUrls:['verified']});
});
test('image extraction resolves relative facility images and rejects unsafe URLs',()=>{
 assert.deepEqual(extractHealthImage('<meta property="og:image" content="/hospital.jpg">','https://hospital.example/about'),{imageUrl:'https://hospital.example/hospital.jpg',imageSourceUrl:'https://hospital.example/about'});
 assert.deepEqual(extractHealthImage('<meta property="og:image" content="javascript:alert(1)"><img alt="hospital" src="/logo.png">','https://hospital.example'),{});
});

const {chooseBestResult} = require('../crawlers/ClinicLocationResolver');
test('geocoder rejects a city centre and another clinic',()=>{
 const facility={name:'Qureshi Dental Clinic (Dr. Yasir Fareed)',city:'Abbottabad',address:'Mansehra Road'};
 assert.equal(chooseBestResult([{lat:'34.2',lon:'73.2',name:'Abbottabad',display_name:'Abbottabad, Pakistan',type:'city'}],facility),null);
 assert.equal(chooseBestResult([{lat:'34.2',lon:'73.2',name:'Noor Dental Clinic',display_name:'Noor Dental Clinic, Abbottabad, Pakistan',type:'dentist'}],facility),null);
 assert.ok(chooseBestResult([{lat:'34.2',lon:'73.2',name:'Qureshi Dental Clinic',display_name:'Qureshi Dental Clinic, Abbottabad, Pakistan',type:'dentist'}],facility));
});

const {matchMedicineImage}=require('../crawlers/MedicineImageMatcher');
test('medicine images reject the wrong strength, pack, manufacturer and form',()=>{
const medicine={productName:'Mep 40mg powder for injection/infusion Each vial',manufacturer:'M/s. Genix Pharma (Pvt) Ltd. DML: 000351',packSize:'1 Vial'};
const product={title:'MEP 40MG INJECTION 1S',vendor:'GENIX PHARMA PRIVATE LIMITED',image:'https://example.com/mep.jpg'};
assert.equal(matchMedicineImage(medicine,product),true);
for(const change of [{title:'MEP 20MG INJECTION 1S'},{title:'MEP 40MG CAPSULE 1S'},{title:'MEP 40MG INJECTION 10S'},{vendor:'OTHER PHARMA'}])assert.equal(matchMedicineImage(medicine,{...product,...change}),false);
});

test('an injection image without a verified volume cannot represent an infusion',()=>{
 assert.equal(matchMedicineImage({productName:'Boschofen Infusion 400mg/100ml Each vial',manufacturer:'Bosch Pharmaceuticals (Pvt) Ltd',packSize:"1's"},{title:'BOSCHOFEN INJECTION 400MG 1S',vendor:'Bosch Pharmaceuticals (Pvt) Ltd',image:'https://example.com/pack.jpg'}),false);
});

const {isValidMedicalService}=require('../crawlers/ClinicEnrichmentCrawler');
test('clinic enrichment ignores directory gibberish and preserves real services',()=>{assert.equal(isValidMedicalService('GSFGDSFG'),false);assert.equal(isValidMedicalService('Gastroscopy'),true);});

test('repository preserves verified values when a later crawler returns empty fields', async()=>{
 const Model=require('../models/HealthFacility'); const {upsertHealthFacility}=require('../repositories/healthFacilityRepository');
 const find=Model.findOne, update=Model.findOneAndUpdate;let written;
 Model.findOne=()=>({lean:async()=>({phones:['0992-123456'],services:['Radiology'],latitude:34,longitude:73,locationSourceUrl:'verified',sourceUrls:['verified']})});
 Model.findOneAndUpdate=async(filter,changes)=>{written=changes.$set;return changes};
 try{await upsertHealthFacility({facilityId:'test-facility',name:'Test',category:'clinic',city:'Abbottabad',phones:[],services:[],latitude:35,sourceUrls:['new']});assert.equal(written.phones,undefined);assert.equal(written.services,undefined);assert.equal(written.latitude,undefined);assert.deepEqual(written.sourceUrls,['verified','new']);}finally{Model.findOne=find;Model.findOneAndUpdate=update;}
});
