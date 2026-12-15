require('dotenv').config();
const fs = require('fs');
const path = require('path');
const mongoose = require('mongoose');
const Institute = require('../../models/Institute');
const connectDB = require('../../config/db');
const {
  scrapeComsatsAbbottabad
} = require('../comsatsscrapper/comsatsScraper');
const {
  mapComsatsData
} = require('./mappers/comsatsMapper');
const {
  crawlWebsite
} = require('./genericWebsiteCrawler');
const {
  mapRegexDataToInstitute
} = require('./regex/regexDataMapper');
const {
  prepareSafeUpdateData,
  updateInstituteSafely,
  updateGenericInstituteSafely
} = require('./instituteUpdater');

class EducationCrawler {
  Institute = Institute;
  connectDB = connectDB;
  scrapeComsatsAbbottabad = scrapeComsatsAbbottabad;
  mapComsatsData = mapComsatsData;
  crawlWebsite = crawlWebsite;
  mapRegexDataToInstitute = mapRegexDataToInstitute;
  prepareSafeUpdateData = prepareSafeUpdateData;
  updateInstituteSafely = updateInstituteSafely;
  updateGenericInstituteSafely = updateGenericInstituteSafely;
  // EDUCATION CRAWLER
  //
  // COMSATS
  //   → dedicated COMSATS scraper
  //   → existing COMSATS updater
  //
  // Other institutes
  //   → generic website crawler
  //   → regex extraction
  //   → regex mapper
  //   → generic safe updater
  //
  // Generic safe updater:
  //   → adds missing fields only
  //   → preserves equivalent existing fields
  //   → blocks conflicts
  //   → does not automatically modify protected arrays
  //
  // SETTINGS
  // IMPORTANT:
  //
  // Keep TRUE until we intentionally perform
  // the controlled MongoDB live test.
  DRY_RUN = false;
  // Stores preview results for inspection.
  crawlerPreviewResults = [];
  // FALSE = all institutes may be processed.
  //
  // TRUE = only TEST_INSTITUTE_NAMES are processed.
  LIMITED_TEST_MODE = false;
  TEST_INSTITUTE_NAMES = [
    'Hazara University Mansehra'
  ];
  COMSATS_NAME = 'COMSATS University Islamabad, Abbottabad Campus';
  // SHARED / CENTRAL PORTALS
  SHARED_PORTAL_HOSTNAMES = new Set([
      'hed.gkp.pk',
      'biseatd.edu.pk'
    ]);
  // Small delay between websites.
  DELAY_BETWEEN_INSTITUTES_MS = 1500;

  // HELPER — DELAY
  delay(milliseconds) {

    return new Promise(
      (resolve) =>
        setTimeout(
          resolve,
          milliseconds
        )
    );
  }

  // HELPER — GET HOSTNAME
  getWebsiteHostname(website) {

    if (
      !website ||
      typeof website !== 'string'
    ) {
      return '';
    }


    let parseableUrl =
      website
        .trim()
        .toLowerCase();


    if (
      !parseableUrl.startsWith(
        'http://'
      ) &&
      !parseableUrl.startsWith(
        'https://'
      )
    ) {

      parseableUrl =
        `https://${parseableUrl}`;

    }


    try {

      const parsed =
        new URL(
          parseableUrl
        );


      let hostname =
        parsed.hostname
          .toLowerCase();


      if (
        hostname.startsWith(
          'www.'
        )
      ) {

        hostname =
          hostname.substring(4);

      }


      return hostname;

    } catch (error) {

      return '';

    }
  }

  // HELPER — SHARED PORTAL
  //
  // IMPORTANT:
  //
  // We block BOTH:
  //
  // hed.gkp.pk
  //
  // AND subdomains such as:
  //
  // admission.hed.gkp.pk
  // xyz.hed.gkp.pk
  //
  // This prevents central HED data from being assigned
  // to an individual college.
  isSharedPortal(website) {

    const hostname =
      this.getWebsiteHostname(
        website
      );


    if (!hostname) {
      return false;
    }


    return Array
      .from(
        this.SHARED_PORTAL_HOSTNAMES
      )
      .some(
        (portalHostname) =>

          hostname ===
            portalHostname ||

          hostname.endsWith(
            `.${portalHostname}`
          )
      );
  }

