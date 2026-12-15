const {
  crawlMarhamClinic,
} = require('../crawlers/MarhamClinicAdapter');

class TestMarhamClinic {
  crawlMarhamClinic = crawlMarhamClinic;

  async test() {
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
        await this.crawlMarhamClinic(url);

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
}

const instance = new TestMarhamClinic();

instance.test();
