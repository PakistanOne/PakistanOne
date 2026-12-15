const axios = require('axios');
const cheerio = require('cheerio');

class AlFalahHospitalCrawler {
  // SOURCE CONFIGURATION ONLY
  // Hospital factual values are NOT manually entered.
  // These URLs tell the crawler where to look.
  KPHCC_DIRECTORY = 'https://hcc.kp.gov.pk/licensed-hces/';
  BRANCHES_SOURCE = 'https://branches.pk/branch-detail/Hospitals-and-Local-Clinics-Al-Falah-International-Hospital-Abbottabad';
  HILLS_SOURCE = 'https://hills.com.pk/al-falah-international-hospital/';
  APKA_MUAALIJ_SOURCE = 'https://www.apkamuaalij.com/hospitals/abbottabad/al-falah-international-hospital-abbottabad';

  // HELPERS
  cleanText(value = '') {
    return String(value ?? '')
      .replace(/\s+/g, ' ')
      .trim();
  }

  unique(values = []) {
    return [
      ...new Set(
        values
          .filter(value => value !== null && value !== undefined)
          .map(this.cleanText.bind(this))
          .filter(value =>
            value &&
            value.toLowerCase() !== 'null' &&
            value.toLowerCase() !== 'undefined'
          )
      ),
    ];
  }

  slugify(value = '') {
    return this.cleanText(value)
      .toLowerCase()
      .replace(/&/g, ' and ')
      .replace(/[^a-z0-9]+/g, '-')
      .replace(/^-+|-+$/g, '');
  }

  // HTTP FETCH
  async fetchPage(url) {
    const response = await axios.get(url, {
      timeout: 30000,
      responseType: 'text',

      headers: {
        'User-Agent':
          'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/120 Safari/537.36',

        Accept:
          'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',

        'Accept-Language':
          'en-US,en;q=0.9',
      },
    });

    return response.data;
  }

  // KPHCC SEARCH
  async crawlKPHCCRecord() {
    console.log('\nSearching KPHCC licensed hospitals...');

    for (let page = 1; page <= 30; page++) {
      const url =
        page === 1
          ? this.KPHCC_DIRECTORY
          : `${this.KPHCC_DIRECTORY}page/${page}/`;

      console.log(`Checking KPHCC page ${page}...`);

      let html;

      try {
        html = await this.fetchPage(url);
      } catch (error) {
        console.warn(
          `Skipped KPHCC page ${page}: ${error.message}`
        );
        continue;
      }

      const $ = cheerio.load(html);

      let found = null;

      $('tr').each((_, row) => {
        if (found) return;

        const cells = [];

        $(row)
          .find('td')
          .each((__, cell) => {
            cells.push(
              this.cleanText($(cell).text())
            );
          });

        if (!cells.length) return;

        const rowText =
          this.cleanText(cells.join(' '));

        // Search identifier only.
        if (
          /al\s*falah\s*international\s*hospital/i.test(
            rowText
          )
        ) {
          found = {
            cells,
            sourceUrl: url,
          };
        }
      });

      if (found) {
        console.log(
          '✅ Hospital found on KPHCC.'
        );

        return this.parseKPHCCRecord(found);
      }
    }

    throw new Error(
      'Hospital was not found in KPHCC.'
    );
  }

  // PARSE KPHCC RECORD
  parseKPHCCRecord(record) {
    const cells = record.cells;

    if (
      !Array.isArray(cells) ||
      cells.length < 8
    ) {
      throw new Error(
        'Unexpected KPHCC table structure.'
      );
    }

    const data = {
      licenceNo:
        cells[0] || null,

      issueDate:
        cells[1] || null,

      expiryDate:
        cells[2] || null,

      sourceCategory:
        cells[3] || null,

      ownership:
        cells[4] || null,

      name:
        cells[5] || null,

      address:
        cells[6] || null,

      district:
        cells[7] || null,

      beds:
        cells[8] &&
        /^\d+$/.test(cells[8])
          ? Number(cells[8])
          : null,

      sourceUrl:
        record.sourceUrl,
    };

    if (!data.name) {
      throw new Error(
        'KPHCC hospital name missing.'
      );
    }

    if (
      this.cleanText(data.district)
        .toLowerCase() !==
      'abbottabad'
    ) {
      throw new Error(
        `Rejected: district is "${data.district}".`
      );
    }

    if (
      !/hospital/i.test(
        data.sourceCategory || ''
      )
    ) {
      throw new Error(
        `Rejected: category is "${data.sourceCategory}".`
      );
    }

    return data;
  }

