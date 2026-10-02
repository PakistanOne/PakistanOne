const {
  crawlWebsite
} = require('./genericWebsiteCrawler');

// --------------------------------------------------
// TEST GENERIC REGEX CRAWLER
// --------------------------------------------------
//
// This file is ONLY for testing.
//
// It:
// 1. Visits the AUST website.
// 2. Converts the homepage HTML to text.
// 3. Runs our regex templates.
// 4. Prints whatever it finds.
//
// It DOES NOT:
// - connect to MongoDB
// - change MongoDB
// - change any institute data
// --------------------------------------------------

const testGenericCrawler = async () => {
  try {
    console.log('======================================');
    console.log('Generic crawler test started');
    console.log('======================================');

    const testUrl = 'https://tameeriwattan.edu.pk';

    console.log(`\nTesting website: ${testUrl}\n`);

    const result = await crawlWebsite(testUrl);

    console.log('\n======================================');
    console.log('REGEX EXTRACTION RESULT');
    console.log('======================================');

    console.log(
      JSON.stringify(result.extractedData, null, 2)
    );

    console.log('\n======================================');
    console.log('Generic crawler test finished');
    console.log('======================================');

    console.log(
      '\nTEST ONLY - Nothing was written to MongoDB.'
    );
  } catch (error) {
    console.error(
      '\nGeneric crawler test failed:',
      error.message
    );
  }
};

testGenericCrawler();