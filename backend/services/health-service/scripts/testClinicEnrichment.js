const {
  enrichClinic,
  validateEnrichedClinic,
} = require('../crawlers/ClinicEnrichmentCrawler');

class TestClinicEnrichment {
  enrichClinic = enrichClinic;
  validateEnrichedClinic = validateEnrichedClinic;

  async testClinicEnrichment() {
    console.log('\n======================================');
    console.log('CLINIC ENRICHMENT TEST');
    console.log('======================================');

    // Verified clinic from KPHCC
    const clinic = {
      facilityId:
        'dr-syed-ghulam-murtaza-specialist-clinic-abbottabad',

      category: 'clinic',

      name:
        'Dr. Syed Ghulam Murtaza Specialist Clinic',

      city: 'Abbottabad',

      address:
        'Doctors Plaza, Opposite Ayub Medical Complex, Abbottabad',

      website: null,

      phones: [],

      emails: [],

      description:
        'Specialist Clinic - Private',

      departments: [
        'General Medicine',
      ],

      services: [],

      openingHours: null,

      latitude: null,

      longitude: null,

      locationSourceUrl: null,

      sourceUrls: [
        'https://hcc.kp.gov.pk/licensed-hces/',
      ],

      lastCrawledAt: null,
    };

    // Additional verified source for this doctor/clinic.
    const verifiedSourceUrls = [
      'https://instacare.pk/doctors/abbottabad/general-physician/dr-syed-ghulam-murtaza',
    ];

    try {
      const enrichedClinic =
        await this.enrichClinic(
          clinic,
          verifiedSourceUrls
        );

      console.log(
        '\n======================================'
      );
      console.log('ENRICHED CLINIC');
      console.log(
        '======================================'
      );

      console.log(
        JSON.stringify(
          enrichedClinic,
          null,
          2
        )
      );

      const validation =
        this.validateEnrichedClinic(
          enrichedClinic
        );

      console.log(
        '\n======================================'
      );
      console.log('VALIDATION RESULT');
      console.log(
        '======================================'
      );

      console.log(
        `Complete: ${validation.valid}`
      );

      if (
        validation.missingFields.length >
        0
      ) {
        console.log('\nStill missing:');

        validation.missingFields.forEach(
          field => {
            console.log(`- ${field}`);
          }
        );
      } else {
        console.log(
          '\n✅ Clinic passed completeness validation.'
        );
      }

      console.log(
        '\n======================================'
      );
      console.log('TEST FINISHED');
      console.log(
        '======================================'
      );

      console.log(
        'MongoDB was NOT changed.'
      );
    } catch (error) {
      console.error(
        '\n❌ ENRICHMENT TEST FAILED'
      );

      console.error(
        error.message
      );
    }
  }
}

const instance = new TestClinicEnrichment();

instance.testClinicEnrichment();
