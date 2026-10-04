require('dotenv').config();

const dns = require('dns');

// Use reliable DNS for MongoDB Atlas SRV lookup
dns.setServers([
  '8.8.8.8',
  '8.8.4.4',
]);

const mongoose = require('mongoose');

const HealthFacility =
  require('../models/HealthFacility');

const {
  discoverAbbottabadHospitals,
} = require('../crawlers/HospitalDiscoveryCrawler');

const {
  crawlHealthWebsite,
} = require('../crawlers/GenericHealthCrawler');

const {
  getHospitalWebsiteFallback,
} = require('../config/hospitalWebsiteFallbacks');


// =====================================================
// HELPERS
// =====================================================

function createFacilityId(name = '') {
  return String(name)
    .toLowerCase()
    .replace(/&/g, ' and ')
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-+|-+$/g, '');
}


function hasText(value) {
  return (
    typeof value === 'string' &&
    value.trim() !== ''
  );
}


function hasItems(value) {
  return (
    Array.isArray(value) &&
    value.length > 0
  );
}


function uniqueStrings(values = []) {
  return [
    ...new Set(
      values
        .filter(Boolean)
        .map(value =>
          String(value).trim()
        )
        .filter(Boolean)
    ),
  ];
}


// =====================================================
// MAIN
// =====================================================