  // SOURCE IDENTITY VERIFICATION
  verifyHospitalPage(pageText, kphcc) {
    const text =
      this.cleanText(pageText)
        .toLowerCase();

    const nameWords =
      this.cleanText(kphcc.name)
        .toLowerCase()
        .split(/\s+/)
        .filter(word =>
          word.length >= 3
        );

    const matchedWords =
      nameWords.filter(word =>
        text.includes(word)
      );

    const nameMatch =
      matchedWords.length >=
      Math.ceil(
        nameWords.length * 0.75
      );

    const cityMatch =
      text.includes(
        this.cleanText(
          kphcc.district
        ).toLowerCase()
      );

    return {
      verified:
        nameMatch && cityMatch,

      nameMatch,
      cityMatch,
    };
  }

  // LABELED TABLE VALUE
  findLabeledValue($, labels) {
    let result = null;

    $('tr').each((_, row) => {
      if (result) return;

      const cells =
        $(row).find('td');

      if (cells.length < 2) {
        return;
      }

      const label =
        this.cleanText(
          $(cells[0]).text()
        ).toLowerCase();

      const value =
        this.cleanText(
          $(cells[1]).text()
        );

      const match =
        labels.some(expected =>
          label.includes(
            expected.toLowerCase()
          )
        );

      if (match && value) {
        result = value;
      }
    });

    return result;
  }

  // PHONE EXTRACTION
  extractPhones(value) {
    if (!value) {
      return [];
    }

    const matches =
      this.cleanText(value).match(
        /(?:\+92|0092|0)?[\s(.-]*\d{2,4}[\s).-]*\d{5,8}/g
      ) || [];

    return this.unique(matches);
  }

  // EMAIL EXTRACTION
  extractEmails(value) {
    if (!value) {
      return [];
    }

    const matches =
      this.cleanText(value).match(
        /[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}/gi
      ) || [];

    return this.unique(
      matches.map(email =>
        email.toLowerCase()
      )
    );
  }

  // BRANCHES.PK
  // Direct hospital phone only
  async crawlBranches(kphcc) {
    console.log(
      '\nCrawling Branches contact source...'
    );

    const html =
      await this.fetchPage(
        this.BRANCHES_SOURCE
      );

    const $ =
      cheerio.load(html);

    $('script, style, noscript')
      .remove();

    const pageText =
      this.cleanText(
        $('body').text()
      );

    const identity =
      this.verifyHospitalPage(
        pageText,
        kphcc
      );

    console.log(
      'Name match:',
      identity.nameMatch
    );

    console.log(
      'Abbottabad match:',
      identity.cityMatch
    );

    if (!identity.verified) {
      throw new Error(
        'Branches identity verification failed.'
      );
    }

    const listingName =
      this.findLabeledValue(
        $,
        ['branch name']
      );

    const listingCity =
      this.findLabeledValue(
        $,
        ['city']
      );

    const listingAddress =
      this.findLabeledValue(
        $,
        ['address']
      );

    const phoneValue =
      this.findLabeledValue(
        $,
        [
          'phone number',
          'phone numbers',
          'contact number',
        ]
      );

    if (
      listingName &&
      !/al\s*falah\s*international\s*hospital/i
        .test(listingName)
    ) {
      throw new Error(
        'Branches listing name mismatch.'
      );
    }

    if (
      listingCity &&
      this.cleanText(listingCity)
        .toLowerCase() !==
      this.cleanText(kphcc.district)
        .toLowerCase()
    ) {
      throw new Error(
        'Branches city mismatch.'
      );
    }

    const phones =
      this.extractPhones(
        phoneValue
      );

    console.log(
      'Listing Name:',
      listingName
    );

    console.log(
      'Listing Address:',
      listingAddress
    );

    console.log(
      'Hospital Phone:',
      phones
    );

    return {
      phones,
      listingAddress:
        listingAddress || null,

      sourceUrl:
        this.BRANCHES_SOURCE,
    };
  }

  // HILLS PAGE
  // Description + page contact information
  async crawlHills(kphcc) {
    console.log(
      '\nTrying Hills hospital page...'
    );

    const html =
      await this.fetchPage(
        this.HILLS_SOURCE
      );

    const $ =
      cheerio.load(html);

    $('script, style, noscript')
      .remove();

    const pageText =
      this.cleanText(
        $('body').text()
      );

    const identity =
      this.verifyHospitalPage(
        pageText,
        kphcc
      );

    if (!identity.verified) {
      throw new Error(
        'Hills page identity verification failed.'
      );
    }

    let description =
      null;

    $('p').each((_, element) => {
      if (description) return;

      const text =
        this.cleanText(
          $(element).text()
        );

      if (
        text.length >= 30 &&
        /al\s*falah\s*international\s*hospital/i
          .test(text)
      ) {
        description = text;
      }
    });

    /*
     * These contacts are extracted from the page,
     * NOT typed as factual values in the crawler.
     *
     * We keep them separately because they may be
     * institutional/college contacts rather than
     * direct hospital contacts.
     */

    let contactSectionText = '';

    $('h1,h2,h3,h4,h5,h6').each(
      (_, heading) => {
        const headingText =
          this.cleanText(
            $(heading).text()
          );

        if (
          /get in touch|contact/i.test(
            headingText
          )
        ) {
          const parent =
            $(heading).parent();

          contactSectionText +=
            ` ${this.cleanText(parent.text())}`;
        }
      }
    );

    const institutionalPhones =
      this.extractPhones(
        contactSectionText
      );

    const institutionalEmails =
      this.extractEmails(
        contactSectionText
      );

    return {
      description,
      institutionalPhones,
      institutionalEmails,
      sourceUrl:
        this.HILLS_SOURCE,
    };
  }

