const axios = require('axios');
const cheerio = require('cheerio');

class AlRasheedHospitalCrawler {
  // SOURCE CONFIGURATION
  // Only source URLs/search identifiers are configured here.
  // Hospital factual data is NOT manually entered.
  KPHCC_DIRECTORY = 'https://hcc.kp.gov.pk/licensed-hces/';
  OFFICIAL_BASE = 'https://www.arh.com.pk';
  OFFICIAL_PAGES = {
    home: `${this.OFFICIAL_BASE}/`,
    about: `${this.OFFICIAL_BASE}/about`,
    departments: `${this.OFFICIAL_BASE}/departments`,
    facilities: `${this.OFFICIAL_BASE}/facilities`,
    doctors: `${this.OFFICIAL_BASE}/doctors`,
  };
  MARHAM_URL = 'https://www.marham.pk/hospitals/abbottabad/al-rasheed-hospital/manshera-road-abbottabad';

  // BASIC HELPERS
  cleanText(value = '') {
    return String(value ?? '')
      .replace(/\u00a0/g, ' ')
      .replace(/\s+/g, ' ')
      .trim();
  }

  unique(values = []) {
    return [
      ...new Set(
        values
          .filter(
            value =>
              value !== null &&
              value !== undefined
          )
          .map(this.cleanText.bind(this))
          .filter(Boolean)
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

  // HTTP
  async fetchPage(url) {
    const response = await axios.get(url, {
      timeout: 20000,
      responseType: 'text',

      headers: {
        'User-Agent':
          'Mozilla/5.0 (Windows NT 10.0; Win64; x64) ' +
          'AppleWebKit/537.36 Chrome/120 Safari/537.36',

        Accept:
          'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',

        'Accept-Language':
          'en-US,en;q=0.9',
      },
    });

    return response.data;
  }

  // KPHCC PRIMARY SOURCE
  async crawlKPHCCRecord() {
    console.log(
      '\nSearching KPHCC licensed hospitals...'
    );

    for (let page = 1; page <= 30; page++) {
      const url =
        page === 1
          ? this.KPHCC_DIRECTORY
          : `${this.KPHCC_DIRECTORY}page/${page}/`;

      console.log(
        `Checking KPHCC page ${page}...`
      );

      let html;

      try {
        html = await this.fetchPage(url);
      } catch (error) {
        console.warn(
          `⚠️ KPHCC page ${page} skipped:`,
          error.code || error.message
        );

        continue;
      }

      const $ = cheerio.load(html);

      let found = null;

      $('tr').each((_, row) => {
        if (found) {
          return;
        }

        const cells = [];

        $(row)
          .find('td')
          .each((__, cell) => {
            cells.push(
              this.cleanText($(cell).text())
            );
          });

        if (!cells.length) {
          return;
        }

        const rowText =
          this.cleanText(cells.join(' '));

        if (
          /al\s*rasheed\s*hospital.*kidney\s*center/i
            .test(rowText)
        ) {
          found = {
            cells,
            sourceUrl: url,
          };
        }
      });

      if (found) {
        console.log(
          '✅ Al Rasheed found on KPHCC.'
        );

        return this.parseKPHCCRecord(found);
      }
    }

    throw new Error(
      'Al Rasheed Hospital was not found on KPHCC.'
    );
  }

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

    const result = {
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

    if (!result.name) {
      throw new Error(
        'KPHCC hospital name missing.'
      );
    }

    if (
      this.cleanText(result.district)
        .toLowerCase() !== 'abbottabad'
    ) {
      throw new Error(
        `Unexpected KPHCC district: ${result.district}`
      );
    }

    if (
      !/hospital/i.test(
        result.sourceCategory || ''
      )
    ) {
      throw new Error(
        `Unexpected KPHCC category: ${result.sourceCategory}`
      );
    }

    return result;
  }

  // OFFICIAL WEBSITE VERIFICATION
  verifyOfficialPage(pageText, kphcc) {
    const text =
      this.cleanText(pageText)
        .toLowerCase();

    const nameMatch =
      (
        text.includes('al rasheed') ||
        text.includes('al-rasheed')
      ) &&
      text.includes('hospital');

    const cityMatch =
      text.includes(
        this.cleanText(
          kphcc.district
        ).toLowerCase()
      );

    return (
      nameMatch &&
      cityMatch
    );
  }

  async fetchOfficialPage(label, url, kphcc) {
    console.log(
      `\nTrying official ${label} page...`
    );

    try {
      const html =
        await this.fetchPage(url);

      const $ =
        cheerio.load(html);

      $('script, style, noscript')
        .remove();

      const pageText =
        this.cleanText(
          $('body').text()
        );

      if (
        !this.verifyOfficialPage(
          pageText,
          kphcc
        )
      ) {
        console.warn(
          `⚠️ Official ${label} page identity verification failed.`
        );

        return null;
      }

      console.log(
        `✅ Official ${label} page verified.`
      );

      return {
        $,
        pageText,
        sourceUrl: url,
      };

    } catch (error) {
      console.warn(
        `⚠️ Official ${label} page unavailable:`,
        error.code || error.message
      );

      return null;
    }
  }

  // CONTACT EXTRACTION
  extractEmails(text = '') {
    const matches =
      String(text).match(
        /[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}/gi
      ) || [];

    return this.unique(
      matches.map(email =>
        email.toLowerCase()
      )
    );
  }

  extractPhones(text = '') {
    const matches =
      String(text).match(
        /(?:\+92|0092|0)[\s().-]*\d{2,4}(?:[\s().-]*\d){6,9}/g
      ) || [];

    return this.unique(matches);
  }

  // OFFICIAL DESCRIPTION
  extractOfficialDescription($) {
    let description = null;

    $('p').each((_, element) => {
      if (description) {
        return;
      }

      const text =
        this.cleanText(
          $(element).text()
        );

      if (
        text.length >= 100 &&
        text.length <= 1200 &&
        (
          /al[\s-]*rasheed/i.test(text) ||
          (
            /hospital/i.test(text) &&
            /patient|healthcare|medical|care|treatment/i
              .test(text)
          )
        )
      ) {
        description = text;
      }
    });

    return description;
  }

  // OFFICIAL DEPARTMENT/SERVICE EXTRACTION
  extractHeadingCandidates($, contextPattern, excludePattern) {
    const values =
      new Set();

    $('h2,h3,h4,h5').each(
      (_, element) => {
        const heading =
          this.cleanText(
            $(element).text()
          );

        if (
          !heading ||
          heading.length < 3 ||
          heading.length > 100
        ) {
          return;
        }

        if (
          excludePattern &&
          excludePattern.test(heading)
        ) {
          return;
        }

        const context =
          this.cleanText(
            $(element)
              .parent()
              .text()
          );

        if (
          contextPattern.test(context)
        ) {
          values.add(heading);
        }
      }
    );

    return this.unique(
      [...values]
    );
  }

  extractOfficialDepartments($) {
    return this.extractHeadingCandidates(
      $,

      /patient|care|consult|treatment|surgery|medicine|medical|renal|kidney|dialysis|urology|nephro|laboratory|radiology|emergency|intensive|icu|nicu|therapy|diagnostic|clinical/i,

      /departments|medical services|clinical scope|specialized clinical centers|contact|quick links|key specialties|need immediate|full treatment spectrum/i
    );
  }

  extractOfficialServices($) {
    return this.extractHeadingCandidates(
      $,

      /facility|patient|pharmacy|room|suite|parking|access|oxygen|washroom|care|laboratory|theatre|diagnostic|inpatient|emergency|icu|nicu/i,

      /our modern facilities|facilities|contact|quick links|key specialties|accessibility.*entry/i
    );
  }

  // OFFICIAL DOCTOR EXTRACTION
  extractOfficialDoctors($) {
    const doctors =
      new Set();

    $('h2,h3,h4,h5,strong').each(
      (_, element) => {
        const text =
          this.cleanText(
            $(element).text()
          );

        if (
          !text ||
          text.length < 4 ||
          text.length > 100
        ) {
          return;
        }

        if (
          /^(dr\.?|prof\.?\s*dr\.?|assoc\.?\s*prof\.?\s*dr\.?)/i
            .test(text)
        ) {
          doctors.add(text);
        }
      }
    );

    return this.unique(
      [...doctors]
    );
  }

  // MARHAM VERIFICATION
  verifyMarhamPage(pageText, kphcc) {
    const text =
      this.cleanText(pageText)
        .toLowerCase();

    const nameMatch =
      text.includes(
        'al rasheed hospital'
      ) ||
      text.includes(
        'al-rasheed hospital'
      );

    const cityMatch =
      text.includes(
        this.cleanText(
          kphcc.district
        ).toLowerCase()
      );

    const roadMatch =
      text.includes('mansehra road') ||
      text.includes('manshera road');

    return {
      nameMatch,
      cityMatch,
      roadMatch,

      verified:
        nameMatch &&
        cityMatch &&
        roadMatch,
    };
  }

  // MARHAM ADDRESS
  extractMarhamAddress($, pageText) {
    let address = null;

    const selectors = [
      '[class*="address"]',
      '[id*="address"]',
    ];

    for (
      const selector of selectors
    ) {
      $(selector).each(
        (_, element) => {
          if (address) {
            return;
          }

          const text =
            this.cleanText(
              $(element).text()
            );

          if (
            /mansehra|manshera/i.test(text) &&
            /abbottabad/i.test(text) &&
            text.length < 300
          ) {
            address = text;
          }
        }
      );

      if (address) {
        break;
      }
    }

    if (address) {
      return address;
    }

    const patterns = [
      /Kalapul[^.]{0,220}Abbottabad/gi,
      /Main\s+Mansehra\s+Road[^.]{0,220}Abbottabad/gi,
      /Main\s+Manshera\s+Road[^.]{0,220}Abbottabad/gi,
    ];

    for (
      const pattern of patterns
    ) {
      const match =
        pageText.match(pattern);

      if (
        match &&
        match[0]
      ) {
        return this.cleanText(
          match[0]
        );
      }
    }

    return null;
  }

  // MARHAM SPECIALTIES
  extractMarhamSpecialties($) {
    const specialties =
      new Set();

    /*
     * No specialty names are stored manually.
     * Values must come from downloaded Marham HTML.
     */

    $('h1,h2,h3,h4').each(
      (_, heading) => {
        const title =
          this.cleanText(
            $(heading).text()
          );

        if (
          !/specialists\s+in\s+al\s+rasheed\s+hospital/i
            .test(title)
        ) {
          return;
        }

        let node =
          $(heading).next();

        let steps = 0;

        while (
          node.length &&
          steps < 15
        ) {
          const nodeText =
            this.cleanText(
              node.text()
            );

          if (
            /^al\s+rasheed\s+hospital\s+doctors\s+list/i
              .test(nodeText)
          ) {
            break;
          }

          node
            .find(
              'li,a,span,p,h3,h4,h5'
            )
            .each(
              (__, element) => {
                const value =
                  this.cleanText(
                    $(element).text()
                  );

                if (
                  !value ||
                  value.length < 3 ||
                  value.length > 80
                ) {
                  return;
                }

                if (
                  /view all|book|appointment|call|reviews?|experience|fee|available|verified/i
                    .test(value)
                ) {
                  return;
                }

                if (
                  /surgeon|ologist|physician|medicine|therapist|specialist/i
                    .test(value)
                ) {
                  specialties.add(value);
                }
              }
            );

          node =
            node.next();

          steps++;
        }
      }
    );


    // Fallback DOM scan
    if (!specialties.size) {
      $('a,li,span').each(
        (_, element) => {
          const value =
            this.cleanText(
              $(element).text()
            );

          if (
            !value ||
            value.length < 4 ||
            value.length > 60
          ) {
            return;
          }

          if (
            /surgeon|ologist|physician|therapist/i
              .test(value)
          ) {
            specialties.add(value);
          }
        }
      );
    }

    return this.unique(
      [...specialties]
    );
  }

  // MARHAM DESCRIPTION
  extractMarhamDescription($) {
    let description = null;

    $('h1,h2,h3,h4').each(
      (_, heading) => {
        if (description) {
          return;
        }

        const title =
          this.cleanText(
            $(heading).text()
          );

        /*
         * Only inspect a genuine "About Al Rasheed Hospital"
         * section.
         */

        if (
          !/^about\s+al\s+rasheed\s+hospital/i
            .test(title)
        ) {
          return;
        }

        let node =
          $(heading).next();

        let steps = 0;

        while (
          node.length &&
          steps < 10
        ) {
          const text =
            this.cleanText(
              node.text()
            );

          const invalidDescription =
            /most experienced doctors|doctors list|book an appointment|consult online|marham|fee range|timings|call now|verified doctors/i
              .test(text);

          const looksLikeDescription =
            text.length >= 120 &&
            text.length <= 1500 &&
            /hospital|medical|healthcare|patient|treatment|services|care/i
              .test(text);

          if (
            !invalidDescription &&
            looksLikeDescription
          ) {
            description = text;
            break;
          }

          node =
            node.next();

          steps++;
        }
      }
    );

    /*
     * IMPORTANT:
     * If a genuine description is not found,
     * return null rather than storing unrelated text.
     */

    return description;
  }

  // MARHAM DOCTORS
  extractMarhamDoctors($) {
    const doctors = new Map();

    /*
     * Doctors are extracted from the downloaded Marham page.
     * No doctor names are manually entered here.
     */

    $('h1,h2,h3,h4,h5,a,strong,span,p').each(
      (_, element) => {
        let text =
          this.cleanText(
            $(element).text()
          );

        if (
          !text ||
          text.length < 5 ||
          text.length > 100
        ) {
          return;
        }

        // Must actually look like a person's doctor name.
        if (
          !/^(dr\.?|prof\.?\s*dr\.?|assoc\.?\s*prof\.?\s*dr\.?)\s+[a-z]/i
            .test(text)
        ) {
          return;
        }

        /*
         * Reject organizations, laboratories,
         * diagnostic centres, hospitals, clinics etc.
         */
        if (
          /laboratory|diagnostic|center|centre|hospital|clinic|pharmacy|medical center|medical centre/i
            .test(text)
        ) {
          return;
        }

        /*
         * Remove Marham UI labels from the person's name.
         */
        text = text
          .replace(/\s+PMDC\s+Verified.*$/i, '')
          .replace(/\s+Verified.*$/i, '')
          .replace(/\s+Book\s+Appointment.*$/i, '')
          .replace(/\s+Available.*$/i, '')
          .trim();

        if (!text) {
          return;
        }

        /*
         * Build a normalized key so:
         *
         * "Dr. Ibrahim Mushtaq PMDC Verified"
         * and
         * "Dr. Ibrahim Mushtaq"
         *
         * become one record.
         */

        const key =
          text
            .toLowerCase()
            .replace(/[^\p{L}\p{N}]+/gu, ' ')
            .trim();

        if (
          key &&
          !doctors.has(key)
        ) {
          doctors.set(
            key,
            text
          );
        }
      }
    );

    return [
      ...doctors.values()
    ];
  }

  // MARHAM FALLBACK CRAWLER
  async crawlMarhamFallback(kphcc) {
    console.log(
      '\n======================================'
    );

    console.log(
      'MARHAM FALLBACK'
    );

    console.log(
      '======================================'
    );

    console.log(
      'Crawling:',
      this.MARHAM_URL
    );

    try {
      const html =
        await this.fetchPage(
          this.MARHAM_URL
        );

      const $ =
        cheerio.load(html);

      $('script,style,noscript')
        .remove();

      const pageText =
        this.cleanText(
          $('body').text()
        );

      const verification =
        this.verifyMarhamPage(
          pageText,
          kphcc
        );

      console.log(
        'Name match:',
        verification.nameMatch
      );

      console.log(
        'Abbottabad match:',
        verification.cityMatch
      );

      console.log(
        'Mansehra Road match:',
        verification.roadMatch
      );

      if (
        !verification.verified
      ) {
        console.warn(
          '⚠️ Marham page rejected because hospital identity could not be verified.'
        );

        return null;
      }

      const address =
        this.extractMarhamAddress(
          $,
          pageText
        );

      const specialties =
        this.extractMarhamSpecialties($);

      const description =
        this.extractMarhamDescription($);

      const doctors =
        this.extractMarhamDoctors($);


      /*
       * DO NOT extract all phone numbers from Marham.
       *
       * Marham can display its own booking/helpline
       * number. We must not save that as the hospital's
       * institutional phone.
       */


      console.log(
        '✅ Marham hospital identity verified.'
      );

      console.log(
        'Fallback Address:',
        address
      );

      console.log(
        'Extracted Specialties:',
        specialties
      );

      console.log(
        'Extracted Doctors:',
        doctors
      );

      console.log(
        'Description:',
        description
      );


      return {
        address,
        specialties,
        doctors,
        description,
        sourceUrl:
          this.MARHAM_URL,
      };

    } catch (error) {
      console.warn(
        '⚠️ Marham fallback failed:',
        error.code || error.message
      );

      return null;
    }
  }

  // MAIN CRAWLER
  async crawlAlRasheedHospital() {
    console.log(
      '\n======================================'
    );

    console.log(
      'AL RASHEED MULTI-SOURCE HOSPITAL CRAWLER'
    );

    console.log(
      '======================================'
    );


    // ---------------------------------------------------
    // 1. KPHCC
    // ---------------------------------------------------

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
      'Category:',
      kphcc.sourceCategory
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


    // ---------------------------------------------------
    // 2. OFFICIAL WEBSITE
    // ---------------------------------------------------

    const home =
      await this.fetchOfficialPage(
        'home',
        this.OFFICIAL_PAGES.home,
        kphcc
      );

    const about =
      await this.fetchOfficialPage(
        'about',
        this.OFFICIAL_PAGES.about,
        kphcc
      );

    const departmentsPage =
      await this.fetchOfficialPage(
        'departments',
        this.OFFICIAL_PAGES.departments,
        kphcc
      );

    const facilitiesPage =
      await this.fetchOfficialPage(
        'facilities',
        this.OFFICIAL_PAGES.facilities,
        kphcc
      );

    const doctorsPage =
      await this.fetchOfficialPage(
        'doctors',
        this.OFFICIAL_PAGES.doctors,
        kphcc
      );


    const officialPages =
      [
        home,
        about,
        departmentsPage,
        facilitiesPage,
        doctorsPage,
      ].filter(Boolean);


    const officialText =
      officialPages
        .map(page =>
          page.pageText
        )
        .join(' ');


    // ---------------------------------------------------
    // 3. OFFICIAL CONTACT DATA
    // ---------------------------------------------------

    let phones = [];

    let emails = [];

    if (
      officialPages.length
    ) {
      phones =
        this.extractPhones(
          officialText
        );

      emails =
        this.extractEmails(
          officialText
        );
    }


    // ---------------------------------------------------
    // 4. OFFICIAL DESCRIPTION
    // ---------------------------------------------------

    let description = null;

    if (about) {
      description =
        this.extractOfficialDescription(
          about.$
        );
    }

    if (
      !description &&
      home
    ) {
      description =
        this.extractOfficialDescription(
          home.$
        );
    }


    // ---------------------------------------------------
    // 5. OFFICIAL DEPARTMENTS
    // ---------------------------------------------------

    let departments = [];

    if (
      departmentsPage
    ) {
      departments =
        this.extractOfficialDepartments(
          departmentsPage.$
        );
    }


    // ---------------------------------------------------
    // 6. OFFICIAL SERVICES
    // ---------------------------------------------------

    let services = [];

    if (
      facilitiesPage
    ) {
      services =
        this.extractOfficialServices(
          facilitiesPage.$
        );
    }


    // ---------------------------------------------------
    // 7. OFFICIAL DOCTORS
    // ---------------------------------------------------

    let doctors = [];

    if (
      doctorsPage
    ) {
      doctors =
        this.extractOfficialDoctors(
          doctorsPage.$
        );
    }


    // ---------------------------------------------------
    // 8. MARHAM FALLBACK
    // ---------------------------------------------------

    let marham = null;

    if (
      !officialPages.length ||
      !departments.length ||
      !doctors.length ||
      !description
    ) {
      marham =
        await this.crawlMarhamFallback(
          kphcc
        );
    }


    // ---------------------------------------------------
    // 9. MERGE VERIFIED FALLBACK DATA
    // ---------------------------------------------------

    let specialties = [];

    if (marham) {
      specialties =
        this.unique(
          marham.specialties
        );


      doctors =
        this.unique([
          ...doctors,
          ...marham.doctors,
        ]);


      if (
        !description &&
        marham.description
      ) {
        description =
          marham.description;
      }
    }


    // ---------------------------------------------------
    // 10. VERIFIED WEBSITE
    // ---------------------------------------------------

    /*
     * Official website is stored only if at least
     * one official page was successfully downloaded
     * and identity-verified.
     */

    const website =
      officialPages.length
        ? this.OFFICIAL_PAGES.home
        : null;


    // ---------------------------------------------------
    // 11. SOURCE URLS
    // ---------------------------------------------------

    const sourceUrls =
      this.unique([
        kphcc.sourceUrl,

        ...officialPages.map(
          page =>
            page.sourceUrl
        ),

        marham
          ? marham.sourceUrl
          : null,
      ]);


    // ---------------------------------------------------
    // 12. FINAL OBJECT
    // ---------------------------------------------------

    const result = {
      facilityId:
        `${this.slugify(kphcc.name)}-${this.slugify(kphcc.district)}`,

      category:
        'hospital',

      name:
        kphcc.name,

      city:
        kphcc.district,

      /*
       * KPHCC remains the canonical address source.
       */
      address:
        kphcc.address,

      website,

      phones:
        this.unique(phones),

      emails:
        this.unique(emails),

      description,

      /*
       * Only official verified departments go here.
       * Marham specialties are kept separately in
       * crawlerMetadata instead of pretending that
       * they are confirmed hospital departments.
       */
      departments:
        this.unique(departments),

      services:
        this.unique(services),

      doctors:
        this.unique(doctors),

      sourceUrls,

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

        officialWebsiteAccessible:
          officialPages.length > 0,

        verifiedOfficialPages:
          officialPages.map(
            page =>
              page.sourceUrl
          ),

        marhamVerified:
          Boolean(marham),

        marhamListingAddress:
          marham
            ? marham.address
            : null,

        specialties,
      },
    };


    // ---------------------------------------------------
    // OUTPUT
    // ---------------------------------------------------

    console.log(
      '\n======================================'
    );

    console.log(
      'FINAL MULTI-SOURCE RESULT'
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
      'Category:',
      result.category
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
      'Website:',
      result.website
    );

    console.log(
      'Phones:',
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
      'Specialties:',
      result.crawlerMetadata.specialties
    );

    console.log(
      'Services:',
      result.services
    );

    console.log(
      'Doctors:',
      result.doctors
    );

    console.log(
      'Source URLs:',
      result.sourceUrls
    );

    console.log(
      'Metadata:',
      result.crawlerMetadata
    );


    if (
      !officialPages.length
    ) {
      console.log(
        '\n⚠️ Official Al Rasheed website is currently unavailable from this network.'
      );

      if (marham) {
        console.log(
          '✅ Verified Marham fallback data was used.'
        );
      }
    }


    if (
      !result.description
    ) {
      console.log(
        'ℹ️ No reliable hospital description was found, so description remains null.'
      );
    }


    console.log(
      '\n✅ Al Rasheed multi-source crawler completed.'
    );

    console.log(
      'MongoDB was NOT changed.'
    );


    return result;
  }
}

const instance = new AlRasheedHospitalCrawler();

module.exports = {
  crawlAlRasheedHospital: instance.crawlAlRasheedHospital.bind(instance),
};
