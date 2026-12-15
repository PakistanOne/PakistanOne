const axios = require('axios');
const cheerio = require('cheerio');

class KPHCCClinicCrawler {
  KPHCC_BASE_URL = 'https://hcc.kp.gov.pk/licensed-hces/';
  DEFAULT_CITY = 'Abbottabad';

  // HELPERS
  cleanText(value) {
    return String(value || '')
      .replace(/\s+/g, ' ')
      .trim();
  }

  slugify(value) {
    return this.cleanText(value)
      .toLowerCase()
      .replace(/&/g, ' and ')
      .replace(/[^a-z0-9]+/g, '-')
      .replace(/^-+|-+$/g, '');
  }

  isClinicCategory(category) {
    const value = this.cleanText(category).toLowerCase();

    return (
      value.includes('clinic') ||
      value.includes('general practitioner') ||
      value.includes('specialist clinic') ||
      value.includes('dental clinic')
    );
  }

  isTargetCity(value, city) {
    return this.cleanText(value)
      .toLowerCase()
      .includes(this.cleanText(city).toLowerCase());
  }

  // PARSE ONE KPHCC DIRECTORY PAGE
  parseClinicRows(html, sourceUrl, city) {
    const $ = cheerio.load(html);

    const clinics = [];

    $('table tbody tr').each((_, row) => {
      const cells = [];

      $(row)
        .find('td')
        .each((__, cell) => {
          cells.push(
            this.cleanText($(cell).text())
          );
        });

      // Expected KPHCC columns:
      // 0 = Licence No
      // 1 = Issue Date
      // 2 = Expire Date
      // 3 = HCE Category
      // 4 = Public / Private
      // 5 = Name of HCE
      // 6 = Address
      // 7 = District
      // 8 = No of Beds

      if (cells.length < 8) {
        return;
      }

      const licenceNo = cells[0];
      const hceCategory = cells[3];
      const ownership = cells[4];
      const name = cells[5];
      const address = cells[6];
      const district = cells[7];

      // Record must have a name.
      if (!name) {
        return;
      }

      // Only clinic-type establishments.
      if (!this.isClinicCategory(hceCategory)) {
        return;
      }

      // IMPORTANT:
      // District is the authoritative location.
      //
      // Example:
      // A Mansehra clinic may have "Abbottabad Road"
      // inside its address. That does NOT make it an
      // Abbottabad clinic.
      //
      // Therefore, when district exists, use district.
      // Address is fallback only if district is missing.

      if (district) {
        if (!this.isTargetCity(district, city)) {
          return;
        }
      } else {
        if (!this.isTargetCity(address, city)) {
          return;
        }
      }

      const facilityId = this.slugify(
        `${name}-${city}`
      );

      clinics.push({
        facilityId,

        category: 'clinic',

        name,

        city,

        address: address || null,

        // KPHCC is a source directory,
        // not the clinic's own website.
        website: null,

        phones: [],

        emails: [],

        description: hceCategory
          ? `${hceCategory}${
              ownership
                ? ` - ${ownership}`
                : ''
            }`
          : null,

        departments: [],

        services: [],

        openingHours: null,

        latitude: null,

        longitude: null,

        locationSourceUrl: null,

        sourceUrls: [sourceUrl],

        lastCrawledAt: new Date(),

        // Used by crawler/test only.
        // This is removed before saving
        // to HealthFacility.
        _sourceMetadata: {
          licenceNo:
            licenceNo || null,

          hceCategory:
            hceCategory || null,

          ownership:
            ownership || null,

          district:
            district || null,
        },
      });
    });

    return clinics;
  }

  // FETCH ONE DIRECTORY PAGE
  async fetchPage(url, city) {
    console.log(
      `Crawling clinic directory: ${url}`
    );

    const response = await axios.get(
      url,
      {
        timeout: 20000,

        headers: {
          'User-Agent':
            'Mozilla/5.0 (compatible; PakistanOneHealthCrawler/1.0)',

          Accept:
            'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
        },
      }
    );

    return this.parseClinicRows(
      response.data,
      url,
      city
    );
  }

  // MAIN CLINIC CRAWLER
  async crawlKPHCCClinics(options = {}) {
    const city = this.cleanText(
      options.city || this.DEFAULT_CITY
    );

    const maxPages =
      Number(options.maxPages) > 0
        ? Number(options.maxPages)
        : 30;

    console.log(
      '\n======================================'
    );

    console.log(
      'KPHCC CLINIC CRAWLER'
    );

    console.log(
      '======================================'
    );

    console.log(`City: ${city}`);

    const clinicMap = new Map();

    for (
      let pageNumber = 1;
      pageNumber <= maxPages;
      pageNumber++
    ) {
      const url =
        pageNumber === 1
          ? this.KPHCC_BASE_URL
          : `${this.KPHCC_BASE_URL}page/${pageNumber}/`;

      try {
        const clinics =
          await this.fetchPage(
            url,
            city
          );

        for (const clinic of clinics) {
          const licenceNo =
            clinic._sourceMetadata
              ?.licenceNo;

          // Licence number is preferred
          // for deduplication.
          const key =
            licenceNo ||
            clinic.facilityId;

          if (!clinicMap.has(key)) {
            clinicMap.set(
              key,
              clinic
            );
          }
        }
      } catch (error) {
        const status =
          error.response?.status;

        // Pagination finished.
        if (status === 404) {
          console.log(
            `No more directory pages after page ${
              pageNumber - 1
            }.`
          );

          break;
        }

        console.error(
          `Failed to crawl page ${pageNumber}:`,
          error.message
        );
      }
    }

    const clinics =
      Array.from(
        clinicMap.values()
      );

    console.log(
      '\n--------------------------------------'
    );

    console.log(
      `Clinics found in ${city}: ${clinics.length}`
    );

    console.log(
      '--------------------------------------'
    );

    for (const clinic of clinics) {
      console.log(
        `${clinic.name} | ${
          clinic.address ||
          'No address'
        }`
      );
    }

    return clinics;
  }

  // CONVERT TO HEALTH FACILITY SCHEMA
  toHealthFacilityData(clinic) {
    return {
      facilityId:
        clinic.facilityId,

      category: 'clinic',

      name:
        clinic.name,

      city:
        clinic.city,

      address:
        clinic.address,

      website:
        clinic.website,

      phones:
        clinic.phones,

      emails:
        clinic.emails,

      description:
        clinic.description,

      departments:
        clinic.departments,

      services:
        clinic.services,

      openingHours:
        clinic.openingHours,

      latitude:
        clinic.latitude,

      longitude:
        clinic.longitude,

      locationSourceUrl:
        clinic.locationSourceUrl,

      sourceUrls:
        clinic.sourceUrls,

      lastCrawledAt:
        clinic.lastCrawledAt,
    };
  }
}

const instance = new KPHCCClinicCrawler();

module.exports = {
  crawlKPHCCClinics: instance.crawlKPHCCClinics.bind(instance),
  toHealthFacilityData: instance.toHealthFacilityData.bind(instance),
};
