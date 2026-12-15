require('dotenv').config();
const {
  discoverAbbottabadHospitals,
} = require('../crawlers/HospitalDiscoveryCrawler');
const {
  discoverClinicSources,
} = require('../crawlers/ClinicSourceDiscovery');

class TestHospitalSourceDiscovery {
  discoverAbbottabadHospitals = discoverAbbottabadHospitals;
  discoverClinicSources = discoverClinicSources;

  // TEST HOSPITAL SOURCE DISCOVERY
  async run() {
    try {
      console.log('');
      console.log(
        '======================================'
      );
      console.log(
        'ABBOTTABAD HOSPITAL SOURCE DISCOVERY'
      );
      console.log(
        '======================================'
      );

      // =================================================
      // STEP 1:
      // Hospitals automatically discover from KPHCC
      // =================================================

      console.log(
        '\nSTEP 1: Discovering hospitals from KPHCC...'
      );

      const hospitals =
        await this.discoverAbbottabadHospitals();

      console.log(
        `\nHospitals discovered: ${hospitals.length}`
      );


      // =================================================
      // STEP 2:
      // Discover sources for every hospital
      // =================================================

      console.log('');
      console.log(
        '======================================'
      );
      console.log(
        'STEP 2: DISCOVERING ONLINE SOURCES'
      );
      console.log(
        '======================================'
      );

      const results = [];


      for (
        let index = 0;
        index < hospitals.length;
        index++
      ) {
        const hospital =
          hospitals[index];

        console.log('');
        console.log(
          '--------------------------------------'
        );

        console.log(
          `[${index + 1}/${hospitals.length}]`
        );

        console.log(
          `Hospital: ${hospital.name}`
        );

        console.log(
          `City: ${hospital.city}`
        );

        console.log(
          `Address: ${hospital.address || 'Not available'}`
        );

        console.log(
          'Searching for verified online sources...'
        );


        try {

          // ---------------------------------------------
          // IMPORTANT:
          //
          // We are NOT supplying a website here.
          //
          // Hospital itself came from KPHCC.
          // SourceDiscovery must find its online
          // sources automatically.
          // ---------------------------------------------

          const sourceResult =
            await this.discoverClinicSources({
              facilityId:
                hospital.facilityId,

              name:
                hospital.name,

              city:
                hospital.city,

              district:
                hospital.district,

              address:
                hospital.address,

              category:
                'hospital',
            });


          console.log(
            '\nSource discovery result:'
          );

          console.log(
            JSON.stringify(
              sourceResult,
              null,
              2
            )
          );


          results.push({
            hospital,
            sourceResult,
            success: true,
          });

        } catch (error) {

          console.log(
            `⚠️ Source discovery failed: ${error.message}`
          );


          results.push({
            hospital,
            sourceResult: null,
            success: false,
            error: error.message,
          });
        }
      }


      // =================================================
      // STEP 3:
      // SUMMARY
      // =================================================

      console.log('');
      console.log(
        '======================================'
      );
      console.log(
        'SOURCE DISCOVERY SUMMARY'
      );
      console.log(
        '======================================'
      );


      for (const result of results) {

        console.log('');
        console.log(
          `Hospital: ${result.hospital.name}`
        );

        if (!result.success) {
          console.log(
            `Status: FAILED`
          );

          console.log(
            `Reason: ${result.error}`
          );

          continue;
        }

        console.log(
          'Status: DISCOVERY COMPLETED'
        );

        console.log(
          'Result:'
        );

        console.log(
          JSON.stringify(
            result.sourceResult,
            null,
            2
          )
        );
      }


      console.log('');
      console.log(
        '======================================'
      );
      console.log(
        'TEST COMPLETED'
      );
      console.log(
        '======================================'
      );

      console.log(
        `Total hospitals: ${hospitals.length}`
      );

      console.log(
        `Discovery attempts: ${results.length}`
      );


    } catch (error) {

      console.error('');
      console.error(
        '======================================'
      );

      console.error(
        'SOURCE DISCOVERY TEST FAILED'
      );

      console.error(
        '======================================'
      );

      console.error(
        error.stack || error.message
      );

      process.exitCode = 1;
    }
  }
}

const instance = new TestHospitalSourceDiscovery();

instance.run();
