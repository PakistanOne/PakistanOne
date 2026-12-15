require('dotenv').config();
const mongoose = require('mongoose');
const connectDB = require('../config/db');
const HealthFacility =
  require('../models/HealthFacility');
const {
  crawlAlFalahHospital,
} = require('../crawlers/AlFalahHospitalCrawler');
const {
  upsertHealthFacility,
} = require('../repositories/healthFacilityRepository');

class SyncAlFalahHospitalToDatabase {
  connectDB = connectDB;
  HealthFacility = HealthFacility;
  crawlAlFalahHospital = crawlAlFalahHospital;
  upsertHealthFacility = upsertHealthFacility;

  // MAIN
  async run() {
    try {
      console.log('\n======================================');
      console.log('AL FALAH HOSPITAL DATABASE SYNC');
      console.log('======================================');

      // -----------------------------------------------
      // 1. Crawl hospital data
      // -----------------------------------------------

      console.log('\nCrawling hospital data...');

      const crawled =
        await this.crawlAlFalahHospital();


      // -----------------------------------------------
      // 2. Basic safety checks
      // -----------------------------------------------

      if (!crawled) {
        throw new Error(
          'Crawler returned no hospital data.'
        );
      }

      if (
        !crawled.facilityId ||
        !crawled.name ||
        !crawled.city
      ) {
        throw new Error(
          'Crawler result is missing required facility fields.'
        );
      }

      if (
        crawled.city
          .trim()
          .toLowerCase() !==
        'abbottabad'
      ) {
        throw new Error(
          `Hospital rejected because city is "${crawled.city}".`
        );
      }


      console.log('\n======================================');
      console.log('CRAWLED DATA READY');
      console.log('======================================');

      console.log(
        'Facility ID:',
        crawled.facilityId
      );

      console.log(
        'Name:',
        crawled.name
      );

      console.log(
        'City:',
        crawled.city
      );

      console.log(
        'Address:',
        crawled.address
      );

      console.log(
        'Phones:',
        crawled.phones
      );

      console.log(
        'Departments:',
        crawled.departments
      );

      console.log(
        'Services:',
        crawled.services
      );


      // -----------------------------------------------
      // 3. Connect MongoDB
      // -----------------------------------------------

      console.log('\nConnecting to MongoDB...');

      await this.connectDB();

      await this.HealthFacility.init();

      console.log(
        '✅ MongoDB connected.'
      );


      // -----------------------------------------------
      // 4. Save crawler result
      // -----------------------------------------------

      console.log(
        '\nSaving crawled hospital data...'
      );

      const saved =
        await this.upsertHealthFacility(
          crawled
        );


      // -----------------------------------------------
      // 5. Read back from database
      // -----------------------------------------------

      const verified =
        await this.HealthFacility
          .findOne({
            facilityId:
              crawled.facilityId,
          })
          .select('-__v')
          .lean();


      if (!verified) {
        throw new Error(
          'Hospital was saved but could not be read back from MongoDB.'
        );
      }


      // -----------------------------------------------
      // 6. Verification output
      // -----------------------------------------------

      console.log('\n======================================');
      console.log('DATABASE SAVE SUCCESSFUL');
      console.log('======================================');

      console.log(
        'MongoDB ID:',
        verified._id
      );

      console.log(
        'Facility ID:',
        verified.facilityId
      );

      console.log(
        'Name:',
        verified.name
      );

      console.log(
        'Category:',
        verified.category
      );

      console.log(
        'City:',
        verified.city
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
        verified.departments
      );

      console.log(
        'Services:',
        verified.services
      );

      console.log(
        'Source URLs:',
        verified.sourceUrls
      );

      console.log(
        '\n✅ Crawled Al Falah hospital data is now stored in MongoDB.'
      );

    } catch (error) {
      console.error('\n❌ DATABASE SYNC FAILED');

      console.error(
        error.stack || error.message
      );

      process.exitCode = 1;

    } finally {
      await mongoose.disconnect();

      console.log(
        '\nMongoDB disconnected.'
      );
    }
  }
}

const instance = new SyncAlFalahHospitalToDatabase();

// START
instance.run();
