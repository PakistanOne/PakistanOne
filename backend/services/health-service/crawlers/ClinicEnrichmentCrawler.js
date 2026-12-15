const axios = require('axios');
const cheerio = require('cheerio');
const {
  crawlInstaCareClinic,
} = require('./InstaCareClinicAdapter');
const {
  crawlMarhamClinic,
} = require('./MarhamClinicAdapter');

class ClinicEnrichmentCrawler {
  crawlInstaCareClinic = crawlInstaCareClinic;
  crawlMarhamClinic = crawlMarhamClinic;
  // CONSTANTS
  THIRD_PARTY_DOMAINS = [
    'instacare.pk',
    'lookup.pk',
    'oladoc.com',
    'marham.pk',
    'healthwire.pk',
  ];
  SOCIAL_DOMAINS = [
    'facebook.com',
    'instagram.com',
    'twitter.com',
    'x.com',
    'linkedin.com',
    'youtube.com',
    'tiktok.com',
  ];
  PLATFORM_EMAIL_DOMAINS = [
    'instacare.pk',
    'lookup.pk',
    'oladoc.com',
    'marham.pk',
    'healthwire.pk',
  ];
  NON_MEDICAL_SERVICES = [
    'appointment booking',
    'book appointment',
    'online appointment',
    'online consultation',
    'call now',
    'contact us',
    'view profile',
    'read more',
    'book now',
    'consult now',
    'video consultation',
  ];

  // BASIC HELPERS
  cleanText(value) {
    return String(value || '')
      .replace(/\s+/g, ' ')
      .trim();
  }

  unique(values = []) {
    return [
      ...new Set(
        values
          .map(this.cleanText.bind(this))
          .filter(Boolean)
      ),
    ];
  }

  normalizeUrl(value) {
    const text = this.cleanText(value);

    if (!text) {
      return null;
    }

    try {
      return new URL(text).href;
    } catch (_) {
      return null;
    }
  }

  getHostname(value) {
    try {
      return new URL(value)
        .hostname
        .toLowerCase()
        .replace(/^www\./, '');
    } catch (_) {
      return '';
    }
  }

  matchesDomain(value, domains) {
    const hostname = this.getHostname(value);

    if (!hostname) {
      return false;
    }

    return domains.some(
      domain =>
        hostname === domain ||
        hostname.endsWith(`.${domain}`)
    );
  }

  isThirdPartyDomain(value) {
    return this.matchesDomain(
      value,
      this.THIRD_PARTY_DOMAINS
    );
  }

  isSocialDomain(value) {
    return this.matchesDomain(
      value,
      this.SOCIAL_DOMAINS
    );
  }

  isBlockedWebsite(value) {
    return (
      this.isThirdPartyDomain(value) ||
      this.isSocialDomain(value)
    );
  }

  isPlatformEmail(email) {
    const value =
      this.cleanText(email).toLowerCase();

    const domain =
      value.split('@')[1] || '';

    return this.PLATFORM_EMAIL_DOMAINS.some(
      blocked =>
        domain === blocked ||
        domain.endsWith(`.${blocked}`)
    );
  }

  // JSON-LD
  extractJsonLd($) {
    const items = [];

    $('script[type="application/ld+json"]').each(
      (_, element) => {
        const raw =
          $(element).html();

        if (!raw) {
          return;
        }

        try {
          const parsed =
            JSON.parse(raw);

          if (Array.isArray(parsed)) {
            items.push(...parsed);
          } else {
            items.push(parsed);
          }
        } catch (_) {
          // Ignore malformed JSON-LD.
        }
      }
    );

    return items;
  }

  flattenJsonLd(items = []) {
    const output = [];

    function visit(value) {
      if (!value) {
        return;
      }

      if (Array.isArray(value)) {
        value.forEach(visit);
        return;
      }

      if (typeof value !== 'object') {
        return;
      }

      output.push(value);

      if (value['@graph']) {
        visit(value['@graph']);
      }
    }

    items.forEach(visit);

    return output;
  }

