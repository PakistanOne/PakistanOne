const axios = require('axios');
const cheerio = require('cheerio');

class AyubHospitalCrawler {
  CONTACT_URL = 'https://ath.gov.pk/contact-us/';
  CLINICAL_URL = 'https://ath.gov.pk/clinical/';
  RADIOLOGY_URL = 'https://ath.gov.pk/radiology/';

  cleanText(value) {
    return value.replace(/\s+/g, ' ').trim();
  }

  async fetchPage(url) {
    const response = await axios.get(url, {
      timeout: 30000,
      responseType: 'text',
      maxContentLength: 5 * 1024 * 1024,
      headers: {
        'User-Agent': 'PakistanOneHealthCrawler/1.0 (student project)',
      },
    });

    return cheerio.load(response.data);
  }

  getContactValue($, label) {
    let value = '';

    $('.aio-ibd-block').each((_, element) => {
      const block = $(element);
      const heading = this.cleanText(
        block.find('h3.aio-icon-title').first().text()
      );

      if (heading.toLowerCase() === label.toLowerCase()) {
        const description = block
          .find('.aio-icon-description')
          .first()
          .clone();

        description.find('br').replaceWith(' ');
        description.find('p').prepend(' ').append(' ');

        value = this.cleanText(description.text());
      }
    });

    return value;
  }

  getRadiologyServices($) {
    const services = [];
    let insideServices = false;
    let foundServicesSection = false;

    $('h2, h3').each((_, element) => {
      const heading = this.cleanText($(element).text());

      if (element.tagName.toLowerCase() === 'h2') {
        insideServices = heading.toUpperCase() === 'OUR SERVICES';

        if (insideServices) {
          foundServicesSection = true;
        }

        return;
      }

      // Sirf services section ki available services extract karein.
      if (
        insideServices &&
        heading &&
        !/soon|not available|unavailable|not operational/i.test(heading)
      ) {
        services.push(heading);
      }
    });

    if (!foundServicesSection || services.length === 0) {
      throw new Error('Ayub radiology services could not be extracted.');
    }

    return [...new Set(services)];
  }

  async crawl() {
    const contactPage = await this.fetchPage(this.CONTACT_URL);
    const clinicalPage = await this.fetchPage(this.CLINICAL_URL);
    const radiologyPage = await this.fetchPage(this.RADIOLOGY_URL);

    const address = this.getContactValue(contactPage, 'Address');
    const phoneText = this.getContactValue(contactPage, 'Phone');

    const phones = [
      ...new Set(phoneText.match(/\b0\d{3}-\d{7}\b/g) || []),
    ];

    const departments = [
      ...new Set(
        clinicalPage('h3.aio-icon-title')
          .map((_, element) =>
            this.cleanText(clinicalPage(element).text())
          )
          .get()
          .filter(Boolean)
      ),
    ];

    const services = this.getRadiologyServices(radiologyPage);

    // Expected fields missing hon to incomplete data save na ho.
    if (!address || phones.length === 0 || departments.length === 0) {
      throw new Error(
        'Ayub extraction incomplete: check contact and clinical selectors.'
      );
    }

    return {
      facilityId: 'ayub-teaching-hospital-abbottabad',
      category: 'hospital',
      name: 'Ayub Teaching Hospital Abbottabad',
      city: 'Abbottabad',
      website: 'https://ath.gov.pk/',
      address,
      phones,
      departments,
      services,
      sourceUrls: [this.CONTACT_URL, this.CLINICAL_URL, this.RADIOLOGY_URL],
      lastCrawledAt: new Date(),
    };
  }
}

module.exports = AyubHospitalCrawler;
