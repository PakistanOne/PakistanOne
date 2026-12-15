const axios = require('axios');
const cheerio = require('cheerio');

class InstaCareClinicAdapter {
  // SERVICE VALIDATION
  BAD_SERVICE_TEXT = [
    'treatments',
    'diseases',
    'show more',
    'show less',
    'book appointment',
    'book now',
    'appointment booking',
    'online consultation',
    'video consultation',
    'call now',
    'contact us',
    'view profile',
    'read more',
    'see more',
    'login',
    'sign in',
    'register',
    'download app',
    'privacy policy',
    'terms and conditions',
    'general physician in',
    'best general physician',
    'best doctor',
    'best doctors',
    'doctor near me',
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

  isInstacareUrl(url) {
    try {
      const hostname = new URL(url)
        .hostname
        .toLowerCase()
        .replace(/^www\./, '');

      return (
        hostname === 'instacare.pk' ||
        hostname.endsWith('.instacare.pk')
      );
    } catch (_) {
      return false;
    }
  }

  getBodyText($) {
    return this.cleanText(
      $('body').text()
    );
  }

  isValidService(value) {
    const text = this.cleanText(value);

    if (
      !text ||
      text.length < 2 ||
      text.length > 100
    ) {
      return false;
    }

    const lower =
      text.toLowerCase();

    if (
      this.BAD_SERVICE_TEXT.some(
        blocked =>
          lower === blocked ||
          lower.includes(blocked)
      )
    ) {
      return false;
    }

    // Reject timings accidentally captured
    // as services.
    if (
      /\b(?:am|pm)\b/i.test(text) &&
      /\d/.test(text)
    ) {
      return false;
    }

    // Reject phone-like values.
    if (
      /^\+?\d[\d\s()-]{7,}$/.test(text)
    ) {
      return false;
    }

    // Reject URLs.
    if (
      /^https?:\/\//i.test(text)
    ) {
      return false;
    }

    return true;
  }

  addService(services, value) {
    const text =
      this.cleanText(value);

    if (
      this.isValidService(text)
    ) {
      services.push(text);
    }
  }

  // SERVICES
  extractServicesFromHeading($) {
    const services = [];

    $('h1, h2, h3, h4, h5, h6').each(
      (_, heading) => {
        const headingText =
          this.cleanText(
            $(heading).text()
          ).toLowerCase();

        const isServiceHeading =
          headingText === 'services' ||
          headingText === 'treatments' ||
          headingText.includes(
            'services offered'
          ) ||
          headingText.includes(
            'treatments offered'
          ) ||
          headingText.includes(
            'conditions treated'
          );

        if (!isServiceHeading) {
          return;
        }

        let current =
          $(heading).next();

        let inspected = 0;

        while (
          current.length &&
          inspected < 12
        ) {
          if (
            current.is(
              'h1, h2, h3, h4, h5, h6'
            )
          ) {
            break;
          }

          current
            .find(
              'li, a, span, p, button'
            )
            .addBack(
              'li, a, span, p, button'
            )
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

          inspected++;
        }
      }
    );

    return this.unique(services);
  }

  extractServicesFromLinks($) {
    const services = [];

    /*
     * InstaCare treatment/service links
     * may not always be direct siblings
     * of the Services heading.
     *
     * We therefore inspect medical-looking
     * links but apply strict filtering.
     */
    $('a[href]').each(
      (_, element) => {
        const href =
          this.cleanText(
            $(element).attr('href')
          ).toLowerCase();

        const text =
          this.cleanText(
            $(element).text()
          );

        if (!text) {
          return;
        }

        const looksMedical =
          href.includes('/treatment') ||
          href.includes('/services') ||
          href.includes('/disease') ||
          href.includes('/condition');

        if (
          looksMedical &&
          this.isValidService(text)
        ) {
          services.push(text);
        }
      }
    );

    return this.unique(services);
  }

  extractServicesFromPageText($) {
    const services = [];

    const bodyText =
      this.getBodyText($);

    /*
     * This is a controlled fallback for
     * InstaCare doctor pages.
     *
     * Search only the text located between
     * "Services" and the next known section.
     */

    const match =
      bodyText.match(
        /\bServices\b([\s\S]*?)(?=\b(?:FAQs?|Frequently Asked Questions|Education|Experience|Reviews?|Practice|Availability|Similar Doctors|Related Doctors)\b)/i
      );

    if (!match) {
      return services;
    }

    let section =
      this.cleanText(match[1]);

    section = section
      .replace(
        /\bShow More\b/gi,
        ' '
      )
      .replace(
        /\bShow Less\b/gi,
        ' '
      );

    /*
     * Try separators commonly produced
     * when cards/list items are converted
     * to page text.
     */
    const candidates =
      section
        .split(
          /\s{2,}|[•|]/g
        )
        .map(this.cleanText.bind(this))
        .filter(Boolean);

    for (
      const candidate
      of candidates
    ) {
      this.addService(
        services,
        candidate
      );
    }

    return this.unique(services);
  }

  extractServices($) {
    const services = [
      ...this.extractServicesFromHeading($),
      ...this.extractServicesFromLinks($),
    ];

    /*
     * Only use text fallback when DOM
     * extraction found nothing.
     */
    if (
      services.length === 0
    ) {
      services.push(
        ...this.extractServicesFromPageText($)
      );
    }

    return this.unique(
      services
    ).filter(
      this.isValidService.bind(this)
    );
  }

  // CLINIC ADDRESS
  extractClinicAddress($) {
    let address = null;

    // ----------------------------------------------
    // 1. JSON-LD
    // ----------------------------------------------

    $('script[type="application/ld+json"]').each(
      (_, element) => {
        if (address) {
          return;
        }

        const raw =
          $(element).html();

        if (!raw) {
          return;
        }

        try {
          const data =
            JSON.parse(raw);

          const items =
            Array.isArray(data)
              ? data
              : data['@graph']
                ? data['@graph']
                : [data];

          for (
            const item
            of items
          ) {
            if (!item) {
              continue;
            }

            const candidate =
              item.address ||
              item.location?.address;

            if (
              typeof candidate ===
              'string'
            ) {
              const text =
                this.cleanText(candidate);

              if (text) {
                address = text;
                break;
              }
            }

            if (
              candidate &&
              typeof candidate ===
              'object'
            ) {
              const parts = [
                candidate.streetAddress,
                candidate.addressLocality,
                candidate.addressRegion,
                candidate.postalCode,
                candidate.addressCountry,
              ]
                .map(this.cleanText.bind(this))
                .filter(Boolean);

              if (
                parts.length > 0
              ) {
                address =
                  this.unique(parts)
                    .join(', ');

                break;
              }
            }
          }
        } catch (_) {
          // Ignore malformed JSON-LD.
        }
      }
    );

    if (address) {
      return address;
    }

    // ----------------------------------------------
    // 2. Visible clinic/practice section
    // ----------------------------------------------

    $('h1, h2, h3, h4, h5').each(
      (_, heading) => {
        if (address) {
          return;
        }

        const headingText =
          this.cleanText(
            $(heading).text()
          ).toLowerCase();

        const relevant =
          headingText.includes('clinic') ||
          headingText.includes('practice') ||
          headingText.includes('location');

        if (!relevant) {
          return;
        }

        let current =
          $(heading).next();

        for (
          let i = 0;
          i < 10 &&
          current.length;
          i++
        ) {
          const text =
            this.cleanText(
              current.text()
            );

          const addressMatch =
            text.match(
              /(?:address|location)\s*:\s*(.+)/i
            );

          if (
            addressMatch &&
            this.cleanText(
              addressMatch[1]
            )
          ) {
            address =
              this.cleanText(
                addressMatch[1]
              );

            return;
          }

          current =
            current.next();
        }
      }
    );

    // ----------------------------------------------
    // 3. Strict page-text fallback
    // ----------------------------------------------

    if (!address) {
      const bodyText =
        this.getBodyText($);

      const match =
        bodyText.match(
          /\b(?:Address|Location)\s*:\s*([^|]{10,200}?Abbottabad)\b/i
        );

      if (match) {
        address =
          this.cleanText(
            match[1]
          );
      }
    }

    return address;
  }

  // OPENING HOURS
  extractOpeningHours($) {
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];

    const results = [];

    const bodyText =
      this.getBodyText($);

    for (
      const day
      of days
    ) {
      /*
       * Supports:
       *
       * Monday - 06:30 PM - 08:30 PM
       * Monday: 06:30 PM - 08:30 PM
       * Monday 06:30 PM to 08:30 PM
       */

      const regex =
        new RegExp(
          `\\b${day}\\b\\s*(?:-|:)?\\s*(\\d{1,2}:\\d{2}\\s*(?:AM|PM))\\s*(?:-|to)\\s*(\\d{1,2}:\\d{2}\\s*(?:AM|PM))`,
          'i'
        );

      const match =
        bodyText.match(regex);

      if (!match) {
        continue;
      }

      const start =
        this.cleanText(
          match[1]
        ).toUpperCase();

      const end =
        this.cleanText(
          match[2]
        ).toUpperCase();

      results.push(
        `${day}: ${start} - ${end}`
      );
    }

    return results.length
      ? this.unique(results).join(' | ')
      : null;
  }