  // PHONE HELPERS
  normalizePhone(value) {
    return this.cleanText(value)
      .replace(/[^\d+]/g, '');
  }

  looksLikePakistanPhone(value) {
    const phone =
      this.normalizePhone(value);

    return (
      /^03\d{9}$/.test(phone) ||
      /^\+923\d{9}$/.test(phone) ||
      /^0\d{9,10}$/.test(phone) ||
      /^\+92\d{9,11}$/.test(phone)
    );
  }

  extractPhones($) {
    const phones = [];

    /*
     * Only explicit telephone links are used.
     *
     * This is important because scanning the
     * complete page can accidentally capture
     * directory/platform helplines.
     */

    $('a[href^="tel:"]').each(
      (_, element) => {
        const href =
          $(element).attr('href');

        if (!href) {
          return;
        }

        const phone =
          href.replace(
            /^tel:/i,
            ''
          );

        if (
          this.looksLikePakistanPhone(phone)
        ) {
          phones.push(phone);
        }
      }
    );

    return this.unique(phones);
  }

  // EMAILS
  extractEmails($) {
    const emails = [];

    $('a[href^="mailto:"]').each(
      (_, element) => {
        const href =
          $(element).attr('href');

        if (!href) {
          return;
        }

        const email =
          href
            .replace(
              /^mailto:/i,
              ''
            )
            .split('?')[0]
            .toLowerCase();

        if (
          email &&
          !this.isPlatformEmail(email)
        ) {
          emails.push(email);
        }
      }
    );

    return this.unique(emails);
  }

  // ADDRESS
  formatStructuredAddress(address) {
    if (!address) {
      return null;
    }

    if (
      typeof address === 'string'
    ) {
      return (
        this.cleanText(address) ||
        null
      );
    }

    if (
      typeof address !== 'object'
    ) {
      return null;
    }

    const parts = [
      address.streetAddress,
      address.addressLocality,
      address.addressRegion,
      address.postalCode,
      address.addressCountry,
    ]
      .map(this.cleanText.bind(this))
      .filter(Boolean);

    return (
      this.unique(parts).join(', ') ||
      null
    );
  }

  extractAddress($, jsonObjects) {
    for (
      const item of jsonObjects
    ) {
      const address =
        this.formatStructuredAddress(
          item.address
        );

      if (address) {
        return address;
      }

      const locationAddress =
        this.formatStructuredAddress(
          item.location?.address
        );

      if (locationAddress) {
        return locationAddress;
      }
    }

    return null;
  }

  // DESCRIPTION
  extractDescription($) {
    const description =
      this.cleanText(
        $('meta[name="description"]')
          .attr('content')
      );

    return description || null;
  }

  // SERVICES
  isValidMedicalService(value) {
    const text =
      this.cleanText(value);

    if (
      !text ||
      text.length < 2 ||
      text.length > 120
    ) {
      return false;
    }

    const lower = text.toLowerCase();
    // Reject nonsensical all-consonant text found in some directory profiles.
    if (/^[a-z]{6,}$/i.test(text) && !/[aeiou]/i.test(text)) return false;

    if (
      this.NON_MEDICAL_SERVICES.some(
        blocked =>
          lower === blocked ||
          lower.includes(blocked)
      )
    ) {
      return false;
    }

    const badPhrases = [
      'best doctor',
      'best doctors',
      'best pulmonologist',
      'find doctor',
      'find doctors',
      'doctor near me',
      'doctors in',
      'hospitals in',
      'clinics in',
      'privacy policy',
      'terms and conditions',
      'download app',
      'sign in',
      'login',
      'register',
    ];

    if (
      badPhrases.some(
        phrase =>
          lower.includes(phrase)
      )
    ) {
      return false;
    }

    return true;
  }

  addService(services, value) {
    if (
      Array.isArray(value)
    ) {
      value.forEach(
        item =>
          this.addService(
            services,
            item
          )
      );

      return;
    }

    if (
      value &&
      typeof value === 'object'
    ) {
      this.addService(
        services,
        value.name
      );

      return;
    }

    if (
      typeof value !== 'string'
    ) {
      return;
    }

    if (
      this.isValidMedicalService(value)
    ) {
      services.push(
        this.cleanText(value)
      );
    }
  }

