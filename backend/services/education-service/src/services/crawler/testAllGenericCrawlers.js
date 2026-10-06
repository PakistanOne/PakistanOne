require('dotenv').config();

const mongoose = require('mongoose');
const fs = require('fs');
const path = require('path');

const Institute = require('../../models/Institute');
const connectDB = require('../../config/db');

const {
  crawlWebsite
} = require('./genericWebsiteCrawler');


// --------------------------------------------------
// GENERIC CRAWLER BATCH TEST
// --------------------------------------------------
//
// TEST ONLY.
//
// This file:
//
// 1. Reads institutes from MongoDB.
// 2. Skips COMSATS Abbottabad.
// 3. Avoids crawling duplicate/shared websites.
// 4. Runs the generic regex crawler.
// 5. Saves results to a JSON file.
// 6. NEVER updates MongoDB.
//
// --------------------------------------------------


// --------------------------------------------------
// SETTINGS
// --------------------------------------------------

const COMSATS_NAME =
  'COMSATS University Islamabad, Abbottabad Campus';
// --------------------------------------------------
// SHARED / CENTRAL PORTALS
// --------------------------------------------------
//
// These websites represent a department, board,
// central portal, or multiple institutes.
//
// Data extracted from them must NOT automatically
// be treated as belonging to one specific institute.
//
// Add more domains here later if the batch test
// reveals additional shared portals.
//

const SHARED_PORTAL_HOSTNAMES = new Set([
  'hed.gkp.pk',
  'biseatd.edu.pk'
]);

// Wait between DIFFERENT websites.

const DELAY_BETWEEN_INSTITUTES_MS = 1500;


// Result file.
//
// It will be created in the same crawler folder.

const RESULTS_FILE = path.join(
  __dirname,
  'genericCrawlerResults.json'
);


// --------------------------------------------------
// HELPER — DELAY
// --------------------------------------------------

const delay = (milliseconds) => {
  return new Promise(
    (resolve) =>
      setTimeout(
        resolve,
        milliseconds
      )
  );
};


// --------------------------------------------------
// HELPER — CHECK EXTRACTED DATA
// --------------------------------------------------

const hasExtractedData = (data) => {
  return (
    data &&
    typeof data === 'object' &&
    !Array.isArray(data) &&
    Object.keys(data).length > 0
  );
};


// --------------------------------------------------
// HELPER — GET FOUND FIELDS
// --------------------------------------------------

const getFoundFields = (data) => {
  if (!hasExtractedData(data)) {
    return [];
  }

  return Object.keys(data);
};


// --------------------------------------------------
// HELPER — NORMALIZE WEBSITE
// --------------------------------------------------
//
// These should be considered the same:
//
// https://hed.gkp.pk
// https://hed.gkp.pk/
// http://hed.gkp.pk
// www.hed.gkp.pk
//
// We normalize them before duplicate checking.
//
// IMPORTANT:
//
// We preserve meaningful paths.
//
// Example:
//
// https://example.com/college-a
//
// is NOT considered the same as:
//
// https://example.com/college-b
//
// --------------------------------------------------

const normalizeWebsite = (website) => {

  if (
    !website ||
    typeof website !== 'string'
  ) {
    return '';
  }


  let normalized =
    website
      .trim()
      .toLowerCase();


  // Add protocol temporarily if missing,
  // so URL parsing works.

  let parseableUrl =
    normalized;


  if (
    !parseableUrl.startsWith('http://') &&
    !parseableUrl.startsWith('https://')
  ) {
    parseableUrl =
      `https://${parseableUrl}`;
  }


  try {

    const parsed =
      new URL(parseableUrl);


    let hostname =
      parsed.hostname
        .toLowerCase();


    // Remove www.

    if (
      hostname.startsWith('www.')
    ) {
      hostname =
        hostname.substring(4);
    }


    // Preserve path because different paths may
    // represent different institute pages.

    let pathname =
      parsed.pathname || '';


    // Remove trailing slashes.

    pathname =
      pathname.replace(
        /\/+$/,
        ''
      );


    return `${hostname}${pathname}`;

  } catch (error) {

    // Fallback if URL is malformed.

    normalized =
      normalized
        .replace(
          /^https?:\/\//,
          ''
        )
        .replace(
          /^www\./,
          ''
        )
        .replace(
          /\/+$/,
          ''
        );


    return normalized;

  }
};

// --------------------------------------------------
// HELPER — CHECK SHARED PORTAL
// --------------------------------------------------

