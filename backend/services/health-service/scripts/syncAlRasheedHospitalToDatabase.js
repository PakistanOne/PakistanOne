const dns = require('dns');
dns.setServers([
  '1.1.1.1',
  '8.8.8.8',
]);
require('dotenv').config();
const mongoose = require('mongoose');
const {
  crawlAlRasheedHospital,
} = require('../crawlers/AlRasheedHospitalCrawler');
const HealthFacility =
  require('../models/HealthFacility');

class SyncAlRasheedHospitalToDatabase {
  crawlAlRasheedHospital = crawlAlRasheedHospital;
  HealthFacility = HealthFacility;

  // DATABASE CONNECTION
  async connectDatabase() {
    const mongoUri =
      process.env.MONGO_URI ||
      process.env.MONGODB_URI;

    if (!mongoUri) {
      throw new Error(
        'MongoDB connection string was not found in .env'
      );
    }

    // IMPORTANT:
    // Use the SAME database as the running Health Service.
    await mongoose.connect(mongoUri, {
      dbName: 'pakistanone_health',
      serverSelectionTimeoutMS: 10000,
    });

    console.log(
      'Health database connected successfully.'
    );
  }

  // MAIN SYNC
  async run() {
    try {
      console.log(
        '\n======================================'
      );
      console.log(
        'AL RASHEED HOSPITAL DATABASE SYNC'
      );
      console.log(
        '======================================'
      );


      // =================================================
      // STEP 1: CRAWL HOSPITAL DATA
      // =================================================

      console.log(
        '\nCrawling hospital data...'
      );

      const crawledData =
        await this.crawlAlRasheedHospital();

      if (
        !crawledData ||
        !crawledData.facilityId ||
        !crawledData.name
      ) {
        throw new Error(
          'Crawler did not return a valid hospital record.'
        );
      }


      console.log(
        '\n======================================'
      );
      console.log(
        'CRAWLED DATA READY'
      );
      console.log(
        '======================================'
      );

      console.log(
        'Facility ID:',
        crawledData.facilityId
      );

      console.log(
        'Name:',
        crawledData.name
      );

      console.log(
        'Category:',
        crawledData.category
      );

      console.log(
        'City:',
        crawledData.city
      );

      console.log(
        'Address:',
        crawledData.address
      );

      console.log(
        'Phones:',
        crawledData.phones || []
      );

      console.log(
        'Emails:',
        crawledData.emails || []
      );

      console.log(
        'Departments:',
        crawledData.departments || []
      );

      console.log(
        'Services:',
        crawledData.services || []
      );

      console.log(
        'Doctors:',
        crawledData.doctors || []
      );

      console.log(
        'Specialties:',
        crawledData.crawlerMetadata?.specialties || []
      );


      // =================================================
      // STEP 2: CONNECT TO CORRECT DATABASE
      // =================================================

      console.log(
        '\nConnecting to MongoDB...'
      );

      await this.connectDatabase();

      console.log(
        '✅ MongoDB connected.'
      );

      console.log(
        'MongoDB database:',
        mongoose.connection.name
      );

      console.log(
        'MongoDB collection:',
        this.HealthFacility.collection.name
      );


      // =================================================
      // STEP 3: PREPARE RECORD
      // =================================================
      //
      // For now we save only the fields supported by
      // HealthFacility.js.
      //
      // Missing information can be completed later.
      // =================================================

      const databaseRecord = {
        facilityId:
          crawledData.facilityId,

        category:
          crawledData.category || 'hospital',

        name:
          crawledData.name,

        city:
          crawledData.city,

        address:
          crawledData.address ?? null,

        website:
          crawledData.website ?? null,

        phones:
          Array.isArray(crawledData.phones)
            ? crawledData.phones
            : [],

        emails:
          Array.isArray(crawledData.emails)
            ? crawledData.emails
            : [],

        description:
          crawledData.description ?? null,

        departments:
          Array.isArray(crawledData.departments)
            ? crawledData.departments
            : [],

        services:
          Array.isArray(crawledData.services)
            ? crawledData.services
            : [],

        sourceUrls:
          Array.isArray(crawledData.sourceUrls)
            ? crawledData.sourceUrls
            : [],

        lastCrawledAt:
          crawledData.lastCrawledAt
            ? new Date(crawledData.lastCrawledAt)
            : new Date(),
      };


      // =================================================
      // STEP 4: SAVE TO health_facilities
      // =================================================

      console.log(
        '\nSaving crawled hospital data...'
      );

      await this.HealthFacility.findOneAndUpdate(
        {
          facilityId:
            crawledData.facilityId,
        },
        {
          $set: databaseRecord,
        },
        {
          upsert: true,
          returnDocument: 'after',
          runValidators: true,
          setDefaultsOnInsert: true,
        }
      );


      // =================================================
      // STEP 5: VERIFY SAVED RECORD
      // =================================================

      const verifiedHospital =
        await this.HealthFacility.findOne({
          facilityId:
            crawledData.facilityId,
        }).lean();

      if (!verifiedHospital) {
        throw new Error(
          'Hospital save operation completed, but verification failed.'
        );
      }


      // =================================================
      // FINAL RESULT
      // =================================================

      console.log(
        '\n======================================'
      );
      console.log(
        'DATABASE SAVE SUCCESSFUL'
      );
      console.log(
        '======================================'
      );

      console.log(
        'MongoDB ID:',
        verifiedHospital._id
      );

      console.log(
        'Facility ID:',
        verifiedHospital.facilityId
      );

      console.log(
        'Name:',
        verifiedHospital.name
      );

      console.log(
        'Category:',
        verifiedHospital.category
      );

      console.log(
        'City:',
        verifiedHospital.city
      );

      console.log(
        'Address:',
        verifiedHospital.address
      );

      console.log(
        'Website:',
        verifiedHospital.website
      );

      console.log(
        'Phones:',
        verifiedHospital.phones || []
      );

      console.log(
        'Emails:',
        verifiedHospital.emails || []
      );

      console.log(
        'Departments:',
        verifiedHospital.departments || []
      );

      console.log(
        'Services:',
        verifiedHospital.services || []
      );

      console.log(
        'Source URLs:',
        verifiedHospital.sourceUrls || []
      );


      console.log(
        '\n======================================'
      );

      console.log(
        'SYNC COMPLETED'
      );

      console.log(
        '======================================'
      );

      console.log(
        '✅ Database: pakistanone_health'
      );

      console.log(
        '✅ Collection: health_facilities'
      );

      console.log(
        '✅ Al Rasheed Hospital saved successfully.'
      );

    } catch (error) {
      console.error(
        '\n======================================'
      );

      console.error(
        'DATABASE SYNC FAILED'
      );

      console.error(
        '======================================'
      );

      console.error(
        error.stack || error.message
      );

      process.exitCode = 1;

    } finally {
      if (
        mongoose.connection.readyState !== 0
      ) {
        await mongoose.disconnect();

        console.log(
          '\nMongoDB disconnected.'
        );
      }
    }
  }
}

const instance = new SyncAlRasheedHospitalToDatabase();

instance.run();