  extractServices($, jsonObjects) {
    const services = [];

    /*
     * Structured medical information
     * is preferred.
     */

    for (
      const item of jsonObjects
    ) {
      this.addService(
        services,
        item.medicalSpecialty
      );

      this.addService(
        services,
        item.specialty
      );

      this.addService(
        services,
        item.availableService
      );

      this.addService(
        services,
        item.knowsAbout
      );
    }

    /*
     * Then inspect only clearly-labelled
     * medical sections.
     */

    $('h1, h2, h3, h4, h5').each(
      (_, heading) => {
        const headingText =
          this.cleanText(
            $(heading).text()
          ).toLowerCase();

        const relevant = [
          'services',
          'treatments',
          'specialities',
          'specialties',
          'expertise',
          'procedures',
          'conditions treated',
        ].some(
          keyword =>
            headingText.includes(
              keyword
            )
        );

        if (!relevant) {
          return;
        }

        let current =
          $(heading).next();

        for (
          let i = 0;
          i < 15 && current.length;
          i++
        ) {
          if (
            current.is(
              'h1, h2, h3, h4, h5'
            )
          ) {
            break;
          }

          current
            .find('li')
            .addBack('li')
            .each(
              (__, element) => {
                this.addService(
                  services,
                  $(element).text()
                );
              }
            );

          current =
            current.next();
        }
      }
    );

    return this.unique(services);
  }

  // OPENING HOURS
  normalizeDay(value) {
    if (!value) {
      return '';
    }

    return this.cleanText(value)
      .split('/')
      .pop();
  }

  isValidOpeningHours(value) {
    const text =
      this.cleanText(value);

    if (!text) {
      return false;
    }

    const lower =
      text.toLowerCase();

    const forbidden = [
      'best doctor',
      'best doctors',
      'best pulmonologist',
      'doctor in islamabad',
      'doctor in lahore',
      'doctor in karachi',
      'appointment booking',
      'privacy policy',
      'terms and conditions',
    ];

    if (
      forbidden.some(
        phrase =>
          lower.includes(phrase)
      )
    ) {
      return false;
    }

    /*
     * Must contain an actual time.
     */

    const hasTime =
      /\b(?:[01]?\d|2[0-3]):[0-5]\d\b/.test(
        text
      ) ||
      /\b(?:0?[1-9]|1[0-2])(?::[0-5]\d)?\s*(?:am|pm)\b/i.test(
        text
      );

    return hasTime;
  }

  formatHoursSpecification(specification) {
    if (!specification) {
      return [];
    }

    if (
      Array.isArray(specification)
    ) {
      return specification.flatMap(
        this.formatHoursSpecification.bind(this)
      );
    }

    if (
      typeof specification ===
      'string'
    ) {
      return this.isValidOpeningHours(
        specification
      )
        ? [this.cleanText(specification)]
        : [];
    }

    if (
      typeof specification !==
      'object'
    ) {
      return [];
    }

    const days =
      Array.isArray(
        specification.dayOfWeek
      )
        ? specification.dayOfWeek
        : specification.dayOfWeek
          ? [specification.dayOfWeek]
          : [];

    const dayText =
      days
        .map(this.normalizeDay.bind(this))
        .filter(Boolean)
        .join(', ');

    const opens =
      this.cleanText(
        specification.opens
      );

    const closes =
      this.cleanText(
        specification.closes
      );

    if (
      !opens ||
      !closes
    ) {
      return [];
    }

    const result =
      dayText
        ? `${dayText}: ${opens} - ${closes}`
        : `${opens} - ${closes}`;

    return this.isValidOpeningHours(
      result
    )
      ? [result]
      : [];
  }