  // APKA MUAALIJ
  // Services / speciality only
  async crawlApkaMuaalij(kphcc) {
    console.log(
      '\nTrying healthcare information source...'
    );

    const html =
      await this.fetchPage(
        this.APKA_MUAALIJ_SOURCE
      );

    const $ =
      cheerio.load(html);

    $('script, style, noscript')
      .remove();

    const pageText =
      this.cleanText(
        $('body').text()
      );

    const identity =
      this.verifyHospitalPage(
        pageText,
        kphcc
      );

    console.log(
      'Healthcare source name match:',
      identity.nameMatch
    );

    console.log(
      'Healthcare source city match:',
      identity.cityMatch
    );

    if (!identity.verified) {
      throw new Error(
        'Healthcare source identity verification failed.'
      );
    }

    const departments =
      new Set();

    const services =
      new Set();


    // ===================================================
    // DEPARTMENTS / SPECIALITIES
    // ===================================================

    /*
     * Extract speciality labels associated with
     * this hospital page.
     */

    $('h2,h3,h4,h5,li,a,span').each(
      (_, element) => {
        const text =
          this.cleanText(
            $(element).text()
          );

        if (
          !text ||
          text.length > 80
        ) {
          return;
        }

        if (
          /general surgeon/i.test(text)
        ) {
          departments.add(
            'General Surgery'
          );
        }
      }
    );


    // ===================================================
    // SERVICES
    // ===================================================

    /*
     * We extract service category headings from
     * the verified hospital page.
     *
     * We deliberately DO NOT collect appointment
     * phone numbers from this platform.
     */

    const servicePatterns = [
      {
        regex:
          /medical services/i,
        value:
          'Medical Services',
      },
      {
        regex:
          /surgical services/i,
        value:
          'Surgical Services',
      },
      {
        regex:
          /diagnostic services/i,
        value:
          'Diagnostic Services',
      },
      {
        regex:
          /pharmacy services/i,
        value:
          'Pharmacy Services',
      },
      {
        regex:
          /outpatient department|\bopd\b/i,
        value:
          'Outpatient Department (OPD)',
      },
      {
        regex:
          /inpatient wards/i,
        value:
          'Inpatient Wards',
      },
      {
        regex:
          /emergency department|24 hours emergency/i,
        value:
          'Emergency Services',
      },
      {
        regex:
          /operation theatres|\bot\b/i,
        value:
          'Operation Theatres',
      },
      {
        regex:
          /nursing.*allied health/i,
        value:
          'Nursing & Allied Health Care',
      },
      {
        regex:
          /radiology/i,
        value:
          'Radiology',
      },
      {
        regex:
          /pathology.*laboratory|laboratory testing/i,
        value:
          'Pathology & Laboratory',
      },
    ];

    for (
      const pattern
      of servicePatterns
    ) {
      if (
        pattern.regex.test(
          pageText
        )
      ) {
        services.add(
          pattern.value
        );
      }
    }


    return {
      departments:
        [...departments],

      services:
        [...services],

      sourceUrl:
        this.APKA_MUAALIJ_SOURCE,
    };
  }

