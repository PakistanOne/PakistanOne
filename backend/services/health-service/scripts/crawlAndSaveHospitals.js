require('dotenv').config();

const mongoose = require('mongoose');

const connectDB = require('../config/db');

const HealthFacility = require('../models/HealthFacility');

const {
  crawlHealthWebsite
} = require('../crawlers/GenericHealthCrawler');

const {
  upsertHealthFacility
} = require('../repositories/healthFacilityRepository');


// =====================================================
// HOSPITALS TO CRAWL
// =====================================================

const hospitals = [
  {
    facilityId: 'abbottabad-medical-complex',
    category: 'hospital',
    name: 'Abbottabad Medical Complex',
    city: 'Abbottabad',
    website: 'https://aimi.edu.pk/amc/'
  },

  {
    facilityId: 'ayub-teaching-hospital-abbottabad',
    category: 'hospital',
    name: 'Ayub Teaching Hospital Abbottabad',
    city: 'Abbottabad',
    website: 'https://ath.gov.pk/'
  },

  {
    facilityId: 'jinnah-international-hospital-abbottabad',
    category: 'hospital',
    name: 'Jinnah International Hospital Abbottabad',
    city: 'Abbottabad',
    website: 'https://jinnahhosp.com/'
  }
];


// =====================================================
// CRAWL ONE HOSPITAL
// =====================================================

async function crawlAndSaveHospital(hospital) {

  console.log('\n======================================');
  console.log(`CRAWLING: ${hospital.name}`);
  console.log('======================================');

  const crawled =
    await crawlHealthWebsite(
      hospital.website
    );


  // Generic crawler ke result ko
  // HealthFacility schema ke format mein convert karo.

  const data = {

    facilityId:
      hospital.facilityId,

    category:
      hospital.category,

    name:
      hospital.name,

    city:
      hospital.city,

    website:
      hospital.website,

    ...(crawled.imageUrl ? {imageUrl: crawled.imageUrl, imageSourceUrl: crawled.imageSourceUrl} : {}),
    address:
      crawled.address || null,

    phones:
      crawled.phones || [],

    emails:
      crawled.emails || [],

    departments:
      crawled.departments || [],

    services:
      crawled.services || [],

    sourceUrls:
      crawled.crawledPages || [
        hospital.website
      ],

    lastCrawledAt:
      new Date()
  };


  // MongoDB mein insert/update

  const saved =
    await upsertHealthFacility(data);


  // Database se dobara read karke verify karo

  const verified =
    await HealthFacility
      .findById(saved._id)
      .lean();


  if (!verified) {
    throw new Error(
      `${hospital.name} could not be read back from database.`
    );
  }


  console.log('\n✅ SAVED SUCCESSFULLY');

  console.log(
    'Name:',
    verified.name
  );

  console.log(
    'Facility ID:',
    verified.facilityId
  );

  console.log(
    'Address:',
    verified.address
  );

  console.log(
    'Phones:',
    verified.phones
  );

  console.log(
    'Emails:',
    verified.emails
  );

  console.log(
    'Departments:',
    verified.departments.length
  );

  console.log(
    'Services:',
    verified.services.length
  );

  return verified;
}


// =====================================================
// MAIN
// =====================================================

async function run() {

  try {

    console.log('\n======================================');
    console.log('HOSPITAL CRAWL + DATABASE SAVE');
    console.log('======================================');


    // MongoDB connect

    await connectDB();

    await HealthFacility.init();

    console.log('\n✅ MongoDB connected');


    let successCount = 0;
    let failureCount = 0;


    // Har hospital ko crawl + save karo

    for (const hospital of hospitals) {

      try {

        await crawlAndSaveHospital(
          hospital
        );

        successCount++;

      } catch (error) {

        failureCount++;

        console.error(
          `\n❌ ${hospital.name} FAILED`
        );

        console.error(
          error.message
        );
      }
    }


    console.log('\n======================================');
    console.log('CRAWL + SAVE COMPLETED');
    console.log('======================================');

    console.log(
      `Successful: ${successCount}`
    );

    console.log(
      `Failed: ${failureCount}`
    );

    console.log(
      `Total: ${hospitals.length}`
    );


  } finally {

    await mongoose.disconnect();

    console.log(
      '\nMongoDB disconnected.'
    );
  }
}


// =====================================================
// START
// =====================================================

run().catch(error => {

  console.error(
    '\nCrawler/save process failed.'
  );

  console.error(
    'Error:',
    error.message
  );

  process.exitCode = 1;
});