  // HELPER — NORMALIZE WEBSITE
  normalizeWebsite(website) {

    if (
      !website ||
      typeof website !== 'string'
    ) {
      return '';
    }


    let parseableUrl =
      website
        .trim()
        .toLowerCase();


    if (
      !parseableUrl.startsWith(
        'http://'
      ) &&
      !parseableUrl.startsWith(
        'https://'
      )
    ) {

      parseableUrl =
        `https://${parseableUrl}`;

    }


    try {

      const parsed =
        new URL(
          parseableUrl
        );


      let hostname =
        parsed.hostname
          .toLowerCase();


      if (
        hostname.startsWith(
          'www.'
        )
      ) {

        hostname =
          hostname.substring(4);

      }


      let pathname =
        parsed.pathname || '';


      pathname =
        pathname.replace(
          /\/+$/,
          ''
        );


      return `${hostname}${pathname}`;

    } catch (error) {

      return website
        .trim()
        .toLowerCase()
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

    }
  }

  // HELPER — PRINT OBJECT
  printObject(title, data) {

    console.log(
      `\n${title}`
    );


    console.log(
      JSON.stringify(
        data,
        null,
        2
      )
    );
  }

  // PROCESS COMSATS
  async processComsats(institute) {

    console.log(
      '\n======================================'
    );

    console.log(
      '[COMSATS] DEDICATED SCRAPER'
    );

    console.log(
      '======================================'
    );


    console.log(
      `[COMSATS] Institute: ${institute.name}`
    );


    console.log(
      `[COMSATS] Website: ${institute.website}`
    );


    // ------------------------------------------------
    // SCRAPE
    // ------------------------------------------------

    const scrapedData =
      await this.scrapeComsatsAbbottabad();


    this.printObject(
      '[COMSATS] SCRAPED DATA',
      scrapedData
    );


    // ------------------------------------------------
    // MAP
    // ------------------------------------------------

    const mappedData =
      this.mapComsatsData(
        scrapedData
      );


    this.printObject(
      '[COMSATS] MAPPED DATA',
      mappedData
    );


    // ------------------------------------------------
    // SAFETY FILTER
    // ------------------------------------------------

    const safeData =
      this.prepareSafeUpdateData(
        mappedData
      );


    this.printObject(
      '[COMSATS] SAFE DATA',
      safeData
    );


    // ------------------------------------------------
    // SAVE PREVIEW RESULT
    // ------------------------------------------------

    this.crawlerPreviewResults.push({

      institute:
        institute.name,

      website:
        institute.website,

      crawlerType:
        'comsats-dedicated',

      status:
        'success',

      scrapedData,

      mappedData,

      safeData

    });


    // ------------------------------------------------
    // NOTHING USEFUL
    // ------------------------------------------------

    if (
      Object.keys(
        safeData
      ).length === 0
    ) {

      console.log(
        '\n[COMSATS] No useful safe data found.'
      );

      return;
    }


    // ------------------------------------------------
    // DRY RUN
    // ------------------------------------------------

    if (this.DRY_RUN) {

      console.log(
        '\n[COMSATS] DRY RUN — MongoDB update blocked.'
      );

      console.log(
        '[COMSATS] The data above is only a preview.'
      );

      return;
    }


    // ------------------------------------------------
    // REAL COMSATS UPDATE
    // ------------------------------------------------

    console.log(
      '\n[COMSATS] Updating MongoDB safely...'
    );


    const updatedInstitute =
      await this.updateInstituteSafely(
        institute._id,
        safeData
      );


    if (updatedInstitute) {

      console.log(
        `[COMSATS] Updated: ${updatedInstitute.name}`
      );

    }
  }