  extractOpeningHours($, jsonObjects) {
    const hours = [];

    /*
     * 1. JSON-LD
     */

    for (
      const item of jsonObjects
    ) {
      hours.push(
        ...this.formatHoursSpecification(
          item.openingHoursSpecification
        )
      );

      if (
        typeof item.openingHours ===
          'string' &&
        this.isValidOpeningHours(
          item.openingHours
        )
      ) {
        hours.push(
          this.cleanText(
            item.openingHours
          )
        );
      }

      if (item.location) {
        hours.push(
          ...this.formatHoursSpecification(
            item.location
              .openingHoursSpecification
          )
        );

        if (
          typeof item.location
            .openingHours ===
            'string' &&
          this.isValidOpeningHours(
            item.location.openingHours
          )
        ) {
          hours.push(
            this.cleanText(
              item.location.openingHours
            )
          );
        }
      }
    }

    /*
     * 2. Explicit schema markup
     */

    $('[itemprop="openingHours"]').each(
      (_, element) => {
        const value =
          $(element).attr('content') ||
          $(element).text();

        if (
          this.isValidOpeningHours(value)
        ) {
          hours.push(
            this.cleanText(value)
          );
        }
      }
    );

    /*
     * IMPORTANT:
     *
     * We do NOT scan the entire body.
     * That previously caused SEO text and
     * unrelated content to become timings.
     */

    const cleaned =
      this.unique(hours);

    return cleaned.length
      ? cleaned.join(' | ')
      : null;
  }

  // OFFICIAL WEBSITE
  extractOfficialWebsite($, sourceUrl) {
    /*
     * A third-party directory itself is
     * never treated as the clinic website.
     */

    if (
      !this.isBlockedWebsite(sourceUrl)
    ) {
      return this.normalizeUrl(
        sourceUrl
      );
    }

    /*
     * Only explicit official-website
     * links are accepted.
     */

    const candidates = [];

    $('a[href]').each(
      (_, element) => {
        const anchorText =
          this.cleanText(
            $(element).text()
          ).toLowerCase();

        if (
          anchorText ===
            'official website' ||
          anchorText ===
            'clinic website' ||
          anchorText ===
            'hospital website'
        ) {
          candidates.push(
            $(element).attr('href')
          );
        }
      }
    );

    for (
      const candidate of candidates
    ) {
      const url =
        this.normalizeUrl(candidate);

      if (
        url &&
        !this.isBlockedWebsite(url)
      ) {
        return url;
      }
    }

    return null;
  }

  // GENERIC SOURCE FETCH
  async fetchSource(sourceUrl) {
    const url =
      this.normalizeUrl(sourceUrl);

    if (!url) {
      throw new Error(
        'A valid source URL is required.'
      );
    }

    const response =
      await axios.get(
        url,
        {
          timeout: 20000,
          maxRedirects: 5,

          headers: {
            'User-Agent':
              'Mozilla/5.0 (compatible; PakistanOneHealthCrawler/1.0)',

            Accept:
              'text/html,application/xhtml+xml',
          },
        }
      );

    return {
      finalUrl:
        response.request?.res
          ?.responseUrl ||
        url,

      html:
        response.data,
    };
  }

