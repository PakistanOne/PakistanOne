const {
  crawlKPHCCClinics,
  toHealthFacilityData,
} = require('../crawlers/KPHCCClinicCrawler');

class TestClinicCrawler {
  crawlKPHCCClinics = crawlKPHCCClinics;
  toHealthFacilityData = toHealthFacilityData;

  async testClinicCrawler() {
    console.log('\n======================================');
    console.log('CLINIC CRAWLER TEST');
    console.log('======================================');

    try {
      const clinics = await this.crawlKPHCCClinics({
        city: 'Abbottabad',
        maxPages: 30,
      });

      console.log('\n======================================');
      console.log('CRAWLER RESULT');
      console.log('======================================');

      console.log(`Total clinics found: ${clinics.length}`);

      if (clinics.length === 0) {
        console.log('\n⚠️ No clinics found.');
        return;
      }

      const facilities = clinics.map(
        this.toHealthFacilityData
      );

      console.log('\nClinic Preview:\n');

      facilities.forEach((clinic, index) => {
        console.log('--------------------------------------');
        console.log(`CLINIC ${index + 1}`);
        console.log('--------------------------------------');

        console.log(`Facility ID: ${clinic.facilityId}`);
        console.log(`Name: ${clinic.name}`);
        console.log(`Category: ${clinic.category}`);
        console.log(`City: ${clinic.city}`);
        console.log(`Address: ${clinic.address}`);
        console.log(`Description: ${clinic.description}`);

        console.log(
          `Phones: ${
            clinic.phones.length > 0
              ? clinic.phones.join(', ')
              : 'Not available'
          }`
        );

        console.log(
          `Emails: ${
            clinic.emails.length > 0
              ? clinic.emails.join(', ')
              : 'Not available'
          }`
        );

        console.log(
          `Source: ${
            clinic.sourceUrls.length > 0
              ? clinic.sourceUrls.join(', ')
              : 'Not available'
          }`
        );
      });

      console.log('\n======================================');
      console.log('TEST COMPLETED SUCCESSFULLY');
      console.log('======================================');

      console.log('\nIMPORTANT:');
      console.log('No MongoDB records were changed.');
      console.log('This was preview/test mode only.');
    } catch (error) {
      console.error('\n❌ CLINIC CRAWLER TEST FAILED');
      console.error(error.message);

      if (error.response) {
        console.error(
          `HTTP Status: ${error.response.status}`
        );
      }
    }
  }
}

const instance = new TestClinicCrawler();

instance.testClinicCrawler();
