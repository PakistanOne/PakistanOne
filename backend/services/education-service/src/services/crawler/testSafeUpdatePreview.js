require('dotenv').config();

const connectDB = require('../../config/db');
const Institute = require('../../models/Institute');

const {
  crawlWebsite
} = require('./genericWebsiteCrawler');

const {
  mapRegexDataToInstitute
} = require('./regex/regexDataMapper');

const {
  createSafeUpdatePreview
} = require('./instituteUpdater');


// --------------------------------------------------
// SAFE UPDATE PREVIEW TEST
// --------------------------------------------------
//
// PURPOSE:
//
// 1. Connect to MongoDB
// 2. Find AUST
// 3. Crawl AUST website
// 4. Extract + validate regex data
// 5. Map data to Institute fields
// 6. Compare proposed data with existing AUST data
// 7. SHOW what would happen
//
// IMPORTANT:
//
// NOTHING IS WRITTEN TO MONGODB.
// --------------------------------------------------

const testSafeUpdatePreview = async () => {
  try {
    console.log('======================================');
    console.log('SAFE UPDATE PREVIEW TEST STARTED');
    console.log('======================================');

    // ------------------------------------------------
    // STEP 1: CONNECT TO DATABASE
    // ------------------------------------------------

    await connectDB();

    // ------------------------------------------------
    // STEP 2: FIND AUST
    // ------------------------------------------------

    const institute =
      await Institute.findOne({
        name: {
          $regex:
            'Abbottabad University of Science and Technology',
          $options: 'i'
        }
      });

    if (!institute) {
      console.log('\nAUST was not found in MongoDB.');
      return;
    }

    console.log('\nAUST found in MongoDB:');
    console.log(institute.name);

    console.log('\nWebsite:');
    console.log(institute.website);

    // ------------------------------------------------
    // STEP 3: SHOW IMPORTANT EXISTING DATA
    // ------------------------------------------------

    console.log('\n======================================');
    console.log('EXISTING AUST DATA');
    console.log('======================================');

    console.log(
      JSON.stringify(
        {
          email:
            institute.email,

          admissionsContact:
            institute.admissionsContact,

          admissionStatus:
            institute.admissionStatus,

          admissionOpenDate:
            institute.admissionOpenDate,

          lastDateToApply:
            institute.lastDateToApply,

          lastDateToApplyDate:
            institute.lastDateToApplyDate,

          entryTestDate:
            institute.entryTestDate,

          scholarships:
            institute.scholarships
        },
        null,
        2
      )
    );

    // ------------------------------------------------
    // STEP 4: RUN GENERIC CRAWLER
    // ------------------------------------------------

    const crawlerResult =
      await crawlWebsite(
        institute.website
      );

    console.log('\n======================================');
    console.log('VALIDATED REGEX DATA');
    console.log('======================================');

    console.log(
      JSON.stringify(
        crawlerResult.extractedData,
        null,
        2
      )
    );

    // ------------------------------------------------
    // STEP 5: MAP REGEX DATA
    // ------------------------------------------------

    const mappedData =
      mapRegexDataToInstitute(
        crawlerResult.extractedData
      );

    console.log('\n======================================');
    console.log('MAPPED INSTITUTE DATA');
    console.log('======================================');

    console.log(
      JSON.stringify(
        mappedData,
        null,
        2
      )
    );

    // ------------------------------------------------
    // STEP 6: CREATE SAFE PREVIEW
    // ------------------------------------------------

    const preview =
      createSafeUpdatePreview(
        institute,
        mappedData
      );

    console.log('\n======================================');
    console.log('SAFE UPDATE PREVIEW');
    console.log('======================================');

    console.log(
      JSON.stringify(
        preview,
        null,
        2
      )
    );

    // ------------------------------------------------
    // FINAL SAFETY MESSAGE
    // ------------------------------------------------

    console.log('\n======================================');
    console.log('SAFE UPDATE PREVIEW TEST FINISHED');
    console.log('======================================');

    console.log(
      '\nTEST ONLY - MongoDB was NOT updated.'
    );

  } catch (error) {
    console.error('\n======================================');
    console.error('SAFE UPDATE PREVIEW TEST FAILED');
    console.error('======================================');

    console.error(error);
  } finally {
    // End this test process cleanly.
    process.exit(0);
  }
};


testSafeUpdatePreview();