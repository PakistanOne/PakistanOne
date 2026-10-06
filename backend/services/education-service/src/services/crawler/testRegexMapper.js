const {
  crawlWebsite
} = require('./genericWebsiteCrawler');

const {
  mapRegexDataToInstitute
} = require('./regex/regexDataMapper');


// --------------------------------------------------
// REGEX MAPPER TEST
// --------------------------------------------------
//
// PURPOSE:
//
// 1. Crawl AUST website
// 2. Extract information using generic regex
// 3. Validate extracted information
// 4. Map it to Institute schema fields
// 5. SHOW us the proposed MongoDB data
//
// IMPORTANT:
//
// THIS FILE DOES NOT CONNECT TO MONGODB.
//
// THIS FILE DOES NOT UPDATE MONGODB.
//
// It is only a test.
// --------------------------------------------------


const testRegexMapper = async () => {
  console.log('======================================');
  console.log('REGEX MAPPER TEST STARTED');
  console.log('======================================');

  const website =
    'https://admissions.hu.edu.pk';

  console.log('\nTesting website:');
  console.log(website);

  try {

    // ------------------------------------------------
    // STEP 1: RUN GENERIC CRAWLER
    // ------------------------------------------------

    const crawlerResult =
      await crawlWebsite(website);


    // ------------------------------------------------
    // STEP 2: GET VALIDATED REGEX DATA
    // ------------------------------------------------

    const validatedData =
      crawlerResult.extractedData;


    console.log('\n======================================');
    console.log('VALIDATED REGEX DATA');
    console.log('======================================');

    console.log(
      JSON.stringify(
        validatedData,
        null,
        2
      )
    );


    // ------------------------------------------------
    // STEP 3: MAP TO INSTITUTE SCHEMA
    // ------------------------------------------------

    const mappedData =
      mapRegexDataToInstitute(
        validatedData
      );


    console.log('\n======================================');
    console.log('PROPOSED INSTITUTE UPDATE');
    console.log('======================================');

    console.log(
      JSON.stringify(
        mappedData,
        null,
        2
      )
    );


    // ------------------------------------------------
    // STEP 4: SAFETY MESSAGE
    // ------------------------------------------------

    console.log('\n======================================');
    console.log('REGEX MAPPER TEST FINISHED');
    console.log('======================================');

    console.log(
      '\nTEST ONLY - Nothing was written to MongoDB.'
    );

  } catch (error) {

    console.error('\n======================================');
    console.error('REGEX MAPPER TEST FAILED');
    console.error('======================================');

    console.error(
      error.message
    );
  }
};


// --------------------------------------------------
// RUN TEST
// --------------------------------------------------

testRegexMapper();