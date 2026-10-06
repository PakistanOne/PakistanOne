const axios = require('axios');
const cheerio = require('cheerio');

const testHazaraText = async () => {
  try {
    console.log('======================================');
    console.log('HAZARA ANNOUNCEMENT TEXT TEST STARTED');
    console.log('======================================');

    const url =
      'https://admissions.hu.edu.pk/announcements/20';

    console.log('\nDownloading:');
    console.log(url);

    const response = await axios.get(url, {
      timeout: 15000,
      headers: {
        'User-Agent':
          'Mozilla/5.0 (compatible; EducationCrawler/1.0)'
      }
    });

    const $ = cheerio.load(response.data);

    // Remove things that are not useful page content.
    $('script, style, noscript, svg').remove();

    const text = $('body')
      .text()
      .replace(/\s+/g, ' ')
      .trim();

    console.log('\nPage downloaded successfully.');

    console.log(
      `\nTotal text characters: ${text.length}`
    );

    console.log('\n======================================');
    console.log('HAZARA ANNOUNCEMENT PAGE TEXT');
    console.log('======================================\n');

    console.log(text);

    console.log('\n======================================');
    console.log('HAZARA TEXT TEST FINISHED');
    console.log('======================================');

    console.log(
      '\nTEST ONLY - Nothing was written to MongoDB.'
    );
  } catch (error) {
    console.error(
      '\nHazara text test failed:',
      error.message
    );
  }
};

testHazaraText();