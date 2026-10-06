const axios = require('axios');
const cheerio = require('cheerio');

const CONTACT_URL = 'https://ath.gov.pk/contact-us/';
const CLINICAL_URL = 'https://ath.gov.pk/clinical/';
const RADIOLOGY_URL = 'https://ath.gov.pk/radiology/';

function cleanText(value) {
  return value.replace(/\s+/g, ' ').trim();
}

async function fetchPage(url) {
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

function getContactValue($, label) {
  let value = '';

  $('.aio-ibd-block').each((_, element) => {
    const block = $(element);
    const heading = cleanText(
      block.find('h3.aio-icon-title').first().text()
    );

    if (heading.toLowerCase() === label.toLowerCase()) {
      const description = block
        .find('.aio-icon-description')
        .first()
        .clone();

      description.find('br').replaceWith(' ');
      description.find('p').prepend(' ').append(' ');

      value = cleanText(description.text());
    }
  });

  return value;
}

function getRadiologyServices($) {
  const services = [];
  let insideServices = false;
  let foundServicesSection = false;

  $('h2, h3').each((_, element) => {
    const heading = cleanText($(element).text());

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

class AyubHospitalCrawler {
  async crawl() {
    const contactPage = await fetchPage(CONTACT_URL);
    const clinicalPage = await fetchPage(CLINICAL_URL);
    const radiologyPage = await fetchPage(RADIOLOGY_URL);

    const address = getContactValue(contactPage, 'Address');
    const phoneText = getContactValue(contactPage, 'Phone');

    const phones = [
      ...new Set(phoneText.match(/\b0\d{3}-\d{7}\b/g) || []),
    ];

    const departments = [
      ...new Set(
        clinicalPage('h3.aio-icon-title')
          .map((_, element) =>
            cleanText(clinicalPage(element).text())
          )
          .get()
          .filter(Boolean)
      ),
    ];

    const services = getRadiologyServices(radiologyPage);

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
      sourceUrls: [CONTACT_URL, CLINICAL_URL, RADIOLOGY_URL],
      lastCrawledAt: new Date(),
    };
  }
}

module.exports = AyubHospitalCrawler;