  // ENRICH ONE CLINIC
  async enrichClinic(clinic, verifiedSourceUrls = []) {
    if (!clinic) {
      throw new Error(
        'Clinic data is required.'
      );
    }

    if (
      !Array.isArray(
        verifiedSourceUrls
      ) ||
      verifiedSourceUrls.length === 0
    ) {
      throw new Error(
        `No verified enrichment source supplied for ${clinic.name}.`
      );
    }

    const enriched = {
      ...clinic,

      phones:
        Array.isArray(clinic.phones)
          ? [...clinic.phones]
          : [],

      emails:
        Array.isArray(clinic.emails)
          ? [...clinic.emails]
          : [],

      services:
        Array.isArray(clinic.services)
          ? [...clinic.services]
          : [],

      sourceUrls:
        Array.isArray(clinic.sourceUrls)
          ? [...clinic.sourceUrls]
          : [],
    };

    /*
     * Keep all timing candidates.
     *
     * If two sources disagree, we will NOT
     * randomly select one.
     */

    const openingHourCandidates = [];

    if (
      enriched.openingHours &&
      this.isValidOpeningHours(
        enriched.openingHours
      )
    ) {
      openingHourCandidates.push({
        source: 'existing-record',

        value:
          this.cleanText(
            enriched.openingHours
          ),
      });
    }

    for (
      const sourceUrl of
      verifiedSourceUrls
    ) {
      try {
        const hostname =
          this.getHostname(sourceUrl);

        // ==================================================
        // INSTACARE
        // ==================================================

        if (
          hostname ===
          'instacare.pk'
        ) {
          console.log(
            `Enriching ${clinic.name} with InstaCare adapter: ${sourceUrl}`
          );

          const data =
            await this.crawlInstaCareClinic(
              sourceUrl
            );

          if (
            Array.isArray(
              data.services
            )
          ) {
            enriched.services =
              this.unique([
                ...enriched.services,
                ...data.services,
              ]).filter(
                this.isValidMedicalService.bind(this)
              );
          }

          if (
            data.specialty &&
            this.isValidMedicalService(
              data.specialty
            )
          ) {
            enriched.services =
              this.unique([
                ...enriched.services,
                data.specialty,
              ]).filter(
                this.isValidMedicalService.bind(this)
              );
          }

          if (
            data.openingHours &&
            this.isValidOpeningHours(
              data.openingHours
            )
          ) {
            openingHourCandidates.push({
              source: sourceUrl,

              value:
                this.cleanText(
                  data.openingHours
                ),
            });
          }

          if (
            !this.cleanText(
              enriched.address
            ) &&
            this.cleanText(
              data.address
            )
          ) {
            enriched.address =
              data.address;
          }

          enriched.sourceUrls.push(
            sourceUrl
          );

          /*
           * IMPORTANT:
           *
           * InstaCare platform contact details
           * are NOT treated as clinic contacts.
           */

          continue;
        }

        // ==================================================
        // MARHAM
        // ==================================================

        if (
          hostname ===
          'marham.pk'
        ) {
          console.log(
            `Enriching ${clinic.name} with Marham adapter: ${sourceUrl}`
          );

          const data =
            await this.crawlMarhamClinic(
              sourceUrl
            );

          if (
            Array.isArray(
              data.services
            )
          ) {
            enriched.services =
              this.unique([
                ...enriched.services,
                ...data.services,
              ]).filter(
                this.isValidMedicalService.bind(this)
              );
          }

          if (
            data.specialty &&
            this.isValidMedicalService(
              data.specialty
            )
          ) {
            enriched.services =
              this.unique([
                ...enriched.services,
                data.specialty,
              ]).filter(
                this.isValidMedicalService.bind(this)
              );
          }

          if (
            data.openingHours &&
            this.isValidOpeningHours(
              data.openingHours
            )
          ) {
            openingHourCandidates.push({
              source: sourceUrl,

              value:
                this.cleanText(
                  data.openingHours
                ),
            });
          }

          if (
            !this.cleanText(
              enriched.address
            ) &&
            this.cleanText(
              data.address
            )
          ) {
            enriched.address =
              data.address;
          }

          enriched.sourceUrls.push(
            sourceUrl
          );

          /*
           * Marham's platform helpline is NOT
           * treated as a clinic direct phone.
           */

          continue;
        }

        // ==================================================
        // GENERIC WEBSITE
        // ==================================================

        console.log(
          `Enriching ${clinic.name}: ${sourceUrl}`
        );

        const {
          html,
          finalUrl,
        } =
          await this.fetchSource(
            sourceUrl
          );

        const $ =
          cheerio.load(html);

        const jsonObjects =
          this.flattenJsonLd(
            this.extractJsonLd($)
          );

        const phones =
          this.extractPhones($);

        const emails =
          this.extractEmails($);

        const services =
          this.extractServices(
            $,
            jsonObjects
          );

        const openingHours =
          this.extractOpeningHours(
            $,
            jsonObjects
          );

        const sourceAddress =
          this.extractAddress(
            $,
            jsonObjects
          );

        const description =
          this.extractDescription($);

        const officialWebsite =
          this.extractOfficialWebsite(
            $,
            finalUrl
          );

        // ==================================================
        // MERGE PHONES
        // ==================================================

        enriched.phones =
          this.unique([
            ...enriched.phones,
            ...phones,
          ]).filter(
            this.looksLikePakistanPhone.bind(this)
          );

        // ==================================================
        // MERGE EMAILS
        // ==================================================

        enriched.emails =
          this.unique([
            ...enriched.emails,
            ...emails,
          ]).filter(
            email =>
              !this.isPlatformEmail(
                email
              )
          );

        // ==================================================
        // MERGE SERVICES
        // ==================================================

        enriched.services =
          this.unique([
            ...enriched.services,
            ...services,
          ]).filter(
            this.isValidMedicalService.bind(this)
          );

        // ==================================================
        // ADDRESS
        // ==================================================

        if (
          !this.cleanText(
            enriched.address
          ) &&
          sourceAddress
        ) {
          enriched.address =
            sourceAddress;
        }

        // ==================================================
        // DESCRIPTION
        // ==================================================

        if (
          !this.cleanText(
            enriched.description
          ) &&
          description
        ) {
          enriched.description =
            description;
        }

        // ==================================================
        // TIMING CANDIDATE
        // ==================================================

        if (
          openingHours &&
          this.isValidOpeningHours(
            openingHours
          )
        ) {
          openingHourCandidates.push({
            source: finalUrl,

            value:
              this.cleanText(
                openingHours
              ),
          });
        }

        // ==================================================
        // OFFICIAL WEBSITE
        // ==================================================

        if (
          !this.cleanText(
            enriched.website
          ) &&
          officialWebsite
        ) {
          enriched.website =
            officialWebsite;
        }

        enriched.sourceUrls.push(
          finalUrl
        );
      } catch (error) {
        console.error(
          `Could not enrich ${clinic.name} from ${sourceUrl}: ${error.message}`
        );
      }
    }

    // ==================================================
    // FINAL TIMING RESOLUTION
    // ==================================================

    const uniqueTimingCandidates =
      [];

    for (
      const candidate of
      openingHourCandidates
    ) {
      const exists =
        uniqueTimingCandidates.some(
          existing =>
            existing.value.toLowerCase() ===
            candidate.value.toLowerCase()
        );

      if (!exists) {
        uniqueTimingCandidates.push(
          candidate
        );
      }
    }

    if (
      uniqueTimingCandidates.length ===
      1
    ) {
      enriched.openingHours =
        uniqueTimingCandidates[0].value;
    } else if (
      uniqueTimingCandidates.length >
      1
    ) {
      /*
       * VERY IMPORTANT:
       *
       * Example:
       *
       * Source A:
       * 04:00 PM - 08:30 PM
       *
       * Source B:
       * 06:30 PM - 08:30 PM
       *
       * We do NOT choose either one.
       *
       * We mark it unresolved instead.
       */

      enriched.openingHours =
        null;

      console.warn(
        `Opening-hours conflict for ${clinic.name}. No timing was selected automatically.`
      );

      uniqueTimingCandidates.forEach(
        candidate => {
          console.warn(
            `  ${candidate.source}: ${candidate.value}`
          );
        }
      );
    } else {
      enriched.openingHours =
        null;
    }

    // ==================================================
    // FINAL SAFETY CLEANUP
    // ==================================================

    enriched.phones =
      this.unique(
        enriched.phones
      ).filter(
        this.looksLikePakistanPhone.bind(this)
      );

    enriched.emails =
      this.unique(
        enriched.emails
      ).filter(
        email =>
          !this.isPlatformEmail(
            email
          )
      );

    enriched.services =
      this.unique(
        enriched.services
      ).filter(
        this.isValidMedicalService.bind(this)
      );

    enriched.sourceUrls =
      this.unique(
        enriched.sourceUrls
      );

    /*
     * Third-party/social websites must never
     * survive as official clinic website.
     */

    if (
      enriched.website &&
      this.isBlockedWebsite(
        enriched.website
      )
    ) {
      enriched.website =
        null;
    }

    /*
     * Invalid timing must never survive.
     */

    if (
      enriched.openingHours &&
      !this.isValidOpeningHours(
        enriched.openingHours
      )
    ) {
      enriched.openingHours =
        null;
    }

    enriched.lastCrawledAt =
      new Date();

    return enriched;
  }

