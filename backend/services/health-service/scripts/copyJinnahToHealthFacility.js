require('dotenv').config();
const mongoose = require('mongoose');
const connectDB = require('../config/db');
const Hospital = require('../models/Hospital');
const HealthFacility = require('../models/HealthFacility');

class CopyJinnahToHealthFacility {
  connectDB = connectDB;
  Hospital = Hospital;
  HealthFacility = HealthFacility;

  async run() {
    try {
      await this.connectDB();
      await this.HealthFacility.init();

      const hospital = await this.Hospital.findOne({
        hospitalId: 'jinnah-international-hospital-abbottabad',
      }).lean();

      if (!hospital) {
        console.log('Jinnah Hospital was not found. Nothing was copied.');
        process.exitCode = 1;
        return;
      }

      const existing = await this.HealthFacility.findOne({
        facilityId: hospital.hospitalId,
      }).lean();

      if (existing) {
        console.log('Facility already exists. No changes made.');
        return;
      }

      const hasCoordinates =
        Number.isFinite(hospital.latitude) &&
        Number.isFinite(hospital.longitude);

      const locationSourceUrl = (hospital.sourceUrls || []).find(
        url => url === 'https://jinnahhosp.com/our-location/'
      );

      const facility = await this.HealthFacility.create({
        facilityId: hospital.hospitalId,
        category: 'hospital',
        name: hospital.name,
        city: hospital.city,
        address: hospital.address,
        website: hospital.website,
        phones: hospital.phones || [],
        emails: hospital.emails || [],
        departments: hospital.departments || [],
        services: hospital.services || [],
        latitude: hasCoordinates ? hospital.latitude : null,
        longitude: hasCoordinates ? hospital.longitude : null,
        locationSourceUrl:
          hasCoordinates ? locationSourceUrl || null : null,
        sourceUrls: hospital.sourceUrls || [],
        lastCrawledAt: hospital.lastCrawledAt || null,
      });

      const verified = await this.HealthFacility.findById(
        facility._id
      ).lean();

      if (!verified) {
        throw new Error('Copied facility could not be read back.');
      }

      console.log('Facility copied and read back successfully.');
      console.log('Name:', verified.name);
      console.log('Category:', verified.category);
      console.log('Collection:', this.HealthFacility.collection.name);
      console.log('Latitude:', verified.latitude);
      console.log('Longitude:', verified.longitude);
      console.log('Original hospital record was preserved.');
    } finally {
      await mongoose.disconnect();
    }
  }
}

const instance = new CopyJinnahToHealthFacility();

instance.run().catch(error => {
  console.error('Copy failed.');
  console.error('Error type:', error.name);
  console.error('Code:', error.code || 'not available');
  process.exitCode = 1;
});
