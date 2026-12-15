require('dotenv').config();
const mongoose = require('mongoose');
const connectDB = require('../config/db');
const Hospital = require('../models/Hospital');
const HealthFacility = require('../models/HealthFacility');
const JinnahHospitalCrawler = require('../crawlers/JinnahHospitalCrawler');
const {
  crawlJinnahLocation,
} = require('../crawlers/JinnahLocationCrawler');
const {
  upsertHospital,
} = require('../repositories/hospitalRepository');
const {
  upsertHealthFacility,
} = require('../repositories/healthFacilityRepository');

class RunJinnahCrawler {
  connectDB = connectDB;
  Hospital = Hospital;
  HealthFacility = HealthFacility;
  JinnahHospitalCrawler = JinnahHospitalCrawler;
  crawlJinnahLocation = crawlJinnahLocation;
  upsertHospital = upsertHospital;
  upsertHealthFacility = upsertHealthFacility;

  async run() {
    try {
      await this.connectDB();
      await this.Hospital.init();
      await this.HealthFacility.init();

      const crawler = new this.JinnahHospitalCrawler();
      const data = await crawler.crawl();
      const location = await this.crawlJinnahLocation();

      data.latitude = location.latitude;
      data.longitude = location.longitude;
      data.sourceUrls = [
        ...new Set([
          ...(data.sourceUrls || []),
          location.sourceUrl,
        ]),
      ];
      data.lastCrawledAt = new Date();

      const facilityData = {
        facilityId: data.hospitalId,
        category: 'hospital',
        name: data.name,
        city: data.city,
        address: data.address,
        website: data.website,
        phones: data.phones,
        emails: data.emails,
        departments: data.departments,
        services: data.services,
        latitude: data.latitude,
        longitude: data.longitude,
        locationSourceUrl: location.sourceUrl,
        sourceUrls: data.sourceUrls,
        lastCrawledAt: data.lastCrawledAt,
      };

      const savedFacility = await this.upsertHealthFacility(facilityData);

      const verifiedFacility = await this.HealthFacility.findById(
        savedFacility._id
      ).lean();

      if (!verifiedFacility) {
        throw new Error('Saved facility could not be read back.');
      }

      if (
        verifiedFacility.latitude !== location.latitude ||
        verifiedFacility.longitude !== location.longitude ||
        verifiedFacility.lastCrawledAt.getTime() !==
          data.lastCrawledAt.getTime()
      ) {
        throw new Error('Saved facility update could not be verified.');
      }

      console.log('Health facility saved and read back successfully.');
      console.log('Name:', verifiedFacility.name);
      console.log('Collection:', this.HealthFacility.collection.name);
      console.log('Latitude:', verifiedFacility.latitude);
      console.log('Longitude:', verifiedFacility.longitude);

      const savedHospital = await this.upsertHospital(data);

      const verifiedHospital = await this.Hospital.findById(
        savedHospital._id
      ).lean();

      if (!verifiedHospital) {
        throw new Error('Saved hospital could not be read back.');
      }

      if (
        verifiedHospital.latitude !== location.latitude ||
        verifiedHospital.longitude !== location.longitude ||
        verifiedHospital.lastCrawledAt.getTime() !==
          data.lastCrawledAt.getTime()
      ) {
        throw new Error('Saved hospital update could not be verified.');
      }

      console.log('Legacy hospital saved and read back successfully.');
      console.log('Collection:', this.Hospital.collection.name);
    } finally {
      await mongoose.disconnect();
    }
  }
}

const instance = new RunJinnahCrawler();

instance.run().catch(error => {
  console.error('Crawler/save failed.');
  console.error('Error type:', error.name);
  console.error('Code:', error.code || 'not available');
  process.exitCode = 1;
});
