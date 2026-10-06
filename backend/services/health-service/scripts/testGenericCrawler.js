const {
  crawlHealthWebsite
} = require('../crawlers/GenericHealthCrawler');

const hospitals = [
  {
    name: 'Abbottabad Medical Complex',
    website: 'https://aimi.edu.pk/amc/'
  },
  {
    name: 'Ayub Teaching Hospital',
    website: 'https://ath.gov.pk/'
  },
  {
    name: 'Jinnah International Hospital',
    website: 'https://jinnahhosp.com/'
  }
];

async function testCrawler() {
  console.log('\n======================================');
  console.log('MULTI-HOSPITAL CRAWLER TEST');
  console.log('======================================');

  for (const hospital of hospitals) {
    console.log('\n\n======================================');
    console.log(`TESTING: ${hospital.name}`);
    console.log(`WEBSITE: ${hospital.website}`);
    console.log('======================================');

    try {
      const result = await crawlHealthWebsite(
        hospital.website
      );

      console.log(`\n✅ ${hospital.name} - SUCCESS`);

      console.log('\nFinal Data:');
      console.log(
        JSON.stringify(result, null, 2)
      );

    } catch (error) {
      console.error(
        `\n❌ ${hospital.name} - FAILED`
      );

      console.error(
        error.message
      );
    }
  }

  console.log('\n======================================');
  console.log('ALL HOSPITAL TESTS COMPLETED');
  console.log('======================================');
}

testCrawler();