const getWebsiteHostname = (website) => {

  if (
    !website ||
    typeof website !== 'string'
  ) {
    return '';
  }

  let parseableUrl =
    website.trim().toLowerCase();

  if (
    !parseableUrl.startsWith('http://') &&
    !parseableUrl.startsWith('https://')
  ) {
    parseableUrl =
      `https://${parseableUrl}`;
  }

  try {

    const parsed =
      new URL(parseableUrl);

    let hostname =
      parsed.hostname.toLowerCase();

    if (
      hostname.startsWith('www.')
    ) {
      hostname =
        hostname.substring(4);
    }

    return hostname;

  } catch (error) {

    return '';

  }
};


const isSharedPortal = (website) => {

  const hostname =
    getWebsiteHostname(website);

  return SHARED_PORTAL_HOSTNAMES.has(
    hostname
  );
};
// --------------------------------------------------
// HELPER — SAVE RESULTS
// --------------------------------------------------
//
// Saves after EVERY institute.
//
// Therefore if the script is manually stopped,
// results from completed institutes remain available.
//
// --------------------------------------------------

const saveResults = (
  results,
  metadata = {}
) => {

  const output = {

    generatedAt:
      new Date().toISOString(),

    testMode: true,

    mongoDbUpdated: false,

    ...metadata,

    results

  };


  fs.writeFileSync(
    RESULTS_FILE,
    JSON.stringify(
      output,
      null,
      2
    ),
    'utf8'
  );
};


// --------------------------------------------------
// HELPER — BUILD FIELD COVERAGE
// --------------------------------------------------

const buildFieldCoverage = (
  results
) => {

  const fieldCoverage = {};


  results.forEach(
    (result) => {

      if (
        !Array.isArray(
          result.foundFields
        )
      ) {
        return;
      }


      result.foundFields.forEach(
        (fieldName) => {

          if (
            !fieldCoverage[fieldName]
          ) {
            fieldCoverage[fieldName] = 0;
          }


          fieldCoverage[fieldName] += 1;

        }
      );

    }
  );


  return fieldCoverage;
};


// --------------------------------------------------
// MAIN TEST
// --------------------------------------------------