  // PROCESS GENERIC INSTITUTE
  async processGenericInstitute(institute) {

      console.log(
        '\n======================================'
      );

      console.log(
        `[GENERIC] ${institute.name}`
      );

      console.log(
        '======================================'
      );


      console.log(
        `[GENERIC] Website: ${institute.website}`
      );


      // ------------------------------------------------
      // CRAWL + REGEX EXTRACTION
      // ------------------------------------------------

      const crawlerResult =
        await this.crawlWebsite(
          institute.website
        );


      const extractedData =
        crawlerResult &&
        crawlerResult.extractedData
          ? crawlerResult.extractedData
          : {};


      this.printObject(
        '[GENERIC] VALIDATED REGEX DATA',
        extractedData
      );


      if (
        Object.keys(
          extractedData
        ).length === 0
      ) {

        console.log(
          '\n[GENERIC] No useful regex data found.'
        );


        this.crawlerPreviewResults.push({

          institute:
            institute.name,

          website:
            institute.website,

          crawlerType:
            'generic',

          status:
            'no-data',

          extractedData: {}

        });


        return;
      }


      // ------------------------------------------------
      // MAP TO INSTITUTE SCHEMA
      // ------------------------------------------------

      const mappedData =
        this.mapRegexDataToInstitute(
          extractedData
        );


      this.printObject(
        '[GENERIC] MAPPED INSTITUTE DATA',
        mappedData
      );


      // ------------------------------------------------
      // SIMPLE SAFE DATA FOR PREVIEW
      // ------------------------------------------------

      const safeData =
        this.prepareSafeUpdateData(
          mappedData
        );


      this.printObject(
        '[GENERIC] SAFE DATA',
        safeData
      );


      // ------------------------------------------------
      // SAVE PREVIEW RESULT
      // ------------------------------------------------

      this.crawlerPreviewResults.push({

        institute:
          institute.name,

        website:
          institute.website,

        crawlerType:
          'generic',

        status:
          'success',

        extractedData,

        mappedData,

        safeData

      });


      if (
        Object.keys(
          safeData
        ).length === 0
      ) {

        console.log(
          '\n[GENERIC] Safety system rejected all extracted data.'
        );

        return;
      }


      // ------------------------------------------------
      // DRY RUN
      // ------------------------------------------------

      if (this.DRY_RUN) {

        console.log(
          '\n[GENERIC] DRY RUN — MongoDB update blocked.'
        );

        console.log(
          '[GENERIC] This is only a proposed update.'
        );

        return;
      }


      // ------------------------------------------------
      // LIVE GENERIC SAFE UPDATE
      // ------------------------------------------------
      //
      // IMPORTANT:
      //
      // Generic websites DO NOT use the COMSATS
      // updater.
      //
      // updateGenericInstituteSafely() compares
      // mapped crawler data with the existing
      // MongoDB institute.
      //
      // Only missing fields are written.
      //
      // Existing equivalent values are preserved.
      //
      // Existing conflicting values are preserved.
      //
      // Protected arrays are not automatically written.
      // ------------------------------------------------

      console.log(
        '\n[GENERIC] Running safe MongoDB comparison...'
      );


      const updateResult =
        await this.updateGenericInstituteSafely(
          institute._id,
          mappedData
        );


      if (
        updateResult &&
        updateResult.updated
      ) {

        console.log(
          `[GENERIC] Updated: ${institute.name}`
        );


        if (
          Array.isArray(
            updateResult.fieldsAdded
          )
        ) {

          console.log(
            `[GENERIC] Fields added: ${updateResult.fieldsAdded.join(', ')}`
          );

        }

      } else {

        console.log(
          `[GENERIC] No MongoDB changes required for: ${institute.name}`
        );

      }
    }

