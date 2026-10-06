const axios = require('axios');
const cheerio = require('cheerio');

const {
  crawlInstaCareClinic,
} = require('./InstaCareClinicAdapter');

const {
  crawlMarhamClinic,
} = require('./MarhamClinicAdapter');

// ==================================================
// CONSTANTS
// ==================================================

const THIRD_PARTY_DOMAINS = [
  'instacare.pk',
  'lookup.pk',
  'oladoc.com',
  'marham.pk',
  'healthwire.pk',
];

const SOCIAL_DOMAINS = [
  'facebook.com',
  'instagram.com',
  'twitter.com',
  'x.com',
  'linkedin.com',
  'youtube.com',
  'tiktok.com',
];

const PLATFORM_EMAIL_DOMAINS = [
  'instacare.pk',
  'lookup.pk',
  'oladoc.com',
  'marham.pk',
  'healthwire.pk',
];

const NON_MEDICAL_SERVICES = [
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

// ==================================================
// BASIC HELPERS
// ==================================================

function cleanText(value) {
  return String(value || '')
    .replace(/\s+/g, ' ')
    .trim();
}

function unique(values = []) {
  return [
    ...new Set(
      values
        .map(cleanText)
        .filter(Boolean)
    ),
  ];
}

function normalizeUrl(value) {
  const text = cleanText(value);

  if (!text) {
    return null;
  }

  try {
    return new URL(text).href;
  } catch (_) {
    return null;
  }
}

function getHostname(value) {
  try {
    return new URL(value)
      .hostname
      .toLowerCase()
      .replace(/^www\./, '');
  } catch (_) {
    return '';
  }
}

function matchesDomain(value, domains) {
  const hostname = getHostname(value);

  if (!hostname) {
    return false;
  }

  return domains.some(
    domain =>
      hostname === domain ||
      hostname.endsWith(`.${domain}`)
  );
}

function isThirdPartyDomain(value) {
  return matchesDomain(
    value,
    THIRD_PARTY_DOMAINS
  );
}

function isSocialDomain(value) {
  return matchesDomain(
    value,
    SOCIAL_DOMAINS
  );
}

function isBlockedWebsite(value) {
  return (
    isThirdPartyDomain(value) ||
    isSocialDomain(value)
  );
}

function isPlatformEmail(email) {
  const value =
    cleanText(email).toLowerCase();

  const domain =
    value.split('@')[1] || '';

  return PLATFORM_EMAIL_DOMAINS.some(
    blocked =>
      domain === blocked ||
      domain.endsWith(`.${blocked}`)
  );
}

// ==================================================
// JSON-LD
// ==================================================

function extractJsonLd($) {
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

function flattenJsonLd(items = []) {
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

// ==================================================
// PHONE HELPERS
// ==================================================

function normalizePhone(value) {
  return cleanText(value)
    .replace(/[^\d+]/g, '');
}

function looksLikePakistanPhone(value) {
  const phone =
    normalizePhone(value);

  return (
    /^03\d{9}$/.test(phone) ||
    /^\+923\d{9}$/.test(phone) ||
    /^0\d{9,10}$/.test(phone) ||
    /^\+92\d{9,11}$/.test(phone)
  );
}

function extractPhones($) {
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
        looksLikePakistanPhone(phone)
      ) {
        phones.push(phone);
      }
    }
  );

  return unique(phones);
}

// ==================================================
// EMAILS
// ==================================================

function extractEmails($) {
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
        !isPlatformEmail(email)
      ) {
        emails.push(email);
      }
    }
  );

  return unique(emails);
}

// ==================================================
// ADDRESS
// ==================================================

