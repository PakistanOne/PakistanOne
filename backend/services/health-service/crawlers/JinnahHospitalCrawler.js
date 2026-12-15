const axios = require('axios');
const cheerio = require('cheerio');

class JinnahHospitalCrawler {
  clean(value) {
    return String(value || '').replace(/\s+/g, ' ').trim();
  }

  unique(values) {
    return [...new Set(values.map(this.clean.bind(this)).filter(Boolean))];
  }

  constructor() {
    this.url = 'https://jinnahhosp.com/';
  }

  async crawl() {
    const response = await axios.get(this.url, {
      timeout: 30000,
      responseType: 'text',
      maxContentLength: 5 * 1024 * 1024,
      headers: {
        'User-Agent': 'PakistanOneHealthCrawler/1.0 (student project)',
      },
    });

    if (!/text\/html/i.test(response.headers['content-type'] || '')) {
      throw new Error('Hospital website did not return HTML.');
    }

    return this.extract(response.data);
  }

  extract(html) {
    const $ = cheerio.load(html);

    const name = this.clean(
      $('h3')
        .filter((_, element) =>
          this.clean($(element).text()).startsWith('Welcome to')
        )
        .first()
        .text()
    ).replace(/^Welcome to\s*/i, '');

    const address = this.clean(
      $('h2')
        .filter((_, element) =>
          this.clean($(element).text()).startsWith('Address:')
        )
        .first()
        .text()
    ).replace(/^Address:\s*/i, '');

    const phones = [];
    const emails = [];

    $('.elementor-icon-box-content').each((_, element) => {
      const label = this.clean(
        $(element).find('.elementor-icon-box-title').text()
      ).toUpperCase();

      const value = this.clean(
        $(element).find('.elementor-icon-box-description').text()
      );

      if (label === 'PHONE' && value) {
        phones.push(value);
      }

      if (label === 'EMAIL') {
        emails.push(
          ...(value.match(/[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}/gi) || [])
        );
      }
    });

    const servicesMenu = $('nav')
      .first()
      .find('a[href="https://jinnahhosp.com/services/"]')
      .first()
      .parent();

    const services = this.unique(
      servicesMenu
        .find('ul a')
        .map((_, element) => $(element).text())
        .get()
    ).filter(value => value.toLowerCase() !== 'more');

    const departments = this.unique(
      $('a[href^="https://jinnahhosp.com/departments/"]')
        .map((_, element) => $(element).text())
        .get()
    ).filter(value => /Department$/i.test(value));

    if (!name || !address || !phones.length) {
      throw new Error(
        'Expected hospital details are missing. Check the website structure.'
      );
    }

    return {
      hospitalId: 'jinnah-international-hospital-abbottabad',
      name,
      city: 'Abbottabad',
      address,
      website: this.url,
      phones: this.unique(phones),
      emails: this.unique(emails),
      departments,
      services,
      sourceUrls: [this.url],
      lastCrawledAt: new Date(),
    };
  }
}

module.exports = JinnahHospitalCrawler;

// Preview extracted data when this file is run directly.
if (require.main === module) {
  new JinnahHospitalCrawler()
    .crawl()
    .then(hospital => {
      console.log(JSON.stringify(hospital, null, 2));
    })
    .catch(error => {
      console.error('Hospital crawl failed:', error.message);
      process.exitCode = 1;
    });
}