async function run() {

  try {

    console.log('');
    console.log('==========================================');
    console.log('SAVE HOSPITAL CRAWLER DATA');
    console.log('==========================================');


    // =================================================
    // STEP 1 - CONNECT MONGODB
    // =================================================

    console.log('');
    console.log('Connecting to MongoDB...');


    await mongoose.connect(
      process.env.MONGO_URI
    );


    console.log('✅ MongoDB Connected');


    // =================================================
    // STEP 2 - DISCOVER HOSPITALS FROM KPHCC
    // =================================================

    console.log('');
    console.log(
      'Discovering Abbottabad hospitals from KPHCC...'
    );


    const hospitals =
      await discoverAbbottabadHospitals();


    console.log('');
    console.log(
      `Hospitals discovered: ${hospitals.length}`
    );


    let created = 0;
    let updated = 0;
    let crawled = 0;
    let crawlerFailed = 0;
    let noWebsite = 0;


    // =================================================
    // STEP 3 - PROCESS EACH HOSPITAL
    // =================================================

    for (
      let index = 0;
      index < hospitals.length;
      index++
    ) {

      const hospital =
        hospitals[index];


      console.log('');
      console.log('==========================================');

      console.log(
        `[${index + 1}/${hospitals.length}] ${hospital.name}`
      );

      console.log('==========================================');


      // -----------------------------------------------
      // Facility ID
      // -----------------------------------------------

      const facilityId =
        hospital.facilityId ||
        createFacilityId(
          hospital.name
        );


      // -----------------------------------------------
      // Check existing MongoDB record
      // -----------------------------------------------

      let record =
        await HealthFacility.findOne({
          facilityId,
        });


      const isNew =
        !record;


      if (!record) {

        record =
          new HealthFacility({
            facilityId,

            category:
              'hospital',

            name:
              hospital.name,

            city:
              hospital.city ||
              hospital.district ||
              'Abbottabad',
          });
      }


      // =================================================
      // STEP 4 - KPHCC DATA
      //
      // Only update when KPHCC actually supplied a value.
      // Missing values DO NOT erase existing manual data.
      // =================================================

      if (
        hasText(
          hospital.name
        )
      ) {
        record.name =
          hospital.name.trim();
      }


      if (
        hasText(
          hospital.city
        )
      ) {
        record.city =
          hospital.city.trim();

      } else if (
        hasText(
          hospital.district
        )
      ) {
        record.city =
          hospital.district.trim();

      } else if (
        !hasText(record.city)
      ) {
        record.city =
          'Abbottabad';
      }


      if (
        hasText(
          hospital.address
        )
      ) {

        record.address =
          hospital.address.trim();
      }


      record.category =
        'hospital';


      // =================================================
      // STEP 5 - GET FALLBACK OFFICIAL WEBSITE
      // =================================================

      const fallbackWebsite =
        getHospitalWebsiteFallback(
          hospital.name
        );


      if (fallbackWebsite) {

        console.log(
          `Official website fallback: ${fallbackWebsite}`
        );


        // Website itself is a verified fallback.
        record.website =
          fallbackWebsite;


        try {

          console.log(
            'Running GenericHealthCrawler...'
          );


          // =============================================
          // Crawl website
          // =============================================

          const crawlResult =
            await crawlHealthWebsite(
              fallbackWebsite
            );


          crawled++;


          // =============================================
          // ADDRESS
          //
          // Only overwrite if crawler found one.
          // =============================================

          if (
            hasText(
              crawlResult?.address
            )
          ) {

            record.address =
              crawlResult.address.trim();
          }


          // =============================================
          // PHONES
          // =============================================

          if (
            hasItems(
              crawlResult?.phones
            )
          ) {

            record.phones =
              uniqueStrings([
                ...(record.phones || []),
                ...crawlResult.phones,
              ]);
          }


          // =============================================
          // EMAILS
          // =============================================

          if (
            hasItems(
              crawlResult?.emails
            )
          ) {

            record.emails =
              uniqueStrings([
                ...(record.emails || []),
                ...crawlResult.emails,
              ]);
          }


          // =============================================
          // DEPARTMENTS
          // =============================================

          if (
            hasItems(
              crawlResult?.departments
            )
          ) {

            record.departments =
              uniqueStrings([
                ...(record.departments || []),
                ...crawlResult.departments,
              ]);
          }


          // =============================================
          // SERVICES
          // =============================================

          if (
            hasItems(
              crawlResult?.services
            )
          ) {

            record.services =
              uniqueStrings([
                ...(record.services || []),
                ...crawlResult.services,
              ]);
          }


          // =============================================
          // SOURCE URLS
          // =============================================

          const discoveredSources =
            uniqueStrings([
              fallbackWebsite,

              ...(
                crawlResult?.crawledPages ||
                []
              ),
            ]);


          if (
            discoveredSources.length > 0
          ) {

            record.sourceUrls =
              uniqueStrings([
                ...(record.sourceUrls || []),
                ...discoveredSources,
              ]);
          }


          // =============================================
          // LAST CRAWLED
          // =============================================

          record.lastCrawledAt =
            new Date();


          console.log(
            '✅ Generic crawler completed.'
          );


          console.log(
            `Phones: ${record.phones.length}`
          );

          console.log(
            `Emails: ${record.emails.length}`
          );

          console.log(
            `Departments: ${record.departments.length}`
          );

          console.log(
            `Services: ${record.services.length}`
          );


        } catch (error) {

          crawlerFailed++;


          console.log(
            `⚠️ Generic crawler failed: ${error.message}`
          );


          // IMPORTANT:
          // We still save KPHCC/basic hospital data.
          // Existing manually entered fields stay untouched.
        }


      } else {

        noWebsite++;


        console.log(
          'No fallback website available.'
        );

        console.log(
          'Saving KPHCC data only.'
        );
      }


      // =================================================
      // STEP 6 - SAVE MONGODB
      // =================================================

      await record.save();


      if (isNew) {

        created++;

        console.log(
          '✅ New MongoDB hospital created.'
        );

      } else {

        updated++;

        console.log(
          '✅ Existing MongoDB hospital updated.'
        );
      }
    }


    // =================================================
    // FINAL SUMMARY
    // =================================================

    console.log('');
    console.log('');
    console.log('==========================================');
    console.log('MONGODB SAVE SUMMARY');
    console.log('==========================================');

    console.log(
      `Hospitals discovered: ${hospitals.length}`
    );

    console.log(
      `New records created: ${created}`
    );

    console.log(
      `Existing records updated: ${updated}`
    );

    console.log(
      `Websites successfully crawled: ${crawled}`
    );

    console.log(
      `Crawler failures: ${crawlerFailed}`
    );

    console.log(
      `Hospitals without website fallback: ${noWebsite}`
    );

    console.log('==========================================');

    console.log('');
    console.log(
      '✅ Hospital data saved to MongoDB.'
    );


  } catch (error) {

    console.error('');
    console.error('==========================================');
    console.error('SAVE FAILED');
    console.error('==========================================');

    console.error(
      error.stack ||
      error.message
    );

    process.exitCode = 1;

  } finally {

    // =================================================
    // CLOSE DATABASE CONNECTION
    // =================================================

    try {

      await mongoose.disconnect();

      console.log(
        'MongoDB connection closed.'
      );

    } catch {
      // Nothing else needed.
    }
  }
}


// =====================================================
// RUN
// =====================================================

run();