const testAllGenericCrawlers =
  async () => {

    const results = [];


    // Tracks websites already crawled.

    const crawledWebsites =
      new Map();


    try {

      console.log(
        '======================================'
      );

      console.log(
        'GENERIC CRAWLER BATCH TEST STARTED'
      );

      console.log(
        '======================================'
      );


      // ------------------------------------------------
      // CONNECT TO MONGODB
      // ------------------------------------------------

      await connectDB();


      // ------------------------------------------------
      // READ ALL INSTITUTES
      // ------------------------------------------------

      const institutes =
        await Institute.find({});
        console.log('\nHAZARA NAME CHECK:');

institutes
  .filter(
    (institute) =>
      institute.name &&
      institute.name
        .toLowerCase()
        .includes('hazara')
  )
  .forEach(
    (institute) => {
      console.log(
        `- "${institute.name}"`
      );
    }
  );


      console.log(
        `\nTotal institutes in MongoDB: ${institutes.length}`
      );


      // ------------------------------------------------
      // KEEP INSTITUTES WITH WEBSITES
      // ------------------------------------------------

      const institutesWithWebsites =
        institutes.filter(
          (institute) =>
            institute.website &&
            typeof institute.website ===
              'string' &&
            institute.website.trim() !== ''
        );


      console.log(
        `Institutes with websites: ${institutesWithWebsites.length}`
      );


      // ------------------------------------------------
      // SKIP COMSATS
      // ------------------------------------------------

      const institutesToTest =
        institutesWithWebsites.filter(
          (institute) =>
            institute.name !==
            COMSATS_NAME
        );


      console.log(
        `Institutes selected: ${institutesToTest.length}`
      );


      console.log(
        '\nCOMSATS skipped because it already has a dedicated scraper.'
      );


      console.log(
        '\nTEST MODE ONLY.'
      );

      console.log(
        'MongoDB will NOT be updated.'
      );


      console.log(
        `\nResults file:\n${RESULTS_FILE}\n`
      );


      // Initial empty file.

      saveResults(
        results,
        {
          totalInstitutes:
            institutesToTest.length,

          completedInstitutes: 0
        }
      );


      // ------------------------------------------------
      // PROCESS EACH INSTITUTE
      // ------------------------------------------------

      for (
        let index = 0;
        index < institutesToTest.length;
        index += 1
      ) {

        const institute =
          institutesToTest[index];


        const instituteName =
          institute.name ||
          'Unknown Institute';


        const website =
          institute.website.trim();


        const normalizedWebsite =
          normalizeWebsite(
            website
          );


        console.log(
          '\n======================================'
        );

        console.log(
          `[${index + 1}/${institutesToTest.length}] ${instituteName}`
        );

        console.log(
          '======================================'
        );

        console.log(
          `Website: ${website}`
        );


        // ------------------------------------------------
        // DUPLICATE / SHARED WEBSITE CHECK
        // ------------------------------------------------
// ------------------------------------------------
// SHARED / CENTRAL PORTAL CHECK
// ------------------------------------------------

if (
  isSharedPortal(
    website
  )
) {

  const portalHostname =
    getWebsiteHostname(
      website
    );

  console.log(
    'SKIPPED: Shared/central portal.'
  );

  console.log(
    `Portal: ${portalHostname}`
  );

  console.log(
    'Portal-level data cannot safely be treated as institute-specific data.'
  );


  results.push({

    name:
      instituteName,

    website,

    normalizedWebsite,

    status:
      'skipped_shared_portal',

    success: false,

    skipped: true,

    reason:
      'Shared/central portal. Extracted data cannot safely be assigned to this specific institute.',

    sharedPortal:
      portalHostname,

    extractedData: {},

    foundFields: [],

    fieldCount: 0

  });


  saveResults(
    results,
    {
      totalInstitutes:
        institutesToTest.length,

      completedInstitutes:
        results.length
    }
  );


  continue;
}
        if (
          crawledWebsites.has(
            normalizedWebsite
          )
        ) {

          const originalInstitute =
            crawledWebsites.get(
              normalizedWebsite
            );


          console.log(
            'SKIPPED: Duplicate/shared website.'
          );

          console.log(
            `Already crawled for: ${originalInstitute}`
          );


          results.push({

            name:
              instituteName,

            website,

            normalizedWebsite,

            status:
              'skipped_duplicate',

            success: false,

            skipped: true,

            reason:
              'Duplicate/shared website. Portal data cannot safely be treated as institute-specific data.',

            duplicateOf:
              originalInstitute,

            extractedData: {},

            foundFields: [],

            fieldCount: 0

          });


          saveResults(
            results,
            {
              totalInstitutes:
                institutesToTest.length,

              completedInstitutes:
                results.length
            }
          );


          continue;
        }


        // ------------------------------------------------
        // MARK WEBSITE AS SEEN
        // ------------------------------------------------
        //
        // We mark it BEFORE crawling.
        //
        // Therefore if the URL is dead, another
        // institute using exactly the same dead URL
        // will not waste time trying it again.
        //
        // ------------------------------------------------

        crawledWebsites.set(
          normalizedWebsite,
          instituteName
        );


        // ------------------------------------------------
        // RUN GENERIC CRAWLER
        // ------------------------------------------------

        try {

          const crawlerResult =
            await crawlWebsite(
              website
            );


          const extractedData =
            crawlerResult &&
            crawlerResult.extractedData
              ? crawlerResult.extractedData
              : {};


          const foundFields =
            getFoundFields(
              extractedData
            );


          console.log(
            '\nEXTRACTED DATA:'
          );


          if (
            hasExtractedData(
              extractedData
            )
          ) {

            console.log(
              JSON.stringify(
                extractedData,
                null,
                2
              )
            );


            console.log(
              `Fields: ${foundFields.join(', ')}`
            );

          } else {

            console.log(
              'No useful regex data found.'
            );

          }


          results.push({

            name:
              instituteName,

            website,

            normalizedWebsite,

            status:
              'completed',

            success: true,

            skipped: false,

            extractedData,

            foundFields,

            fieldCount:
              foundFields.length

          });


        } catch (error) {

          console.log(
            '\nCRAWLER FAILED'
          );

          console.log(
            error.message
          );


          results.push({

            name:
              instituteName,

            website,

            normalizedWebsite,

            status:
              'failed',

            success: false,

            skipped: false,

            extractedData: {},

            foundFields: [],

            fieldCount: 0,

            error:
              error.message

          });

        }


        // ------------------------------------------------
        // SAVE PROGRESS IMMEDIATELY
        // ------------------------------------------------

        saveResults(
          results,
          {
            totalInstitutes:
              institutesToTest.length,

            completedInstitutes:
              results.length
          }
        );


        console.log(
          'Progress saved to genericCrawlerResults.json'
        );


        // ------------------------------------------------
        // WAIT BEFORE NEXT WEBSITE
        // ------------------------------------------------

        if (
          index <
          institutesToTest.length - 1
        ) {

          console.log(
            `Waiting ${DELAY_BETWEEN_INSTITUTES_MS}ms...`
          );


          await delay(
            DELAY_BETWEEN_INSTITUTES_MS
          );

        }
      }


      // ------------------------------------------------
      // FINAL STATISTICS
      // ------------------------------------------------

      const completed =
        results.filter(
          (result) =>
            result.status ===
            'completed'
        );


      const failed =
        results.filter(
          (result) =>
            result.status ===
            'failed'
        );


      const skippedDuplicates =
        results.filter(
          (result) =>
            result.status ===
            'skipped_duplicate'
        );
const skippedSharedPortals =
  results.filter(
    (result) =>
      result.status ===
      'skipped_shared_portal'
  );

      const withData =
        completed.filter(
          (result) =>
            result.fieldCount > 0
        );


      const withoutData =
        completed.filter(
          (result) =>
            result.fieldCount === 0
        );


      const fieldCoverage =
        buildFieldCoverage(
          results
        );


      // ------------------------------------------------
      // FINAL SAVE WITH SUMMARY
      // ------------------------------------------------

      const finalOutput = {

        generatedAt:
          new Date().toISOString(),

        testMode: true,

        mongoDbUpdated: false,

        summary: {

          institutesSelected:
            institutesToTest.length,

          uniqueWebsitesCrawled:
            completed.length +
            failed.length,

          crawlerCompleted:
            completed.length,

          crawlerFailed:
            failed.length,

         duplicateWebsitesSkipped:
  skippedDuplicates.length,

sharedPortalsSkipped:
  skippedSharedPortals.length,

          institutesWithExtractedData:
            withData.length,

          institutesWithoutExtractedData:
            withoutData.length,

          fieldCoverage

        },

        results

      };


      fs.writeFileSync(
        RESULTS_FILE,
        JSON.stringify(
          finalOutput,
          null,
          2
        ),
        'utf8'
      );


      // ------------------------------------------------
      // SMALL TERMINAL SUMMARY
      // ------------------------------------------------

      console.log(
        '\n\n======================================'
      );

      console.log(
        'BATCH TEST SUMMARY'
      );

      console.log(
        '======================================'
      );


      console.log(
        `Institutes selected: ${institutesToTest.length}`
      );

      console.log(
        `Unique websites crawled: ${completed.length + failed.length}`
      );

      console.log(
        `Crawler completed: ${completed.length}`
      );

      console.log(
        `Crawler failed: ${failed.length}`
      );

      console.log(
  `Duplicate websites skipped: ${skippedDuplicates.length}`
);

console.log(
  `Shared portals skipped: ${skippedSharedPortals.length}`
);

      console.log(
        `Institutes with extracted data: ${withData.length}`
      );

      console.log(
        `Institutes with no extracted data: ${withoutData.length}`
      );


      console.log(
        '\nFIELD COVERAGE:'
      );


      if (
        Object.keys(
          fieldCoverage
        ).length === 0
      ) {

        console.log(
          'No fields extracted.'
        );

      } else {

        Object.entries(
          fieldCoverage
        )
          .sort(
            (a, b) =>
              b[1] - a[1]
          )
          .forEach(
            ([fieldName, count]) => {

              console.log(
                `${fieldName}: ${count}`
              );

            }
          );

      }


      // ------------------------------------------------
      // FAILED WEBSITES
      // ------------------------------------------------

      if (
        failed.length > 0
      ) {

        console.log(
          '\nFAILED WEBSITES:'
        );


        failed.forEach(
          (result) => {

            console.log(
              `- ${result.name}`
            );

            console.log(
              `  ${result.website}`
            );

            console.log(
              `  ${result.error}`
            );

          }
        );

      }


      console.log(
        '\n======================================'
      );

      console.log(
        'GENERIC CRAWLER BATCH TEST FINISHED'
      );

      console.log(
        '======================================'
      );


      console.log(
        '\nTEST ONLY - MongoDB was NOT updated.'
      );


      console.log(
        '\nComplete results saved to:'
      );

      console.log(
        RESULTS_FILE
      );


    } catch (error) {

      console.error(
        '\nBatch test failed:',
        error.message
      );


      // Save whatever results we have even if
      // an unexpected batch-level error occurs.

      try {

        saveResults(
          results,
          {
            batchError:
              error.message,

            completedInstitutes:
              results.length
          }
        );


        console.log(
          '\nPartial results were saved.'
        );

      } catch (
        saveError
      ) {

        console.error(
          'Could not save partial results:',
          saveError.message
        );

      }


    } finally {

      // ------------------------------------------------
      // CLOSE MONGODB CONNECTION
      // ------------------------------------------------

      try {

        await mongoose.connection.close();


        console.log(
          '\nMongoDB connection closed.'
        );

      } catch (error) {

        console.log(
          '\nCould not close MongoDB connection cleanly:',
          error.message
        );

      }

    }
  };


// --------------------------------------------------
// RUN DIRECTLY
// --------------------------------------------------

if (
  require.main === module
) {
  testAllGenericCrawlers();
}


// --------------------------------------------------
// EXPORT
// --------------------------------------------------

module.exports = {
  testAllGenericCrawlers
};