  // SPECIALTY
  extractSpecialty($) {
    // ----------------------------------------------
    // 1. JSON-LD
    // ----------------------------------------------

    let specialty = null;

    $('script[type="application/ld+json"]').each(
      (_, element) => {
        if (specialty) {
          return;
        }

        const raw =
          $(element).html();

        if (!raw) {
          return;
        }

        try {
          const data =
            JSON.parse(raw);

          const items =
            Array.isArray(data)
              ? data
              : data['@graph']
                ? data['@graph']
                : [data];

          for (
            const item
            of items
          ) {
            const candidate =
              item?.medicalSpecialty ||
              item?.specialty;

            if (
              typeof candidate ===
              'string' &&
              this.isValidService(candidate)
            ) {
              specialty =
                this.cleanText(candidate);

              break;
            }

            if (
              candidate &&
              typeof candidate ===
              'object' &&
              this.isValidService(
                candidate.name
              )
            ) {
              specialty =
                this.cleanText(
                  candidate.name
                );

              break;
            }
          }
        } catch (_) {
          // Ignore malformed JSON-LD.
        }
      }
    );

    if (specialty) {
      return specialty;
    }

    // ----------------------------------------------
    // 2. Breadcrumb / URL
    // ----------------------------------------------

    const canonical =
      $('link[rel="canonical"]')
        .attr('href') || '';

    const match =
      canonical.match(
        /\/doctors\/[^/]+\/([^/]+)\//i
      );

    if (match) {
      const value =
        match[1]
          .replace(/-/g, ' ')
          .replace(
            /\b\w/g,
            char =>
              char.toUpperCase()
          );

      if (
        this.isValidService(value)
      ) {
        return value;
      }
    }

    return null;
  }

