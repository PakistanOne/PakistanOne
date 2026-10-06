const {
  fetchWebsiteHtml,
  convertHtmlToText
} = require('./genericWebsiteCrawler');

// --------------------------------------------------
// AUST TEXT DEBUG TEST
// --------------------------------------------------
//
// PURPOSE:
//
// Download the AUST Fall 2026 admission page
// and show us the actual text that our crawler sees.
//
// This file:
//
// - DOES NOT connect to MongoDB
// - DOES NOT update MongoDB
// - DOES NOT change the main crawler
//
// It is only for debugging our regex templates.
// --------------------------------------------------

const testAustText = async () => {
  try {
    console.log('======================================');
    console.log('AUST TEXT TEST STARTED');
    console.log('======================================');

    const url =
      'https://aust.edu.pk/admission-open-fall-2026/';

    console.log('\nDownloading:');
    console.log(url);

    // ----------------------------------------------
    // STEP 1: DOWNLOAD HTML
    // ----------------------------------------------

    const html =
      await fetchWebsiteHtml(url);

    console.log(
      '\nAUST page downloaded successfully.'
    );

    // ----------------------------------------------
    // STEP 2: CONVERT HTML TO TEXT
    // ----------------------------------------------

    const websiteText =
      convertHtmlToText(html);

    console.log(
      `\nTotal text characters: ${websiteText.length}`
    );

    // ----------------------------------------------
    // STEP 3: PRINT WEBSITE TEXT
    // ----------------------------------------------

    console.log('\n======================================');
    console.log('AUST PAGE TEXT');
    console.log('======================================\n');

    console.log(websiteText);

    console.log('\n======================================');
    console.log('AUST TEXT TEST FINISHED');
    console.log('======================================');

    console.log(
      '\nTEST ONLY - Nothing was written to MongoDB.'
    );
  } catch (error) {
    console.error(
      '\nAUST text test failed:',
      error.message
    );
  }
};

testAustText();