const axios = require('axios');
const cheerio = require('cheerio');

class CheckHospitalWebsite {
  async checkWebsite() {
    const url = process.argv[2] || 'https://jinnahhosp.com/';

    const response = await axios.get(url, {
      timeout: 30000,
      responseType: 'text',
      maxContentLength: 5 * 1024 * 1024,
      headers: {
        'User-Agent': 'PakistanOneHealthCrawler/1.0 (student project)',
      },
    });

    const $ = cheerio.load(response.data);

    console.log('Website fetched successfully.');
    console.log('Status:', response.status);
    console.log('Page title:', $('title').text().trim());
    const pageCopy = cheerio.load(response.data);

  pageCopy('script, style, noscript, svg').remove();

  const pageText = pageCopy('body')
    .text()
    .replace(/\s+/g, ' ')
    .trim();

  console.log('\nPage text:');
  console.log(pageText);
  console.log('\nLocation embeds:');

  $('iframe').each((_, element) => {
    console.log($.html(element));
  });

  console.log('\nStructured location data:');

  $('script[type="application/ld+json"]').each((_, element) => {
    console.log($(element).html());
  });
  console.log('\nContact blocks HTML:');

  $('h1, h2, h3, h4, h5, h6').each((_, element) => {
    const heading = $(element).text().replace(/\s+/g, ' ').trim();

    if (/^(address|phone|email|contact informations?)$/i.test(heading)) {
      console.log($(element).parent().parent().prop('outerHTML'));
    }
  });

  console.log('\nContact links:');

  $('a[href^="tel:"], a[href^="mailto:"]').each((_, element) => {
    console.log($.html(element));
  });
  console.log('\nHeadings HTML:');

  $('h1, h2, h3, h4, h5, h6').each((_, element) => {
    console.log($.html(element));
  });

    const websiteUrl = new URL(url);
    const links = new Map();

    $('a[href]').each((_, element) => {
      const text = $(element).text().replace(/\s+/g, ' ').trim();
      const href = $(element).attr('href');

      try {
        const link = new URL(href, websiteUrl);

        if (
          ['http:', 'https:'].includes(link.protocol) &&
          link.hostname === websiteUrl.hostname
        ) {
          link.hash = '';
          const fullUrl = link.href;

          if (!links.has(fullUrl)) {
            links.set(fullUrl, text || '(no link text)');
          }
        }
      } catch {
        // Invalid links ko skip karein.
      }
    });

    console.log('\nWebsite links:');

    for (const [link, text] of links) {
      console.log(`${text} -> ${link}`);
    }
  }
}

const instance = new CheckHospitalWebsite();

instance.checkWebsite().catch(error => {
  console.error('Website fetch failed.');
  console.error('Code:', error.code || 'unknown');
  console.error('HTTP status:', error.response?.status || 'not available');
  process.exitCode = 1;
});