  // QUALIFICATIONS
  extractQualifications($) {
    const bodyText =
      this.getBodyText($);

    const knownQualifications = [
      'MBBS',
      'MCPS',
      'FCPS',
      'MRCP',
      'MRCGP',
      'FRCP',
      'MD',
      'MS',
      'Diploma in Diabetes',
      'Dip. Diabetes',
      'Dip Diabetes',
    ];

    const found = [];

    for (
      const qualification
      of knownQualifications
    ) {
      const escaped =
        qualification.replace(
          /[.*+?^${}()|[\]\\]/g,
          '\\$&'
        );

      if (
        new RegExp(
          `\\b${escaped}\\b`,
          'i'
        ).test(bodyText)
      ) {
        found.push(
          qualification
        );
      }
    }

    return this.unique(found);
  }

  // CONSULTATION FEE
  extractConsultationFee($) {
    const bodyText =
      this.getBodyText($);

    const patterns = [
      /\bFee\s*:\s*Rs\.?\s*([\d,]+)/i,
      /\bConsultation Fee\s*:\s*Rs\.?\s*([\d,]+)/i,
      /\bcharges\s+Rs\.?\s*([\d,]+)/i,
      /\bRs\.?\s*([\d,]+)\s*(?:consultation|fee)/i,
    ];

    for (
      const pattern
      of patterns
    ) {
      const match =
        bodyText.match(pattern);

      if (!match) {
        continue;
      }

      const value =
        Number(
          match[1]
            .replace(/,/g, '')
        );

      if (
        Number.isFinite(value) &&
        value > 0
      ) {
        return value;
      }
    }

    return null;
  }

