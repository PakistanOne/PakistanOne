require('dotenv').config();
const {
  discoverAbbottabadHospitals,
} = require('../crawlers/HospitalDiscoveryCrawler');
const {
  discoverClinicSources,
} = require('../crawlers/ClinicSourceDiscovery');
const {
  discoverOfficialWebsite,
} = require('../crawlers/OfficialWebsiteDiscovery');

class TestOfficialWebsiteDiscovery {
  discoverAbbottabadHospitals = discoverAbbottabadHospitals;
  discoverClinicSources = discoverClinicSources;
  discoverOfficialWebsite = discoverOfficialWebsite;

  // MAIN TEST
  async run() {
    try {
      console.log('');
      console.log('======================================');
      console.log('OFFICIAL WEBSITE DISCOVERY TEST');
      console.log('======================================');


      // =================================================
      // STEP 1
      // Discover Abbottabad hospitals automatically
      // =================================================

      console.log('');
      console.log(
        'STEP 1: Discovering Abbottabad hospitals...'
      );

      const hospitals =
        await this.discoverAbbottabadHospitals();

      console.log('');
      console.log(
        `Total hospitals discovered: ${hospitals.length}`
      );


      // =================================================
      // STEP 2
      // Process every hospital automatically
      // =================================================

      const results = [];


      for (
        let index = 0;
        index < hospitals.length;
        index++
      ) {
        const hospital = hospitals[index];

        console.log('');
        console.log('======================================');
        console.log(
          `[${index + 1}/${hospitals.length}] ${hospital.name}`
        );
        console.log('======================================');

        console.log(
          `Address: ${hospital.address || 'Not available'}`
        );

        console.log(
          `District: ${hospital.district || 'Abbottabad'}`
        );


        try {

          // =============================================
          // A. Discover online portal/source pages
          // =============================================

          console.log('');
          console.log(
            'Finding verified online source pages...'
          );

          const sourceResult =
            await this.discoverClinicSources({
              facilityId:
                hospital.facilityId,

              name:
                hospital.name,

              city:
                hospital.city || 'Abbottabad',

              district:
                hospital.district || 'Abbottabad',

              address:
                hospital.address,

              category:
                'hospital',
            });


          // =============================================
          // B. IMPORTANT FIX
          //
          // ClinicSourceDiscovery already returns:
          //
          // sourceResult.verifiedSourceUrls
          //
          // Therefore we use that directly.
          //
          // We DO NOT recursively collect URLs.
          // We DO NOT use rejected URLs.
          // =============================================

          const verifiedSourceUrls =
            Array.isArray(
              sourceResult?.verifiedSourceUrls
            )
              ? sourceResult.verifiedSourceUrls
              : [];


          console.log('');
          console.log(
            `Verified source URLs passed to website discovery: ${verifiedSourceUrls.length}`
          );


          if (verifiedSourceUrls.length > 0) {

            for (
              const url of verifiedSourceUrls
            ) {
              console.log(
                `   ✓ ${url}`
              );
            }

          } else {

            console.log(
              '   No verified portal source available.'
            );
          }


          // =============================================
          // C. Discover official website
          // =============================================

          console.log('');
          console.log(
            'Searching for official hospital website...'
          );

          const websiteResult =
            await this.discoverOfficialWebsite({
              hospital,

              sourceUrls:
                verifiedSourceUrls,
            });


          // =============================================
          // D. Store test result
          // =============================================

          const discoveredWebsite =
            websiteResult?.website ||
            null;


          if (discoveredWebsite) {

            console.log('');
            console.log(
              `✅ Official website discovered: ${discoveredWebsite}`
            );

          } else {

            console.log('');
            console.log(
              '⚠️ Official website not discovered.'
            );
          }


          results.push({
            hospital:
              hospital.name,

            address:
              hospital.address || null,

            verifiedSources:
              verifiedSourceUrls.length,

            website:
              discoveredWebsite,

            success:
              Boolean(discoveredWebsite),
          });


        } catch (error) {

          console.log('');
          console.log(
            `⚠️ Hospital processing failed: ${error.message}`
          );


          results.push({
            hospital:
              hospital.name,

            address:
              hospital.address || null,

            verifiedSources:
              0,

            website:
              null,

            success:
              false,

            error:
              error.message,
          });
        }
      }


      // =================================================
      // FINAL SUMMARY
      // =================================================

      console.log('');
      console.log('');
      console.log('======================================');
      console.log('FINAL WEBSITE DISCOVERY SUMMARY');
      console.log('======================================');


      let websitesFound = 0;
      let totalVerifiedSources = 0;


      for (const result of results) {

        console.log('');
        console.log(
          `Hospital: ${result.hospital}`
        );

        console.log(
          `Verified sources: ${result.verifiedSources}`
        );

        console.log(
          `Official website: ${
            result.website ||
            'NOT FOUND'
          }`
        );


        totalVerifiedSources +=
          result.verifiedSources;


        if (result.success) {
          websitesFound++;
        }
      }


      console.log('');
      console.log('======================================');
      console.log('TEST TOTALS');
      console.log('======================================');

      console.log(
        `Total hospitals: ${results.length}`
      );

      console.log(
        `Total verified portal sources: ${totalVerifiedSources}`
      );

      console.log(
        `Official websites discovered: ${websitesFound}`
      );

      console.log(
        `Official websites not discovered: ${
          results.length -
          websitesFound
        }`
      );

      console.log('======================================');


      // =================================================
      // IMPORTANT
      // This is only a test.
      // MongoDB is NOT changed here.
      // =================================================

      console.log('');
      console.log(
        'ℹ️ This was a discovery test only.'
      );

      console.log(
        'ℹ️ MongoDB was NOT changed.'
      );


    } catch (error) {

      console.error('');
      console.error('======================================');
      console.error('TEST FAILED');
      console.error('======================================');

      console.error(
        error.stack ||
        error.message
      );

      process.exitCode = 1;
    }
  }
}

const instance = new TestOfficialWebsiteDiscovery();

// RUN
instance.run();