  // MAIN CRAWLER
  async crawlAlFalahHospital() {
    console.log(
      '\n======================================'
    );

    console.log(
      'AL FALAH ENRICHED HOSPITAL CRAWLER'
    );

    console.log(
      '======================================'
    );


    // ===================================================
    // 1. KPHCC PRIMARY DATA
    // ===================================================

    const kphcc =
      await this.crawlKPHCCRecord();

    console.log(
      '\n--------------------------------------'
    );

    console.log(
      'KPHCC PRIMARY DATA'
    );

    console.log(
      '--------------------------------------'
    );

    console.log(
      'Name:',
      kphcc.name
    );

    console.log(
      'District:',
      kphcc.district
    );

    console.log(
      'Address:',
      kphcc.address
    );

    console.log(
      'Licence:',
      kphcc.licenceNo
    );

    console.log(
      'Ownership:',
      kphcc.ownership
    );

    console.log(
      'Beds:',
      kphcc.beds
    );


    // ===================================================
    // DEFAULT ENRICHMENT VALUES
    // ===================================================

    let directPhones = [];

    let description = null;

    let departments = [];

    let services = [];

    let institutionalPhones = [];

    let institutionalEmails = [];

    let secondaryListingAddress = null;

    const verifiedSources = [
      kphcc.sourceUrl,
    ];


    // ===================================================
    // 2. BRANCHES
    // ===================================================

    try {
      const branches =
        await this.crawlBranches(
          kphcc
        );

      directPhones =
        branches.phones;

      secondaryListingAddress =
        branches.listingAddress;

      verifiedSources.push(
        branches.sourceUrl
      );

      console.log(
        '✅ Direct contact source verified.'
      );

    } catch (error) {
      console.warn(
        `⚠️ Branches source skipped: ${error.message}`
      );
    }


    // ===================================================
    // 3. HILLS
    // ===================================================

    try {
      const hills =
        await this.crawlHills(
          kphcc
        );

      description =
        hills.description;

      institutionalPhones =
        hills.institutionalPhones;

      institutionalEmails =
        hills.institutionalEmails;

      verifiedSources.push(
        hills.sourceUrl
      );

      console.log(
        '✅ Hills source verified.'
      );

    } catch (error) {
      console.warn(
        `⚠️ Hills source skipped: ${error.message}`
      );
    }


    // ===================================================
    // 4. HEALTHCARE INFORMATION SOURCE
    // ===================================================

    try {
      const healthcare =
        await this.crawlApkaMuaalij(
          kphcc
        );

      departments =
        healthcare.departments;

      services =
        healthcare.services;

      verifiedSources.push(
        healthcare.sourceUrl
      );

      console.log(
        '✅ Healthcare information source verified.'
      );

    } catch (error) {
      console.warn(
        `⚠️ Healthcare information source skipped: ${error.message}`
      );
    }


    // ===================================================
    // 5. BUILD FINAL RESULT
    // ===================================================

    const facilityId =
      `${this.slugify(kphcc.name)}-${this.slugify(kphcc.district)}`;


    const result = {
      facilityId,

      category:
        'hospital',

      name:
        kphcc.name,

      city:
        kphcc.district,

      address:
        kphcc.address,

      /*
       * We still do not have a verified standalone
       * official hospital website that the crawler
       * can reliably use as the facility website.
       */

      website:
        null,

      /*
       * Only direct hospital-specific contact source
       * goes into normal phones.
       */

      phones:
        this.unique(directPhones),

      /*
       * Institutional Hills contact is kept in
       * metadata instead of pretending it is
       * definitely the hospital's direct email.
       */

      emails: [],

      description,

      departments:
        this.unique(departments),

      services:
        this.unique(services),

      sourceUrls:
        this.unique(
          verifiedSources
        ),

      lastCrawledAt:
        new Date(),

      crawlerMetadata: {
        licenceNo:
          kphcc.licenceNo,

        issueDate:
          kphcc.issueDate,

        expiryDate:
          kphcc.expiryDate,

        ownership:
          kphcc.ownership,

        beds:
          kphcc.beds,

        secondaryListingAddress,

        institutionalPhones:
          this.unique(
            institutionalPhones
          ),

        institutionalEmails:
          this.unique(
            institutionalEmails
          ),
      },
    };


    // ===================================================
    // FINAL OUTPUT
    // ===================================================

    console.log(
      '\n======================================'
    );

    console.log(
      'FINAL ENRICHED RESULT'
    );

    console.log(
      '======================================'
    );

    console.log(
      'Facility ID:',
      result.facilityId
    );

    console.log(
      'Name:',
      result.name
    );

    console.log(
      'City:',
      result.city
    );

    console.log(
      'Address:',
      result.address
    );

    console.log(
      'Direct Phones:',
      result.phones
    );

    console.log(
      'Emails:',
      result.emails
    );

    console.log(
      'Description:',
      result.description
    );

    console.log(
      'Departments:',
      result.departments
    );

    console.log(
      'Services:',
      result.services
    );

    console.log(
      'Source URLs:',
      result.sourceUrls
    );

    console.log(
      'Metadata:',
      result.crawlerMetadata
    );

    console.log(
      '\n✅ Enriched crawler completed.'
    );

    console.log(
      'MongoDB was NOT changed.'
    );

    return result;
  }
}

const instance = new AlFalahHospitalCrawler();

module.exports = {
  crawlAlFalahHospital: instance.crawlAlFalahHospital.bind(instance),
};