  // MAIN CRAWLER
  async runEducationCrawler() {

      try {

        console.log(
          '======================================'
        );

        console.log(
          'EDUCATION CRAWLER STARTED'
        );

        console.log(
          '======================================'
        );


        console.log(
          `\nMode: ${
            this.DRY_RUN
              ? 'DRY RUN / PREVIEW'
              : 'LIVE UPDATE'
          }`
        );


        if (this.DRY_RUN) {

          console.log(
            'MongoDB updates are BLOCKED.'
          );

        } else {

          console.log(
            'WARNING: MongoDB updates are ENABLED.'
          );

        }


        // ------------------------------------------------
        // CONNECT
        // ------------------------------------------------

        await this.connectDB();


        // ------------------------------------------------
        // READ INSTITUTES
        // ------------------------------------------------

        const institutes =
          await this.Institute.find({});


        console.log(
          `\nTotal institutes found: ${institutes.length}`
        );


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
        // LIMITED TEST SELECTION
        // ------------------------------------------------

        const institutesToProcess =
          this.LIMITED_TEST_MODE

            ? institutesWithWebsites.filter(
                (institute) =>
                  this.TEST_INSTITUTE_NAMES.includes(
                    institute.name
                  )
              )

            : institutesWithWebsites;


        console.log(
          `Institutes selected for this run: ${institutesToProcess.length}`
        );


        if (this.LIMITED_TEST_MODE) {

          console.log(
            '\nLIMITED TEST MODE ENABLED.'
          );

          console.log(
            'Only institutes listed in TEST_INSTITUTE_NAMES will be processed.'
          );

        }


        // ------------------------------------------------
        // TRACK DUPLICATE WEBSITES
        // ------------------------------------------------

        const processedWebsites =
          new Map();


        // ------------------------------------------------
        // PROCESS EACH INSTITUTE
        // ------------------------------------------------

        for (
          let index = 0;
          index <
            institutesToProcess.length;
          index += 1
        ) {

          const institute =
            institutesToProcess[
              index
            ];


          const website =
            institute.website.trim();


          console.log(
            '\n\n######################################'
          );

          console.log(
            `[${index + 1}/${institutesToProcess.length}] ${institute.name}`
          );

          console.log(
            '######################################'
          );


          // ------------------------------------------------
          // COMSATS
          // ------------------------------------------------

          if (
            institute.name ===
            this.COMSATS_NAME
          ) {

            try {

              await this.processComsats(
                institute
              );

            } catch (error) {

              console.error(
                '\n[COMSATS] Processing failed:',
                error.message
              );


              this.crawlerPreviewResults.push({

                institute:
                  institute.name,

                website:
                  institute.website,

                crawlerType:
                  'comsats-dedicated',

                status:
                  'failed',

                error:
                  error.message

              });

            }


            continue;
          }


          // ------------------------------------------------
          // SHARED PORTAL
          // ------------------------------------------------

          if (
            this.isSharedPortal(
              website
            )
          ) {

            console.log(
              '\n[SKIPPED] Shared/central portal.'
            );


            console.log(
              `[SKIPPED] Portal: ${this.getWebsiteHostname(website)}`
            );


            console.log(
              '[SKIPPED] Portal-level data will not be assigned to this institute.'
            );


            this.crawlerPreviewResults.push({

              institute:
                institute.name,

              website:
                institute.website,

              crawlerType:
                'generic',

              status:
                'skipped-shared-portal',

              portal:
                this.getWebsiteHostname(
                  website
                )

            });


            continue;
          }


          // ------------------------------------------------
          // DUPLICATE WEBSITE
          // ------------------------------------------------

          const normalizedWebsite =
            this.normalizeWebsite(
              website
            );


          if (
            processedWebsites.has(
              normalizedWebsite
            )
          ) {

            const originalInstitute =
              processedWebsites.get(
                normalizedWebsite
              );


            console.log(
              '\n[SKIPPED] Duplicate website.'
            );


            console.log(
              `[SKIPPED] Already processed for: ${originalInstitute}`
            );


            this.crawlerPreviewResults.push({

              institute:
                institute.name,

              website:
                institute.website,

              crawlerType:
                'generic',

              status:
                'skipped-duplicate',

              alreadyProcessedFor:
                originalInstitute

            });


            continue;
          }


          processedWebsites.set(
            normalizedWebsite,
            institute.name
          );


          // ------------------------------------------------
          // GENERIC CRAWLER
          // ------------------------------------------------

          try {

            await this.processGenericInstitute(
              institute
            );

          } catch (error) {

            console.error(
              '\n[GENERIC] Processing failed:',
              error.message
            );


            this.crawlerPreviewResults.push({

              institute:
                institute.name,

              website:
                institute.website,

              crawlerType:
                'generic',

              status:
                'failed',

              error:
                error.message

            });

          }


          // ------------------------------------------------
          // DELAY
          // ------------------------------------------------

          if (
            index <
            institutesToProcess.length - 1
          ) {

            await this.delay(
              this.DELAY_BETWEEN_INSTITUTES_MS
            );

          }
        }


        // ------------------------------------------------
        // SAVE PREVIEW / RUN RESULTS
        // ------------------------------------------------

        const previewFilePath =
          path.join(
            __dirname,
            'educationCrawlerPreview.json'
          );


        fs.writeFileSync(
          previewFilePath,

          JSON.stringify(
            {

              generatedAt:
                new Date().toISOString(),

              dryRun:
                this.DRY_RUN,

              totalResults:
                this.crawlerPreviewResults.length,

              results:
                this.crawlerPreviewResults

            },
            null,
            2
          ),

          'utf8'
        );


        console.log(
          `\nPreview results saved to:\n${previewFilePath}`
        );


        // ------------------------------------------------
        // FINISH
        // ------------------------------------------------

        console.log(
          '\n======================================'
        );

        console.log(
          'EDUCATION CRAWLER FINISHED'
        );

        console.log(
          '======================================'
        );


        if (this.DRY_RUN) {

          console.log(
            '\nDRY RUN COMPLETE.'
          );

          console.log(
            'MongoDB institute data was NOT updated.'
          );

        } else {

          console.log(
            '\nLIVE UPDATE RUN COMPLETE.'
          );

        }


      } catch (error) {

        console.error(
          '\nEducation crawler failed:',
          error.message
        );

      } finally {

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
    }
}

const instance = new EducationCrawler();

if (
  require.main === module
) {

  instance.runEducationCrawler();

}

module.exports = {
  runEducationCrawler: instance.runEducationCrawler.bind(instance),
};
