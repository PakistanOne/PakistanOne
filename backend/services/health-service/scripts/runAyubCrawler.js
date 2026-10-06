require('dotenv').config();

const mongoose = require('mongoose');
const connectDB = require('../config/db');
const HealthFacility = require('../models/HealthFacility');
const AyubHospitalCrawler = require('../crawlers/AyubHospitalCrawler');

const {
  upsertHealthFacility,
} = require('../repositories/healthFacilityRepository');

async function run() {
  try {
    const crawler = new AyubHospitalCrawler();
    const data = await crawler.crawl();

    await connectDB();
    await HealthFacility.init();

    const saved = await upsertHealthFacility(data);

    const verified = await HealthFacility.findById(saved._id).lean();

    if (!verified) {
      throw new Error('Saved Ayub facility could not be read back.');
    }

    if (
      verified.facilityId !== data.facilityId ||
      verified.address !== data.address ||
      JSON.stringify(verified.phones) !== JSON.stringify(data.phones) ||
      JSON.stringify(verified.departments) !==
        JSON.stringify(data.departments) ||
      verified.lastCrawledAt?.getTime() !== data.lastCrawledAt.getTime()
    ) {
      throw new Error('Saved Ayub data could not be verified.');
    }

    console.log('Ayub facility saved and read back successfully.');
    console.log('Name:', verified.name);
    console.log('Category:', verified.category);
    console.log('Collection:', HealthFacility.collection.name);
    console.log('Address:', verified.address);
    console.log('Phones:', verified.phones.join(', '));
    console.log('Departments:', verified.departments.length);
  } finally {
    await mongoose.disconnect();
  }
}

run().catch(error => {
  console.error('Ayub crawler/save failed.');
  console.error('Error type:', error.name);
  console.error('Code:', error.code || 'not available');
  process.exitCode = 1;
});