  // VALIDATION
  validateEnrichedClinic(clinic) {
    const missingFields = [];
    const invalidFields = [];

    // ------------------------------------------
    // NAME
    // ------------------------------------------

    if (
      !this.cleanText(clinic.name)
    ) {
      missingFields.push(
        'name'
      );
    }

    // ------------------------------------------
    // CITY
    // ------------------------------------------

    if (
      !this.cleanText(clinic.city)
    ) {
      missingFields.push(
        'city'
      );
    }

    // ------------------------------------------
    // ADDRESS
    // ------------------------------------------

    if (
      !this.cleanText(clinic.address)
    ) {
      missingFields.push(
        'address'
      );
    }

    // ------------------------------------------
    // PHONE
    // ------------------------------------------

    if (
      !Array.isArray(
        clinic.phones
      ) ||
      clinic.phones.length === 0
    ) {
      missingFields.push(
        'phones'
      );
    } else if (
      clinic.phones.some(
        phone =>
          !this.looksLikePakistanPhone(
            phone
          )
      )
    ) {
      invalidFields.push(
        'phones'
      );
    }

    // ------------------------------------------
    // SERVICES
    // ------------------------------------------

    if (
      !Array.isArray(
        clinic.services
      ) ||
      clinic.services.length === 0
    ) {
      missingFields.push(
        'services'
      );
    }

    // ------------------------------------------
    // OPENING HOURS
    // ------------------------------------------

    if (
      !this.cleanText(
        clinic.openingHours
      )
    ) {
      missingFields.push(
        'openingHours'
      );
    } else if (
      !this.isValidOpeningHours(
        clinic.openingHours
      )
    ) {
      invalidFields.push(
        'openingHours'
      );
    }

    // ------------------------------------------
    // COORDINATES
    // ------------------------------------------
    //
    // Coordinates are OPTIONAL.
    //
    // They will be handled separately by the
    // application/map layer.
    //
    // If coordinates happen to exist, however,
    // validate them so invalid coordinates are
    // not silently accepted.
    // ------------------------------------------

    if (
      clinic.latitude != null
    ) {
      const latitude =
        Number(
          clinic.latitude
        );

      if (
        !Number.isFinite(latitude) ||
        latitude < -90 ||
        latitude > 90
      ) {
        invalidFields.push(
          'latitude'
        );
      }
    }

    if (
      clinic.longitude != null
    ) {
      const longitude =
        Number(
          clinic.longitude
        );

      if (
        !Number.isFinite(longitude) ||
        longitude < -180 ||
        longitude > 180
      ) {
        invalidFields.push(
          'longitude'
        );
      }
    }

    // ------------------------------------------
    // WEBSITE
    // ------------------------------------------

    if (
      clinic.website &&
      this.isBlockedWebsite(
        clinic.website
      )
    ) {
      invalidFields.push(
        'website'
      );
    }

    // ------------------------------------------
    // EMAIL
    // ------------------------------------------

    if (
      Array.isArray(
        clinic.emails
      ) &&
      clinic.emails.some(
        this.isPlatformEmail.bind(this)
      )
    ) {
      invalidFields.push(
        'emails'
      );
    }

    return {
      valid:
        missingFields.length === 0 &&
        invalidFields.length === 0,

      missingFields,

      invalidFields,
    };
  }
}

const instance = new ClinicEnrichmentCrawler();

module.exports = {
  isValidMedicalService: instance.isValidMedicalService.bind(instance),
  enrichClinic: instance.enrichClinic.bind(instance),
  validateEnrichedClinic: instance.validateEnrichedClinic.bind(instance),
};
