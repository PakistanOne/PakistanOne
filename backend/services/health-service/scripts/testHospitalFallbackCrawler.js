require('dotenv').config();
const {
  discoverAbbottabadHospitals,
} = require('../crawlers/HospitalDiscoveryCrawler');
const {
  crawlHealthWebsite,
} = require('../crawlers/GenericHealthCrawler');
const {
  getHospitalWebsiteFallback,
} = require('../config/hospitalWebsiteFallbacks');

class TestHospitalFallbackCrawler {
  discoverAbbottabadHospitals = discoverAbbottabadHospitals;
  crawlHealthWebsite = crawlHealthWebsite;
  getHospitalWebsiteFallback = getHospitalWebsiteFallback;

  // MAIN TEST
  async run() {

    console.log('');
    console.log('==========================================');
    console.log('HOSPITAL FALLBACK + GENERIC CRAWLER TEST');
    console.log('==========================================');


    try {

      // =================================================
      // STEP 1
      // Discover hospitals automatically from KPHCC
      // =================================================

      console.log('');
      console.log(
        'STEP 1: Discovering Abbottabad hospitals from KPHCC...'
      );

      const hospitals =
        await this.discoverAbbottabadHospitals();


      console.log('');
      console.log(
        `Total hospitals discovered: ${hospitals.length}`
      );


      // =================================================
      // RESULT STORAGE
      // =================================================

      const results = [];


      // =================================================
      // STEP 2
      // Process every discovered hospital
      // =================================================

      for (
        let index = 0;
        index < hospitals.length;
        index++
      ) {

        const hospital =
          hospitals[index];


        console.log('');
        console.log('');
        console.log('==========================================');

        console.log(
          `[${index + 1}/${hospitals.length}] ${hospital.name}`
        );

        console.log('==========================================');


        // ===============================================
        // Find manually verified fallback URL
        // ===============================================

        const website =
          this.getHospitalWebsiteFallback(
            hospital.name
          );


        // ===============================================
        // No fallback website
        // ===============================================

        if (!website) {

          console.log(
            '⚠️ No fallback official website available.'
          );

          console.log(
            'Generic crawler skipped for this hospital.'
          );


          results.push({

            hospital:
              hospital.name,

            website:
              null,

            status:
              'NO_FALLBACK_URL',

            phones: [],

            emails: [],

            address:
              hospital.address || null,

            departments: [],

            services: [],

          });


          continue;
        }


        // ===============================================
        // Website found
        // ===============================================

        console.log(
          `Fallback website: ${website}`
        );

        console.log(
          'Running GenericHealthCrawler...'
        );


        try {

          // =============================================
          // Run existing generic crawler
          // =============================================

          const crawled =
            await this.crawlHealthWebsite(
              website
            );


          // =============================================
          // Save TEST result in memory
          // =============================================

          results.push({

            hospital:
              hospital.name,

            website:
              website,

            status:
              'CRAWLED',

            title:
              crawled?.title || null,

            address:
              crawled?.address ||
              hospital.address ||
              null,

            phones:
              crawled?.phones || [],

            emails:
              crawled?.emails || [],

            departments:
              crawled?.departments || [],

            services:
              crawled?.services || [],

            crawledPages:
              crawled?.crawledPages || [],

          });


        } catch (error) {

          console.log('');
          console.log(
            `❌ Generic crawler failed: ${error.message}`
          );


          results.push({

            hospital:
              hospital.name,

            website:
              website,

            status:
              'CRAWLER_FAILED',

            error:
              error.message,

            phones: [],

            emails: [],

            address:
              hospital.address || null,

            departments: [],

            services: [],

          });
        }
      }


      // =================================================
      // FINAL SUMMARY
      // =================================================

      console.log('');
      console.log('');
      console.log('==========================================');
      console.log('FINAL GENERIC CRAWLER SUMMARY');
      console.log('==========================================');


      let crawledCount = 0;
      let noFallbackCount = 0;
      let failedCount = 0;


      for (const result of results) {

        console.log('');
        console.log('------------------------------------------');

        console.log(
          `Hospital: ${result.hospital}`
        );

        console.log(
          `Status: ${result.status}`
        );

        console.log(
          `Website: ${result.website || 'NOT AVAILABLE'}`
        );


        if (
          result.status === 'CRAWLED'
        ) {

          crawledCount++;


          console.log(
            `Address: ${result.address || 'NOT FOUND'}`
          );

          console.log(
            `Phones found: ${result.phones.length}`
          );

          console.log(
            `Emails found: ${result.emails.length}`
          );

          console.log(
            `Departments found: ${result.departments.length}`
          );

          console.log(
            `Services found: ${result.services.length}`
          );

          console.log(
            `Pages crawled: ${result.crawledPages.length}`
          );

        } else if (
          result.status === 'NO_FALLBACK_URL'
        ) {

          noFallbackCount++;

        } else if (
          result.status === 'CRAWLER_FAILED'
        ) {

          failedCount++;
        }
      }


      // =================================================
      // TOTALS
      // =================================================

      console.log('');
      console.log('');
      console.log('==========================================');
      console.log('TEST TOTALS');
      console.log('==========================================');

      console.log(
        `Hospitals discovered from KPHCC: ${hospitals.length}`
      );

      console.log(
        `Hospitals successfully crawled: ${crawledCount}`
      );

      console.log(
        `Hospitals without fallback URL: ${noFallbackCount}`
      );

      console.log(
        `Crawler failures: ${failedCount}`
      );

      console.log('==========================================');


      // =================================================
      // SAFETY MESSAGE
      // =================================================

      console.log('');
      console.log(
        'ℹ️ TEST ONLY - MongoDB was NOT changed.'
      );

      console.log(
        'ℹ️ Hospital information was extracted by GenericHealthCrawler.'
      );

      console.log('');


    } catch (error) {

      console.error('');
      console.error('==========================================');
      console.error('TEST FAILED');
      console.error('==========================================');

      console.error(
        error.stack ||
        error.message
      );

      process.exitCode = 1;
    }
  }
}

const instance = new TestHospitalFallbackCrawler();

// RUN
instance.run();
