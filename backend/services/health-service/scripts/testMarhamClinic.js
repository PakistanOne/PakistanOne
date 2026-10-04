const {
  crawlMarhamClinic,
} = require('../crawlers/MarhamClinicAdapter');

async function test() {
  const url =
    'https://www.marham.pk/doctors/abbottabad/general-physician/dr-syed-ghulam-murtaza';

  console.log(
    '\n======================================'
  );
  console.log('MARHAM ADAPTER TEST');
  console.log(
    '======================================\n'
  );

  try {
    const result =
      await crawlMarhamClinic(url);

    console.log(
      JSON.stringify(
        result,
        null,
        2
      )
    );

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
      '\n❌ MARHAM TEST FAILED'
    );

    console.error(
      error.message
    );
  }
}

test();