function formatStructuredAddress(
  address
) {
  if (!address) {
    return null;
  }

  if (
    typeof address === 'string'
  ) {
    return (
      cleanText(address) ||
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
    .map(cleanText)
    .filter(Boolean);

  return (
    unique(parts).join(', ') ||
    null
  );
}

function extractAddress(
  $,
  jsonObjects
) {
  for (
    const item of jsonObjects
  ) {
    const address =
      formatStructuredAddress(
        item.address
      );

    if (address) {
      return address;
    }

    const locationAddress =
      formatStructuredAddress(
        item.location?.address
      );

    if (locationAddress) {
      return locationAddress;
    }
  }

  return null;
}

// ==================================================
// DESCRIPTION
// ==================================================

function extractDescription($) {
  const description =
    cleanText(
      $('meta[name="description"]')
        .attr('content')
    );

  return description || null;
}

// ==================================================
// SERVICES
// ==================================================

function isValidMedicalService(
  value
) {
  const text =
    cleanText(value);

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
    NON_MEDICAL_SERVICES.some(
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

function addService(
  services,
  value
) {
  if (
    Array.isArray(value)
  ) {
    value.forEach(
      item =>
        addService(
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
    addService(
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
    isValidMedicalService(value)
  ) {
    services.push(
      cleanText(value)
    );
  }
}

function extractServices(
  $,
  jsonObjects
) {
  const services = [];

  /*
   * Structured medical information
   * is preferred.
   */

  for (
    const item of jsonObjects
  ) {
    addService(
      services,
      item.medicalSpecialty
    );

    addService(
      services,
      item.specialty
    );

    addService(
      services,
      item.availableService
    );

    addService(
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
        cleanText(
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
              addService(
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

  return unique(services);
}

// ==================================================
// OPENING HOURS
// ==================================================

function normalizeDay(value) {
  if (!value) {
    return '';
  }

  return cleanText(value)
    .split('/')
    .pop();
}

function isValidOpeningHours(
  value
) {
  const text =
    cleanText(value);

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

function formatHoursSpecification(
  specification
) {
  if (!specification) {
    return [];
  }

  if (
    Array.isArray(specification)
  ) {
    return specification.flatMap(
      formatHoursSpecification
    );
  }

  if (
    typeof specification ===
    'string'
  ) {
    return isValidOpeningHours(
      specification
    )
      ? [cleanText(specification)]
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
      .map(normalizeDay)
      .filter(Boolean)
      .join(', ');

  const opens =
    cleanText(
      specification.opens
    );

  const closes =
    cleanText(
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

  return isValidOpeningHours(
    result
  )
    ? [result]
    : [];
}

function extractOpeningHours(
  $,
  jsonObjects
) {
  const hours = [];

  /*
   * 1. JSON-LD
   */

  for (
    const item of jsonObjects
  ) {
    hours.push(
      ...formatHoursSpecification(
        item.openingHoursSpecification
      )
    );

    if (
      typeof item.openingHours ===
        'string' &&
      isValidOpeningHours(
        item.openingHours
      )
    ) {
      hours.push(
        cleanText(
          item.openingHours
        )
      );
    }

    if (item.location) {
      hours.push(
        ...formatHoursSpecification(
          item.location
            .openingHoursSpecification
        )
      );

      if (
        typeof item.location
          .openingHours ===
          'string' &&
        isValidOpeningHours(
          item.location.openingHours
        )
      ) {
        hours.push(
          cleanText(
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
        isValidOpeningHours(value)
      ) {
        hours.push(
          cleanText(value)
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
    unique(hours);

  return cleaned.length
    ? cleaned.join(' | ')
    : null;
}

// ==================================================
// OFFICIAL WEBSITE
// ==================================================

function extractOfficialWebsite(
  $,
  sourceUrl
) {
  /*
   * A third-party directory itself is
   * never treated as the clinic website.
   */

  if (
    !isBlockedWebsite(sourceUrl)
  ) {
    return normalizeUrl(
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
        cleanText(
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
      normalizeUrl(candidate);

    if (
      url &&
      !isBlockedWebsite(url)
    ) {
      return url;
    }
  }

  return null;
}

// ==================================================
// GENERIC SOURCE FETCH
// ==================================================

async function fetchSource(
  sourceUrl
) {
  const url =
    normalizeUrl(sourceUrl);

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

// ==================================================
// ENRICH ONE CLINIC
// ==================================================

async function enrichClinic(
  clinic,
  verifiedSourceUrls = []
) {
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
    isValidOpeningHours(
      enriched.openingHours
    )
  ) {
    openingHourCandidates.push({
      source: 'existing-record',

      value:
        cleanText(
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
        getHostname(sourceUrl);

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
          await crawlInstaCareClinic(
            sourceUrl
          );

        if (
          Array.isArray(
            data.services
          )
        ) {
          enriched.services =
            unique([
              ...enriched.services,
              ...data.services,
            ]).filter(
              isValidMedicalService
            );
        }

        if (
          data.specialty &&
          isValidMedicalService(
            data.specialty
          )
        ) {
          enriched.services =
            unique([
              ...enriched.services,
              data.specialty,
            ]).filter(
              isValidMedicalService
            );
        }

        if (
          data.openingHours &&
          isValidOpeningHours(
            data.openingHours
          )
        ) {
          openingHourCandidates.push({
            source: sourceUrl,

            value:
              cleanText(
                data.openingHours
              ),
          });
        }

        if (
          !cleanText(
            enriched.address
          ) &&
          cleanText(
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
          await crawlMarhamClinic(
            sourceUrl
          );

        if (
          Array.isArray(
            data.services
          )
        ) {
          enriched.services =
            unique([
              ...enriched.services,
              ...data.services,
            ]).filter(
              isValidMedicalService
            );
        }

        if (
          data.specialty &&
          isValidMedicalService(
            data.specialty
          )
        ) {
          enriched.services =
            unique([
              ...enriched.services,
              data.specialty,
            ]).filter(
              isValidMedicalService
            );
        }

        if (
          data.openingHours &&
          isValidOpeningHours(
            data.openingHours
          )
        ) {
          openingHourCandidates.push({
            source: sourceUrl,

            value:
              cleanText(
                data.openingHours
              ),
          });
        }

        if (
          !cleanText(
            enriched.address
          ) &&
          cleanText(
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
        await fetchSource(
          sourceUrl
        );

      const $ =
        cheerio.load(html);

      const jsonObjects =
        flattenJsonLd(
          extractJsonLd($)
        );

      const phones =
        extractPhones($);

      const emails =
        extractEmails($);

      const services =
        extractServices(
          $,
          jsonObjects
        );

      const openingHours =
        extractOpeningHours(
          $,
          jsonObjects
        );

      const sourceAddress =
        extractAddress(
          $,
          jsonObjects
        );

      const description =
        extractDescription($);

      const officialWebsite =
        extractOfficialWebsite(
          $,
          finalUrl
        );

      // ==================================================
      // MERGE PHONES
      // ==================================================

      enriched.phones =
        unique([
          ...enriched.phones,
          ...phones,
        ]).filter(
          looksLikePakistanPhone
        );

      // ==================================================
      // MERGE EMAILS
      // ==================================================

      enriched.emails =
        unique([
          ...enriched.emails,
          ...emails,
        ]).filter(
          email =>
            !isPlatformEmail(
              email
            )
        );

      // ==================================================
      // MERGE SERVICES
      // ==================================================

      enriched.services =
        unique([
          ...enriched.services,
          ...services,
        ]).filter(
          isValidMedicalService
        );

      // ==================================================
      // ADDRESS
      // ==================================================

      if (
        !cleanText(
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
        !cleanText(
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
        isValidOpeningHours(
          openingHours
        )
      ) {
        openingHourCandidates.push({
          source: finalUrl,

          value:
            cleanText(
              openingHours
            ),
        });
      }

      // ==================================================
      // OFFICIAL WEBSITE
      // ==================================================

      if (
        !cleanText(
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
    unique(
      enriched.phones
    ).filter(
      looksLikePakistanPhone
    );

  enriched.emails =
    unique(
      enriched.emails
    ).filter(
      email =>
        !isPlatformEmail(
          email
        )
    );

  enriched.services =
    unique(
      enriched.services
    ).filter(
      isValidMedicalService
    );

  enriched.sourceUrls =
    unique(
      enriched.sourceUrls
    );

  /*
   * Third-party/social websites must never
   * survive as official clinic website.
   */

  if (
    enriched.website &&
    isBlockedWebsite(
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
    !isValidOpeningHours(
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

// ==================================================
// VALIDATION
// ==================================================

function validateEnrichedClinic(
  clinic
) {
  const missingFields = [];
  const invalidFields = [];

  // ------------------------------------------
  // NAME
  // ------------------------------------------

  if (
    !cleanText(clinic.name)
  ) {
    missingFields.push(
      'name'
    );
  }

  // ------------------------------------------
  // CITY
  // ------------------------------------------

  if (
    !cleanText(clinic.city)
  ) {
    missingFields.push(
      'city'
    );
  }

  // ------------------------------------------
  // ADDRESS
  // ------------------------------------------

  if (
    !cleanText(clinic.address)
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
        !looksLikePakistanPhone(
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
    !cleanText(
      clinic.openingHours
    )
  ) {
    missingFields.push(
      'openingHours'
    );
  } else if (
    !isValidOpeningHours(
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
    isBlockedWebsite(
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
      isPlatformEmail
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

// ==================================================
// EXPORTS
// ==================================================

module.exports = {
  isValidMedicalService,
  enrichClinic,
  validateEnrichedClinic,
};