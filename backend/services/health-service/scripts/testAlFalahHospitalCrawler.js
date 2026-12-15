const {
  crawlAlFalahHospital,
} = require('../crawlers/AlFalahHospitalCrawler');

class TestAlFalahHospitalCrawler {
  crawlAlFalahHospital = crawlAlFalahHospital;

  async run() {
    try {
      console.log('\n======================================');
      console.log('AL FALAH HOSPITAL CRAWLER TEST');
      console.log('======================================');

      const result =
        await this.crawlAlFalahHospital();

      console.log('\n======================================');
      console.log('TEST SUCCESSFUL');
      console.log('======================================');

      console.log(
        JSON.stringify(result, null, 2)
      );

      console.log('\nMongoDB was NOT changed.');

    } catch (error) {
      console.error('\n======================================');
      console.error('TEST FAILED');
      console.error('======================================');

      console.error(
        error.stack || error.message
      );

      process.exitCode = 1;
    }
  }
}

const instance = new TestAlFalahHospitalCrawler();

instance.run();
