const {
  crawlKPHCCClinics,
  toHealthFacilityData,
} = require('../crawlers/KPHCCClinicCrawler');
const {
  discoverClinicSources,
} = require('../crawlers/ClinicSourceDiscovery');

class TestClinicSourceDiscovery {
  crawlKPHCCClinics = crawlKPHCCClinics;
  toHealthFacilityData = toHealthFacilityData;
  discoverClinicSources = discoverClinicSources;

  async testAllClinicSourceDiscovery() {
    console.log('\n======================================');
    console.log('ALL CLINICS SOURCE DISCOVERY TEST');
    console.log('======================================');

    try {
      // ==========================================
      // STEP 1: FETCH KPHCC CLINICS
      // ==========================================

      console.log(
        '\nFetching Abbottabad clinics automatically from KPHCC...'
      );

      const rawClinics = await this.crawlKPHCCClinics({
        city: 'Abbottabad',
        maxPages: 30,
      });

      if (!rawClinics.length) {
        console.log('\nNo clinics found.');
        return;
      }

      const clinics = rawClinics.map(
        this.toHealthFacilityData
      );

      console.log(
        `\nTotal KPHCC clinics: ${clinics.length}`
      );

      // ==========================================
      // STEP 2: DISCOVER SOURCES FOR EVERY CLINIC
      // ==========================================

      const results = [];

      for (
        let index = 0;
        index < clinics.length;
        index++
      ) {
        const clinic = clinics[index];

        console.log('\n');
        console.log('######################################');
        console.log(
          `CLINIC ${index + 1} OF ${clinics.length}`
        );
        console.log('######################################');

        console.log(`Name: ${clinic.name}`);
        console.log(`City: ${clinic.city}`);
        console.log(
          `Address: ${clinic.address || 'Not available'}`
        );

        try {
          const discovery =
            await this.discoverClinicSources(clinic);

          results.push({
            clinic,
            discovery,
            error: null,
          });
        } catch (error) {
          console.error(
            `\n❌ Discovery failed: ${error.message}`
          );

          results.push({
            clinic,
            discovery: null,
            error: error.message,
          });
        }
      }

      // ==========================================
      // STEP 3: SUMMARY
      // ==========================================

      const matched = results.filter(
        result =>
          result.discovery &&
          result.discovery.verifiedSourceUrls &&
          result.discovery.verifiedSourceUrls.length > 0
      );

      const unmatched = results.filter(
        result =>
          !result.discovery ||
          !result.discovery.verifiedSourceUrls ||
          result.discovery.verifiedSourceUrls.length === 0
      );

      const failed = results.filter(
        result => result.error
      );

      console.log('\n\n======================================');
      console.log('FINAL DISCOVERY SUMMARY');
      console.log('======================================');

      console.log(
        `Total KPHCC clinics checked: ${results.length}`
      );

      console.log(
        `Clinics with verified external source: ${matched.length}`
      );

      console.log(
        `Clinics with no verified external source: ${unmatched.length}`
      );

      console.log(
        `Discovery errors: ${failed.length}`
      );

      // ==========================================
      // MATCHED CLINICS
      // ==========================================

      console.log('\n======================================');
      console.log('MATCHED CLINICS');
      console.log('======================================');

      if (!matched.length) {
        console.log(
          'No verified external sources were found.'
        );
      } else {
        matched.forEach(
          (result, index) => {
            console.log(
              `\n${index + 1}. ${result.clinic.name}`
            );

            console.log(
              `   Address: ${
                result.clinic.address ||
                'Not available'
              }`
            );

            result.discovery.verifiedSources.forEach(
              source => {
                console.log(
                  `   ✓ ${source.portal}`
                );

                console.log(
                  `     ${source.url}`
                );

                console.log(
                  `     Verification score: ${source.score}`
                );

                console.log(
                  `     Evidence: ${
                    source.reasons?.length
                      ? source.reasons.join(', ')
                      : 'None'
                  }`
                );
              }
            );
          }
        );
      }

      // ==========================================
      // UNMATCHED CLINICS
      // ==========================================

      console.log('\n======================================');
      console.log('NO VERIFIED EXTERNAL SOURCE');
      console.log('======================================');

      unmatched.forEach(
        (result, index) => {
          console.log(
            `${index + 1}. ${result.clinic.name}`
          );
        }
      );

      // ==========================================
      // SAFETY CHECK
      // ==========================================

      const wrongCityResults = matched.filter(
        result => {
          const expectedCity =
            String(
              result.clinic.city || ''
            ).toLowerCase();

          return (
            expectedCity !== 'abbottabad'
          );
        }
      );

      console.log('\n======================================');
      console.log('CITY SAFETY CHECK');
      console.log('======================================');

      if (wrongCityResults.length === 0) {
        console.log(
          '✓ All processed KPHCC records belong to Abbottabad.'
        );
      } else {
        console.log(
          `⚠️ Unexpected non-Abbottabad records: ${wrongCityResults.length}`
        );
      }

      // ==========================================
      // FINISH
      // ==========================================

      console.log('\n======================================');
      console.log('TEST FINISHED');
      console.log('======================================');

      console.log(
        'MongoDB was NOT changed.'
      );

      console.log(
        'No clinic-specific source URL, phone, timing, or doctor data was manually entered.'
      );
    } catch (error) {
      console.error('\n❌ TEST FAILED');
      console.error(
        error.stack || error.message
      );

      console.log(
        '\nMongoDB was NOT changed.'
      );
    }
  }
}

const instance = new TestClinicSourceDiscovery();

instance.testAllClinicSourceDiscovery();
