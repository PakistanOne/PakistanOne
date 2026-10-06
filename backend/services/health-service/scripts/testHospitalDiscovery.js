const {
  discoverAbbottabadHospitals,
} = require('../crawlers/HospitalDiscoveryCrawler');

async function run() {
  try {
    const hospitals =
      await discoverAbbottabadHospitals();

    console.log('');
    console.log(
      '======================================'
    );

    console.log(
      'FINAL DISCOVERED HOSPITALS'
    );

    console.log(
      '======================================'
    );

    console.log(
      JSON.stringify(
        hospitals,
        null,
        2
      )
    );
  } catch (error) {
    console.error(
      'Hospital discovery failed.'
    );

    console.error(
      error.stack || error.message
    );

    process.exitCode = 1;
  }
}

run();