  // COORDINATES
  validLatitude(value) {
    const number =
      Number(value);

    return (
      Number.isFinite(number) &&
      number >= -90 &&
      number <= 90
    )
      ? number
      : null;
  }

  validLongitude(value) {
    const number =
      Number(value);

    return (
      Number.isFinite(number) &&
      number >= -180 &&
      number <= 180
    )
      ? number
      : null;
  }

  extractCoordinates($) {
    let latitude = null;
    let longitude = null;

    /*
     * Only use coordinates actually
     * embedded in InstaCare structured
     * data. Never invent coordinates.
     */

    $('script[type="application/ld+json"]').each(
      (_, element) => {
        if (
          latitude !== null &&
          longitude !== null
        ) {
          return;
        }

        const raw =
          $(element).html();

        if (!raw) {
          return;
        }

        try {
          const data =
            JSON.parse(raw);

          const items =
            Array.isArray(data)
              ? data
              : data['@graph']
                ? data['@graph']
                : [data];

          for (
            const item
            of items
          ) {
            const geo =
              item?.geo ||
              item?.location?.geo;

            if (!geo) {
              continue;
            }

            const lat =
              this.validLatitude(
                geo.latitude
              );

            const lng =
              this.validLongitude(
                geo.longitude
              );

            if (
              lat !== null &&
              lng !== null
            ) {
              latitude = lat;
              longitude = lng;
              break;
            }
          }
        } catch (_) {
          // Ignore malformed JSON-LD.
        }
      }
    );

    return {
      latitude,
      longitude,
    };
  }

  // MAIN ADAPTER
  async crawlInstaCareClinic(sourceUrl) {
    if (
      !this.isInstacareUrl(sourceUrl)
    ) {
      throw new Error(
        'InstaCareClinicAdapter only accepts instacare.pk URLs.'
      );
    }

    const response =
      await axios.get(
        sourceUrl,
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

    const $ =
      cheerio.load(
        response.data
      );

    const services =
      this.extractServices($);

    const openingHours =
      this.extractOpeningHours($);

    const address =
      this.extractClinicAddress($);

    const specialty =
      this.extractSpecialty($);

    const qualifications =
      this.extractQualifications($);

    const consultationFee =
      this.extractConsultationFee($);

    const {
      latitude,
      longitude,
    } =
      this.extractCoordinates($);

    return {
      sourceType:
        'instacare',

      sourceUrl,

      address,

      specialty,

      services,

      openingHours,

      qualifications,

      consultationFee,

      latitude,

      longitude,

      /*
       * IMPORTANT:
       *
       * InstaCare platform phone/email/
       * social links are NOT treated as
       * direct clinic contact details.
       */

      phones: [],

      emails: [],

      website: null,
    };
  }
}

const instance = new InstaCareClinicAdapter();

module.exports = {
  crawlInstaCareClinic: instance.crawlInstaCareClinic.bind(instance),
};
